local player=game.Players.LocalPlayer
local Scope=require(script.Parent:WaitForChild("ModeScope"))
local Theme=require(script.Parent:WaitForChild("MenuTheme"))
local Icons=require(game.ReplicatedStorage:WaitForChild("Crossgrounds"):WaitForChild("InterfaceIcons"))
local Gui=game:GetService("GuiService")
local screen=Instance.new("ScreenGui")
screen.Name="NeoEliminationFeedback"
screen.IgnoreGuiInset=true
screen.ResetOnSpawn=false
screen.DisplayOrder=24
screen.Enabled=false
screen.Parent=player.PlayerGui
local row=Instance.new("Frame")
row.Name="Sequence"
row.AnchorPoint=Vector2.new(.5,.5)
row.Size=UDim2.fromOffset(210,36)
row.BackgroundTransparency=1
row.Parent=screen
local text=Instance.new("TextLabel")
text.Name="XP"
text.BackgroundTransparency=1
text.Size=UDim2.new(1,-38,1,0)
text.Font=Enum.Font.GothamBold
text.TextColor3=Color3.fromRGB(244,221,151)
text.TextSize=21
text.TextStrokeTransparency=.4
text.Parent=row
local skull=Icons.Image(row,"skull",28,Color3.fromRGB(255,164,83))
if skull then skull.Position=UDim2.new(1,-32,.5,-14) skull.Visible=false end
local count,total,last=0,0,-math.huge
local function clear()
 count,total,last=0,0,-math.huge
 screen.Enabled=false
end
Scope.Changed:Connect(clear)
Theme.Style.Observe(screen,clear)
game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("CombatFeedback").OnClientEvent:Connect(function(data)
 if not Scope:IsCombat() or not Theme.Style.IsNova() or typeof(data)~="table" or data.kind~="Kill" then return end
 local now=os.clock()
 if now-last>5 then count,total=0,0 end
 count+=1
 total+=math.max(0,tonumber(data.xp) or 0)
 last=now
 text.Text="×"..count.."   +"..total.." XP"
 if skull then
  local medal=data.headshot and "headshot" or data.medal
  local icon=({headshot="skull",defending="shield",attacking="swords"})[medal]
  skull.Visible=icon~=nil
  if icon then Icons.Apply(skull,icon,medal=="headshot" and Color3.fromRGB(255,164,83) or Color3.fromRGB(126,225,218)) end
  skull:SetAttribute("AccessibleLabel",({headshot="Headshot",defending="Defesa",attacking="Ataque"})[medal] or "")
 end
end)
local elapsed=0
game:GetService("RunService").RenderStepped:Connect(function(dt)
 elapsed+=dt
 if elapsed<.1 then return end
 elapsed=0
 screen.Enabled=Theme.Style.IsNova() and Scope:IsCombat() and os.clock()-last<5
  and not player:GetAttribute("ExperienceMenuOpen") and not player:GetAttribute("ClientLoading")
  and not player:GetAttribute("HUDLayoutEditing") and not Gui.MenuIsOpen
  and not player:GetAttribute("ProgressionMenuOpen") and not player:GetAttribute("CareerMenuOpen")
  and not player:GetAttribute("SocialMenuOpen") and not player:GetAttribute("ClanMenuOpen")
  and not player:GetAttribute("LobbyMusicMenuOpen")
 if not screen.Enabled then return end
 text.TextSize=21*(player:GetAttribute("SettingFontScale") or 1)
 text.TextColor3=player:GetAttribute("SettingHighContrast") and Color3.new(1,1,1) or Color3.fromRGB(244,221,151)
 local viewport=workspace.CurrentCamera.ViewportSize
 local point=player:GetAttribute("AimScreenPosition") or viewport*.5
 local radius=player:GetAttribute("CombatAiming") and math.min(viewport.X,viewport.Y)*.36 or 40
 if player:GetAttribute("SettingEliminationNoticePosition")==1 and point.X-radius-18>=210 then
  row.AnchorPoint=Vector2.new(1,.5)
  row.Position=UDim2.fromOffset(point.X-radius-18,point.Y)
 else
  row.AnchorPoint=Vector2.new(.5,1)
  row.Position=UDim2.new(.5,0,1,-math.max(32,viewport.Y*.06))
 end
end)
