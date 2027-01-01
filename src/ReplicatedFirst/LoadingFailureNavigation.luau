-- Available before StarterPlayerScripts and independent of menu initialization.
local Navigation={}
function Navigation.new(gui,buttons,back)
 local Input=game:GetService("ContextActionService")
 local self={Index=1}
 local actionName=gui.Name.."FailureNavigation"
 local lastStep=-math.huge
 local edges={}
 local connections={}
 function self:Refresh()
  if not buttons[self.Index].Button.Visible then self.Index=1 end
  for i,entry in buttons do edges[i].Transparency=gui.Enabled and entry.Button.Visible and i==self.Index and 0 or 1 end
 end
 function self:Handle(_,state,input)
  if not gui.Enabled or not buttons[1].Button.Visible or game:GetService("GuiService").MenuIsOpen then return Enum.ContextActionResult.Pass end
  local key=input.KeyCode
  if state==Enum.UserInputState.Begin then
   if key==Enum.KeyCode.ButtonA or key==Enum.KeyCode.Return then
    buttons[self.Index].Activate()
    self:Refresh()
    return Enum.ContextActionResult.Sink
   elseif key==Enum.KeyCode.ButtonB then
    back()
    return Enum.ContextActionResult.Sink
   end
  end
  local direction=key==Enum.KeyCode.DPadDown or key==Enum.KeyCode.Down
  local reverse=key==Enum.KeyCode.DPadUp or key==Enum.KeyCode.Up
  if key==Enum.KeyCode.Thumbstick1 then
   if math.abs(input.Position.Y)<.55 then lastStep=-math.huge return Enum.ContextActionResult.Sink end
   direction=input.Position.Y<0 reverse=not direction
  end
  if (state==Enum.UserInputState.Begin or state==Enum.UserInputState.Change) and (direction or reverse) and os.clock()-lastStep>.2 then
   lastStep=os.clock()
   local step=direction and 1 or -1
   for _=1,#buttons do
    self.Index=(self.Index-1+step)%#buttons+1
    if buttons[self.Index].Button.Visible then break end
   end
   self:Refresh()
  end
  return Enum.ContextActionResult.Sink
 end
 for i,entry in buttons do
  local edge=Instance.new("UIStroke")
  edge.Name="LoadingFocus"edge.Color=Color3.fromRGB(83,222,231)edge.Thickness=2
  edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border edge.Transparency=1 edge:SetAttribute("ThemePreserve",true)edge.Parent=entry.Button
  edges[i]=edge
  table.insert(connections,entry.Button.MouseEnter:Connect(function()self.Index=i self:Refresh()end))
  table.insert(connections,entry.Button:GetPropertyChangedSignal("Visible"):Connect(function()self:Refresh()end))
 end
 table.insert(connections,gui:GetPropertyChangedSignal("Enabled"):Connect(function()self:Refresh()end))
 Input:BindActionAtPriority(actionName,function(...)return self:Handle(...)end,false,11000,
  Enum.KeyCode.ButtonA,Enum.KeyCode.ButtonB,Enum.KeyCode.DPadUp,Enum.KeyCode.DPadDown,
  Enum.KeyCode.Thumbstick1,Enum.KeyCode.Up,Enum.KeyCode.Down,Enum.KeyCode.Return)
 gui.Destroying:Once(function()
  Input:UnbindAction(actionName)
  for _,connection in connections do connection:Disconnect()end
 end)
 self:Refresh()
 return self
end
return Navigation
