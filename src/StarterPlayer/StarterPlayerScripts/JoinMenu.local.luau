local Scope=require(script.Parent:WaitForChild("ModeScope")) if not Scope:HasCTFRuntime() then return end
local player=game.Players.LocalPlayer
local Nav=require(script.Parent:WaitForChild("MenuNavigation")) local Router=require(script.Parent:WaitForChild("ControlRouter"))
local Bridge=require(script.Parent:WaitForChild("HubBridge")) local Cascade=require(script.Parent:WaitForChild("CascadeMenu"))
local events=game.ReplicatedStorage.Events
local joinResult=events:WaitForChild("JoinMatchResult")
local joinRemote=events:WaitForChild("JoinMatch") local leaveRemote=events:WaitForChild("LeaveMatch")
local gui=Instance.new("ScreenGui") gui.Name="JoinMenu" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true gui.DisplayOrder=50 gui.Enabled=false gui.Parent=player.PlayerGui
local browser=Cascade.new(gui,"Backdrop","CONFLITO")
local joining=false
local show
local function stay()
 if player:GetAttribute("InMatch") and not player:GetAttribute("InArena") then leaveRemote:FireServer() end
 show(false) player:SetAttribute("CTFLobbyMenuDismissed",true)
end
browser.OnClose=stay
local keep=browser:Button("RootPane","StayLobby","Permanecer no lobby",stay)
local function request()
 if joining or not Scope:IsCTF() or player:GetAttribute("InArena") or player:GetAttribute("CrossgroundsTransition") then return end
 if player:GetAttribute("CTFPracticeRange")==true then show(false) return end
 joining=true joinRemote:FireServer()
 task.delay(5,function() joining=false end)
end
local joinButton=browser:Button("RootPane","JoinButton","Entrar na partida",request)
browser:Button("RootPane","Loadout","Armamentos  ›",function() show(false) Nav:OpenMenu("Loadout") end)
browser:Button("RootPane","Settings","Ajustes",function() show(false) Nav:OpenMenu("Settings") end)
browser:Button("RootPane","ReturnHub","Voltar ao lobby principal",function() show(false) Bridge:Send("returnHub") end)
local status=browser:Info("RootPane","Status","",0) status.LayoutOrder=-1
local function updatePracticeLabels()
 local practice=player:GetAttribute("CTFPracticeRange")==true
 keep.Text=practice and "Continuar no Practice Range" or "Permanecer no lobby"
 joinButton.Text=practice and "Voltar ao Practice Range" or "Entrar na partida"
end
show=function(on)
 on=on and Scope:IsCTF() and not player:GetAttribute("InArena")
 gui.Enabled=on browser:SetOpen(on) player:SetAttribute("CTFKitMenuOpen",on) updatePracticeLabels()
end
Nav:SetBack(browser.Panel,function() if #browser.Stack>1 then browser:Push({"RootPane"}) else stay() end end,keep)
joinResult.OnClientEvent:Connect(function(success,message) joining=false status.Text=message or "" status.Size=UDim2.new(1,-8,0,success and 0 or 62) if success then show(false) else browser:Push({"RootPane"}) show(true) end end)
Router:Register("KitMenu",function(state) if state==Enum.UserInputState.Begin and not player:GetAttribute("InArena") and not player:GetAttribute("ExperienceMenuOpen") then show(not gui.Enabled) end end,{allowMenus=true})
game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt) if prompt.Name=="KitPrompt" then browser:Push({"RootPane"}) show(true) end end)
player:GetAttributeChangedSignal("InArena"):Connect(function() if player:GetAttribute("InArena") then show(false) end end)
Scope.Changed:Connect(function() joining=false browser:Push({"RootPane"}) show(false) end)
player:GetAttributeChangedSignal("CTFPracticeRange"):Connect(updatePracticeLabels)
Nav.MenuRequested:Connect(function(id) if id=="CTFKits" and Scope:IsCTF() then browser:Push({"RootPane"}) show(true) elseif id=="Resume" or id=="Settings" or id=="Main" then show(false) end end)
browser:Push({"RootPane"}) show(false)
