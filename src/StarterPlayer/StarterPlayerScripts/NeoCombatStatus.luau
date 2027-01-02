local Theme=require(script.Parent:WaitForChild("MenuTheme"))
local Scope=require(script.Parent:WaitForChild("ModeScope"))
local Kits=require(game.ReplicatedStorage.KitDefinitions)
local View={}
function View.new(gui,legacy)
 local root=Instance.new("Frame")
 root.Name="NeoCombatStatus"
 root.BackgroundTransparency=1
 root.Size=UDim2.fromScale(1,1)
 root.Visible=false
 root.Parent=gui
 local function frame(name,parent,size)
  local f=Instance.new("Frame")
  f.Name=name f.BorderSizePixel=0 f.BackgroundColor3=Color3.fromRGB(11,20,27)
  f.BackgroundTransparency=.22 f.Size=size f.Parent=parent
  Instance.new("UICorner",f).CornerRadius=UDim.new(0,6)
  return f
 end
 local function text(name,parent,size)
  local t=Instance.new("TextLabel")
  t.Name=name t.BackgroundTransparency=1 t.Size=size t.Font=Enum.Font.GothamBold
  t.TextSize=16 t.TextColor3=Color3.new(1,1,1) t.TextXAlignment=Enum.TextXAlignment.Left
  t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=parent
  return t
 end
 local vitals=frame("Vitals",root,UDim2.fromOffset(260,90))
 vitals.AnchorPoint=Vector2.new(0,1)
 local value=text("Value",vitals,UDim2.fromOffset(228,36))
 value.Position=UDim2.fromOffset(16,4)
 value.TextSize=25
 local health=frame("Health",vitals,UDim2.fromOffset(228,12))
 health.Position=UDim2.fromOffset(16,48)
 local fill=frame("Fill",health,UDim2.fromScale(1,1))
 fill.BackgroundTransparency=0
 local stamina=frame("Stamina",vitals,UDim2.fromOffset(228,6))
 stamina.Position=UDim2.fromOffset(16,68)
 for _,bar in {health,stamina} do
  bar.BackgroundColor3=Color3.fromRGB(58,72,84)
  bar.BackgroundTransparency=0
 end
 local energy=frame("Fill",stamina,UDim2.fromScale(1,1))
 energy.BackgroundColor3=Color3.fromRGB(125,202,233) energy.BackgroundTransparency=0
 local equipment=frame("Equipment",root,UDim2.fromOffset(382,150))
 equipment.AnchorPoint=Vector2.new(1,1)
 local name=text("WeaponName",equipment,UDim2.fromOffset(350,32))
 name.TextSize=18 name.Position=UDim2.fromOffset(16,6)
 local ammo=text("Ammo",equipment,UDim2.fromOffset(154,58))
 ammo.TextSize=40 ammo.Position=UDim2.fromOffset(16,40)
 local weaponPreview=require(script.Parent:WaitForChild("WeaponSilhouette")).new
 local mainPreview=weaponPreview(equipment,"CurrentWeapon",UDim2.fromOffset(186,35),UDim2.fromOffset(174,70))
 local secondaryPreview=weaponPreview(equipment,"SecondaryWeapon",UDim2.fromOffset(198,107),UDim2.fromOffset(98,38))
 local meleePreview=weaponPreview(equipment,"MeleeWeapon",UDim2.fromOffset(306,107),UDim2.fromOffset(58,38))
 local reserve=text("Reserve",equipment,UDim2.fromOffset(180,32))
 reserve.Position=UDim2.fromOffset(16,104) reserve.TextSize=17
 reserve.TextColor3=Color3.fromRGB(194,216,232)
 local player=game.Players.LocalPlayer
 local view={}
 function view:Update(tool,weaponIds,visible)
  local neo=Theme.Style.IsNova()
  root.Visible=neo and visible and not player:GetAttribute("ExperienceMenuOpen") and not player:GetAttribute("HUDLayoutEditing")
  if neo then legacy.Visible=false end
  if not root.Visible then return end
  local v=workspace.CurrentCamera.ViewportSize
  local touch=Theme.Mobile()
  local scale=math.min(math.clamp(v.Y/720,.7,1.25)*math.max(.92,player:GetAttribute("SettingHUDScale") or 1),(v.X-48)/680)
  for _,f in {vitals,equipment} do
   local s=f:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",f)
   s.Scale=scale
  end
  -- On touch, the bottom perimeter is occupied by essential combat buttons.
  local bottom=touch and math.min(v.Y*.4,160) or math.max(24,v.Y*.04)
  vitals.Position=UDim2.new(0,math.max(16,v.X*.035),1,-bottom)
  equipment.Position=UDim2.new(1,-math.max(16,v.X*.035),1,-bottom)
  equipment.BackgroundTransparency=player:GetAttribute("SettingHighContrast") and 0 or .12
  vitals.BackgroundTransparency=equipment.BackgroundTransparency
  local h=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
  local hp=h and h.Health or 0
  value.Text=tostring(math.ceil(hp)).." / "..tostring(math.ceil(h and h.MaxHealth or 0))
  local ratio=hp/math.max(1,h and h.MaxHealth or 1)
  fill.BackgroundColor3=ratio<=.3 and Color3.fromRGB(255,112,101) or ratio<=.5 and Color3.fromRGB(255,199,97) or Color3.fromRGB(84,207,148)
  value.TextColor3=ratio<=.5 and fill.BackgroundColor3 or Color3.new(1,1,1)
  fill.Size=UDim2.fromScale(math.clamp(hp/math.max(1,h and h.MaxHealth or 1),0,1),1)
  energy.Size=UDim2.fromScale(math.clamp((player:GetAttribute("Stamina") or 100)/100,0,1),1)
  local id=tool and tool:GetAttribute("WeaponId")
  local data=id and Kits.Weapons[id]
  name.Text=data and data.Name or tool and tool.Name or "SEM EQUIPAMENTO"
  local gun=data and data.Kind=="Gun"
  local rounds=gun and (tool:GetAttribute("PredictedAmmo") or tool:GetAttribute("Ammo") or 0) or 0
  ammo.Text=gun and (tool:GetAttribute("Reloading") and "···" or tostring(rounds)) or "—"
  local low=gun and rounds<=math.max(1,(tool:GetAttribute("Magazine") or data.Magazine or 0)*.25)
  ammo.TextColor3=low and (rounds==0 and Color3.fromRGB(255,112,101) or Color3.fromRGB(255,199,97)) or Color3.new(1,1,1)
  reserve.Text=""
  if gun then reserve.Text="RESERVA  "..((Scope:IsArena() or data.InfiniteReserve) and "∞" or tostring(tool:GetAttribute("ReserveAmmo") or 0)) end
  mainPreview(tool)
  local secondary,melee
  local owned={}
  for _,container in {player.Character,player:FindFirstChildOfClass("Backpack")} do
   if container then
    for _,item in container:GetChildren() do
     if item:IsA("Tool") then owned[item:GetAttribute("WeaponId") or item.Name]=item end
    end
   end
  end
  for _,other in weaponIds or {} do
   local definition=Kits.Weapons[other]
   if definition and definition.Kind=="Gun" then
    if other~=id then secondary=owned[other] end
   else melee=owned[other] end
  end
  secondaryPreview(secondary)
  meleePreview(melee)
 end
 return view
end
return View
