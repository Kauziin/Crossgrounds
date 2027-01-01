-- Shared presentation for humans and AI; ADS and aim assist never toggle it.
local Service={}
local Players=game:GetService("Players")
function Service.Apply(character,team)
 if not character then return end
 local outline=character:FindFirstChild("TeamOutline") or Instance.new("Highlight")
 outline.Name="TeamOutline" outline.Adornee=character
 outline.FillTransparency=1 outline.OutlineTransparency=.35
 outline.OutlineColor=team and team.TeamColor.Color or Color3.fromRGB(235,110,95)
 outline.DepthMode=Enum.HighlightDepthMode.Occluded outline.Enabled=true outline.Parent=character
 return outline
end
function Service.Start()
 if Service.started then return end Service.started=true
 local function added(player)
  local function refresh() Service.Apply(player.Character,player.Team) end
  player.CharacterAdded:Connect(refresh)
  player:GetPropertyChangedSignal("Team"):Connect(refresh)
  player:GetAttributeChangedSignal("CrossgroundsMode"):Connect(refresh)
  refresh()
 end
 Players.PlayerAdded:Connect(added)
 for _,player in Players:GetPlayers() do added(player) end
end
return Service
