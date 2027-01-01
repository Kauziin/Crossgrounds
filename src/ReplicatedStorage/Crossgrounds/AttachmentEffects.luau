local Config=require(script.Parent.WeaponVisualConfiguration)
local Attachments=require(script.Parent.AttachmentCatalog)
local Audio=require(script.Parent.WeaponAudioLibrary)
local Movement=require(script.Parent.CombatMovement)
local Effects={}
function Effects.Configuration(id,configuration)
 local clean,err=Config.Validate(id,configuration or {},true)
 if not clean then return nil,err end
 local suppressed=id=='as_val' local noise=1
 for _,attachmentId in clean do local a=Attachments[attachmentId] if a.suppressed then suppressed=true noise=math.min(noise,a.noiseMultiplier or 1) end end
 return {noise=noise,spread=clean.underbarrel=="foregrips_commando_foregrip" and .6 or 1,horizontal=clean.underbarrel=="foregrips_commando_foregrip" and .85 or 1,suppressed=suppressed}
end
-- Combat data is already resolved once by WeaponStats on both peers.
function Effects.Spread(data,aiming,character)
 if aiming then return 0 end
 local spread = data.Spread or 0
 if not character or spread <= 0 then return spread end
 -- Sample actual planar speed on each peer. The shot request cannot specify accuracy.
 -- Apply percentages to the resolved cone so grips keep their benefit during movement.
 local root = character:FindFirstChild("HumanoidRootPart")
 if root then
  local velocity = root.AssemblyLinearVelocity
  local speed = Vector3.new(velocity.X,0,velocity.Z).Magnitude
  local walk = math.clamp((speed-.5)/17.5,0,1)
  local run = math.clamp((speed-18)/7,0,1)
  spread *= 1 + .16*walk + .32*run
 end
 return character:GetAttribute("Crouching") and spread*Movement.CrouchSpread or spread
end
function Effects.Recoil(data,tool)
 local p=table.clone(data.VisualRecoil or {Push=.08,Roll=.4})
 return p
end
function Effects.Apply(tool,id,configuration)
 local m,err=Effects.Configuration(id,configuration) if not m then return nil,err end
 tool:SetAttribute("Suppressed",m.suppressed) tool:SetAttribute("ShotNoiseMultiplier",m.noise)
 tool:SetAttribute("AttachmentSpreadMultiplier",m.spread) tool:SetAttribute("AttachmentHorizontalMultiplier",m.horizontal)
 local sound=tool:FindFirstChild("Handle") and tool.Handle:FindFirstChild("FireSound")
 if sound then
  local base=sound:GetAttribute("UnsuppressedVolume") or sound.Volume sound:SetAttribute("UnsuppressedVolume",base)
  local original=sound:GetAttribute("UnsuppressedSoundId") or sound.SoundId
  sound:SetAttribute("UnsuppressedSoundId",original)
  local sample=m.suppressed and Audio.Fire(id,true)
  sound.SoundId=sample or original
  sound.Volume=base*(m.suppressed and .6 or 1)
  local eq=sound:FindFirstChild("SuppressorEQ") if eq then eq:Destroy() end
  if m.suppressed and not sample then eq=Instance.new("EqualizerSoundEffect") eq.Name="SuppressorEQ" eq.HighGain=-20 eq.MidGain=-8 eq.LowGain=-3 eq.Parent=sound end
 end
 return tool
end
return Effects
