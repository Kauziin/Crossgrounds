local SoundService = game:GetService("SoundService")
local Scope = require(script.Parent:WaitForChild("ModeScope"))
local SniperZoom = require(game.ReplicatedStorage:WaitForChild("Crossgrounds"):WaitForChild("SniperZoom"))
local feedback = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("CombatFeedback")

-- Runtime copies of the sound settings in Development.Assets.AudioSources.
local function createSound(name, id)
 local sound = Instance.new("Sound")
 sound.Name = name
 sound.SoundId = "rbxassetid://" .. id
 sound.Volume = .5
 sound.Parent = SoundService
 return sound
end

-- Only local gunshot emitters are routed here. Voice chat, footsteps and menus stay untouched.
local gunfire = Instance.new("SoundGroup")
gunfire.Name = "CombatGunfire"
local normal = .88
gunfire.Volume = normal
gunfire.Parent = SoundService
local release = game:GetService("TweenService"):Create(gunfire,TweenInfo.new(.12),{Volume=normal})
local hits = {}
for i=1,6 do
 hits[i] = createSound(i==1 and "Hit Marker" or "Hit Marker "..i, "9120619991")
end
local kill = createSound("Kill Sound", "129006786473373")
local sniper = createSound("Sniper Headshot Kill Sound", "137648621945441")
local player=game.Players.LocalPlayer
local index, sequence = 0, 0
local function volumes()
 local hitVolume = player:GetAttribute("SettingHitmarkerVolume") or .85
 for _,voice in hits do voice.Volume=hitVolume end
 local value=player:GetAttribute("SettingKillFeedbackVolume") or .5
 kill.Volume=value sniper.Volume=value
end
player:GetAttributeChangedSignal("SettingHitmarkerVolume"):Connect(volumes)
player:GetAttributeChangedSignal("SettingKillFeedbackVolume"):Connect(volumes)
volumes()
task.spawn(function()
 game:GetService("ContentProvider"):PreloadAsync({hits[1],kill,sniper})
end)

feedback.OnClientEvent:Connect(function(data)
 if not Scope:IsCombat() or typeof(data) ~= "table" then return end
 if data.kind == "Kill" then
  local sound = data.headshot and data.weaponId and SniperZoom.IsSniper(data.weaponId) and sniper or kill
  sound:Stop()
  sound:Play()
 elseif data.kind == "Hit" and hits[1].Volume>0 then
  -- Open a short gap in the gunfire at confirmation, before the marker's attack.
  sequence+=1
  local ticket=sequence
  release:Cancel()
  gunfire.Volume=.46
  index=index%#hits+1
  local voice=hits[index]
  voice.TimePosition=0
  voice:Play()
  task.delay(.09,function()
   if ticket==sequence then release:Play() end
  end)
 end
end)

Scope.Changed:Connect(function()
 sequence+=1
 release:Cancel()
 gunfire.Volume=normal
 for _,voice in hits do voice:Stop() end
 kill:Stop()
 sniper:Stop()
end)
