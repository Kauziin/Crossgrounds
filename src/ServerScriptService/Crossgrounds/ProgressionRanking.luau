-- Ranking callbacks read local caches only. Storage and name resolution run in bounded workers.
local R={}
local Players=game:GetService("Players")
local DSS=game:GetService("DataStoreService")
local studio=game:GetService("RunService"):IsStudio()
local S=require(game.ReplicatedStorage.Crossgrounds.ProgressionSchema)
local Career=require(script.Parent.CareerService)
local cache,names,nameQueue,nameBusy,nameRetry={},{},{},{},{}
local indexQueue,indexed,indexActive,indexWorkers={},{},{},0
local snapshot,friends
local function store(mode,metric) return DSS:GetOrderedDataStore((mode=="general" and metric=="Level" and Career.Enabled() and "CG_Rank_v3_" or "CG_Rank_v2_")..mode.."_"..metric) end
local function sort(rows)
 table.sort(rows,function(a,b) return a.value==b.value and a.userId<b.userId or a.value>b.value end)
 for i,row in rows do row.rank=i end
end
local function pumpIndex()
 while indexWorkers<2 and next(indexQueue) do
  local id,data
  for candidate,value in indexQueue do if not indexActive[candidate] then id=candidate data=value break end end
  if not id then break end
  indexQueue[id]=nil indexActive[id]=true indexWorkers+=1
  task.spawn(function()
   local ok,err=xpcall(function()
    local scores=indexed[id] or {} indexed[id]=scores
    for _,mode in S.Modes do for _,metric in S.Metrics[mode] do
     local key=mode..metric local value=S.Value(data,mode,metric)
     if value>0 and scores[key]~=value then
      local saved,message=pcall(function() store(mode,metric):UpdateAsync(tostring(id),function(old) return math.max(old or 0,value) end) end)
      if saved then scores[key]=value if cache[key] then cache[key].at=-math.huge end
      else warn("Ranking index "..key..": "..tostring(message)) end
      task.wait(.1)
     end
    end end
   end,debug.traceback)
   if not ok then warn("Ranking index worker: "..tostring(err)) end
   indexWorkers-=1 indexActive[id]=nil pumpIndex()
  end)
 end
end
function R.Index(id,data)
 if studio or id<=0 or type(data)~="table" then return end
 indexQueue[id]=table.clone(data) pumpIndex()
end
local function displayName(id)
 local online=Players:GetPlayerByUserId(id)
 if online then return online.DisplayName end
 if names[id] then return names[id] end
 if not nameBusy[id] and os.clock()>=(nameRetry[id] or 0) then nameQueue[id]=true end
 return "Jogador "..id,nameBusy[id]~=nil or nameQueue[id]~=nil
end
local function refresh(mode,metric)
 local key=mode..metric local value=cache[key]
 if not value then value={at=0,rows={},ready=false} cache[key]=value end
 if value.loading or value.retryAt and os.clock()<value.retryAt or value.ready and os.clock()-value.at<120 then return value end
 value.loading=true
 task.spawn(function()
  local started=os.clock()
  local ok,result=pcall(function()
   local pages=store(mode,metric):GetSortedAsync(false,100,1)
   local rows={}
   for _,entry in pages:GetCurrentPage() do local id=tonumber(entry.key) if id and id>0 then table.insert(rows,{userId=id,value=entry.value}) displayName(id) end end
   sort(rows) return {rows=rows,complete=pages.IsFinished}
  end)
  value.loading=false value.duration=os.clock()-started
  if ok then value.rows=result.rows value.complete=result.complete value.ready=true value.at=os.clock() value.error=nil value.retryAt=nil
  else value.error=tostring(result) value.retryAt=os.clock()+10 warn("Ranking read "..key..": "..value.error) end
  workspace:SetAttribute("RankingLastQuerySeconds",value.duration)
  workspace:SetAttribute("RankingLastQuery",key)
 end)
 return value
