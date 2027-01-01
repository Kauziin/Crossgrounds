-- Crossgrounds adapter for the TimePlayedClass board by RenanMSV.
-- ProgressionService owns play time. This display only consumes ranking snapshots.
local http = game:GetService("HttpService")
local storage = game:GetService("ServerStorage")
local board = script.Parent
local config = require(board.Settings)
local block = board.ScoreBlock
local front = block.Leaderboard
local timer = board.UpdateBoardTimer.Timer.TextLabel
local avatar = board:FindFirstChild("First Place Avatar")
local lastWinner

block.NoAPIServices.Enabled = false
block.WaitingSync.Enabled = false
block.Credits.Enabled = true
block.NoDataFound.Warning.Visible = true
block.NoDataFound.Warning.Text = "Carregando tempo jogado…"
block.NoDataFound.Enabled = true
front.Enabled = false

local back = front:Clone()
back.Name = "_backside"
back.Face = Enum.NormalId.Back
back.Parent = block

local function formatTime(seconds)
 if seconds < 60 then return string.format("%ds", seconds) end
 return string.format("%02dd : %02dh : %02dm", math.floor(seconds / 86400),
  math.floor(seconds / 3600) % 24, math.floor(seconds / 60) % 60)
end

local function render(rows)
 local top = {}
 for _, row in rows do
  if not config.IGNORED_PLAYERS[row.userId] then
   table.insert(top, row)
   if #top == 10 then break end
  end
 end

 for _, gui in {front, back} do
  for i = 1, 10 do
   local row = top[i]
   local name = gui.Names["Name" .. i]
   local score = gui.Score["Score" .. i]
   local photo = gui.Photos["Photo" .. i]
   name.Visible = row ~= nil
   score.Visible = row ~= nil
   photo.Visible = row ~= nil and row.userId > 0
   if row then
    name.Text = row.name
    score.Text = formatTime(row.value)
    photo.Image = "rbxthumb://type=AvatarHeadShot&id=" .. row.userId .. "&w=150&h=150"
   end
  end
  gui.Enabled = #top > 0
 end
 block.NoDataFound.Enabled = #top == 0
 block.NoDataFound.Warning.Text = "Ainda não há tempo registrado."

 local winner = top[1] and top[1].userId
 if winner and winner > 0 and winner ~= lastWinner and avatar and config.SHOW_1ST_PLACE_AVATAR then
  lastWinner = winner
  task.spawn(function()
   require(avatar.PlayAnimationInRig).SetRigHumanoidDescription(winner, config.TRY_ADJUST_AVATAR)
  end)
 end
end

local function update()
 local encoded = storage:GetAttribute("PlaytimeSnapshot")
 if not encoded then return end
 local data = http:JSONDecode(encoded)
 if data.rows then
  render(data.rows)
 elseif data.status == "error" then
  block.NoDataFound.Warning.Text = "Ranking indisponível. Tentando novamente…"
 end
end

storage:GetAttributeChangedSignal("PlaytimeSnapshot"):Connect(update)
update()
while board:IsDescendantOf(workspace) do
 local nextUpdate = storage:GetAttribute("PlaytimeNextUpdate")
 if nextUpdate then
  local seconds = math.max(0, math.ceil(nextUpdate - workspace:GetServerTimeNow()))
  local label = game:GetService("RunService"):IsStudio() and "Sessão do Studio" or "Tempo jogado"
  timer.Text = string.format("%s · Atualiza em %ds", label, seconds)
 else
  timer.Text = "Carregando tempo jogado…"
 end
 task.wait(1)
end
