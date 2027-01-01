local Avatar={}
local Players=game:GetService("Players")
local Outlines=require(game.ServerScriptService.Crossgrounds.CharacterOutlines)
local pool,seen,cache,loading={},{},{},{}
local roster,usedIds,usedNames={},{},{}
local rigs=setmetatable({},{__mode="k"})
local aliases={"CG_Eco","CG_Nimbo","CG_Rubi","CG_Cobalto","CG_Lince","CG_Orion","CG_Brisa","CG_Atlas","CG_Cedro","CG_Rastro","CG_Vega","CG_Faisca"}
local function collect(player)
 if player.UserId<=0 then return end
 local ok,pages=pcall(function() return Players:GetFriendsAsync(player.UserId) end)
 if not ok then return end
 for _=1,2 do
  for _,friend in pages:GetCurrentPage() do
   if not seen[friend.Id] and type(friend.Username)=="string" then seen[friend.Id]=true table.insert(pool,{id=friend.Id,username=friend.Username}) end
  end
  if pages.IsFinished then break end
  if not pcall(function() pages:AdvanceToNextPageAsync() end) then break end
 end
end
local function excluded(item)
 if item.id>0 and Players:GetPlayerByUserId(item.id) then return true end
 for _,player in Players:GetPlayers() do if player.Name:lower()==item.username:lower() then return true end end
 return false
