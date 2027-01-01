-- Objective presentation is local to living players inside the active CTF map.
local player = game.Players.LocalPlayer
local Run = game:GetService("RunService")
local Notice = require(script.Parent:WaitForChild("CTFFlagNotice")).new(player)
local Audio = require(script.Parent:WaitForChild("GameAudio"))
local AudioPolicy = require(game.ReplicatedStorage.Crossgrounds.AudioEventPolicy)
local TEXT_RANGE = 95
local MARKER_RANGE = 650
local MARKER_HEIGHT = 24

local arena, legacyAdded
local markers = {}

local function hideLegacyLabel(object)
 if object.Name == "FlagLabel" and (object:IsA("BillboardGui") or object:IsA("SurfaceGui")) then
  object.Enabled = false
 end
end

local function clearMarker(team)
 local marker = markers[team]
 if marker then
  marker.anchor:Destroy()
  markers[team] = nil
 end
end

local function refreshArena()
 local current = workspace:FindFirstChild("CTFInfrastructure")
 if current == arena then return end
 if legacyAdded then legacyAdded:Disconnect() legacyAdded = nil end
 for _, team in {"Blue", "Red"} do clearMarker(team) end
 arena = current
 if arena then
  legacyAdded = arena.DescendantAdded:Connect(hideLegacyLabel)
  for _, object in arena:GetDescendants() do hideLegacyLabel(object) end
 end
end

local function teamColor(team)
 local instance = game:GetService("Teams"):FindFirstChild(team)
 return instance and instance.TeamColor.Color or (team == "Blue" and Color3.fromRGB(80, 178, 255) or Color3.fromRGB(255, 103, 91))
end

local function flagName(team)
 return team == "Blue" and "AZUL" or "VERMELHA"
end

local function createMarker(team)
 local tint = teamColor(team)
 local anchor = Instance.new("Part")
 anchor.Name = "CTFObjectiveMarker" .. team
 anchor.Size = Vector3.one
 anchor.Anchored = true
 anchor.Transparency = 1
 anchor.CanCollide = false
 anchor.CanTouch = false
 anchor.CanQuery = false
 anchor.CastShadow = false

 local bottom = Instance.new("Attachment", anchor)
 local top = Instance.new("Attachment", anchor)
 top.Position = Vector3.new(0, MARKER_HEIGHT, 0)

 local beam = Instance.new("Beam")
 beam.Name = "FlagLight"
 beam.Attachment0 = bottom
 beam.Attachment1 = top
 beam.FaceCamera = true
 beam.Color = ColorSequence.new(tint)
 beam.Transparency = NumberSequence.new({
  NumberSequenceKeypoint.new(0, .30),
  NumberSequenceKeypoint.new(.65, .64),
  NumberSequenceKeypoint.new(1, .93),
 })
 beam.Width0 = 2.1
 beam.Width1 = .6
 beam.LightEmission = 1
 beam.Enabled = false
 beam.Parent = anchor

 local label = Instance.new("BillboardGui")
 label.Name = "ObjectiveIndicator"
 label.Adornee = top
 label.Size = UDim2.fromOffset(210, 44)
 label.MaxDistance = MARKER_RANGE
 label.AlwaysOnTop = true
 label.Enabled = false
 label.Parent = anchor

 local text = Instance.new("TextLabel")
 text.Size = UDim2.fromScale(1, 1)
 text.BackgroundTransparency = 1
 text.TextStrokeTransparency = .35
 text.TextColor3 = tint
 text.Font = Enum.Font.GothamBold
 text.TextSize = 14
 text.TextWrapped = true
 text.Parent = label

 local diamond = Instance.new("Frame")
 diamond.Name = "TeamDiamond"
 diamond.AnchorPoint = Vector2.new(.5, .5)
 diamond.Position = UDim2.fromScale(.5, .5)
 diamond.Size = UDim2.fromOffset(9, 9)
 diamond.Rotation = 45
 diamond.BackgroundColor3 = tint
 diamond.BorderSizePixel = 0
 diamond.Parent = label
 local outline = Instance.new("UIStroke", diamond)
 outline.Color = Color3.fromRGB(13, 18, 25)
 outline.Thickness = 1.5

 anchor.Parent = arena
 return {anchor = anchor, beam = beam, label = label, text = text, diamond = diamond}
end

local groundRay = RaycastParams.new()
groundRay.RespectCanCollide = true

local function updateMarker(team, target, carrier, description, camera)
 local marker = markers[team]
 local targetPosition = target.Position
 local distance = (camera.CFrame.Position - targetPosition).Magnitude
 if distance > MARKER_RANGE or carrier == player.Character then
  clearMarker(team)
  return
 end
 if not marker then
  marker = createMarker(team)
  markers[team] = marker
 end

 local nearby = distance <= TEXT_RANGE
 local ground = targetPosition - Vector3.new(0, carrier and 3 or 4.5, 0)
 if nearby then
  groundRay.FilterDescendantsInstances = carrier and {carrier} or {target}
  local hit = workspace:Raycast(targetPosition, Vector3.new(0, -60, 0), groundRay)
  if hit then ground = hit.Position end
 end
 marker.anchor.Position = ground
 marker.beam.Enabled = nearby
 marker.text.Text = description
 marker.text.Visible = nearby
 marker.diamond.Visible = not nearby
 marker.label.Enabled = true
