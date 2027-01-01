local Service = {}
local Career=require(script.Parent.CareerService)
local Party=require(script.Parent.PartyService)
local awarded=Instance.new("BindableEvent") Service.Awarded=awarded.Event
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Balance = require(script.Parent.ProgressionBalance)
local Policy = require(script.Parent.ProgressionPolicy)
local store = not RunService:IsStudio() and game:GetService("DataStoreService"):GetDataStore("CrossgroundsProgression_v1") or nil
local fields = {"XP","Coins","Kills","Deaths","Captures","PlaySeconds","BotKills","TrainingKills"}
local Schema=require(game.ReplicatedStorage.Crossgrounds.ProgressionSchema)
for _,key in Schema.Fields do if not table.find(fields,key) then table.insert(fields,key) end end
for _,mode in Schema.Modes do if mode~="general" then for _,key in Schema.Fields do table.insert(fields,Schema.Key(mode,key)) end end end
local Ranking=require(script.Parent.ProgressionRanking)
local CareerPolicy=require(game.ReplicatedStorage.Crossgrounds.CareerPolicy)
local IdentityCatalog=require(game.ReplicatedStorage.Crossgrounds.IdentityCatalog)
local FramePolicy=require(game.ReplicatedStorage.Crossgrounds.ProfileFramePolicy)
local savedFriends={}
local friendResults={}
local state = {}
local friendRate = {}
local function blank()
 local result = {}
 for _, key in fields do result[key] = 0 end
 return result
end
local function clean(source)
 local result = blank()
 if type(source) == "table" then
  for _, key in fields do
   local value = source[key]
   if type(value) == "number" and value == value and value >= 0 then result[key] = math.floor(math.min(value, 2^50)) end
  end
 end
 return result
end
local function level(xp)
 return math.floor((xp / 250) ^ (1 / 1.45)) + 1
end
-- The pre-migration store owns the selected cosmetics until the career cutover.
local function legacyProfile(record)
 local stats=table.clone(record.base)
 for _,key in fields do stats[key]+=record.pending[key] end
 stats.ProfileAppearance=record.appearance
 stats.ClanState=record.clanState
 local profile=CareerPolicy.Migrate(stats)
 IdentityCatalog.Grant(profile)
 profile.identityOnly=true
 return profile
end

local function publishAppearance(player,profile)
 local public=CareerPolicy.Public(profile,player.UserId,player.DisplayName)
 player:SetAttribute("CareerIdentity",game.HttpService:JSONEncode(public))
end

-- Clan-only adapter for servers that still use CrossgroundsProgression_v1.
-- The career store and its cutover flag remain untouched.
local Legacy={}
local clanCommitted=Instance.new("BindableEvent")
Legacy.Committed=clanCommitted.Event
Service.ClanProfile=Career.Enabled() and Career or Legacy

function Legacy.Get(player)
 local r=state[player]
 if not r or not r.loaded or r.clanError then return nil end
 local profile=legacyProfile(r)
 profile.revision=r.clanState and r.clanState.revision or 0
 return profile
end

function Legacy.Stage(player,apply)
 local r=state[player]
 local p=Legacy.Get(player)
 if not p then return false,"Perfil de clã indisponível." end
 local accepted,reason=apply(p)
 if not accepted then return false,reason end
 r.clanState={revision=p.revision,clan=p.clan,invites=p.clanInvites,reward=p.cosmetics.cards.clan==true}
 r.clanDirty=true
 return true
end

function Legacy.Flush(player)
 local r=state[player]
 if not r or not r.loaded or r.clanError then return false,"Perfil de clã indisponível." end
 if r.clanSaving then return false,"Salvamento de clã em andamento." end
 if not r.clanDirty then return true,Legacy.Get(player) end
 -- A retry after a lost response must confirm the same write. New awards
 -- arriving during UpdateAsync stay staged for the following revision.
 local snapshot=r.clanState
 local write=r.clanWrite
 if not write then
  write=table.clone(snapshot)
  write.revision+=1
  write.token=game.HttpService:GenerateGUID(false)
  r.clanWrite=write
  r.clanSource=snapshot
 end
 r.clanSaving=true
 local conflict=false
 local ok,saved=pcall(function()
  return store:UpdateAsync("u"..player.UserId,function(previous)
   conflict=false
   if previous~=nil and type(previous)~="table" then conflict=true return nil end
   local current=previous and previous.ClanState
   if type(current)=="table" and current.token==write.token then return previous end
   if (current~=nil and type(current)~="table") or (current and current.revision or 0)~=write.revision-1 then
    conflict=true return nil
   end
   local merged=table.clone(previous or {})
   merged.ClanState=write
   return merged
  end)
 end)
 r.clanSaving=false
 if not ok or not saved then
  if conflict then r.clanError="Perfil de clã alterado em outra sessão. Entre novamente." end
  return false,r.clanError or "Não foi possível confirmar o salvamento do clã. Atualize o painel."
 end
 r.clanDirty=r.clanState~=r.clanSource
 r.clanState.revision=write.revision
 r.clanWrite=nil
 r.clanSource=nil
 local p=Legacy.Get(player)
 if not p then return false,"Sessão encerrada." end
 p.clan=CareerPolicy.Copy(write.clan)
 p.clanInvites=CareerPolicy.Copy(write.invites)
 publishAppearance(player,p)
 clanCommitted:Fire(player,p)
 return true,p
