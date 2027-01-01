-- Compatibility facade; humans and bots share the authoritative match ledger.
local Match=require(script.Parent.MatchStats)
local Stats={}
function Stats.Attach(model) return Match.Attach(model,"ctf",model:GetAttribute("CTFTeam")) end
function Stats.Add(model,field) Match.Add(model,field,"ctf") end
function Stats.Remove(model) Match.SetActive(model,"ctf",false) end
function Stats.Reset() Match.Begin("ctf",workspace:GetAttribute("CTFMatchSequence") or 0) end
function Stats.Snapshot() return Match.Bots("ctf") end
return Stats
