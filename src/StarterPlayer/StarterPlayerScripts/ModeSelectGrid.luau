-- Shared Play cards. Entry and training permissions remain in HubController/HubBridge.
local Presentation = require(script.Parent:WaitForChild("ModePresentation"))
local Grid = {}
local Players=game:GetService('Players')
local Input=require(script.Parent:WaitForChild("InputMode"))
local Keys=require(script.Parent:WaitForChild("InputIcons"))
local Theme=require(script.Parent:WaitForChild("MenuTheme"))
Grid.__index = Grid

local Palette=require(script.Parent:WaitForChild("MenuTheme")).Settings
local ACCENT=Palette.Accent local WHITE=Palette.Text local MUTED=Palette.Muted local SURFACE=Palette.Surface

local function make(class, parent, name)
    local v = Instance.new(class)
    v.Name = name
    if v:IsA("GuiObject") then v:SetAttribute("CascadeDecoration",true) v.Active=false v.Selectable=false end
    v.Parent = parent
    return v
end

local function rounded(object, radius)
    local corner = make("UICorner", object, "Corner")
    corner.CornerRadius = UDim.new(0, radius)
    return corner
end

local function label(parent, name, value, size, bold)
    local v = make("TextLabel", parent, name)
    v.BackgroundTransparency = 1
    v.ZIndex=4
    v.Text = value
    v.TextColor3 = WHITE
    v.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    v.TextSize = size
    v.TextXAlignment = Enum.TextXAlignment.Left
    v.TextYAlignment = Enum.TextYAlignment.Center
    v.TextTruncate = Enum.TextTruncate.AtEnd
    return v
end

