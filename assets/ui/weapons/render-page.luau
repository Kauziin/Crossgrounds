local function bounds(model)
 local low=Vector3.new(math.huge,math.huge,math.huge)
 local high=-low
 for _,p in model:GetDescendants()do if p:IsA("BasePart")then
  for _,x in {-1,1}do for _,y in {-1,1}do for _,z in {-1,1}do
   local v=p.CFrame:PointToWorldSpace(p.Size*Vector3.new(x,y,z)*.5)
   low=Vector3.new(math.min(low.X,v.X),math.min(low.Y,v.Y),math.min(low.Z,v.Z))
   high=Vector3.new(math.max(high.X,v.X),math.max(high.Y,v.Y),math.max(high.Z,v.Z))
  end end end
 end end
 return CFrame.new((low+high)/2),high-low
end
return function(page)
 local session=game.ServerStorage.HUDRenderSession
 local stage=workspace.HUDRenderStage
 for _,o in stage:GetChildren()do if o.Name~="Background"then o:Destroy()end end
 local ids=game:GetService("HttpService"):JSONDecode(session:GetAttribute("Ids"))
 local catalog=require(game.ReplicatedStorage.Crossgrounds.WeaponCatalog)
 local visuals=require(game.ServerScriptService.Crossgrounds.ImportedWeaponVisuals)
 local output={}
 for index=(page-1)*36+1,math.min(page*36,#ids)do
  local id=ids[index]
  local ok,model,err=pcall(visuals.Build,id,{})  if id:find("^hud_")then
   local tool=game.ServerScriptService.MainGameScript.GameManager.WeaponFactory
   local success,result=pcall(function()if id:find("^hud_arena_")then return require(tool):Create("ArenaPistol",id:sub(11))end return require(tool):Create(id:sub(5))end)
   ok=success model=nil
   if success and result then
    model=Instance.new("Model")
    for _,child in result:GetChildren()do child.Parent=model end
    result:Destroy()
   end
  end
  if ok and model then
   for _,part in model:GetDescendants()do
    if part:IsA("BasePart")then
     if part.Transparency>=.95 then part:Destroy()
     else
      part.Color=Color3.new(1,1,1)part.Material=Enum.Material.SmoothPlastic part.Reflectance=0 part.Transparency=0 part.Anchored=true part.CastShadow=false
      if part:IsA("MeshPart")then part.TextureID=""part.RenderFidelity=Enum.RenderFidelity.Precise end
     end
    elseif part:IsA("SurfaceAppearance")or part:IsA("Decal")or part:IsA("Texture")or part:IsA("LuaSourceContainer")or part:IsA("Sound")or part:IsA("ParticleEmitter")or part:IsA("Trail")or part:IsA("Beam")or part:IsA("Light")then part:Destroy()
    elseif part:IsA("SpecialMesh")then part.TextureId=""part.VertexColor=Vector3.one end
   end
   if #model:GetChildren()>0 then
    model:PivotTo(CFrame.identity)
    local melee=id=="hud_Knife" or id=="hud_Axe" or catalog.Get(id) and catalog.Get(id).category=="MELEE"
    if melee then
     local _,s=bounds(model)
     if s.X>s.Z then model:PivotTo(CFrame.Angles(0,math.pi/2,0)*model:GetPivot())end
     model:PivotTo(CFrame.Angles(math.pi/2,0,0)*model:GetPivot())
     _,s=bounds(model)
     if s.Y>s.Z then model:PivotTo(CFrame.Angles(math.pi/2,0,0)*model:GetPivot())end
    end
    local cf,size=bounds(model)
    local scale=math.min(8/math.max(.01,size.Z),3.8/math.max(.01,size.Y))
    model:ScaleTo(model:GetScale()*scale)
    cf,size=bounds(model)
    local cell=(index-1)%36
    local row=math.floor(cell/6)local col=cell%6
    local center=Vector3.new(0,10000+(2.5-row)*6,(2.5-col)*10)
    model:PivotTo(CFrame.new(center-cf.Position)*model:GetPivot())
    model.Name=id model.Parent=stage
    table.insert(output,{id=id,index=index,melee=melee,row=row,col=col})
   else model:Destroy()table.insert(output,{id=id,error="Empty model"})end
  else table.insert(output,{id=id,error=tostring(err or model)})end
  if index%6==0 then task.wait()end
 end
 local camera=workspace.CurrentCamera
 camera.FieldOfView=10
 local distance=18/math.tan(math.rad(5))
 camera.CFrame=CFrame.lookAt(Vector3.new(distance,10000,0),Vector3.new(0,10000,0))
 return output
end