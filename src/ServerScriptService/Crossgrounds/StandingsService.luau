local Service={}
local Players=game:GetService("Players")
local Match=require(script.Parent.MatchStats)
local Sort=require(game.ReplicatedStorage.Crossgrounds.Standings)
function Service:Snapshot(mode)
 local rows={}
 for _,player in Players:GetPlayers() do
  if player:GetAttribute("CrossgroundsMode")==mode and (mode~="ctf" or player:GetAttribute("InMatch")) then
   local team=mode=="get_out" and (player:GetAttribute("GetOutRole")=="beast" and "Beast" or "Survivors") or player.Team and player.Team.Name
   local row=Match.Row(player,mode,team)
   if row then
    row.prestige=player:GetAttribute("Podium_"..mode)
    row.status=player:GetAttribute("GetOutResult") or player:GetAttribute("GetOutRole")
    table.insert(rows,row)
   end
  end
 end
 if mode=="ctf" then for _,row in Match.Bots(mode) do table.insert(rows,row) end end
 Sort.Sort(rows)
 local groups=mode=="ctf" and {{id="Blue",name="TIME A · AZUL",color=Color3.fromRGB(91,169,255),entries={}},{id="Red",name="TIME B · VERMELHO",color=Color3.fromRGB(245,103,108),entries={}}}
  or mode=="get_out" and {{id="Survivors",name="TIME A · SOBREVIVENTES",color=Color3.fromRGB(91,199,164),entries={}},{id="Beast",name="TIME B · BESTA",color=Color3.fromRGB(224,116,107),entries={}}} or nil
 if groups then
  for _,row in rows do for _,group in groups do if row.team==group.id then table.insert(group.entries,row) end end end
  for _,group in groups do Sort.Sort(group.entries) end
 end
 return {mode=mode,entries=rows,teams=groups,round=mode=="ctf" and workspace:GetAttribute("CTFMatchSequence") or nil}
end
function Service:Start()
 if self.started then return end self.started=true
 local root=game.ReplicatedStorage.Crossgrounds.Remotes
 local event=root:FindFirstChild("Standings") or Instance.new("RemoteEvent") event.Name="Standings" event.Parent=root
 local get=root:FindFirstChild("GetStandings") or Instance.new("RemoteFunction") get.Name="GetStandings" get.Parent=root
 get.OnServerInvoke=function(player) return self:Snapshot(player:GetAttribute("CrossgroundsMode")) end
 task.spawn(function() while true do
  local packets={}
  for _,player in Players:GetPlayers() do
   local mode=player:GetAttribute("CrossgroundsMode")
   if mode=="arena" or mode=="ctf" or mode=="get_out" or mode=="duels" then
    if not packets[mode] then
     local ok,value=xpcall(function() return self:Snapshot(mode) end,debug.traceback)
     if ok then packets[mode]=value else warn("Standings "..mode..": "..tostring(value)) workspace:SetAttribute("StandingsError",tostring(value):sub(1,1000)) end
    end
    if packets[mode] then event:FireClient(player,packets[mode]) end
   end
  end
  task.wait(1)
 end end)
end
return Service
