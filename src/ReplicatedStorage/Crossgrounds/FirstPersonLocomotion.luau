local Motion = {}
Motion.__index = Motion

local Catalog = require(script.Parent.WeaponCatalog)
local Hold = require(script.Parent.WeaponHold)
local TAU = 2 * math.pi

-- Each profile describes the carry pose at full sprint and the amplitude of one stride.
local compact = {offset = Vector3.new(.08, -.24, .09), angles = Vector3.new(-24, -5, 9), swing = 1.2}
local heavy = {offset = Vector3.new(-.13, -.15, .21), angles = Vector3.new(-11, 7, -7), swing = .65}
local rifle = {offset = Vector3.new(-.18, -.21, .15), angles = Vector3.new(-19, 10, -12), swing = 1}
local pistol = {offset = Vector3.new(.15, -.32, .10), angles = Vector3.new(-31, -8, 12), swing = 1.35}

local shotgun = {offset = Vector3.new(-.21, -.17, .14), angles = Vector3.new(-14, 14, -9), swing = .87}
local marksman = {offset = Vector3.new(-.14, -.16, .17), angles = Vector3.new(-15, 8, -8), swing = .79}
local support = {offset = Vector3.new(-.17, -.19, .22), angles = Vector3.new(-13, 9, -6), swing = .58}
local special = {offset = Vector3.new(-.09, -.18, .14), angles = Vector3.new(-10, 5, -4), swing = .53}
local melee = {offset = Vector3.new(.11, -.19, .06), angles = Vector3.new(-17, -10, 15), swing = 1.14}
local categories = {
	["ASSAULT RIFLES"] = rifle, ["SUBMACHINE GUNS"] = compact,
	["SNIPER RIFLES"] = heavy, ["LIGHT MACHINE GUNS"] = support,
	["MARKSMAN RIFLES"] = marksman, SHOTGUNS = shotgun,
	PISTOLS = pistol, SPECIAL = special, MELEE = melee,
}
local legacy = {SMG = compact, Sniper = heavy, SPAS12 = shotgun, Blaster = special, AutoBlaster = special}

local function profileFor(tool)
	if not tool then return rifle end
	if Hold.IsPistol(tool) then return pistol end
	local id = tool:GetAttribute("VisualWeaponId") or tool:GetAttribute("WeaponId")
	local weapon = id and Catalog.Get(id)
	local category = weapon and weapon.category
	if tool:GetAttribute("WeaponKind") == "Melee" then return melee end
	local base = weapon and weapon.combatId or tool:GetAttribute("WeaponId")
	return categories[category] or legacy[base] or legacy[id] or rifle
end

function Motion.new()
	local self = setmetatable({profile = rifle}, Motion)
	self:Reset()
	return self
end

function Motion:Reset()
	self.phase = 0
	self.run = 0
	self.walk = 0
	self.speed = 0
end

function Motion:SetTool(tool)
	self.profile = profileFor(tool)
	self:Reset()
end

function Motion:Update(dt, velocity, grounded, sprinting, interrupted, sliding)
	dt = math.clamp(dt, 0, .05)
	local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
	local moving = grounded and not sliding and speed > .6
	local runTarget = moving and sprinting and not interrupted
		and math.clamp((speed - .6) / (30 - .6), 0, 1) or 0
	local walkTarget = moving and math.clamp(speed / 16, 0, 1) or 0
	self.run += (runTarget - self.run) * (1 - math.exp(-dt * (interrupted and 23 or 10)))
	self.walk += (walkTarget - self.walk) * (1 - math.exp(-dt * 14))
	self.speed += ((moving and speed or 0) - self.speed) * (1 - math.exp(-dt * 12))

	-- Keep a single phase through walk, sprint and aim. One revolution is two steps.
	self.phase = (self.phase + dt * TAU * math.min(self.speed / 13, 2.1)) % TAU
	local sway = math.sin(self.phase)
	local step = math.cos(self.phase * 2)
	local profile = self.profile
	local run = self.run
	local stride = run * profile.swing
	local offset = profile.offset * run + Vector3.new(sway * .15, step * .055, math.sin(self.phase * 2) * .035) * stride
	local angles = profile.angles * run + Vector3.new(step * 2.1, sway * 2.5, sway * 4) * stride
	return CFrame.new(offset) * CFrame.Angles(math.rad(angles.X), math.rad(angles.Y), math.rad(angles.Z)),
		run, self.phase, self.walk, profile.swing
end

return Motion
