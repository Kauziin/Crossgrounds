-- Authoritative match-only records. Never stored in the career or used to grant XP.
local Stats={}
local Players=game:GetService("Players")
local rounds={}
local hits=setmetatable({},{__mode="k"})
local resolved=setmetatable({},{__mode="k"})
local fields={"Kills","Assists","Deaths","Captures","Returns","Damage","Objectives","Escapes","Rescues"}
local function identity(actor)
 if not actor then return end
 if actor:IsA("Player") then return actor.UserId,actor end
 local player=Players:GetPlayerFromCharacter(actor)
 if player then return player.UserId,player end
 if actor:GetAttribute("CTFBot") then
  local team,slot=actor:GetAttribute("CTFTeam"),actor:GetAttribute("CTFSlot")
  if (team=="Blue" or team=="Red") and typeof(slot)=="number" then return -(team=="Blue" and 100 or 200)-slot,nil end
 end
end
local function publish(record)
 local actor=record.actor
 if not actor or not actor.Parent then return end
 for _,field in fields do actor:SetAttribute("Match"..field,record[field]) end
 if actor:IsA("Model") then
  for _,field in {"Kills","Deaths","Captures","Assists"} do actor:SetAttribute("CTF"..field,record[field]) end
 end
end
function Stats.Begin(mode,sequence)
 rounds[mode]={sequence=sequence,records={}}
end
function Stats.Attach(actor,mode,team)
 local id,player=identity(actor) if not id then return end
 local round=rounds[mode]
 if not round then Stats.Begin(mode,0) round=rounds[mode] end
 local record=round.records[id]
 if not record then
  record={id=id,mode=mode,active=true}
  for _,field in fields do record[field]=0 end
  round.records[id]=record
 end
 record.actor=player or actor record.model=player and player.Character or actor
 record.team=team or (player and player.Team and player.Team.Name) or actor:GetAttribute("CTFTeam")
 record.name=player and player.DisplayName or ((actor:GetAttribute("BotUsername") or actor:GetAttribute("BotAlias") or actor.Name).." (AI)")
 record.avatarUserId=player and player.UserId or actor:GetAttribute("AvatarUserId") or 0
 record.isBot=player==nil record.active=true
 publish(record)
 return record
end
function Stats.Get(actor,mode)
 local id=identity(actor) local round=rounds[mode]
 return id and round and round.records[id]
end
function Stats.SetActive(actor,mode,value)
 local record=Stats.Get(actor,mode)
 if record then record.active=value end
end
function Stats.Add(actor,field,mode,amount)
 if not table.find(fields,field) then return end
 local record=Stats.Get(actor,mode) or Stats.Attach(actor,mode)
 if not record then return end
 record[field]+=math.max(0,amount or 1) publish(record)
end
function Stats.RecordHit(attacker,humanoid,amount,mode)
 local record=Stats.Get(attacker,mode) or Stats.Attach(attacker,mode)
 if not record or amount<=0 or humanoid.Health<=0 then return end
 local victim=Stats.Get(humanoid.Parent,mode) or Stats.Attach(humanoid.Parent,mode)
 if not victim or victim.id==record.id or (mode=="ctf" and record.team==victim.team) then return end
 local ledger=hits[humanoid]
 if not ledger or ledger.round~=rounds[mode] then ledger={round=rounds[mode],contributors={}} hits[humanoid]=ledger end
 ledger.last=record.id ledger.at=os.clock()
 ledger.contributors[record.id]={at=ledger.at,actor=record.actor}
 Stats.Add(attacker,"Damage",mode,amount)
end
function Stats.ResolveDeath(model,humanoid,mode,killer)
 if not humanoid or humanoid.Health>0 or resolved[humanoid] then return false end
 resolved[humanoid]=true
 local victim=Stats.Get(model,mode) or Stats.Attach(model,mode)
 if not victim then return false end
 Stats.Add(model,"Deaths",mode)
 local round=rounds[mode] local ledger=hits[humanoid]
 local killerId=killer and identity(killer) or ledger and ledger.last
 local credit=ledger and ledger.contributors[killerId]
 local attacker=credit and credit.actor
 local record=killerId and round.records[killerId]
 if ledger and ledger.round==round and record and record.id~=victim.id and credit and os.clock()-credit.at<=10 and (mode~="ctf" or record.team~=victim.team) then
  Stats.Add(attacker,"Kills",mode)
  for id,contribution in ledger.contributors do
   local helper=round.records[id]
   if id~=killerId and id~=victim.id and helper and helper.active and os.clock()-contribution.at<=10 and (mode~="ctf" or helper.team==record.team) then
    Stats.Add(contribution.actor,"Assists",mode)
   end
  end
 end
 hits[humanoid]=nil
 return true
end
function Stats.Row(actor,mode,team)
 local record=Stats.Attach(actor,mode,team) if not record then return end
 return {userId=record.id,avatarUserId=record.avatarUserId,isBot=record.isBot,name=record.name,team=record.team,
  kills=record.Kills,assists=record.Assists,deaths=record.Deaths,captures=record.Captures,returns=record.Returns,
  damage=math.floor(record.Damage+.5),objectives=record.Objectives,escapes=record.Escapes,rescues=record.Rescues,
  score=mode=="ctf" and record.Captures or mode=="get_out" and record.Objectives or record.Kills}
end
function Stats.Bots(mode)
 local rows={} local round=rounds[mode]
 if round then for _,record in round.records do
  if record.isBot and record.active and record.actor and record.actor.Parent then
   local row=Stats.Row(record.actor,mode,record.team) if row then table.insert(rows,row) end
  end
 end end
 return rows
end
return Stats