end

function Legacy.Refresh(player)
 local r=state[player]
 if r and r.clanError then return false,r.clanError end
 if r and r.clanWrite then return Legacy.Flush(player) end
 return true
end

function Legacy.Mutate(player,apply)
 local r=state[player]
 if not r or r.clanSaving or r.clanWrite then return false,"Atualize o painel para confirmar o salvamento." end
 local ok,why=Legacy.Stage(player,apply)
 if not ok then return false,why end
 local saved,result=Legacy.Flush(player)
 return saved,saved and "Clã atualizado." or result
end

local function legacyAppearance(player,action,payload)
 local record=state[player]
 if not record or not record.loaded then return false,"Carregando perfil." end
 local profile=legacyProfile(record)
 if action=="get" then return true,profile end
 if player:GetAttribute("CrossgroundsMode")~="hub" or player:GetAttribute("CrossgroundsTransition")
  or player:GetAttribute("InMatch") or player:GetAttribute("InArena") then
  return false,"Volte ao lobby para personalizar o perfil."
 end
 if record.savingAppearance then return false,"Aguarde o salvamento." end
 local ok,reason
 if action=="identity" and type(payload)=="table" then
  ok,reason=CareerPolicy.EquipIdentity(profile,payload.slot,payload.id)
 elseif action=="frameLayers" then
  ok,reason=FramePolicy.Set(profile,payload)
 elseif action=="rankStyle" then
  ok,reason=CareerPolicy.SetRankStyle(profile,payload)
 else
  return false,"Recurso de carreira indisponível."
 end
 if not ok then return false,reason end
 local appearance={identity=profile.identity,frameLayers=profile.frameLayers,rankStyle=profile.rankStyle}
 record.savingAppearance=true
 local success,saved=pcall(function()
  return store:UpdateAsync("u"..player.UserId,function(previous)
   if previous~=nil and type(previous)~="table" then return nil end
   local nextRecord=table.clone(previous or {})
   nextRecord.ProfileAppearance=appearance
   return nextRecord
  end)
 end)
 record.savingAppearance=false
 if not success or not saved then return false,"Falha ao salvar personalização." end
 record.appearance=appearance
 if player.Parent and state[player]==record then publishAppearance(player,profile) end
 return true,"Perfil atualizado."
end

local function publish(player, record)
 if not player.Parent then return end
 for _, key in fields do player:SetAttribute("Progress"..key, record.base[key] + record.pending[key]) end
 local career=Career.Get(player)
 player:SetAttribute("ProgressLevel", career and require(game.ReplicatedStorage.Crossgrounds.CareerPolicy).Level(career.cycleXP,career.phase) or level(record.base.XP + record.pending.XP))
 player:SetAttribute("ProgressionReady", record.loaded)
end
local function award(player, amounts, mode, weapon, training)
 local record = state[player]
 if not record then return end
 local baseAmounts=table.clone(amounts)
 local profile=Career.Get(player)
 local membership=profile and profile.clan or record.clanState and record.clanState.clan
 local clanContext=membership and membership.state=="active"and{clanId=membership.id,epoch=membership.epoch}or nil
 local eligible=mode and Party.Session(player,mode)
 local weaponXP
 if amounts.XP and amounts.XP>0 then
  amounts=table.clone(amounts)
  amounts.XP,weaponXP=Party.RewardXP(player,amounts.XP,mode,weapon,training)
 end
 if Career.Enabled() and record.loaded then Career.Award(player,amounts,mode,weapon,weaponXP) end
 for key, value in pairs(amounts) do
  if record.pending[key] and type(value) == "number" and value > 0 then
   record.pending[key] += math.floor(value)
   local modeKey=mode and Schema.Key(mode,key)
   if modeKey and mode~="general" and record.pending[modeKey] then record.pending[modeKey]+=math.floor(value) end
  end
 end
 publish(player, record)
 if record.loaded then awarded:Fire(player,mode,baseAmounts,weapon,amounts.XP or 0,training==true,eligible==true,clanContext) end
 return amounts.XP or 0
