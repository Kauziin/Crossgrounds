-- Rasterized side projection of visible part envelopes. No live 3D viewport.
local Silhouette={}
local Atlas=require(game.ReplicatedStorage:WaitForChild("Crossgrounds"):WaitForChild("WeaponHUDAtlas"))
local cache=setmetatable({},{__mode="k"})
local WIDTH,HEIGHT=80,32
local function cross(a,b,c)
 return (b.X-a.X)*(c.Y-a.Y)-(b.Y-a.Y)*(c.X-a.X)
end
local function hull(points)
 table.sort(points,function(a,b)return a.X==b.X and a.Y<b.Y or a.X<b.X end)
 local lower,upper={},{}
 for _,p in points do
  while #lower>=2 and cross(lower[#lower-1],lower[#lower],p)<=0 do table.remove(lower) end
  table.insert(lower,p)
 end
 for i=#points,1,-1 do
  local p=points[i]
  while #upper>=2 and cross(upper[#upper-1],upper[#upper],p)<=0 do table.remove(upper) end
  table.insert(upper,p)
 end
 table.remove(lower)table.remove(upper)
 for _,p in upper do table.insert(lower,p) end
 return lower
end
local function raster(tool)
 local handle=tool:FindFirstChild("Handle",true) or tool:FindFirstChildWhichIsA("BasePart",true)
 if not handle then return {} end
 local parts={}
 local minX,minY,minZ=math.huge,math.huge,math.huge
 local maxX,maxY,maxZ=-math.huge,-math.huge,-math.huge
 for _,part in tool:GetDescendants() do
  if part:IsA("BasePart") and part.Transparency<.95 then
   local corners={}
   for _,x in {-1,1} do for _,y in {-1,1} do for _,z in {-1,1} do
    local p=handle.CFrame:PointToObjectSpace(part.CFrame:PointToWorldSpace(part.Size*Vector3.new(x,y,z)*.5))
    minX=math.min(minX,p.X)maxX=math.max(maxX,p.X)
    minY=math.min(minY,p.Y)maxY=math.max(maxY,p.Y)
    minZ=math.min(minZ,p.Z)maxZ=math.max(maxZ,p.Z)
    table.insert(corners,p)
   end end end
   table.insert(parts,corners)
  end
 end
 if #parts==0 then return {} end
 local useX=maxX-minX>maxZ-minZ
 local length=useX and maxX-minX or maxZ-minZ
 local scale=math.min((WIDTH-4)/math.max(length,.01),(HEIGHT-4)/math.max(maxY-minY,.01))
 local mid=useX and (minX+maxX)/2 or (minZ+maxZ)/2
 local centerY=(minY+maxY)/2
 local lines={}
 for y=1,HEIGHT do lines[y]={} end
 for _,corners in parts do
  local points={}
  for _,p in corners do table.insert(points,Vector2.new(((useX and p.X or -p.Z)-(useX and mid or -mid))*scale+WIDTH/2,(centerY-p.Y)*scale+HEIGHT/2)) end
  local polygon=hull(points)
  for y=1,HEIGHT do
   local cuts={}
   for i,a in polygon do
    local b=polygon[i%#polygon+1]
    local scan=y-.5
    if (a.Y<=scan and b.Y>scan) or (b.Y<=scan and a.Y>scan) then table.insert(cuts,a.X+(scan-a.Y)*(b.X-a.X)/(b.Y-a.Y)) end
   end
   table.sort(cuts)
   for i=1,#cuts-1,2 do
    for x=math.max(1,math.ceil(cuts[i])),math.min(WIDTH,math.floor(cuts[i+1])) do lines[y][x]=true end
   end
  end
 end
 local rectangles={}
 local previous={}
 for y,line in lines do
  local current={}
  local x=1
  while x<=WIDTH do
   if line[x] then
    local first=x
    repeat x+=1 until x>WIDTH or not line[x]
    local key=first..":"..x
    local r=previous[key]
    if r then r[4]+=1 else r={first-1,y-1,x-first,1}table.insert(rectangles,r) end
    current[key]=r
   else x+=1 end
  end
  previous=current
 end
 return rectangles
end
function Silhouette.new(parent,name,position,size)
 local root=Instance.new("Frame")
 root.Name=name root.ZIndex=30 root.BackgroundTransparency=1 root.Position=position root.Size=size root.Parent=parent
 local last
 return function(tool)
  if tool==last then return end
  last=tool
  root:ClearAllChildren()
  if not tool then return end
  local cosmetic=tool:GetAttribute("CosmeticId")
  local art=Atlas.Get(tool:GetAttribute("VisualWeaponId")) or cosmetic and Atlas.Get("hud_arena_"..cosmetic) or Atlas.Get(tool:GetAttribute("WeaponId"))
  if art then
   local image=Instance.new("ImageLabel")
   image.Name="WeaponRender"
   image.ZIndex=30
   image.BackgroundTransparency=1
   image.Size=UDim2.fromScale(1,1)
   image.ScaleType=Enum.ScaleType.Fit
   image.Image=art.Image
   image.ImageRectOffset=Vector2.new(art.X,art.Y)
   image.ImageRectSize=Vector2.new(256,128)
   image.Parent=root
   return
  end
  if tool.TextureId~="" then
   local image=Instance.new("ImageLabel")
   image.Name="WeaponArt"
   image.ZIndex=30
   image.BackgroundTransparency=1
   image.Size=UDim2.fromScale(1,1)
   image.ScaleType=Enum.ScaleType.Fit
   image.Image=tool.TextureId
   image.Parent=root
   return
  end
  if not cache[tool] then cache[tool]=raster(tool) end
  for _,r in cache[tool] do
   local pixel=Instance.new("Frame")
   pixel.Name="Silhouette"
   pixel:SetAttribute("ThemePreserve",true)
   pixel.BackgroundColor3=Color3.fromRGB(232,241,246)
   pixel.BorderSizePixel=0
   pixel.Position=UDim2.fromScale(r[1]/WIDTH,r[2]/HEIGHT)
   pixel.Size=UDim2.fromScale(r[3]/WIDTH,r[4]/HEIGHT)
   pixel.Parent=root
  end
 end
end
return Silhouette
