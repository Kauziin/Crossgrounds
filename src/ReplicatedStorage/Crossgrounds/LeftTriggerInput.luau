local Trigger = {}
Trigger.PressDepth = 0.15
Trigger.ReleaseDepth = 0.08

function Trigger.Filter(input, state, held)
 if input.KeyCode ~= Enum.KeyCode.ButtonL2 then return state end
 local device = input.UserInputType
 local wasHeld = held[device] == true
 if state == Enum.UserInputState.Cancel then
  held[device] = nil
  return state
 end
 local depth = input.Position.Z
 local isHeld = depth >= (wasHeld and Trigger.ReleaseDepth or Trigger.PressDepth)
 held[device] = isHeld or nil
 if isHeld and not wasHeld then return Enum.UserInputState.Begin end
 if wasHeld and not isHeld then return Enum.UserInputState.End end
 if isHeld then return Enum.UserInputState.Change end
 return nil
end

return Trigger

