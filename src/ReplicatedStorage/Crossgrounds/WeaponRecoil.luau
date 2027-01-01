-- Cosmetic weapon-only spring, independent from camera orientation and shot direction.
local Recoil={} Recoil.__index=Recoil
function Recoil.new() return setmetatable({push=0,pitch=0,roll=0,pushV=0,pitchV=0,rollV=0},Recoil) end
function Recoil:Reset() self.push=0 self.pitch=0 self.roll=0 self.pushV=0 self.pitchV=0 self.rollV=0 self.elapsed=math.huge self.heldPitch=0 self.lastSide=nil end
-- Choose once per shot. The weapon and camera springs consume the same sign.
function Recoil:Side(profile,randomSide)
 local side=randomSide
 if self.lastSide and (self.elapsed or math.huge)<.28 then
  if profile.Pattern=="Horizontal" then side=-self.lastSide
  elseif profile.Pattern=="Diagonal" then side=self.lastSide end
 end
 self.lastSide=side
 return side
end
function Recoil:Kick(profile,side)
 self.elapsed=0
 self.heldPitch=math.clamp((profile.Restart and 0 or self.pitch or 0)+(profile.Pitch or 2)*(profile.Sustain or 0),0,profile.MaxHoldPitch or 7)
 if profile.Restart then self.pushV=0 self.pitchV=0 self.rollV=0 end
 self.pushV=math.min(self.pushV+(profile.Push or .1)*18,40)
 local pitch=profile.Pitch or 2
 if profile.Pattern=="Punch" then
  -- Spend part of the impulse immediately, then let the spring settle.
  self.pitch=math.min(self.pitch+pitch*.36,profile.MaxPitch or 16)
  self.pitchV=math.min(self.pitchV+pitch*10,220)
 else
  self.pitchV=math.min(self.pitchV+pitch*18,220)
 end
 self.rollV=math.clamp(self.rollV+(side or 1)*(profile.Roll or .4)*15,-40,40)
end
function Recoil:Update(dt,profile)
 self.elapsed=(self.elapsed or math.huge)+math.max(0,dt)
 local time=math.clamp(dt,0,.1) local spring=profile.Spring or 200 local damping=profile.Damping or 27
 while time>0 do
  -- Split at the exact release time so an extra frame cannot extend the hold.
  local hold=(profile.ReturnDelay or 0)-(self.elapsed-time)
  local target=hold>1e-7 and (self.heldPitch or 0) or 0
  local step=math.min(time,1/240)
  if hold>1e-7 then step=math.min(step,hold) end
  time-=step
  self.pushV+=(-spring*self.push-damping*self.pushV)*step
  self.pitchV+=(-spring*(self.pitch-target)-damping*self.pitchV)*step
  self.rollV+=(-spring*self.roll-damping*self.rollV)*step
  self.push=math.clamp(self.push+self.pushV*step,0,profile.MaxPush or 1.6)
  self.pitch=math.clamp(self.pitch+self.pitchV*step,0,profile.MaxPitch or 16)
  self.roll=math.clamp(self.roll+self.rollV*step,-(profile.MaxSide or 4),profile.MaxSide or 4)
 end
 return self.push,self.pitch,self.roll
end
return Recoil
