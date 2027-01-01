-- Shared reversible ADS timeline. Progress is owned by the weapon controller,
-- so releasing/re-entering ADS continues from the current pose without a snap.
local ADS={}
local function ramp(value,first,last)
 local t=math.clamp((value-first)/(last-first),0,1)
 return t*t*(3-2*t)
end
-- Measure travel in viewmodel space, where the eye is the origin.
-- Keep the closed glass until the accessory has covered most of that distance.
function ADS.Proximity(eye,hipDistance,aimDistance,alignment)
 local travel=hipDistance-aimDistance
 if travel<.05 then return alignment end
 return math.clamp((hipDistance-eye.Magnitude)/travel,0,1)
end
function ADS.Advance(progress,held,dt,speed)
 return math.clamp(progress+(held and 1 or -1)*dt*speed/.19,0,1)
end
function ADS.Sample(progress,profile,proximity)
 local p=math.clamp(progress or 0,0,1)
 profile=profile or {}
 local approach=proximity or ramp(p,0,1)
 return {
  alignment=ramp(p,0,1),
  lens=ramp(approach,profile.lensFadeStart or .54,profile.lensFadeEnd or .97),
  peripheral=ramp(approach,.62,1),
  reticle=ramp(approach,.74,.97),
  hip=1-ramp(approach,.74,.97),
  arms=ramp(approach,.60,1),
 }
end
function ADS.Pose(hip,aligned,progress) return hip:Lerp(aligned,ADS.Sample(progress).alignment) end
return ADS
