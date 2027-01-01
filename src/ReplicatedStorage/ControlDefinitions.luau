local Policy=require(script.Parent:WaitForChild("ControlPolicy"))
Policy.Contexts.Slide={"ctf","arena"}
local Controls={}
Controls.Order={"ScopeZoomIn","ScopeZoomOut","SniperZoom","AdminSpeedUp","AdminSpeedDown","AdminPreviousMap","AdminNextMap","AdminClean","AdminMode","Crouch","Slide","Sprint","Perspective","SwitchWeapon","ShiftLock","ReloadInteract","Interact","Shoulder","Fire","Aim","Jump","Menu","KitMenu","VoteMenu","Leave"}
Controls.Actions={
 ScopeZoomIn={Label="Ampliar mira",Keyboard="Equals",Gamepad="DPadUp"},
 ScopeZoomOut={Label="Reduzir mira",Keyboard="Minus",Gamepad="DPadDown"},
 SniperZoom={Label="Alternar ampliação da sniper",Keyboard="Z",Gamepad="ButtonL3"},
 MenuPrevious={Label="Menu · categoria anterior",Keyboard="Q",Gamepad="ButtonL1"},
 MenuNext={Label="Menu · próxima categoria",Keyboard="E",Gamepad="ButtonR1"},
 AdminSpeedUp={Label="Admin · Aumentar velocidade",Keyboard="Equals",Gamepad="ButtonR1",AdminOnly=true},
 AdminSpeedDown={Label="Admin · Diminuir velocidade",Keyboard="Minus",Gamepad="ButtonL1",AdminOnly=true},
 AdminPreviousMap={Label="Admin · Mapa anterior",Keyboard="PageUp",Gamepad="DPadUp",AdminOnly=true},
 AdminNextMap={Label="Admin · Próximo mapa",Keyboard="PageDown",Gamepad="DPadDown",AdminOnly=true},
 AdminClean={Label="Admin · Captura limpa",Keyboard="F7",Gamepad="ButtonY",AdminOnly=true},
 AdminMode={Label="Modo admin · câmera livre",Gamepad="DPadLeft",Keyboard="F6",AdminOnly=true},
 GetOutCrawl={Label="Get Out · rastejar",Gamepad="ButtonL2",Keyboard="LeftControl"},
 GetOutAttack={Label="Get Out · martelo",Gamepad="ButtonR2",Keyboard="MouseButton1"},
 GetOutDrop={Label="Get Out · soltar vítima",Gamepad="ButtonR1",Keyboard="X"},
 GetOutCheck={Label="Get Out · confirmar teste",Gamepad="ButtonA",Keyboard="Space"},
 GetOutHacker={Label="Get Out · habilidade da Besta",Gamepad="ButtonY",Keyboard="Q"},
 Crouch={Label="Agachar / levantar",Gamepad="ButtonB",Keyboard="LeftControl"},
 Interact={Label="Interagir",Gamepad="ButtonX",Keyboard="E"},
 Slide={Label="Deslizar durante corrida",Gamepad="ButtonR3",Keyboard="C"},
 Sprint={Label="Correr",Gamepad="ButtonL3",Keyboard="LeftShift"},
 Perspective={Label="Trocar câmera",Gamepad="ButtonR3",Keyboard="V"},
 SwitchWeapon={Label="Trocar arma",Gamepad="ButtonY",Keyboard="Q"},
 ShiftLock={Label="Alternar Shift Lock",Gamepad="ButtonL1",Keyboard="LeftAlt"},
 ReloadInteract={Label="Recarregar / interagir",Gamepad="ButtonX",Keyboard="R"},
 Shoulder={Label="Trocar ombro",Gamepad="ButtonR1",Keyboard="X"},
 Fire={Label="Atacar",Gamepad="ButtonR2",Keyboard="MouseButton1"},
 Aim={Label="Mirar",Gamepad="ButtonL2",Keyboard="MouseButton2"},
 Jump={Label="Pular",Gamepad="ButtonA",Keyboard="Space"},
 Menu={Label="Menu de pausa",Gamepad="DPadRight",Keyboard="M"},
 KitMenu={Label="Seleção de kit",Gamepad="DPadUp",Keyboard="B"},
 VoteMenu={Label="Votação",Gamepad="DPadDown",Keyboard="T"},
 Leave={Label="Voltar ao lobby",Gamepad="DPadLeft",Keyboard="L"},
}
for _,action in {"MenuPrevious","MenuNext","GetOutCrawl","GetOutAttack","GetOutDrop","GetOutCheck","GetOutHacker"} do table.insert(Controls.Order,action) end
-- ButtonSelect is reserved for Roblox UI selection; it did not dispatch Jump in Studio.
Controls.GamepadKeys={"ButtonA","ButtonB","ButtonX","ButtonY","ButtonL1","ButtonR1","ButtonL2","ButtonR2","ButtonL3","ButtonR3","DPadLeft","DPadRight","DPadUp","DPadDown"}
function Controls:GestureKey(action,device)
 return "Gesture"..action..device
end
function Controls:GestureOptions(action)
 local list={{"default","Padrão"}}
 if action=="Crouch" or action=="Sprint" or action=="Aim" then
  table.insert(list,{"hold","Manter pressionado"})
  table.insert(list,{"toggle","Alternar"})
 end
 if action~="Fire" and action~="Aim" and action~="GetOutAttack" then
  for _,option in {{"wait350","Segurar 0,35 s"},{"wait650","Segurar 0,65 s"},
   {"twice250","2 toques · 0,25 s"},{"twice450","2 toques · 0,45 s"},{"triple","3 toques · 0,35 s"}} do
   table.insert(list,option)
  end
 end
 return list
end
function Controls:ValidGesture(action,device,value)
 if type(value)~="string" or #value>48 or not self.Actions[action] then return false end
 if value=="default" then return true end
 if action=="Menu" or action=="MenuPrevious" or action=="MenuNext" then return false end
 local modifier=value:match("^plus:(%w+)$")
 if modifier then return self:IsAllowed(device,modifier,action) end
 for _,option in self:GestureOptions(action) do if value==option[1] then return true end end
 return false
end
function Controls:Attribute(action,device) return "Bind"..action..device end
function Controls:Conflicts(first,second) return Policy.Conflicts(first,second) end
function Controls:IsAllowed(device,name,action)
 if type(name)~="string" or not self.Actions[action] or (device~="Keyboard" and device~="Gamepad") then return false end
 if device=="Gamepad" then
  if (action=="MenuPrevious" or action=="MenuNext") and table.find({"ButtonA","ButtonB","DPadUp","DPadDown","DPadLeft","DPadRight"},name) then return false end
  return table.find(self.GamepadKeys,name)~=nil
 end
 if name=="MouseButton1" or name=="MouseButton2" or name=="MouseButton3" then return true end
 local ok,key=pcall(function() return Enum.KeyCode[name] end)
 if not ok or not key or key==Enum.KeyCode.Unknown then return false end
 if name:match("^Button") or name:match("^DPad") or name:match("^Thumbstick") then return false end
 if table.find({"Escape","Tab","One","Two","Three","Backquote","Return","KeypadEnter","Up","Down","Left","Right"},name) then return false end
 return not table.find({"W","A","S","D","Space"},name) or name=="Space" and (action=="Jump" or action=="GetOutCheck")
end
function Controls:Input(name)
 if name:match("^MouseButton") then return Enum.UserInputType[name] end
 return Enum.KeyCode[name]
end
return Controls