end
local function tick(player)
 local record=state[player] if not record then return end
 local time=os.clock() local elapsed=math.max(0,math.floor(time-record.lastTick))
 record.lastTick+=elapsed
 if elapsed>0 then award(player,{PlaySeconds=elapsed},record.mode) end
 record.mode=player:GetAttribute("CrossgroundsMode")
end
function Service.Kill(player,kind,headshot,weapon)
 local amounts=Policy.Reward(kind,headshot)
 local mode=kind=="training" and (player:GetAttribute("CrossgroundsMode")=="ctf" and "ctf" or "arena") or kind=="arena" and "arena" or "ctf"
 return award(player,amounts,mode,weapon,kind=="training")
end
function Service.ArenaDeath(player) award(player,{Deaths=1},"arena") end
function Service.ArenaKill(player,headshot) return Service.Kill(player,"arena",headshot) end
function Service.CTFKill(player,isBot,weapon) return Service.Kill(player,isBot and "bot" or "ctf",false,weapon) end
local function flushClan(player)
 local r=state[player]
 if r and r.clanDirty and not r.clanSaving then Legacy.Flush(player) end
end
local function save(player)
 local record = state[player]
 if not record or not record.loaded or record.saving then return end
 if Career.Enabled() then
  record.saving=true
  local ok,saved=Career.Flush(player)
  if ok then
   record.base=clean(saved.stats)
   local current=Career.Get(player)
   for _,key in fields do record.pending[key]=math.max(0,(current.stats[key] or 0)-record.base[key]) end
   publish(player,record)
  end
  record.saving=false return
 end
 if RunService:IsStudio() or player.UserId<=0 then return end
 local delta = {}
 local dirty = false
 for _, key in fields do delta[key] = record.pending[key] if delta[key] > 0 then dirty = true end end
 if not dirty and record.visitSaved then Ranking.Index(player.UserId,record.base) return end
 record.saving = true
 local ok, saved = pcall(function()
  return store:UpdateAsync("u" .. player.UserId, function(previous)
   local merged = clean(previous)
   if type(previous)=="table" then merged.ProfileAppearance=previous.ProfileAppearance merged.ClanState=previous.ClanState end
   for _, key in fields do merged[key] += delta[key] end
   merged.HasPlayed=true
   return merged
  end)
 end)
 if ok then
  record.visitSaved=true
  record.base = clean(saved)
  for _, key in fields do record.pending[key] = math.max(0, record.pending[key] - delta[key]) end
  publish(player, record)
  Ranking.Index(player.UserId,record.base)
 else
  warn("Crossgrounds progression save: " .. tostring(saved))
 end
 record.saving = false
end
local function watchStats(player, record, folder)
 if not folder or not folder:IsA("Folder") or record.watched[folder] then return end
 record.watched[folder] = true
 local map = {
  Deaths = {Deaths = 1},
  Captures = {XP = "CTFCaptureXP", Coins = "CTFCaptureCoins", Captures = 1},
 }
 for name, rule in pairs(map) do
  local value = folder:FindFirstChild(name)
  if value and value:IsA("IntValue") then
   local previous = value.Value
   table.insert(record.connections, value.Changed:Connect(function(newValue)
    local gained = math.max(0, newValue - previous)
    previous = newValue
    if gained == 0 or player:GetAttribute("CrossgroundsMode") ~= "ctf" then return end
    local amounts = {}
    for key, amount in pairs(rule) do
     amounts[key] = type(amount) == "string" and Balance.Get(amount) * gained or amount * gained
    end
    award(player, amounts,"ctf")
   end))
  end
 end