function Grid.new(container, nav, callbacks)
    assert(container:IsA("ScrollingFrame"), "Grade: espera um ScrollingFrame")
    assert(not container:FindFirstChildOfClass("UIListLayout"), "Remova UIListLayout antes de criar a grade")

    local self = setmetatable({
        Parent = container,
        Nav = nav,
        Callbacks = callbacks,
        Cards = {},
        Catalog = {},
        Connections = {},
    }, Grid)

    local layout = container:FindFirstChildOfClass('UIGridLayout')or make("UIGridLayout", container, "ModeGridLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.FillDirectionMaxCells = 2
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.CellPadding = UDim2.fromOffset(12, 12)
    self.Layout = layout

    for index, modeId in ipairs(Presentation.Order) do
        local config = Presentation.Cards[modeId]
        local card = make("TextButton", container, modeId)
        card.Text = "" card.Active=true
        card.AutoButtonColor = false
        card.BackgroundColor3 = SURFACE
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.LayoutOrder = index
        card:SetAttribute("AccessibleLabel", modeId)
        rounded(card, 12)

        local background = make("ImageLabel", card, "ModeImage")
        background.ZIndex=2
        background.Image = config.Image or ""
        background.ScaleType = Enum.ScaleType.Crop
        background.BackgroundTransparency = 1
        background.Size = UDim2.fromScale(1, 1)
        background.Active = false
        background.Selectable = false

        local name=label(card,"Name",modeId,23,true)
        local dot=make("Frame",card,"StatusDot")
        dot.BorderSizePixel=0 dot.ZIndex=4 rounded(dot,6)
        local tag=label(card,"ModeType",({ctf="EQUIPES",arena="PISTOLAS",duels="DUELOS",get_out="SOBREVIVÊNCIA"})[modeId] or config.Stage,13,true)
        local subtitle=label(card,"Description",config.Subtitle,16,false)
        subtitle.TextColor3=Color3.fromRGB(211,228,239)
        subtitle.TextWrapped=true
        local population=label(card,"PlayerCount","",14,false)
        population.TextColor3=MUTED
        local globalPopulation=label(card,"GlobalPlayerCount","",13,false)
        globalPopulation.TextColor3=MUTED
        globalPopulation.TextXAlignment=Enum.TextXAlignment.Right
        local stroke = make("UIStroke", card, "FocusOutline")
        stroke.Color = ACCENT
        stroke.Thickness = 2
        stroke.Transparency = 1
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

        local function shortcut(id, text, key, callback)
            local button=make('TextButton',card,id)
            button.ZIndex=5
            button.Text=''
            button:SetAttribute('AccessibleLabel',text)
            button.BackgroundTransparency=.18
            button.BackgroundColor3=SURFACE
            button.Active=true
            button.AnchorPoint=Vector2.new(1,1)
            rounded(button,8)

            local glyph=Keys:Glyph(button,'ShortcutGlyph',key,18)
            glyph.Position=UDim2.new(0,7,.5,-9)
            glyph.ZIndex=6
            for _,child in glyph:GetChildren() do child.ZIndex=6 end
            local caption=label(button,'ShortcutLabel',text,15,true)
            caption.ZIndex=6
            caption.TextXAlignment=Enum.TextXAlignment.Center
            caption.TextWrapped=true
            caption.TextTruncate=Enum.TextTruncate.None
            button.Activated:Connect(callback)
            return button
        end
        local function preview()
            if modeId=="radar" then
                self.Expanded=not self.Expanded
                self:SetVisible(self.Show~=false)
                self:Resize()
                nav:Focus(card)
                if self.Expanded then nav:Focus(self.Cards.tower_defense.Button) end
                return true
            end
            if config.Note then
                require(script.Parent.MenuDialog).new({
                    Navigation=nav,Title=config.Name,
                    Message=config.Stage.."\n\n"..config.Note,Actions={{Text="Voltar"}},
                })
                return true
            end
            return false
        end
        local function enter()
            if preview() then return end
            local entry=self.Catalog[modeId]
            if entry and entry.canEnter then callbacks.Play(modeId) else callbacks.Details(modeId) end
        end
        local function inspect()
            if preview() then return end
            local entry=self.Catalog[modeId]
            if modeId=="ctf" and entry and entry.canEnter and callbacks.Kit then callbacks.Kit()
            else callbacks.Details(modeId) end
        end
        local play=shortcut("Play","Entrar","ButtonA",enter)
        local details=shortcut("Details","Detalhes","ButtonX",inspect)
        local practice=modeId=="ctf" and shortcut("PracticeRange","Treinar","ButtonY",function()
            local e=self.Catalog[modeId]
            if e and e.canEnter then callbacks.Practice(modeId) end
        end) or nil
        card.BackgroundColor3=Color3.fromRGB(17,31,44)
        for _,btn in {details,practice} do
            btn.BackgroundColor3=Color3.fromRGB(43,64,80)
            btn.BackgroundTransparency=0
        end
        self.Cards[modeId] = {
            Button = card,
            Background = background,
            Name = name,
            TypeTag = tag,
            ModeType = tag.Text,
            Dot = dot,
            Stroke = stroke,
            Population=population,GlobalPopulation=globalPopulation,Details=details,Play=play,Practice=practice,
        }

        nav:Connect(card,enter)
        nav:SetActions(card,{
            custom=inspect,
            reset=practice and function()local e=self.Catalog[modeId] if e and e.canEnter then callbacks.Practice(modeId)end end or nil,
        })
        if practice then card:SetAttribute("MenuResetLabel","Treinar") end
        card:SetAttribute("MenuCustomLabel",practice and "Escolher kit" or "Detalhes")
    end
    table.insert(self.Connections, nav.FocusChanged:Connect(function(target)
        for id, card in pairs(self.Cards) do
            if card.Button==target then self.Last=id end
            card.Button.BackgroundColor3=card.Button==target and Color3.fromRGB(25,52,65) or Color3.fromRGB(17,31,44)
            card.Stroke.Transparency = card.Button == target and 0 or 1
        end
    end))
    table.insert(self.Connections, container:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        self:Resize()
    end))
    self:SetVisible(true)
    self:Resize()
    local function refresh()self:RefreshPopulation()self:RefreshShortcuts()end
    table.insert(self.Connections,Input.Changed:Connect(refresh))table.insert(self.Connections,Keys.Changed:Connect(refresh))
    for id in self.Cards do
        table.insert(self.Connections,workspace:GetAttributeChangedSignal('CrossgroundsGlobalPlayers_' .. id):Connect(function() self:RefreshPopulation() end))
    end
    self.PlayerConnections={}
    local function observe(p)local cs={}for _,key in {'CrossgroundsMode','CTFPracticeRange'}do table.insert(cs,p:GetAttributeChangedSignal(key):Connect(function()self:RefreshPopulation()end))end self.PlayerConnections[p]=cs self:RefreshPopulation()end
    for _,p in Players:GetPlayers()do observe(p)end
    table.insert(self.Connections,Players.PlayerAdded:Connect(observe))
    table.insert(self.Connections,Players.PlayerRemoving:Connect(function(p)for _,c in self.PlayerConnections[p]or{}do c:Disconnect()end self.PlayerConnections[p]=nil task.defer(function()if self.Parent.Parent then self:RefreshPopulation()end end)end))
    self:RefreshShortcuts()
    return self
