local Scope=require(script.Parent:WaitForChild("ModeScope"))
if not Scope:HasCombatRuntime() then return end
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local CAS=game:GetService("ContextActionService")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local events=game.ReplicatedStorage:WaitForChild("Events")
local action=events:WaitForChild("WeaponAction") 
local reload=events:WaitForChild("WeaponReload")
local ShotMath=require(game.ReplicatedStorage.Crossgrounds.ShotMath)
local Effects=require(game.ReplicatedStorage.Crossgrounds.AttachmentEffects)
local Stats=require(game.ReplicatedStorage.Crossgrounds.WeaponStats)
local Sights=require(game.ReplicatedStorage.Crossgrounds.SightDefinitions)
local Audio=require(game.ReplicatedStorage.Crossgrounds.WeaponAudioLibrary)
local MinimumShotInterval=require(game.ReplicatedStorage.Crossgrounds.ShotLedger).MinimumShotInterval
local Kits=require(game.ReplicatedStorage:WaitForChild("KitDefinitions"))
local Presentation=require(script.Parent:WaitForChild("CombatPresentation"))
local Router=require(script.Parent:WaitForChild("ControlRouter"))
local Interaction=require(script.Parent:WaitForChild("InteractionController"))
local prediction=require(game.ReplicatedStorage.Crossgrounds.ShotPrediction).new()
local Burst=require(game.ReplicatedStorage.Crossgrounds.BurstFire)
local burstGeneration=0 local bursting=false
local held=false local nextUse=0 local equipped local shotSequence=0
local gui=Instance.new("ScreenGui") gui.Name="WeaponHUD" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=19 gui.Parent=player:WaitForChild("PlayerGui")
local reticle=require(game.ReplicatedStorage.Crossgrounds.Reticle).new(gui,"Crosshair")
local cross=reticle.Root
local rangeText=Instance.new("TextLabel") rangeText.Name="RangeBand" rangeText.AnchorPoint=Vector2.new(.5,0)
rangeText.Size=UDim2.fromOffset(220,22) rangeText.BackgroundTransparency=1 rangeText.Font=Enum.Font.GothamMedium
rangeText.TextSize=12 rangeText.TextColor3=Color3.fromRGB(223,232,241) rangeText.TextStrokeTransparency=.4 rangeText.Visible=false rangeText.Parent=gui
local function scan()
 local c=player.Character local tool=c and c:FindFirstChildOfClass("Tool")
 if tool~=equipped then burstGeneration+=1 bursting=false held=false Presentation:SetFiring(false) Presentation:ClearShots() equipped=tool nextUse=0 end
end
local function canUse()
 local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 return equipped and h and h.Health>0 and not Presentation:IsBlocked()
end
local function use()
 if not canUse() or os.clock()<nextUse then return end
 local data=Stats.ResolveTool(equipped) if not data then return end
 if equipped:GetAttribute("Reloading") then return end
 if data.Kind=="Gun" and prediction:Available(equipped)<=0 then reload:FireServer(equipped) nextUse=os.clock()+.3 return end
 local burst=Burst.Config(data,equipped:GetAttribute("BurstConversion")==true)
 local now=os.clock() local cooldown=burst and burst.interval or Scope:IsArena() and data.SourcePack~="ProjectileTest" and math.max(1,data.Cooldown) or data.Cooldown
 -- Preserve the schedule across small frame overruns; never send a catch-up burst.
 nextUse=math.max(nextUse+cooldown,now+math.max(MinimumShotInterval,cooldown-.012))
 local target,cameraOrigin,cameraDirection,hit=Presentation:GetAimWorld(data.Range+12)
 local shotOrigin=Presentation:GetShotOrigin()
 local request={version=1,time=workspace:GetServerTimeNow(),cameraOrigin=cameraOrigin,cameraDirection=cameraDirection,aiming=Presentation:IsAiming()}
 -- Position is an observation hint, never an authoritative hit/damage report.
 local model=hit and require(game.ReplicatedStorage.Crossgrounds.ShotQuery).ModelFromPart(hit.Instance)
 if model then request.view={part=hit.Instance,position=hit.Instance.Position} end
 local shotId
 if data.Kind=="Gun" then shotSequence+=1 shotId=shotSequence prediction:Reserve(shotId,equipped,now) Presentation:PredictShot(shotId,equipped,target,request) end
 action:FireServer(equipped,target,shotOrigin,shotId,request)
 return true