end

local function insideArena(root)
 if not arena or not root then return false end
 local center = arena:GetAttribute("PlayRegionCenter") or Vector3.new(0, 60, 0)
 local half = (arena:GetAttribute("PlayRegionSize") or Vector3.new(420, 160, 240)) * .5
 local delta = root.Position - center
 return math.abs(delta.X) <= half.X and math.abs(delta.Y) <= half.Y and math.abs(delta.Z) <= half.Z
end

local elapsed = 0
Run.Heartbeat:Connect(function(dt)
 elapsed += dt
 if elapsed < .1 then return end
 elapsed = 0
 refreshArena()

 local participating = player:GetAttribute("CrossgroundsMode") == "ctf"
  and player:GetAttribute("InMatch") == true and player:GetAttribute("AdminFreecam") ~= true
 Notice:SetEnabled(participating)
 local inRound = participating and player:GetAttribute("InArena") == true
  and workspace:GetAttribute("RoundState") == "Playing"
 local character = player.Character
 local root = character and character:FindFirstChild("HumanoidRootPart")
 local humanoid = character and character:FindFirstChildOfClass("Humanoid")
 local camera = workspace.CurrentCamera
 local showWorld = inRound and camera and humanoid and humanoid.Health > 0 and insideArena(root)
 local carriers = {}
 local home = arena and player.Team and arena:FindFirstChild(player.Team.Name.."Base")
 local blocked = home and home:GetAttribute("FlagState") ~= "home"

 for _, team in {"Blue", "Red"} do
  local base = arena and arena:FindFirstChild(team .. "Base")
  local state = base and base:GetAttribute("FlagState")
  local ref = base and base:FindFirstChild("FlagCarrier")
  local carrier = state == "carried" and ref and ref.Value or nil
  local target, description
  if carrier then
   target = carrier:FindFirstChild("HumanoidRootPart")
   local name = base:GetAttribute("FlagCarrierName") or carrier:GetAttribute("BotAlias") or carrier.Name
   description = name .. "\nBANDEIRA " .. flagName(team)
    if inRound then
    local own = player.Team and player.Team.Name == team
    local selfCarrier = carrier == character
    table.insert(carriers, {
     team = team,
     priority = own and 1 or selfCarrier and 2 or 3,
      title = own and "INTERCEPTE O PORTADOR" or selfCarrier and (blocked and "CAPTURA BLOQUEADA · AGUARDE" or "VOLTE À SUA BASE") or "ESCOLTE O ALIADO",
      short = own and "INTERCEPTE" or selfCarrier and (blocked and "AGUARDE" or "VOLTE À BASE") or "ESCOLTE",
      name = own and ("Sua bandeira · "..name) or selfCarrier and (blocked and "Captura bloqueada · aguarde" or "Você carrega a bandeira inimiga") or ("Bandeira inimiga · "..name),
     color = own and Color3.fromRGB(255, 112, 101) or Color3.fromRGB(75, 225, 185),
    })
   end
  elseif base and state ~= "carried" then
   target = base:FindFirstChild("FlagPole")
   description = "BANDEIRA " .. flagName(team)
    if state == "dropped" then
     description ..= " · CAÍDA"
     if inRound then
      local own = player.Team and player.Team.Name == team
      local seconds = math.max(0,math.ceil((base:GetAttribute("FlagReturnAt") or 0)-workspace:GetServerTimeNow()))
      table.insert(carriers,{
       team=team, priority=own and 1 or 4, color=Color3.fromRGB(255,208,109),
       title=own and "RECUPERE SUA BANDEIRA" or "PEGUE A BANDEIRA INIMIGA",
       short=own and "RECUPERE" or "AVANCE",
       seconds=seconds, name="Bandeira "..flagName(team).." no chão · "..seconds.." s",
      })
     end
    end
  end

  if showWorld and target and target:IsA("BasePart") then
   updateMarker(team, target, carrier, description, camera)
  else
   clearMarker(team)
  end
 end

 table.sort(carriers, function(a, b) return a.priority < b.priority end)
 Notice:SetCarriers(carriers)
end)
refreshArena()

task.spawn(function()
 game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("CTFFlagAlert").OnClientEvent:Connect(function(data)
  if player:GetAttribute("CrossgroundsMode") ~= "ctf" or not player:GetAttribute("InMatch") then return end
  Notice:SetEnabled(not player:GetAttribute("AdminFreecam"))
  Notice:Notify(data)
  local cue = AudioPolicy.Flag(data, player.Team and player.Team.Name)
  if cue and Audio:Play(cue) and data.kind == "pickup" and (data.self or cue == "FlagStolen") then
   local base = arena and arena:FindFirstChild(data.team.."Base")
   task.delay(.28, function()
    if base and base.Parent and base:GetAttribute("FlagState") == "carried" and player:GetAttribute("InMatch") then
     Audio:Play(data.self and "FlagCarrying" or "FlagWarning")
    end
   end)
  end
 end)
end)
