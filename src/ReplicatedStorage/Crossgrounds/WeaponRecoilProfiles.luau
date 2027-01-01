-- Weapon-space kick (studs/degrees) and recoverable camera displacement (degrees).
local Profiles={
 m4a1={Pattern="Horizontal",Push=.22,Pitch=2.45,Roll=.56,Spring=215,Damping=28,ReturnDelay=.065,Sustain=.09,CameraRise=.48,CameraSide=.31},
 mp7={Pattern="Horizontal",Push=.14,Pitch=1.65,Roll=.48,Spring=255,Damping=29,ReturnDelay=.05,Sustain=.07,CameraRise=.30,CameraSide=.26},
 oden={Pattern="Punch",Push=.49,Pitch=5.9,Roll=.42,Spring=155,Damping=24,ReturnDelay=.115,Sustain=.16,CameraRise=1.26,CameraSide=.10},
 ram_7={Pattern="Diagonal",Push=.22,Pitch=2.6,Roll=.48,Spring=215,Damping=28,ReturnDelay=.075,Sustain=.1,CameraRise=.49,CameraSide=.22},
 ak_47={Pattern="Diagonal",Push=.30,Pitch=2.75,Roll=.58,Lift=.14,Restart=true,Spring=170,Damping=26,ReturnDelay=.07,Sustain=.10,CameraRise=.79,CameraSide=.29},
 m13={Push=.20,Pitch=2.1,Roll=.25,Spring=230,Damping=30,ReturnDelay=.08,Sustain=.10,CameraRise=.35,CameraSide=.08},
 cr_56_amax={Push=.35,Pitch=8.2,Roll=.8,Spring=190,Damping=26,ReturnDelay=.13,Sustain=.22,CameraRise=1.5,CameraSide=.16},
 fr_5_56={Push=.28,Pitch=3.4,Roll=.35,Spring=155,Damping=25,ReturnDelay=.18,Sustain=.24,CameraRise=.7,CameraSide=.08},
 scar_h={Pattern="Punch",Push=.46,Pitch=4.8,Roll=.48,Spring=130,Damping=23,ReturnDelay=.16,Sustain=.13,CameraRise=1.02,CameraSide=.12},
 ax_50={Push=1.05,Pitch=7,Roll=1.6,Spring=130,Damping=22,ReturnDelay=.16,Sustain=.15,CameraRise=2.2,CameraSide=.25},
 hdr={Push=.75,Pitch=4.5,Roll=.95,Spring=155,Damping=25,ReturnDelay=.14,Sustain=.12,CameraRise=1.4,CameraSide=.16},
 rytec_amr={Push=1.40,Pitch=9.4,Roll=2.1,Spring=120,Damping=21,ReturnDelay=.19,Sustain=.20,CameraRise=3.0,CameraSide=.32},
 barrett_m82={Push=1.40,Pitch=9.2,Roll=2.0,Spring=120,Damping=21,ReturnDelay=.19,Sustain=.20,CameraRise=2.9,CameraSide=.30},
 dragunov={Push=1.05,Pitch=8.6,Roll=1.7,Spring=140,Damping=23,ReturnDelay=.17,Sustain=.22,CameraRise=2.5,CameraSide=.28},
 kar98k={Push=.85,Pitch=5.8,Roll=1.25,Spring=155,Damping=24,ReturnDelay=.14,Sustain=.13,CameraRise=1.8,CameraSide=.20},
}
local API={Profiles=Profiles}
function API.Apply(weapons)
 if weapons.Sniper and weapons.Sniper.VisualRecoil then weapons.Sniper.VisualRecoil.MaxPush=1 end
 for id,profile in Profiles do if weapons[id] then weapons[id].VisualRecoil=table.clone(profile) weapons[id].RecoverableRecoil=true end end
end
return API
