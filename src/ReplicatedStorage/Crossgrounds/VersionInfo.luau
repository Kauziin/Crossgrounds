-- Single source of truth for the Crossgrounds experience version.
-- Convention: MAJOR.MINOR.BUILD
-- - MAJOR and MINOR advance manually at milestones.
-- - BUILD increments by the number of files changed in each modification.
--   Example: a modification touching 3 files bumps 0.4.158 -> 0.4.161.
local VersionInfo = {}
VersionInfo.Major = 0
VersionInfo.Minor = 4
VersionInfo.Build = 354

function VersionInfo.String()
	return VersionInfo.Major .. "." .. VersionInfo.Minor .. "." .. VersionInfo.Build
end

return VersionInfo
