--!nonstrict
--[[
  TimePlayedClass, RenanMSV @2024
  A ModuleScript that plays an animation on a rig.
  The rig is provided by the user through the
  "Rig" object below.
]]

local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")

if not script.Parent or not script.Parent.Parent then return {} end
local SettingsModule = script.Parent.Parent:FindFirstChild("Settings")
local Config = require(SettingsModule)

local function bool(v, d) if typeof(v) == "boolean" then return v end; return d end

local CONST_DEBUG_ENABLED = bool(Config.DO_DEBUG, false)
local CONST_DEBUG_PREFIX = "TopTimePlayed Board:"
local CONST_RIG_STORAGE_NAME = "TopTimePlayedLeaderboard_DancingRigStorage"

local dbg = {
  -- Warns if debug enabled
  warn = function(...) if CONST_DEBUG_ENABLED then warn(CONST_DEBUG_PREFIX, ...) end end,
  -- Prints if debug enabled
  log = function(...) if CONST_DEBUG_ENABLED then print(CONST_DEBUG_PREFIX, ...) end end,
}

local usernameCache = {}

local function getUsernameAsync(userid: number)
  if usernameCache[userid] then -- already cached, return
    return usernameCache[userid]
  end
  local success, resultOrError = pcall(function ()
    return Players:GetNameFromUserIdAsync(userid)
  end)
  if not success then
    dbg.warn(("Error retrieving username of userid %d. Cause: %s"):format(userid, resultOrError))
    return "Name not found"
  else
    usernameCache[userid] = resultOrError
    return resultOrError
  end
end

local PlayAnimationInRig = {}

PlayAnimationInRig.currentId = -1
PlayAnimationInRig.animation = script.Parent:FindFirstChild("AnimationToPlay")
PlayAnimationInRig.tag = script.Parent:FindFirstChild("FirstPlaceTag")
PlayAnimationInRig.pedestal = script.Parent:FindFirstChild("Pedestal")
PlayAnimationInRig.rig = script.Parent:FindFirstChild("Rig")
PlayAnimationInRig.rigCopy = PlayAnimationInRig.rig:Clone()
PlayAnimationInRig.rigCopyStorage = ServerStorage:FindFirstChild(CONST_RIG_STORAGE_NAME)
if not PlayAnimationInRig.rigCopyStorage then
  PlayAnimationInRig.rigCopyStorage = Instance.new("Folder")
  PlayAnimationInRig.rigCopyStorage.Name = CONST_RIG_STORAGE_NAME
  PlayAnimationInRig.rigCopyStorage.Parent = ServerStorage
end
PlayAnimationInRig.rigCopy.Parent = PlayAnimationInRig.rigCopyStorage
PlayAnimationInRig.animationTrack = nil :: AnimationTrack?


function PlayAnimationInRig.StopAnimationTrack()
  if PlayAnimationInRig.animationTrack then
    PlayAnimationInRig.animationTrack:Stop()
    PlayAnimationInRig.animationTrack = nil
  end
end


function PlayAnimationInRig.AnimateRig()
  PlayAnimationInRig.StopAnimationTrack()
  PlayAnimationInRig.humanoid = PlayAnimationInRig.rig.Humanoid
  PlayAnimationInRig.rigAnimator = PlayAnimationInRig.humanoid.Animator
  PlayAnimationInRig.animationTrack = PlayAnimationInRig.rigAnimator:LoadAnimation(PlayAnimationInRig.animation)
  if PlayAnimationInRig.animationTrack then
    PlayAnimationInRig.animationTrack.Looped = true
    PlayAnimationInRig.animationTrack:Play()
  end
end


function PlayAnimationInRig.SetRigHumanoidDescription(userId: number, tryAdjustAvatar: boolean)
  if PlayAnimationInRig.currentId == userId then
    dbg.log("First place player did not change since last check. Will skip loading the avatar")
    return
  end
  PlayAnimationInRig.currentId = userId
  PlayAnimationInRig.StopAnimationTrack()
  PlayAnimationInRig.rig:Destroy()
  PlayAnimationInRig.rig = PlayAnimationInRig.rigCopy:Clone()
  PlayAnimationInRig.rig.Parent = script.Parent
  local rig = PlayAnimationInRig.rig
  if tryAdjustAvatar then PlayAnimationInRig.FitCharacterToPedestal() end
  PlayAnimationInRig.AnimateRig()
  task.spawn(function ()
    local tries = 0
    local maxTries = 3
    local retryCooldown = 5
    local skip = false
    local username
    repeat
      tries += 1
      local success, err = pcall(function ()
        local humanoidDescription = Players:GetHumanoidDescriptionFromUserId(userId)
        if rig ~= PlayAnimationInRig.rig then return end
        local humanoid: Humanoid = rig.Humanoid
        humanoid:ApplyDescriptionResetAsync(humanoidDescription)
        username = getUsernameAsync(userId)
      end)
      if rig ~= PlayAnimationInRig.rig then return end
      if not success then
        dbg.warn(("Failed to get humanoid description/username of userid %d. Cause: %s"):format(userId, err))
        task.wait(retryCooldown)
        continue
      end
      skip = true
      local tagClone = PlayAnimationInRig.tag:Clone()
      tagClone.Enabled = true
      tagClone.Parent = PlayAnimationInRig.rig.Head
      PlayAnimationInRig.humanoid.DisplayName = username
      if tryAdjustAvatar then
        PlayAnimationInRig.FitCharacterToPedestal()
      end
    until tries >= maxTries or skip == true
  end)
end


function PlayAnimationInRig.FitCharacterToPedestal()
  local rig = PlayAnimationInRig.rig
  local root = rig:FindFirstChild("HumanoidRootPart")
  local human = rig:FindFirstChildOfClass("Humanoid")
  if not root or not human or not PlayAnimationInRig.pedestal then return end
  -- Use the standing height, independent of the current dance pose.
  local height = root.Size.Y / 2 + human.HipHeight
  local leg = rig:FindFirstChild("Left Leg")
  if leg then height += leg.Size.Y end
  local stand = PlayAnimationInRig.pedestal:GetPivot()
  rig:PivotTo(stand * CFrame.new(0, height, 0) * root.CFrame:ToObjectSpace(rig:GetPivot()))
end

return PlayAnimationInRig
