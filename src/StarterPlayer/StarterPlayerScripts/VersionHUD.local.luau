-- Tiny corner version label plus a soft-shutdown notice during experience updates.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local gui = player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui", 10)
if not gui then return end

local Root = game.ReplicatedStorage.Crossgrounds
local version = require(Root.VersionInfo).String()

local screen = Instance.new("ScreenGui")
screen.Name = "VersionHUD"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = true
screen.DisplayOrder = 5
screen.Parent = gui

local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(1, 1)
label.Position = UDim2.new(1, -6, 1, -4)
label.Size = UDim2.fromOffset(96, 14)
label.BackgroundTransparency = 1
label.Font = Enum.Font.Code
label.TextSize = 12
label.TextXAlignment = Enum.TextXAlignment.Right
label.TextColor3 = Color3.new(1, 1, 1)
label.TextTransparency = 0.55
label.Text = version
label.Parent = screen

local function refreshVersion()
	label.Text = Root:GetAttribute("CrossgroundsVersion") or version
end
refreshVersion()
Root:GetAttributeChangedSignal("CrossgroundsVersion"):Connect(refreshVersion)

local notice = Instance.new("TextLabel")
notice.AnchorPoint = Vector2.new(0.5, 1)
notice.Position = UDim2.new(0.5, 0, 1, -28)
notice.Size = UDim2.fromOffset(440, 30)
notice.BackgroundColor3 = Color3.new(0, 0, 0)
notice.BackgroundTransparency = 0.45
notice.Font = Enum.Font.GothamMedium
notice.TextSize = 14
notice.TextColor3 = Color3.new(1, 1, 1)
notice.Visible = false
notice.Parent = screen

local function refreshNotice()
	local message = Root:GetAttribute("CrossgroundsServerUpdate")
	notice.Visible = message ~= nil
	notice.Text = message or ""
end
refreshNotice()
Root:GetAttributeChangedSignal("CrossgroundsServerUpdate"):Connect(refreshNotice)