end
local function fallback(slot)
 local username=aliases[(slot-1)%#aliases+1]
 local suffix=0
 while usedNames[username:lower()] or excluded({id=0,username=username}) do suffix+=1 username=aliases[(slot-1)%#aliases+1].."_"..suffix end
 usedNames[username:lower()]=true
 return {id=0,username=username,slot=slot}
end
function Avatar:BeginRound() for _,rig in rigs do rig:Destroy()end rigs=setmetatable({},{__mode="k"}) roster={} usedIds={} usedNames={} end
function Avatar:Identity(slot)
 local item=roster[slot]
 if item and excluded(item) then item=nil end
 if not item then
  for _,candidate in pool do
   if not excluded(candidate) and not usedIds[candidate.id] and not usedNames[candidate.username:lower()] then
    item={id=candidate.id,username=candidate.username,slot=slot} usedIds[item.id]=true usedNames[item.username:lower()]=true break
   end
  end
  item=item or fallback(slot) roster[slot]=item
 end
 return item
end
function Avatar:Decorate(bot,team)
 local h=bot:FindFirstChildOfClass("Humanoid") if not h then return end
 local display=(bot:GetAttribute("BotUsername") or bot:GetAttribute("BotAlias") or bot.Name).." (AI)"
 h.DisplayName=display h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.Viewer
 h.NameDisplayDistance=0 h.HealthDisplayDistance=45 h.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOn
 Outlines.Apply(bot,team)
 local head=bot:FindFirstChild("Head")
 if head then
  local old=head:FindFirstChild("TeamTag") if old then old:Destroy() end
  local tag=Instance.new("BillboardGui") tag.Name="TeamTag" tag.Size=UDim2.fromOffset(180,20) tag.StudsOffsetWorldSpace=Vector3.new(0,1.7,0) tag.MaxDistance=45 tag.AlwaysOnTop=false tag.Parent=head
  local text=Instance.new("TextLabel") text.Size=UDim2.fromScale(1,1) text.BackgroundTransparency=1 text.TextSize=11 text.TextColor3=team.TeamColor.Color text.TextStrokeTransparency=.35 text.Font=Enum.Font.GothamMedium text.Text=display text.Parent=tag
 end
end
function Avatar:Apply(bot,slot,team)
 local item=self:Identity(slot)
 bot:SetAttribute("AvatarReady",false)
 task.delay(15,function()if bot.Parent and not bot:GetAttribute("AvatarReady") then
  if not rigs[bot]then rigs[bot]=game.ServerStorage.CTFBotTemplate:Clone()end
  bot:SetAttribute("AvatarLoadError","Avatar demorou; usando rig seguro provisório.")bot:SetAttribute("AvatarReady",true)
 end end)
 bot.Name=item.username.." (AI)" bot:SetAttribute("BotUsername",item.username) bot:SetAttribute("BotAlias",item.username) bot:SetAttribute("AvatarUserId",item.id)
 local h=bot:FindFirstChildOfClass("Humanoid") if not h then return end
 do
  local body=bot:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors",bot)
  body.HeadColor3=Color3.fromHSV((slot*.173)%1,.35,.85) body.LeftArmColor3=body.HeadColor3 body.RightArmColor3=body.HeadColor3
  body.TorsoColor3=Color3.fromHSV((slot*.137)%1,.65,.55) body.LeftLegColor3=Color3.fromRGB(42,47,59) body.RightLegColor3=body.LeftLegColor3
 end
 self:Decorate(bot,team)
 task.spawn(function()
  if item.id>0 and loading[item.id] then
   local deadline=os.clock()+10 repeat task.wait(.2) until not loading[item.id] or os.clock()>deadline or not bot.Parent
  end
  local description=cache[item.id]
  if item.id==0 then description=Instance.new("HumanoidDescription")
  elseif not description and not loading[item.id] then
   loading[item.id]=true
   local ok,value
   for attempt=1,3 do
    ok,value=pcall(function()return Players:GetHumanoidDescriptionFromUserIdAsync(item.id)end)
    if ok or not bot.Parent then break end task.wait(attempt)
   end
   loading[item.id]=nil if ok then cache[item.id]=value description=value end
  end
  if not description or not bot.Parent or roster[slot]~=item or bot:GetAttribute("AvatarUserId")~=item.id or excluded(item) then if item.id==0 and description then description:Destroy() end return end
  local copy=description:Clone()
  copy.HeightScale=1 copy.WidthScale=1 copy.DepthScale=1 copy.HeadScale=1 copy.BodyTypeScale=0 copy.ProportionScale=0
  if item.id==0 then
   copy.HeadColor=Color3.fromHSV((slot*.173)%1,.35,.85)copy.LeftArmColor=copy.HeadColor copy.RightArmColor=copy.HeadColor
   copy.TorsoColor=Color3.fromHSV((slot*.137)%1,.65,.55)
  end
  local ok,rig=pcall(function()return Players:CreateHumanoidModelFromDescriptionAsync(copy,Enum.HumanoidRigType.R15)end)copy:Destroy()
  if item.id==0 then description:Destroy()end
  if not bot.Parent or roster[slot]~=item then if ok then rig:Destroy()end return end
  if ok then
   for _,v in rig:GetDescendants()do if v:IsA("LuaSourceContainer")then v:Destroy()end end
   local animate=game.ServerStorage.CTFBotTemplate:FindFirstChild("Animate")if animate then animate:Clone().Parent=rig end
   local h=rig:FindFirstChildOfClass("Humanoid")h.BreakJointsOnDeath=false h.RequiresNeck=false
   if rigs[bot]then rigs[bot]:Destroy()end rigs[bot]=rig
   bot:SetAttribute("AvatarLoadError",nil)bot:SetAttribute("AvatarLoaded",item.id>0)
  else
   warn("Bot avatar "..item.id..": "..tostring(rig))
   rigs[bot]=rigs[bot] or game.ServerStorage.CTFBotTemplate:Clone()
   bot:SetAttribute("AvatarLoadError",tostring(rig):sub(1,250))
  end
  bot:SetAttribute("AvatarReady",true)

 end)
end
function Avatar:Restore(bot)
 local source=rigs[bot]if not source then return false end
 local copy=source:Clone()
 for _,v in bot:GetChildren()do v:Destroy()end
 for _,v in copy:GetChildren()do v.Parent=bot end copy:Destroy()
 bot.PrimaryPart=bot:FindFirstChild("HumanoidRootPart")
 for _,v in bot:GetDescendants()do if v:IsA("BasePart")then v.Anchored=false v.AssemblyLinearVelocity=Vector3.zero v.AssemblyAngularVelocity=Vector3.zero end end
 return bot.PrimaryPart~=nil
end
function Avatar:RefreshExclusion(bot,slot,team)
 local item=roster[slot]
 if item and excluded(item) then
  -- A human arrival takes precedence; the replacement remains fixed afterwards.
  roster[slot]=fallback(slot) self:Apply(bot,slot,team)
 end
end
Players.PlayerAdded:Connect(function(player) task.spawn(collect,player) end)
for _,player in Players:GetPlayers() do task.spawn(collect,player) end
return Avatar