end
local function added(player)
 if state[player] then return end
 local record = {lastTick=os.clock(),lastSave=os.clock(),mode=player:GetAttribute("CrossgroundsMode"),base = blank(), pending = blank(), loaded = false, saving = false, watched = {}, connections = {}}
 state[player] = record
 table.insert(record.connections,player:GetAttributeChangedSignal("CrossgroundsMode"):Connect(function() tick(player) end))
 publish(player, record)
 table.insert(record.connections, player.ChildAdded:Connect(function(child)
  if child.Name == "leaderstats" then watchStats(player, record, child) end
 end))
 watchStats(player, record, player:FindFirstChild("leaderstats"))
 task.spawn(function()
  local attempt=0
  while state[player]==record and player.Parent do
   attempt+=1
   local data,err
   if Career.Enabled() then data,err=Career.Open(player)
   elseif not RunService:IsStudio() and player.UserId>0 then
    local ok,value=pcall(function() return store:GetAsync("u"..player.UserId) end)
    if ok then
     data=clean(value)
     record.visitSaved=Policy.HasPlayed(value)
     record.appearance=type(value)=="table" and value.ProfileAppearance or nil
     if type(value)=="table" and value.ClanState~=nil then
      local valid=CareerPolicy.Migrate({ClanState=value.ClanState})
      if valid then record.clanState=value.ClanState else record.clanError="Dados de clã inválidos." end
     end
    else err=tostring(value) end
   else data=blank() end
   if data then
    if Career.Enabled() then record.base=clean(data.stats) record.visitSaved=true Career.Award(player,record.pending)
    else
     record.base=clean(data)
     publishAppearance(player,legacyProfile(record))
    end
    player:SetAttribute("ProgressionLoadError",nil) player:SetAttribute("ProgressionLoadAttempt",attempt)
    break
   end
   player:SetAttribute("ProgressionLoadError",true) player:SetAttribute("ProgressionLoadAttempt",attempt)
   player:SetAttribute("ProgressionLoadMessage",err or "Tentando carregar perfil novamente.")
   warn("Crossgrounds profile retry / "..player.UserId..": "..tostring(err))
   task.wait(math.min(30,2^math.min(attempt,5)))
  end
  if state[player] == record and player.Parent then record.loaded = true publish(player, record) Ranking.Index(player.UserId,record.base) end
 end)
end
function Service.Snapshot(player)
 local record=state[player] if not record then return nil end
 local data={userId=player.UserId,name=player.DisplayName,ready=record.loaded}
 for _,key in fields do data[key]=record.base[key]+record.pending[key] end
 local career=Career.Get(player)
 if career then for key,value in Career.Stats(career) do if key:sub(1,6)=="Career" then data[key]=value end end end
 data.Level=career and require(game.ReplicatedStorage.Crossgrounds.CareerPolicy).Level(career.cycleXP,career.phase) or level(data.XP) return data
end
function Service.Result(player,mode,won,extra)
 if not Schema.Primary[mode] then return end
 local amounts=table.clone(extra or {})
 amounts[won and "Wins" or "Losses"]=1
 award(player,amounts,mode)
end
function Service.GetOutResult(round)
 if not round or round.progressRecorded then return end
 round.progressRecorded=true
 if round.ending and round.ending:find("technical",1,true) then return end
 local escaped=0
 for p,result in round.status do
  local won=result=="escaped" or result=="beast_contained"
  if won then escaped+=1 end
  if result~="disconnected" then Service.Result(p,"get_out",won,won and {SurvivorWins=1,Escapes=result=="escaped" and 1 or 0} or nil) end
 end
 if round.beast and round.beast.Parent then Service.Result(round.beast,"get_out",escaped==0,escaped==0 and {BeastWins=1} or nil) end