end
local function beginFire()
 if bursting then return end
 local tool=equipped local data=tool and Stats.ResolveTool(tool)
 if data and data.Kind=="Gun" and not tool:GetAttribute("Reloading") and prediction:Available(tool)<=0 then
  local handle=tool:FindFirstChild("Handle")
  if handle then
   local sound=Instance.new("Sound") sound.Name="EmptyWeapon" sound.SoundId=Audio.Empty sound.Volume=.35 sound.Parent=handle
   game:GetService("Debris"):AddItem(sound,2) sound:Play()
  end
 end
 local cfg=data and Burst.Config(data,tool:GetAttribute("BurstConversion")==true)
 if not cfg then use() return end
 if os.clock()<nextUse then return end
 bursting=true local token=burstGeneration
 task.spawn(function()
  for i=1,cfg.count do
   if token~=burstGeneration or equipped~=tool or not canUse() or tool:GetAttribute("Reloading") then break end
   if not use() then break end
   if i<cfg.count then task.wait(math.max(MinimumShotInterval,cfg.interval+.01)) end
  end
  if token==burstGeneration then nextUse=math.max(nextUse,os.clock()+cfg.pause) bursting=false end
 end)
end
Router:Register("Fire",function(state,input)
 if state==Enum.UserInputState.Begin then
  if not canUse() or input.UserInputType==Enum.UserInputType.MouseButton1 and Presentation:PointerOverButton() then return Enum.ContextActionResult.Pass end
  held=true Presentation:SetFiring(true) beginFire()
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then held=false Presentation:SetFiring(false) end
 return Enum.ContextActionResult.Sink
end,{touch=true,title="TIRO",position=UDim2.fromScale(.87,.58)})
Router:Register("Interact",function(state)
 if state==Enum.UserInputState.Begin then
  if not Interaction:Nearest() then return Enum.ContextActionResult.Pass end
  Interaction:Begin()
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then
  Interaction:End()
 end
 return Enum.ContextActionResult.Sink
end,{scope="interaction"})
Router:Register("ReloadInteract",function(state,input)
 if state==Enum.UserInputState.Begin then
  scan() local data=equipped and Stats.ResolveTool(equipped)
  if (not Scope:IsCTF() or not input or input.UserInputType==Enum.UserInputType.Touch) and Interaction:Nearest() then Interaction:Begin()
  elseif canUse() and data and data.Kind=="Gun" and not equipped:GetAttribute("Reloading")
   and (equipped:GetAttribute("Ammo") or 0)<data.Magazine and (data.InfiniteReserve or (equipped:GetAttribute("ReserveAmmo") or 0)>0) then
   reload:FireServer(equipped)
  end
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then Interaction:End() end
 return Enum.ContextActionResult.Sink
end,{touch=true,title="RECARGA / USAR",position=UDim2.fromScale(.74,.7),scope="interaction"})
Router:Register("Aim",function(state)
 if state==Enum.UserInputState.Begin then
  if not canUse() then return Enum.ContextActionResult.Pass end
  Presentation:SetAiming(true)
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then
  Presentation:SetAiming(false)
 end
 return Enum.ContextActionResult.Sink
end,{touch=true,title="MIRA",position=UDim2.fromScale(.9,.34)})
local function switchWeapon(step)
 if not Presentation:IsBlocked() then
  local c=player.Character local h=c and c:FindFirstChildOfClass("Humanoid")
  local weapons=require(script.Parent.ModeScope):IsArena() and {Kits.ArenaWeapons[1],Kits.ArenaGunId(player:GetAttribute("ArenaPistolVisual"))}
  if require(script.Parent.ModeScope):IsCTF() then
   local raw=player:GetAttribute("CTFArsenalState")
   local ok,state=pcall(game.HttpService.JSONDecode,game.HttpService,raw or "")
   local c=ok and state.active
   if c then local catalog=require(game.ReplicatedStorage.Crossgrounds.WeaponCatalog) weapons={catalog.Get(c.primaryWeaponId).combatId,catalog.Get(c.secondaryWeaponId).combatId,c.meleeWeaponId} end
  end
  if not h or not weapons or h.Health<=0 then return end
  local id=equipped and equipped:GetAttribute("WeaponId") local index=table.find(weapons,id) or 0 local nextId=weapons[(index-1+step)%#weapons+1]
  for _,container in {player.Backpack,c} do for _,t in container:GetChildren() do if t:IsA("Tool") and t:GetAttribute("WeaponId")==nextId then h:EquipTool(t) return end end end
 end
end
Router:Register("SwitchWeapon",function(state)
 if state==Enum.UserInputState.Begin then switchWeapon(1) end
end)
UIS.InputChanged:Connect(function(input,processed)
 if not processed and input.UserInputType==Enum.UserInputType.MouseWheel and input.Position.Z~=0 then
  switchWeapon(input.Position.Z>0 and -1 or 1)
 end
end)
events:WaitForChild("CombatFeedback").OnClientEvent:Connect(function(data)
 if data.kind=="Shot" and not data.shotId then Presentation:Kick(data.weapon) end
end)
events:WaitForChild("ShotResult").OnClientEvent:Connect(function(message)
 prediction:Confirm(message) Presentation:ConfirmShot(message)
 player:SetAttribute("LastShotAccepted",message.accepted) player:SetAttribute("LastShotReason",message.reason)
end)
events:WaitForChild("ShotVisual").OnClientEvent:Connect(function(message) Presentation:RenderShot(message) end)
player.CharacterRemoving:Connect(function() prediction:Clear() Presentation:ClearShots() end)
UIS.WindowFocusReleased:Connect(function() held=false Presentation:SetFiring(false) end)
RunService:BindToRenderStep("CTFWeaponInput",Enum.RenderPriority.Camera.Value+3,function()
 scan() prediction:Prune(os.clock())
 if equipped then equipped:SetAttribute("PredictedAmmo",prediction:Available(equipped)) end
 local data=equipped and Stats.ResolveTool(equipped)
 local sight=equipped and Sights.GetForTool(equipped)
 local hip=sight and Presentation.HipVisibility or 1
 cross.Visible=data and data.Kind=="Gun" and canUse() and hip>.001 or false
 rangeText.Visible=false
 if data then
  local camera=workspace.CurrentCamera
  local spread=Effects.Spread(data,not sight and Presentation:IsAiming(),player.Character)
  if sight then spread*=hip end
  local radius=ShotMath.SpreadRadius(spread,data.ProjectilesPerShot,camera.ViewportSize.Y,camera.FieldOfView)
  reticle:Update(function(key)
   local value=player:GetAttribute("Setting"..key)
   if value==nil then return require(game.ReplicatedStorage.ExperienceSettings).Rules[key].Default end
   return value
  end,radius,hip)
  local point=Presentation:GetShotViewport()
  cross.Position=UDim2.fromOffset(point.X,point.Y)
  local hit,origin=Presentation:GetRangeTarget()
  local model=hit and require(game.ReplicatedStorage.Crossgrounds.ShotQuery).ModelFromPart(hit.Instance)
  if cross.Visible and hit and origin then
   local distance=(hit.Position-origin).Magnitude
   local band=player:GetAttribute("CombatAiming") and model and " · "..Kits.RangeBand(data,distance) or ""
   rangeText.TextTransparency=1-hip
   rangeText.TextStrokeTransparency=1-.6*hip
   rangeText.Text=string.format("%d studs",math.floor(distance+.5))..band
   rangeText.Position=UDim2.fromOffset(point.X,point.Y+math.max(32,radius+18)) rangeText.Visible=true
  end
  if held and data.Kind=="Gun" and data.Automatic and not Burst.Config(data,equipped:GetAttribute("BurstConversion")==true) then use() end
 end
 if Presentation:IsBlocked() then held=false Presentation:SetFiring(false) end
end)

