-- Imported sample IDs originate in ServerStorage.ImportedArsenalOriginals.
-- Availability/permissions and listening must be checked in the published universe.
local Library={}
-- Samples curated in ServerStorage.Development.Assets.AudioSources.
local rifle,ak,lapua,heavy=8169240213,5910000043,3074350504,5700090398
local nine,fortyFive,twelve=87534588983395,3096150128,127720368177687
local fire={
 Rifle=rifle,m4a1=rifle,kilo_141=rifle,m13=rifle,grau_5_56=rifle,ram_7=rifle,fr_5_56=rifle,
 ak_47=ak,cr_56_amax=ak,an_94=ak,scar_h=136984740307266,fal=136984740307266,
 SMG=nine,p90=nine,mp5=nine,mp7=nine,uzi=nine,aug=nine,iso=nine,pp_19_bizon=nine,
 striker_45=fortyFive,fennec=fortyFive,
 Sniper=lapua,ax_50=heavy,hdr=lapua,rytec_amr=heavy,barrett_m82=heavy,dragunov=103104730555203,
 kar98k=159409422,spr_208=82111105348711,
 ["725"]=twelve,model_680=twelve,r9_0=twelve,origin_12=twelve,jak_12=twelve,Shotgun725=twelve,SPAS12=twelve,
 m1911=1136243671,x16=1136243671,m19=1136243671,renetti=1136243671,sykov=1136243671,
 desert_eagle=82286818216627,ArenaPistol=115486270266848,
}
local suppressed={}
for id,sample in fire do
 if sample==rifle then suppressed[id]=78894015238536
 elseif sample==nine or sample==1136243671 then suppressed[id]=130946834720896
 elseif sample==fortyFive then suppressed[id]=84869968716924
 elseif sample==twelve then suppressed[id]=99831976291946
 elseif id=="spr_208" then suppressed[id]=94291108433840 end
end
function Library.Fire(id,isSuppressed)
 local sample=isSuppressed and suppressed[id] or not isSuppressed and fire[id]
 return sample and "rbxassetid://"..sample or nil
end
Library.Empty="rbxassetid://136205387185309"
Library.Banks={
 mp7={MagOut=2111370397,MagIn=2111371028,Seat=484110242,BoltBack=1081972959,BoltForward=1081973132},
 mp5={MagOut=292201848,MagIn=293309896,Seat=321719832},
 pkm={MagOut=620783923,MagIn=620784044,Seat=627851977,BoltBack=393678915,BoltForward=393678926,LidUp=873154055,LidDown=873154203},
 awp={MagOut=1352731010,MagIn=1352730873,Seat=537744814,BoltBack=1352729449,BoltForward=1352729982},
 fn_fal={MagOut=877467882,MagIn=898393418,Seat=321719832,BoltBack=1544313552,BoltForward=1313112558},
}
Library.Profiles={mp7="mp7",mp5="mp5",pkm="pkm",fn_fal="fn_fal",awp="awp",ax_50="awp"}
Library.Provisional={ax_50=true} -- Shared bolt-action bank, not an original AX-50 recording.
local shotgunReload={
 model_680={{at=.34,name="Insert",id=139827026287805},{at=.86,name="Pump",id=113837896417526}},
 SPAS12={{at=.34,name="Insert",id=139827026287805},{at=.86,name="Pump",id=113837896417526}},
 origin_12={{at=.49,name="Magazine",id=8190500163}},
}
function Library.Events(id,empty)
 if shotgunReload[id] then return shotgunReload[id] end
 local bank=Library.Banks[Library.Profiles[id]] if not bank then return {} end
 local times={{.05,"LidUp"},{.12,"MagOut"},{.62,"MagIn"},{.72,"Seat"},{.76,"LidDown"}}
 if empty then table.insert(times,{.80,"BoltBack"}) table.insert(times,{.90,"BoltForward"}) end
 local result={} for _,event in times do if bank[event[2]] then table.insert(result,{at=event[1],name=event[2],id=bank[event[2]]}) end end
 return result
end
-- Never replay old events when a weapon enters hearing range midway through reload.
function Library.Crossed(events,previous,current)
 local result={} for _,event in events do if event.at>previous and event.at<=current then table.insert(result,event) end end return result
end
return Library