end

function Grid:RefreshPopulation()
 for id,c in self.Cards do
  local entry=self.Catalog[id]local cap=entry and entry.capacity and entry.capacity.maxCombatants
  if entry and entry.route=='local'then
   local n=0 for _,p in Players:GetPlayers()do if p:GetAttribute('CrossgroundsMode')==id and not p:GetAttribute('CTFPracticeRange')then n+=1 end end
   c.Population.Text=tostring(n)..(cap and ' / '..cap or '')..' neste servidor'
  else c.Population.Text=cap and 'Até '..cap..' jogadores'or id=='get_out'and '2–5 jogadores'or ''end
  local global=workspace:GetAttribute('CrossgroundsGlobalPlayers_' .. id)
  c.GlobalPopulation.Text=global ~= nil and tostring(global)..' em todos os servidores' or ''
 end
end
function Grid:RefreshShortcuts()
 local pad=not Theme.Mobile() and Input:Get()==Enum.PreferredInput.Gamepad
 for id,c in self.Cards do
  local enabled=c.Button:GetAttribute("Playable")==true
  local q=self.Queue or {}
  local ready=q.state=="ready" and q.gameId==id
  local waiting=self.Pending or q.state=="joining" or q.state=="entering" or q.state=="travelling"
  c.Play.ShortcutLabel.Text=not enabled and "Detalhes" or waiting and "Aguarde…" or ready and not q.variant and "Confirmar" or q.state=="failed" and q.gameId==id and "Tentar de novo" or "Entrar"
  if id=="radar" then
   c.Play.ShortcutLabel.Text=self.Expanded and "Recolher" or "Ver ideias"
   c.Button:SetAttribute("MenuCustomLabel",c.Play.ShortcutLabel.Text)
  end
  c.Play.BackgroundTransparency=0
  c.Play.BackgroundColor3=enabled and Color3.fromRGB(88,226,205) or Color3.fromRGB(43,64,80)
  c.Play.ShortcutLabel.TextColor3=enabled and Color3.fromRGB(6,30,39) or WHITE
  c.Details.Visible=enabled
  c.Details.ShortcutLabel.Text=id=="ctf" and "Escolher kit" or "Detalhes"
  if c.Practice then
   c.Practice.Visible=enabled
   c.Practice.ShortcutLabel.Text=ready and q.variant=="practice" and "Confirmar" or "Treinar"
  end
  for _,b in {c.Play,c.Details,c.Practice} do
   b.ShortcutGlyph.Visible=pad
   local inset=pad and 25 or 0
   b.ShortcutLabel.Position=UDim2.fromOffset(inset,0)
   b.ShortcutLabel.Size=UDim2.new(1,-inset,1,0)
   b:SetAttribute("AccessibleLabel",b.ShortcutLabel.Text)
  end
 end
end
function Grid:SetVisible(on)
 self.Show=on
 for id,c in self.Cards do
  c.Button.Visible=on and (not Presentation.Cards[id].Note or self.Expanded==true)
 end
end
function Grid:Update(catalog,queue,pending)
 self.Queue=queue self.Pending=pending
 table.clear(self.Catalog)
 for _,item in catalog or {} do self.Catalog[item.id]=item end
 for id,c in self.Cards do
  local config=Presentation.Cards[id]
  local item=not config.Stage and self.Catalog[id]
  local enabled=item and item.canEnter==true or false
  c.Name.Text=id=="arena" and require(game.ReplicatedStorage.Crossgrounds.GameCatalog).Gunfight or config.Name or item and item.name or ({ctf="Conflito",duels="Duels",get_out="Get Out"})[id]
  local availability=not item and "AGUARDE" or item.status=="planned" and "EM BREVE" or "INDISPONÍVEL"
  c.TypeTag.Text=config.Stage or enabled and c.ModeType or availability
  c.Dot.BackgroundColor3=enabled and Color3.fromRGB(94,230,188) or Color3.fromRGB(255,191,112)
  if config.Stage then c.Dot.BackgroundColor3=Color3.fromRGB(168,188,255) end
  c.TypeTag.TextColor3=c.Dot.BackgroundColor3
  c.Button:SetAttribute("AccessibleLabel",c.Name.Text.." · "..c.TypeTag.Text)
  c.Button:SetAttribute("Playable",enabled)
  c.Background.ImageTransparency=enabled and 0 or .38
 end
 self:RefreshPopulation()
 self:Resize()
