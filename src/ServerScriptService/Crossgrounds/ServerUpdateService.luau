-- Detects experience updates and migrates players to fresh servers (soft shutdown).
-- New servers announce their PlaceVersion through MessagingService; older servers
-- that see a newer PlaceVersion teleport their players to a reserved server
-- running the updated place, then let the empty server close.
local Service = {}
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Messaging = game:GetService("MessagingService")
local Teleport = game:GetService("TeleportService")
local Root = game.ReplicatedStorage.Crossgrounds
local TOPIC = "CrossgroundsVersionUpdate"
local SHUTDOWN_DELAY = 8

local function announce()
	if Run:IsStudio() then return end
	local ok, err = pcall(function()
		Messaging:PublishAsync(TOPIC, { placeVersion = game.PlaceVersion, jobId = game.JobId })
	end)
	if not ok then warn("ServerUpdateService: announce failed: " .. tostring(err)) end
end

local function beginShutdown(newerVersion)
	if Service.shuttingDown then return end
	Service.shuttingDown = true
	Root:SetAttribute("CrossgroundsServerUpdate", "A experiência foi atualizada — movendo para um novo servidor...")
	warn("ServerUpdateService: newer place version detected (" .. tostring(newerVersion) .. "); beginning soft shutdown.")
	task.spawn(function()
		local reserved, code = pcall(function() return Teleport:ReserveServer(game.PlaceId) end)
		task.wait(SHUTDOWN_DELAY)
		while true do
			local list = Players:GetPlayers()
			if #list == 0 then break end
			if reserved then
				local moved = pcall(function()
					local options = Instance.new("TeleportOptions")
					options:SetTeleportData({ softShutdown = true })
					Teleport:TeleportAsync(game.PlaceId, list, code, options)
				end)
				if not moved then break end
			else
				for _, p in list do p:Kick("A experiência foi atualizada. Entre novamente para jogar na nova versão.") end
				break
			end
			task.wait(3)
		end
	end)
end

function Service:Start()
	if self.started then return end self.started = true
	local info = require(Root.VersionInfo)
	Root:SetAttribute("CrossgroundsVersion", info.String())
	if Run:IsStudio() then return end
	announce()
	local ok = pcall(function()
		Messaging:SubscribeAsync(TOPIC, function(message)
			local data = message.Data
			if type(data) ~= "table" or data.jobId == game.JobId then return end
			if type(data.placeVersion) == "number" and data.placeVersion > game.PlaceVersion then
				beginShutdown(data.placeVersion)
			end
		end)
	end)
	if not ok then warn("ServerUpdateService: MessagingService unavailable; update detection disabled on this server.") end
end

return Service