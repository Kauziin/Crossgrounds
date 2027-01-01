local Catalog=require(game.ReplicatedStorage.Crossgrounds.IdentityCatalog)
local Frames=require(script.Parent.ProfileFrameView)
local Icons=require(game.ReplicatedStorage.Crossgrounds.InterfaceIcons)
local View={}
local iconRoles={default="shield",prestige="medal",mastery="award",legend="crown",midnight="orbit",copper="diamond",glacier="snowflake",signal="radio",viper="zap",classic="star",astral="sparkles",solar="sun",nebula="eclipse",ember="flame"}
function View.Icon(id)
 return iconRoles[id] or "badge"
end
local function color(rgb) return Color3.fromRGB(table.unpack(rgb)) end
function View.paintCard(gradient,art)
 local left,right=color(art.a),color(art.b)
 gradient.Rotation=0
 if not art.pattern then
  gradient.Color=ColorSequence.new(left,right)
  return
 end
 local highlight=right:Lerp(color(art.accent),.4)
 local points={ColorSequenceKeypoint.new(0,left),ColorSequenceKeypoint.new(.52,left:Lerp(right,.38))}
 local bands
 if art.pattern=="glacier" then
  gradient.Rotation=-32
  bands={{.68,right},{.69,highlight},{.72,right},{.82,left},{.83,right}}
 elseif art.pattern=="signal" then
  gradient.Rotation=8
  bands={{.7,right},{.715,highlight},{.73,right},{.77,right},{.785,highlight},{.80,right},{.86,left}}
 else
  gradient.Rotation=32
  bands={{.66,right},{.67,left},{.75,left},{.76,highlight},{.83,right},{.84,left}}
 end
 for _,stop in bands do table.insert(points,ColorSequenceKeypoint.new(stop[1],stop[2])) end
 table.insert(points,ColorSequenceKeypoint.new(1,right))
 gradient.Color=ColorSequence.new(points)
end

function View.decorateButton(button,data)
 local padding=button:FindFirstChildOfClass("UIPadding")or Instance.new("UIPadding")padding.PaddingLeft=UDim.new(0,58)padding.Parent=button
 local image=Instance.new("ImageLabel")image.Name="ProfileAvatar"image.BackgroundColor3=Color3.fromRGB(16,32,40)image.Position=UDim2.new(0,-47,.5,-18)image.Size=UDim2.fromOffset(36,36)image.Parent=button
 if type(data.userId)=="number"and data.userId>0 then image.Image="rbxthumb://type=AvatarHeadShot&id="..data.userId.."&w=150&h=150"end
 Frames.Render(image,data)
 return image
end
function View.new(parent)
 local card=Instance.new("Frame") card.Name="PlayerIdentity" card.Size=UDim2.new(1,0,0,126) card.BorderSizePixel=0 card.Parent=parent
 local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(0,10) corner.Parent=card
 local gradient=Instance.new("UIGradient") gradient.Parent=card
 local image=Instance.new("ImageLabel") image.Name="Avatar" image.BackgroundTransparency=1 image.Position=UDim2.fromOffset(12,14) image.Size=UDim2.fromOffset(78,78) image.Parent=card
 local labels={}
 for _,def in {{"Name",108,12,22},{"Title",108,43,15},{"Progress",108,69,14},{"Emblem",14,96,17}} do
  local label=Instance.new("TextLabel") label.Name=def[1] label.Text="" label.BackgroundTransparency=1 label.Position=UDim2.fromOffset(def[2],def[3]) label.Size=UDim2.new(1,-def[2]-10,0,24) label.TextXAlignment=Enum.TextXAlignment.Left label.TextColor3=Color3.new(1,1,1) label.Font=Enum.Font.GothamMedium label.TextSize=def[4] label.TextTruncate=Enum.TextTruncate.AtEnd label.Parent=card labels[def[1]]=label
 end
 local emblemImage=Icons.Image(card,"shield",19)
 local rankImage=Icons.Image(card,"star",16)
 if emblemImage then
  emblemImage.Position=UDim2.fromOffset(14,98)
  labels.Emblem.Position=UDim2.fromOffset(40,96)
  labels.Emblem.Size=UDim2.new(1,-48,0,24)
 end
 if rankImage then rankImage.Position=UDim2.fromOffset(108,73)end
 local avatarId
 local result={Frame=card}
 function result:Render(data)
  local identity=data.identity or {}
  local art=Catalog.cards[identity.card] or Catalog.cards.default
  card.BackgroundColor3=Color3.new(1,1,1) View.paintCard(gradient,art)
  Frames.Render(image,data)
  labels.Name.Text=data.name or "Jogador"
  labels.Title.Text=(Catalog.titles[identity.title] or Catalog.titles.default).name
  labels.Progress.Text=(data.phase=="legend" and "Lenda" or data.phase=="mastery" and "Maestria" or "Prestígio "..tostring(data.prestige or 0)).." · Nível "..tostring(data.level or 1)
  local rank=Catalog.rankStyles[data.rankStyle]or Catalog.rankStyles.classic
  local special=data.phase=="mastery"or data.phase=="legend"
  labels.Progress.TextColor3=special and color(rank.color)or Color3.new(1,1,1)
  if rankImage then
   rankImage.Visible=special
   if special then Icons.Apply(rankImage,View.Icon(data.rankStyle),color(rank.color)) end
   local indent=special and 129 or 108
   labels.Progress.Position=UDim2.fromOffset(indent,69)
   labels.Progress.Size=UDim2.new(1,-indent-8,0,24)
  end
  local emblem=Catalog.emblems[identity.emblem] or Catalog.emblems.default
  labels.Emblem.TextColor3=emblem.color and color(emblem.color) or Color3.new(1,1,1)
  if emblemImage then Icons.Apply(emblemImage,View.Icon(identity.emblem),labels.Emblem.TextColor3) end
  labels.Emblem.Text=art.name..(data.clan and(" · Clã "..tostring(data.clan.code))or"")
  -- Slider updates should not request another thumbnail or flash the avatar.
  if avatarId~=data.userId then
   avatarId=data.userId
   image.Image=type(avatarId)=="number" and avatarId>0 and ("rbxthumb://type=AvatarHeadShot&id="..avatarId.."&w=150&h=150") or ""
  end
 end
 return result
end
return View