end
function Grid:Resize()
 self:RefreshShortcuts()
 local scale=1 local at=self.Parent
 while at do
  local modifier=at:FindFirstChildOfClass("UIScale")
  if modifier then scale*=modifier.Scale end
  at=at.Parent
 end
 local width=math.floor(self.Parent.AbsoluteSize.X/math.max(.1,scale))-10
 if width<1 then return end
 local height=self.Parent.AbsoluteSize.Y/math.max(.1,scale)
 local compact=width<830
 local tiny=width<580
 local gap=10
 local fs=Players.LocalPlayer:GetAttribute("SettingFontScale") or 1
 local font=math.max(1,fs)
 local neo=self.Parent:FindFirstAncestor("NovaHub")~=nil
 local count=self.Expanded and #Presentation.Order or table.find(Presentation.Order,"radar")
 local h=math.max(math.ceil((compact and 184 or 106)*font),math.min(154,math.floor((height-gap*4-6)/5)))
 self.Layout.CellPadding=UDim2.fromOffset(0,gap)
 self.Layout.FillDirectionMaxCells=1
 self.Layout.CellSize=UDim2.fromOffset(width,h)
 self.Layout.HorizontalAlignment=Enum.HorizontalAlignment.Center
 local function rect(o,x,y,w,t)
  o.Position=UDim2.fromOffset(x,y)
  o.Size=UDim2.fromOffset(w,t)
 end
 for i,id in Presentation.Order do
  local c=self.Cards[id]
  local planned=Presentation.Cards[id].Stage~=nil
  local thumb=(tiny or planned) and 0 or math.min(math.floor(width*(width<966 and .16 or .21)),math.floor(h*1.9))
  local x=thumb+18
  if neo then
   c.Name.TextSize=24*fs
   c.TypeTag.TextSize=16*fs
   c.Button.Description.TextSize=18*fs
   c.Population.TextSize=16*fs
   c.GlobalPopulation.TextSize=16*fs
  end
  c.Background.Visible=thumb>0
  rect(c.Background,0,0,thumb,h)
  local actionWidth=math.min(width<966 and 108 or width<1260 and 126 or 158,math.floor((width-42)/3))
  local actions={c.Play}
  if c.Practice and c.Practice.Visible then table.insert(actions,c.Practice)end
  if c.Details.Visible then table.insert(actions,c.Details)end
  local side=compact and 0 or 3*(actionWidth+8)+16
  local room=width-x-side-14
  local top=math.floor((h-(compact and 56 or 0)-98*font)/2)
  rect(c.Name,x,top,room*.51,32*font)
  local tagW=math.min(room*.48,164*font)
  rect(c.Dot,x+room-tagW,top+13*font,8,8)
  rect(c.TypeTag,x+room-tagW+14,top,tagW-14,32*font)
  rect(c.Button.Description,x,top+31*font,room,41*font)
  rect(c.Population,x,top+73*font,room,22*font)
  c.GlobalPopulation.Visible=room>390*font
  rect(c.GlobalPopulation,x,top+73*font,room,22*font)
  for j,b in actions do
   b.AnchorPoint=Vector2.zero
   local w=compact and math.floor((width-32-8*(#actions-1))/#actions) or actionWidth
   rect(b,width-16-j*w-(j-1)*8,compact and h-55 or (h-46)/2,w,46)
   b.ShortcutLabel.TextSize=neo and math.min(17*fs,w/7.6) or (w<105 and 13 or 15)
  end
  local b=c.Button
  b.NextSelectionUp=i>1 and self.Cards[Presentation.Order[i-1]].Button or nil
  b.NextSelectionDown=i<count and self.Cards[Presentation.Order[i+1]].Button or nil
  b.NextSelectionLeft=nil b.NextSelectionRight=nil
 end
 self.Parent.CanvasSize=UDim2.fromOffset(0,count*(h+gap)-gap+4)
end
function Grid:DefaultFocus()
 local target=self.Queue and self.Queue.state=="ready" and self.Queue.gameId or self.Last or "ctf"
 return (self.Cards[target] or self.Cards.ctf).Button
end

function Grid:Destroy()
    for _,cs in self.PlayerConnections or {}do for _,c in cs do c:Disconnect()end end
    for _, connection in ipairs(self.Connections) do
        connection:Disconnect()
    end
    for _, card in pairs(self.Cards) do
        card.Button:Destroy()
    end
    self.Layout:Destroy()
end

return Grid
