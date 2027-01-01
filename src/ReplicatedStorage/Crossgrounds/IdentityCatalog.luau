local C={}
C.rankStyles={classic={name="Clássico",glyph="✧",color={249,201,83}},astral={name="Astral",glyph="✦",color={190,151,255}},solar={name="Solar",glyph="★",color={255,151,86}}}
C.rankStyles.nebula={name="Nebulosa",glyph="◈",color={119,208,245}}
C.rankStyles.ember={name="Brasa",glyph="◇",color={242,135,91}}
C.cards={
 default={name="Primeiros passos",a={12,37,49},b={32,113,126}},
 hunter={name="Na linha de frente",a={43,20,18},b={155,66,38}},
 objective={name="Pelo objetivo",a={14,38,29},b={41,130,83}},
 prestige={name="Novo começo",a={33,24,54},b={112,72,160}},
 mastery={name="Maestria",a={42,32,12},b={185,143,39}},
 legend={name="Lenda",a={42,14,32},b={167,43,110}},
}
C.frames={default={name="Essencial",color={112,166,180}},prestige={name="Prestígio",color={170,126,231}},mastery={name="Maestria",color={249,201,83}},legend={name="Lenda",color={255,115,187}}}
C.emblems={default={name="Recruta",glyph="◆"},prestige={name="Renascido",glyph="✦"},mastery={name="Mestre",glyph="✧"},legend={name="Lenda",glyph="★"}}
C.titles={default={name="Recruta"},hunter={name="Linha de frente"},objective={name="Pelo objetivo"},prestige={name="Renascido"},mastery={name="Mestre"},legend={name="Lenda"}}
C.cards.clan={name="Companheiros",a={18,44,40},b={51,138,110}}
C.frames.clan={name="Companheiros",color={105,224,178}}
C.titles.clan={name="Pilar do clã"}
-- Starter cosmetics are granted to both existing and new profiles.
C.cards.midnight={name="Meia-noite",a={12,16,35},b={63,62,128}}
C.cards.copper={name="Horizonte",a={35,22,20},b={148,88,54}}
C.frames.midnight={name="Orbital",color={151,163,255}}
C.frames.copper={name="Cobre",color={236,165,108}}
C.emblems.midnight={name="Órbita",glyph="◈"}
C.emblems.copper={name="Vanguarda",glyph="◇"}
C.titles.midnight={name="Entre estrelas"}
C.titles.copper={name="Sempre em frente"}
-- Coordinated sets can also be mixed slot by slot.
local collections={
 glacier={name="Geleira",title="Sangue frio",glyph="❄",base={8,26,48},ink={28,112,154},accent={125,229,255},roundness=.02},
 signal={name="Sinal",title="Na frequência",glyph="⌁",base={17,36,29},ink={51,94,57},accent={177,239,115},roundness=.22},
 viper={name="Víbora",title="Ataque relâmpago",glyph="▼",base={45,13,18},ink={153,37,45},accent={255,126,91},roundness=0},
}
for id,set in collections do
 C.cards[id]={name=set.name,a=set.base,b=set.ink,accent=set.accent,pattern=id}
 C.frames[id]={name=set.name,color=set.accent,roundness=set.roundness}
 C.titles[id]={name=set.title}
 C.emblems[id]={name=set.name,glyph=set.glyph,color=set.accent}
 C.rankStyles[id]={name=set.name,glyph=set.glyph,color=set.accent}
end
for id,radius in {default=.12,prestige=0,mastery=.04,legend=.15,clan=0,midnight=.22,copper=.04} do
 C.frames[id].roundness=radius
end
function C.Grant(p)
 for _,category in {"cards","frames","emblems","titles"} do
  for id in collections do p.cosmetics[category][id]=true end
  p.cosmetics[category].midnight=true
  p.cosmetics[category].copper=true
 end
 local function grant(id,all)
  p.cosmetics.cards[id]=true p.cosmetics.titles[id]=true
  if all then p.cosmetics.frames[id]=true p.cosmetics.emblems[id]=true end
 end
 if (p.stats.Kills or 0)>=100 then grant("hunter") end
 if (p.stats.Captures or 0)>=10 then grant("objective") end
 if p.prestige>=1 then grant("prestige",true) end
 if p.phase=="mastery" or p.phase=="legend" then grant("mastery",true) end
 if p.phase=="legend" then grant("legend",true) end
end
return C