end
local friendFlights={}
local function friends(player)
 local cached=friendResults[player]
 if cached and (friendFlights[player] or os.clock()-cached.at<120) then return cached.rows,cached.message,friendFlights[player]~=nil end
 local own=Service.Snapshot(player)
 cached={at=os.clock(),rows=own and {own} or {},message="Consultando amigos com histórico..."}
 friendResults[player]=cached local token={} friendFlights[player]=token
 task.spawn(function()
  local ok,pages=pcall(function() return Players:GetFriendsAsync(player.UserId) end)
  if not ok then cached.message="Lista de amigos indisponível; nova tentativa em instantes." cached.at=os.clock()-110 friendFlights[player]=nil return end
  local candidates={}
  repeat
   for _,friend in pages:GetCurrentPage() do table.insert(candidates,friend) if #candidates>=60 then break end end
   if #candidates>=60 or pages.IsFinished then break end
   if not pcall(function() pages:AdvanceToNextPageAsync() end) then break end
  until false
  local cursor,matches,remaining=0,0,4
  local function valid() return player.Parent and friendFlights[player]==token end
  for _=1,4 do task.spawn(function()
   local success,err=xpcall(function()
    while valid() and matches<8 do
     cursor+=1 local friend=candidates[cursor] if not friend then break end
     local id=friend.Id local online=Players:GetPlayerByUserId(id) local data=online and Service.Snapshot(online)
     if not data or not data.ready then
      local saved=savedFriends[id]
      if saved and os.clock()-saved.at<120 then data=saved.data
      elseif Career.Enabled() then data=Career.ReadStats(id) savedFriends[id]={at=os.clock(),data=data}
      elseif not RunService:IsStudio() then
       local read,value=pcall(function() return store:GetAsync("u"..id) end)
       data=read and Policy.HasPlayed(value) and value or nil savedFriends[id]={at=os.clock(),data=data}
      else data=nil end
     end
     if data and valid() and matches<8 then
      matches+=1 local row=table.clone(data) row.userId=id row.name=friend.DisplayName or friend.Username
      row.Level=row.CareerLevel or level(row.XP or 0) table.insert(cached.rows,row)
      table.sort(cached.rows,function(a,b)return (a.XP or 0)>(b.XP or 0)end)
     end
     task.wait(.1)
    end
   end,debug.traceback)
   if not success then warn("Friend progress: "..tostring(err)) end
   remaining-=1
   if remaining==0 and valid() then cached.at=os.clock() cached.message="Até 8 amigos com histórico, entre os 60 contatos consultados." friendFlights[player]=nil end
  end) end
 end)
 return cached.rows,cached.message,true
end
function Service:Start()
 if self.started then return end
 self.started = true
 Career.Start(legacyAppearance)
 Career.Committed:Connect(function(player,saved) Ranking.Index(player.UserId,Career.Stats(saved)) end)
 Career.Changed:Connect(function(player) local r=state[player] if r then publish(player,r) end end)
 local remotes = game.ReplicatedStorage.Crossgrounds.Remotes
 Ranking.Start(Service.Snapshot,friends)
 local profile=remotes:FindFirstChild("GetProgressProfile") or Instance.new("RemoteFunction")
 profile.Name="GetProgressProfile" profile.Parent=remotes
 profile.OnServerInvoke=function(player) return Service.Snapshot(player) end
 local compare = remotes:FindFirstChild("GetFriendProgress") or Instance.new("RemoteFunction")
 compare.Name = "GetFriendProgress"
 compare.Parent = remotes
 compare.OnServerInvoke = function(player)
  local now = os.clock()
  if now - (friendRate[player] or -100) < .2 then return nil, "Aguarde para atualizar o comparativo." end
  friendRate[player] = now
  return friends(player)
 end
 Players.PlayerAdded:Connect(added)
 Players.PlayerRemoving:Connect(function(player)
  tick(player) flushClan(player) save(player)
  if Career.Enabled() then Career.Close(player) end
  local record = state[player]
  if record then for _, connection in ipairs(record.connections) do connection:Disconnect() end end
  state[player] = nil friendRate[player] = nil friendResults[player]=nil friendFlights[player]=nil
 end)
 for _, player in Players:GetPlayers() do added(player) end
 task.spawn(function()
  while true do
   task.wait(2)
   local hub = workspace:FindFirstChild("CrossgroundsPrototype")
   local zone = hub and hub:FindFirstChild("AFKZone")
   for _, player in Players:GetPlayers() do
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local inside = false
    if zone and root and player:GetAttribute("CrossgroundsMode") == "hub" then
     local p = zone.CFrame:PointToObjectSpace(root.Position)
     inside = math.abs(p.X) <= zone.Size.X/2 and math.abs(p.Y) <= zone.Size.Y/2 and math.abs(p.Z) <= zone.Size.Z/2
    end
    if player:GetAttribute("IsAFK") ~= inside then player:SetAttribute("IsAFK", inside) end
   end
  end
 end)
 task.spawn(function()
  while true do
   task.wait(10)
   for _, player in Players:GetPlayers() do
    tick(player)
    local record=state[player]
    if record and os.clock()-record.lastSave>=60 then record.lastSave=os.clock() flushClan(player) save(player) end
   end
  end
 end)
 game:BindToClose(function()
  for _, player in Players:GetPlayers() do tick(player) flushClan(player) save(player) end
 end)
end
return Service
