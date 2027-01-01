-- Pure selection policy: safety class first, weighted variety within that class.
local Selector={}
function Selector.Choose(candidates,random)
 local bestTier=math.huge
 for _,c in candidates do
  c.tier=c.nearest>=28 and c.visible==0 and 1 or c.nearest>=18 and c.aimed==0 and 2 or c.nearest>=10 and 3 or 4
  bestTier=math.min(bestTier,c.tier)
 end
 local pool={}local total=0 local leastRisk=math.huge
 for _,c in candidates do if c.tier==bestTier then
  c.risk=math.max(0,28-c.nearest)*3+c.visible*15+c.aimed*25
  leastRisk=math.min(leastRisk,c.risk)
 end end
 for _,c in candidates do if c.tier==bestTier and (bestTier<3 or c.risk<=leastRisk+12)then
  -- Distance saturates early. Lateral and central covered spawns remain competitive.
  local distance=.8+.2*math.clamp(c.nearest/45,0,1)
  c.weight=distance/(1+c.recent*5+c.personal*5+c.death*4+c.visible*.7+c.aimed*2)
  total+=c.weight table.insert(pool,c)
 end end
 if #pool==0 then return nil end
 local roll=(random or math.random)()*total
 for _,c in pool do roll-=c.weight if roll<=0 then return c.cf,c end end
 local c=pool[#pool]return c.cf,c
end
return Selector
