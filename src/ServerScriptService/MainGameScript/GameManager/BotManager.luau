local Bots={}
local Players=game:GetService("Players")
local Teams=game:GetService("Teams")
local Flags=require(script.Parent.FlagService)
local Brain=require(script.Parent.BotBrain)
local Avatar=require(script.Parent.AvatarService)
local Spawn=require(script.Parent.SpawnService)
local Damage=require(script.Parent.DamageService)
local Arsenal=require(game.ServerScriptService.Crossgrounds.BotArsenal)
local MatchStats=require(game.ServerScriptService.Crossgrounds.CTFMatchStats)
local Match=require(game.ServerScriptService.Crossgrounds.MatchStats)
local template=game.ServerStorage.CTFBotTemplate
local folder=workspace:FindFirstChild("CTFBots") or Instance.new("Folder",workspace) folder.Name="CTFBots"
local bench=Instance.new("Folder") bench.Name="CrossgroundsBotBench" bench.Parent=game.ServerStorage
local bots={Blue={},Red={}} local active=false local generation=0
local function park(entry)
 local model=entry.model
 Brain:Stop(model) Damage:Unwatch(model) Flags:DropCarrier(model)
 model.Parent=bench entry.deployed=false
end
local function create(team,slot)
 local model=template:Clone()
 model:SetAttribute("CTFBot",true) model:SetAttribute("CTFTeam",team.Name) model:SetAttribute("CTFSlot",slot)
 model:SetAttribute("CTFRole",slot<=2 and "Runner" or slot<=4 and "Soldier" or "Guardian")
 model.Parent=bench
 local weapon=Arsenal.Assign(model:GetAttribute("CTFRole"))
 model:SetAttribute("BotWeaponId",weapon)
 local entry={model=model,slot=slot,team=team,readyAt=0,deployed=false,weapon=weapon}
 local h=model:FindFirstChildOfClass("Humanoid") h.BreakJointsOnDeath=false h.RequiresNeck=false
 Avatar:Apply(model,slot+(team.Name=="Red" and 6 or 0),team)
 MatchStats.Attach(model) Match.SetActive(model,"ctf",false)
 return entry
end
local function deploy(entry)
 local model,team,slot=entry.model,entry.team,entry.slot
 if not model:GetAttribute("AvatarReady")then return end
 Damage:Unwatch(model)
 if not Avatar:Restore(model)then return end
 local animate=model:FindFirstChild("Animate")if animate then animate.Enabled=false end
 local h=model:FindFirstChildOfClass("Humanoid")
 h.BreakJointsOnDeath=false h.RequiresNeck=false h.MaxHealth=300 h.Health=300
 entry.deployed=true model:SetAttribute("BotRespawning",false) model.Parent=folder
 Avatar:Decorate(model,team)
 MatchStats.Attach(model)
 Spawn:Place(model,team)
 local root=model:FindFirstChild("HumanoidRootPart") if root then root.AssemblyLinearVelocity=Vector3.zero root.AssemblyAngularVelocity=Vector3.zero pcall(function() root:SetNetworkOwner(nil) end) end
 local role=model:GetAttribute("CTFRole")
 local tool=Arsenal.Create(entry.weapon) tool.Parent=model h:EquipTool(tool)
 Damage:Watch(model)
 if animate then animate.Enabled=true end
 local round=generation
 h.Died:Once(function()
  Brain:Stop(model) Damage:Unwatch(model) Flags:DropCarrier(model)
  model:SetAttribute("BotRespawning",true)
  entry.readyAt=os.clock()+7+math.random()*2 entry.deployed=false
  task.delay(2.5,function()
   if active and generation==round and model.Parent and model:FindFirstChildOfClass("Humanoid")==h then model.Parent=bench end
  end)
 end)
 task.spawn(function() if active and entry.deployed then Brain:Start(model,team,slot,Flags,function() return active and entry.deployed and generation==round end) end end)
end
function Bots:Reconcile()
 if not active then return end
 local roster={}
 for _,team in Teams:GetTeams()do if bots[team.Name]then
  local humans=0 for _,p in Players:GetPlayers()do if p:GetAttribute("InMatch")and p.Team==team then humans+=1 end end
  for slot=1,6 do local entry=bots[team.Name][slot]if not entry then entry=create(team,slot)bots[team.Name][slot]=entry end if slot<=6-humans then table.insert(roster,entry)end end
 end end
 require(game.ServerScriptService.Crossgrounds.BotProfiles).Assign(roster)
 for _,team in Teams:GetTeams() do
  local list=bots[team.Name]
  if list then
   local humans=0 for _,player in Players:GetPlayers() do if player:GetAttribute("InMatch") and player.Team==team then humans+=1 end end
   local needed=math.max(0,6-humans)
   for slot=1,6 do if not list[slot]then list[slot]=create(team,slot)end end
   for slot=1,6 do
    local entry=list[slot]
    if not entry then entry=create(team,slot) list[slot]=entry end
    Avatar:RefreshExclusion(entry.model,slot+(team.Name=="Red" and 6 or 0),team)
    if slot>needed then
     if entry.deployed then park(entry) end
     Match.SetActive(entry.model,"ctf",false)
    else
     Match.SetActive(entry.model,"ctf",true)
     if not entry.deployed and os.clock()>=entry.readyAt then deploy(entry)
     elseif entry.deployed and entry.model:GetAttribute("BotRuntimeActive")==false and os.clock()>=(entry.restartAt or 0)then
      entry.restartAt=os.clock()+2
      Brain:Start(entry.model,team,slot,Flags,function()return active and entry.deployed end)
     end
    end
   end
  end
 end
end
function Bots:StartRound()
 self:StopRound() generation+=1 Avatar:BeginRound() Arsenal.BeginRound() active=true self:Reconcile()
end
function Bots:StopRound()
 active=false generation+=1
 for _,list in bots do for slot,entry in list do
  park(entry) MatchStats.Remove(entry.model) entry.model:Destroy() list[slot]=nil
 end end
end
function Bots:GetCounts()
 local function count(list)
  local total=0 for _,entry in list do local h=entry.model:FindFirstChildOfClass("Humanoid") if entry.deployed and h and h.Health>0 then total+=1 end end return total
 end
 return count(bots.Blue),count(bots.Red)
end
Players.PlayerAdded:Connect(function(player)
 if not active then return end
 for _,list in bots do for _,entry in list do
  local model=entry.model
  if model:GetAttribute("AvatarUserId")==player.UserId or (model:GetAttribute("BotUsername") or ""):lower()==player.Name:lower() then
   Avatar:RefreshExclusion(model,entry.slot+(entry.team.Name=="Red" and 6 or 0),entry.team)
  end
 end end
end)
return Bots