end
local function global(player,mode,metric)
 if studio then return {entries={},unavailable=true,complete=true,refreshing=false,message="Ranking global exige servidor publicado. Dados de Studio não concedem prestígio."} end
 local value=refresh(mode,metric) local entries={} local personal local resolvingNames=false
 for i,row in value.rows do
  local label,pending=displayName(row.userId) resolvingNames=resolvingNames or pending==true
  table.insert(entries,{rank=i,userId=row.userId,name=label,value=row.value})
  if player and row.userId==player.UserId then
   local tiedBoundary=not value.complete and row.value==value.rows[#value.rows].value
   personal={rank=not tiedBoundary and i or nil,value=row.value,label=tiedBoundary and "Posição em empate fora do limite da consulta" or nil}
  end
 end
 if player and not personal then
  local own=snapshot(player)
  personal={value=own and S.Value(own,mode,metric) or 0,label=value.ready and "Fora do Top 100 consultado" or "Consultando classificação"}
 end
 local message=not value.ready and (value.error and "Consulta indisponível; nova tentativa em instantes." or "Consultando classificação...")
  or value.error and "Exibindo última classificação disponível; tentando atualizar."
  or "Top 100 · empates ordenados por ID."
 return {entries=entries,personal=personal,complete=value.complete==true,at=value.at,refreshing=value.loading or not value.ready or value.error~=nil or resolvingNames,
  message=message,verified=value.ready and (value.complete or #value.rows>=3 and value.rows[3].value>value.rows[#value.rows].value)}
end
-- The lobby shares the same ordered store and name workers as the rankings menu.
local function playtimeBoard()
 if not R.started then return nil, "loading" end
 if studio then
  local rows = {}
  for _, player in Players:GetPlayers() do
   local data = snapshot(player)
   if data and data.ready and data.PlaySeconds > 0 then
    table.insert(rows, {userId=player.UserId, name=player.DisplayName, value=data.PlaySeconds})
   end
  end
  sort(rows)
  return rows, "studio"
 end

 local ranking = global(nil, "general", "PlaySeconds")
 local source = cache.generalPlaySeconds
 if not source.ready then return nil, source.error and "error" or "loading" end
 return ranking.entries, source.error and "stale" or "ready"
end

local function prestige()
 for mode,metric in S.Primary do
  local data=global(nil,mode,metric)
  if data.verified then
   local ranks={} for i=1,math.min(3,#data.entries) do ranks[data.entries[i].userId]=i end
   for _,player in Players:GetPlayers() do player:SetAttribute("Podium_"..mode,ranks[player.UserId]) end
  end
 end
end
function R.Start(getSnapshot,getFriends)
 if R.started then return end R.started=true snapshot=getSnapshot friends=getFriends
 local hub = workspace:FindFirstChild("CrossgroundsPrototype")
 local lobby = hub and hub:FindFirstChild("LobbyWorld")
 local board = lobby and lobby:FindFirstChild("TimePlayedLeaderboard")
 if board then
  -- The sandboxed display receives public rows, never a reference to the ranking service.
  task.spawn(function()
   local http = game:GetService("HttpService")
   local storage = game:GetService("ServerStorage")
   while board:IsDescendantOf(workspace) do
    local rows, status = playtimeBoard()
    local interval = status == "ready" and 60 or 5
    storage:SetAttribute("PlaytimeNextUpdate", workspace:GetServerTimeNow() + interval)
    storage:SetAttribute("PlaytimeSnapshot", http:JSONEncode({rows=rows, status=status}))
    task.wait(interval)
   end
  end)
 end
 local root=game.ReplicatedStorage.Crossgrounds.Remotes
 local remote=root:FindFirstChild("GetProgressRanking") or Instance.new("RemoteFunction") remote.Name="GetProgressRanking" remote.Parent=root
 local rates={}
 remote.OnServerInvoke=function(player,mode,metric,scope)
  if not S.Valid(mode,metric) or (scope~="global" and scope~="friends") then return nil,"Filtro inválido." end
  local now=os.clock() if now-(rates[player] or -100)<.2 then return nil,"Aguarde antes de atualizar.",.25 end rates[player]=now
  if scope=="global" then return global(player,mode,metric) end
  local records,message,refreshing=friends(player) local rows={}
  for _,data in records do table.insert(rows,{userId=data.userId,name=data.name,value=S.Value(data,mode,metric)}) end
  sort(rows) local personal for _,row in rows do if row.userId==player.UserId then personal={rank=row.rank,value=row.value} end end
  return {entries=rows,personal=personal,message=message,refreshing=refreshing}
 end
 Players.PlayerRemoving:Connect(function(player) rates[player]=nil end)
 -- A small fixed pool prevents a Top 100 request from spawning 100 simultaneous name calls.
 for _=1,4 do task.spawn(function() while R.started do
  local id=next(nameQueue)
  if id then
   nameQueue[id]=nil nameBusy[id]=true
   local ok,value=pcall(function() return Players:GetNameFromUserIdAsync(id) end)
   if ok then names[id]=value nameRetry[id]=nil else nameRetry[id]=os.clock()+30 end
   nameBusy[id]=nil
  end
  task.wait(.2)
 end end) end
 task.spawn(function() while R.started do prestige() task.wait(5) end end)
end
return R
