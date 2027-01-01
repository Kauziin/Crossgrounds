-- Bounds the caller's wait; a timed-out remote is allowed to finish without changing the UI.
local Request={}
function Request.Invoke(remote,seconds,...)
 if not remote then return false,"Serviço indisponível." end
 local args=table.pack(...) local completed=false local values
 task.spawn(function() values=table.pack(pcall(function() return remote:InvokeServer(table.unpack(args,1,args.n)) end)) completed=true end)
 local deadline=os.clock()+seconds
 while not completed and os.clock()<deadline do task.wait(.05) end
 if not completed then return false,"A consulta demorou mais que o esperado. Tentando novamente." end
 return table.unpack(values,1,values.n)
end
return Request
