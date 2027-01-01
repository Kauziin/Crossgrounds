local Bridge={}
local root=game.ReplicatedStorage:WaitForChild("Crossgrounds"):WaitForChild("Remotes")
local command=root:WaitForChild("Command")
local event=root:WaitForChild("State")
local requestState=root:WaitForChild("RequestState")
local signal=Instance.new("BindableEvent") Bridge.Changed=signal.Event
local current,request local serial=0
local function apply(data)
 if type(data)~="table" or data.version~=1 then return end
 if current and (data.revision or 0)<(current.revision or 0) then return end
 current=data
 if request and data.ackRequestId==request.requestId then
  request=nil Bridge.Pending=false Bridge.LocalError=nil
 elseif not request then Bridge.LocalError=nil end
 signal:Fire()
end
event.OnClientEvent:Connect(apply)
function Bridge:Get() return current end
function Bridge:Send(action,gameId,ticket,variant)
 if request then return end
 serial+=1
 local data={action=action,requestId=serial,gameId=gameId,ticket=ticket,variant=variant}
 request=data self.Pending=true self.LocalError=nil
 command:FireServer(data) signal:Fire()
 task.spawn(function()
  local started=os.clock() local nextRetry=started+1
  while request==data do
   task.wait(.25)
   if os.clock()>=nextRetry then
    requestState:FireServer()
    command:FireServer(data) -- The server deduplicates requestId; no repeated transition.
    nextRetry=os.clock()+2
   end
   if os.clock()-started>=12 and request==data then
    request=nil self.Pending=false self.LocalError="Não foi possível confirmar o pedido. O estado do servidor está sendo consultado."
    signal:Fire() break
   end
  end
 end)
end
task.spawn(function()
 local started=os.clock()
 while true do
  requestState:FireServer()
  if not current and os.clock()-started>12 then Bridge.LocalError="Aguardando o catálogo do servidor..." signal:Fire() end
  task.wait(not current and 1 or request and 1 or 5)
 end
end)
return Bridge
