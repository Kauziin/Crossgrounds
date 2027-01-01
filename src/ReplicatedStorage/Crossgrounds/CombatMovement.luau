-- Prototype slide tuning, shared by authority and presentation. No airborne boost.
local Movement={Duration=.72,Cooldown=1.25,MinSpeed=12,ExitSpeed=7}
Movement.CrouchSpeed = .55
Movement.CrouchSpread = .70
Movement.CrouchMotion = .55

function Movement.StanceSpeed(character)
 return character:GetAttribute("Crouching") and Movement.CrouchSpeed or 1
end

function Movement.DirectionalSpeed(direction,forward)
 local move=Vector3.new(direction.X,0,direction.Z)
 local facing=Vector3.new(forward.X,0,forward.Z)
 if move.Magnitude<.01 or facing.Magnitude<.01 then return 1 end
 local dot=math.clamp(move.Unit:Dot(facing.Unit),-1,1)
 local angle=math.acos(dot)/(math.pi*.5)
 return angle<=1 and 1-.30*angle or .70-.15*(angle-1)
end
function Movement.CanSlide(s)
 return (s.mode=="ctf" and s.playing or s.mode=="arena" and s.playing)==true
  and s.alive==true and s.grounded==true and s.sprinting==true
  and not s.blocked and (s.speed or 0)>=Movement.MinSpeed and (s.cooldown or 0)<=0
end
function Movement.Speed(initial,elapsed)
 local t=math.clamp(elapsed/Movement.Duration,0,1)
 return initial+(Movement.ExitSpeed-initial)*(t*(2-t))
end
return table.freeze(Movement)
