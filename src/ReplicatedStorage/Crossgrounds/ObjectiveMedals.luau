-- Presentation only. Uses the same seven-stud home area as flag capture.
local Medals={}
local function atHome(character,base)
 local root=character and character:FindFirstChild("HumanoidRootPart")
 local stand=base and base:FindFirstChild("FlagStand")
 if not root or not stand then return false end
 local delta=root.Position-(stand.Position-Vector3.new(0,.5,0))
 return Vector2.new(delta.X,delta.Z).Magnitude<=7 and math.abs(delta.Y)<12
end
function Medals.Classify(attacker,victim,teamName,arena,headshot)
 if headshot then return "headshot" end
 if not attacker or not victim or not arena or not table.find({"Blue","Red"},teamName) then return end
 local enemy=teamName=="Blue" and "Red" or "Blue"
 if victim:GetAttribute("CarryingFlag")==teamName or attacker:GetAttribute("CarryingFlag")==enemy
  or atHome(attacker,arena:FindFirstChild(teamName.."Base")) then return "defending" end
 if atHome(victim,arena:FindFirstChild(enemy.."Base")) then return "attacking" end
end
return Medals
