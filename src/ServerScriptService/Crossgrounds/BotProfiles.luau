local Profiles={}
Profiles.Default="Regular"
Profiles.Order={"Recruit","Regular","Hardened","Veteran"}
Profiles.Weights={.4,.3,.2,.1}
Profiles.Difficulties={
 Recruit={Label="Recruta",Reaction={1.5,2.6},Scan=.4,AimRate=65,TurnRate=90,Error=8,Lead=0,Memory=2.5,Accuracy=.25,FireRate=.35,Walk=14},
 Regular={Label="Regular",Reaction={.45,.7},Scan=.25,AimRate=130,TurnRate=150,Error=2.1,Lead=.08,Memory=4,Accuracy=.58,FireRate=.6,Walk=18},
 Hardened={Label="Casca-grossa",Reaction={.2,.32},Scan=.18,AimRate=200,TurnRate=210,Error=.65,Lead=.14,Memory=5,Accuracy=.78,FireRate=.8,Walk=21,Tactical=true},
 Veteran={Label="Veterano",Reaction={.12,.2},Scan=.14,AimRate=280,TurnRate=260,Error=.15,Lead=.2,Memory=6,Accuracy=.9,FireRate=1,Walk=24,Tactical=true,Jump=true},
}
function Profiles.Counts(count)
 local result={}local total=0 local fractions={}
 for i,id in Profiles.Order do local exact=count*Profiles.Weights[i]result[id]=math.floor(exact)total+=result[id]table.insert(fractions,{id=id,value=exact-result[id],order=i})end
 table.sort(fractions,function(a,b)return a.value==b.value and a.order<b.order or a.value>b.value end)
 for i=1,count-total do result[fractions[i].id]+=1 end
 return result
end
function Profiles.Assign(entries)
 local quota=Profiles.Counts(#entries)local pending={}
 for _,entry in entries do local id=entry.model:GetAttribute("BotDifficulty")if quota[id] and quota[id]>0 then quota[id]-=1 else table.insert(pending,entry)end end
 local deck={}for _,id in Profiles.Order do for _=1,quota[id]do table.insert(deck,id)end end
 for i=#deck,2,-1 do local j=math.random(i)deck[i],deck[j]=deck[j],deck[i]end
 for i,entry in pending do entry.model:SetAttribute("BotDifficulty",deck[i])end
end
Profiles.Personalities={
 Aggressive={Engage=.2,Objective=-.05,Risk=.22,Cover=-.1},
 Defensive={Engage=-.08,Objective=.05,Risk=-.12,Cover=.25},
 Flanker={Engage=.08,Objective=.1,Risk=.06,Cover=.05},
 Objective={Engage=-.12,Objective=.28,Risk=-.04,Cover=.1},
 Support={Engage=-.03,Objective=.15,Risk=-.08,Cover=.15},
 Cautious={Engage=-.12,Objective=.02,Risk=-.2,Cover=.3},
}
Profiles.PersonalityOrder={"Aggressive","Defensive","Flanker","Objective","Support","Cautious"}
Profiles.Budget={PathsPerSecond=4,ConcurrentPaths=2,VisionPerSecond=120,DecisionInterval=.4,Tick=1/60}
function Profiles.Resolve(difficulty,personality)
 return Profiles.Difficulties[difficulty] or Profiles.Difficulties[Profiles.Default],Profiles.Personalities[personality] or Profiles.Personalities.Objective
end
return Profiles
