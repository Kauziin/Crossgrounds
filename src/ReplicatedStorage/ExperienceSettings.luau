local Settings={}
Settings.Order={"AutoSprint","ReducedMenuMotion","FieldOfView","AimSensitivity","LookSensitivity","LeftStickDeadzone","RightStickDeadzone","StickCurve","StickCurveStrength","AimAssist","AimAssistStrength","AimAssistSlowdown","AimAssistTracking","AimAssistCentering","MenuVolume","MenuSFXVolume","Shoulder","FirstPerson","ShiftLock","DamageFlash","CameraMotion"}
Settings.Rules={
 AutoSprint={Label="Corrida automática no toque",Default=false},
 ReducedMenuMotion={Label="Reduzir movimento dos menus",Default=false},
 FieldOfView={Label="Campo de visão (FOV)",Default=70,Min=60,Max=110,Step=1},
 AimSensitivity={Label="Sensibilidade ao mirar",Default=.55,Min=.1,Max=1.5,Step=.05},
 LookSensitivity={Label="Sensibilidade da câmera",Default=1,Min=.2,Max=4,Step=.1},
 LeftStickDeadzone={Label="Zona morta esquerda (%)",Default=.05,Min=0,Max=.4,Step=.01,Percent=true},
 RightStickDeadzone={Label="Zona morta direita (%)",Default=.10,Min=0,Max=.4,Step=.01,Percent=true},
 StickCurve={Label="Resposta do analógico direito",Default=1,Choices={-1,1},Labels={[-1]="LINEAR",[1]="DINÂMICA (CURVA S)"}},
 StickCurveStrength={Label="Intensidade da curva S (%)",Default=.65,Min=0,Max=1,Step=.05,Percent=true},
 AimAssist={Label="Assistência de mira (controle/toque)",Default=true},
 AimAssistStrength={Label="Intensidade da assistência (%)",Default=.45,Min=0,Max=1,Step=.05,Percent=true},
 AimAssistSlowdown={Label="Desaceleração perto do alvo (%)",Default=1,Min=0,Max=1,Step=.05,Percent=true},
 AimAssistTracking={Label="Acompanhamento do movimento (%)",Default=1,Min=0,Max=1,Step=.05,Percent=true},
 AimAssistCentering={Label="Atração suave ao alvo (%)",Default=.65,Min=0,Max=1,Step=.05,Percent=true},
 MenuVolume={Label="Volume da música",Default=.22,Min=0,Max=.7,Step=.01},
 MenuSFXVolume={Label="Sons de navegação",Default=.18,Min=0,Max=.7,Step=.01},
 Shoulder={Label="Ombro",Default=1,Choices={-1,1},Labels={[-1]="ESQUERDO",[1]="DIREITO"}},
 FirstPerson={Label="Perspectiva inicial",Default=false,Labels={[false]="TERCEIRA PESSOA",[true]="PRIMEIRA PESSOA"}},
 ShiftLock={Label="Shift Lock padrão",Default=true},
 CameraMotion={Label="Oscilação da câmera",Default=.35,Min=0,Max=1,Step=.05},
 DamageFlash={Label="Intensidade do dano na tela",Default=.55,Min=.1,Max=.8,Step=.05},
}
Settings.Version=2
local extra={
 SniperSmokeEnabled={Label="Rastro de fumaça das snipers",Default=true,Category="Graphics"},
 SniperSmokeDuration={Label="Duração da fumaça da sniper (s)",Default=1.2,Min=.2,Max=3,Step=.1,Category="Graphics"},
 SniperSmokeWidth={Label="Espessura da fumaça da sniper",Default=.16,Min=.06,Max=.4,Step=.02,Category="Graphics"},
 HitmarkerVolume={Label="Volume do hitmarker",Default=.85,Min=0,Max=1,Step=.05,Percent=true,Category="Audio"},
 KillFeedbackVolume={Label="Volume de confirmação de eliminação",Default=.5,Min=0,Max=1,Step=.05,Percent=true,Category="Audio"},
 GraphicsQuality={Label="Qualidade gráfica",Default=2,Choices={1,2,3,4},Labels={[1]="BAIXO",[2]="MÉDIO",[3]="ALTO",[4]="ULTRA"},Category="Graphics"},
 MatchMusicEnabled={Label="Música durante partidas",Default=true,Category="Audio"},
 SimpleAnimations={Label="Animações simples",Default=false,Category="Accessibility"},
 WeaponAnimationIntensity={Label="Movimento das armas",Default=1,Min=0,Max=1,Step=.05,Percent=true,Category="Accessibility"},
 FOVTransitionSpeed={Label="Velocidade do FOV",Default=1,Min=.15,Max=1,Step=.05,Percent=true,Category="Accessibility"},
 WeaponFOVScale={Label="FOV das armas",Default=1,Choices={.75,1,1.25},Labels={[.75]="MENOS INTENSO",[1]="NORMAL",[1.25]="MAIS INTENSO"},Category="Camera"},
 GameSFXVolume={Label="Sons da partida",Default=.5,Min=0,Max=1,Step=.05,Percent=true,Category="Audio"},
 BeastProximityVolume={Label="Proximidade da Besta",Default=.35,Min=0,Max=1,Step=.05,Percent=true,Category="Audio"},
 MenuScale={Label="Escala do menu",Default=1,Min=.8,Max=1.3,Step=.05,Percent=true,Category="Interface"},
 InterfaceStyle={Label='Estilo da interface',Default=0,Choices={0,1},Labels={[0]='CLÁSSICA',[1]='NEO'},Category='Interface'},
 HUDScale={Label="Escala da HUD",Default=1,Min=.8,Max=1.3,Step=.05,Percent=true,Category="Interface",ModeOverride=true},
 FontScale={Label="Tamanho adicional do texto",Default=1,Min=.9,Max=1.35,Step=.05,Percent=true,Category="Accessibility"},
 AccentHue={Label="Matiz",Default=180,Min=0,Max=359,Step=1,Category="Themes"},
 AccentSaturation={Label="Saturação",Default=.84,Min=0,Max=1,Step=.01,Percent=true,Category="Themes"},
 AccentValue={Label="Brilho",Default=1,Min=0,Max=1,Step=.01,Percent=true,Category="Themes"},
 HighContrast={Label="Alto contraste",Default=false,Category="Accessibility"},
 EliminationNoticePosition={Label="Posição do aviso de eliminações e XP",Default=0,Choices={0,1},Labels={[0]="INFERIOR",[1]="À ESQUERDA DA MIRA"},Category="Interface",ModeOverride=true},
 KillFeedVisible={Label="Mostrar killfeed",Default=true,Category="Interface",ModeOverride=true},
 ReticleStyle={Label="Estilo do retículo",Default=1,Choices={1,2,3,4,5},Labels={"CRUZ","ANEL","CRUZ E ANEL","TÁTICO","DIAGONAL"},Category="Reticle",ModeOverride=true},
 ReticleColor={Label="Cor do retículo",Default=1,Choices={1,2,3,4,5,6},Labels={[1]="BRANCO",[2]="VERDE",[3]="CIANO",[4]="AMARELO",[5]="ROSA",[6]="VERMELHO"},Category="Reticle",ModeOverride=true},
 ReticleSize={Label="Comprimento do retículo",Default=4,Min=2,Max=16,Step=1,Category="Reticle",ModeOverride=true},
 ReticleThickness={Label="Espessura do retículo",Default=1,Min=1,Max=4,Step=1,Category="Reticle",ModeOverride=true},
 ReticleGap={Label="Abertura fixa do retículo",Default=7,Min=2,Max=20,Step=1,Category="Reticle",ModeOverride=true},
 ReticleDot={Label="Ponto central",Default=true,Category="Reticle",ModeOverride=true},
 ReticleOutline={Label="Contorno do retículo",Default=true,Category="Reticle",ModeOverride=true},
 ReticleOpacity={Label="Opacidade do retículo",Default=1,Min=.2,Max=1,Step=.05,Percent=true,Category="Reticle",ModeOverride=true},
 ReticleDynamic={Label="Abertura pela dispersão da arma",Default=true,Category="Reticle",ModeOverride=true},
}
local themeChoices={0} local themeLabels={[0]='PERSONALIZADO'}
for i,preset in require(script.Parent.Crossgrounds.ThemeCatalog).Presets do table.insert(themeChoices,i) themeLabels[i]=preset.Name end
extra.ThemePreset={Label='Tema da interface',Default=1,Choices=themeChoices,Labels=themeLabels,Category='Themes'}
for key,rule in extra do Settings.Rules[key]=rule table.insert(Settings.Order,key) end
Settings.Rules.CameraMotion.ModeOverride=true Settings.Rules.DamageFlash.ModeOverride=true
local Layout=require(script.Parent.Crossgrounds.MobileLayout)
for key,rule in {
 MobileMenuScale={Label='Escala dos menus no celular',Default=.6,Min=.35,Max=1,Step=.05,Percent=true},
 TouchSafeX={Label='Zona segura horizontal',Default=0,Min=0,Max=.2,Step=.01,Percent=true},
 TouchSafeY={Label='Zona segura vertical',Default=0,Min=0,Max=.2,Step=.01,Percent=true},
} do rule.Category='Touch' rule.PreferenceDevice='Touch' Settings.Rules[key]=rule table.insert(Settings.Order,key) end
for action,data in Layout.Buttons do
 if data.Optional then Settings.Rules[Layout.Key(action,'Visible')]={Label='Mostrar '..data.Label:lower(),Default=true,MobileLayout=true} end
 for _,field in {"X","Y","Size","Opacity"} do
  local limits=field=="Size" and {40,112} or field=="Opacity" and {.15,1} or {0,1}
  Settings.Rules[Layout.Key(action,field)]={Default=data[field],MobileLayout=true,Min=limits[1],Max=limits[2],Step=field=="Size" and 1 or field=="Opacity" and .01 or .0001}
 end
end
Settings.Groups={
 {Label="CÂMERA E VISUAL",Keys={"FieldOfView","CameraMotion","DamageFlash","FirstPerson","Shoulder","ShiftLock"}},
 {Label="MIRA E SENSIBILIDADE",Keys={"LookSensitivity","AimSensitivity","AimAssist","AimAssistStrength"}},
 {Label="CONTROLE · ANALÓGICOS",Keys={"LeftStickDeadzone","RightStickDeadzone","StickCurve","StickCurveStrength"}},
 {Label="ÁUDIO",Keys={"MenuVolume","MenuSFXVolume"}},
}
local Controls=require(script.Parent.ControlDefinitions)
for action,data in pairs(Controls.Actions) do
 for _,device in {"Gamepad","Keyboard"} do Settings.Rules[Controls:Attribute(action,device)]={Default=data[device],Device=device,Action=action}
  if action~="Menu" and action~="MenuPrevious" and action~="MenuNext" then
   Settings.Rules[Controls:GestureKey(action,device)]={Default="default",Category="Bindings",Gesture=action,PreferenceDevice=device}
  end
 end
end
local categories={Gameplay={"AutoSprint"},Camera={"FieldOfView","WeaponFOVScale","FirstPerson","ShiftLock","Shoulder","CameraMotion"},Aim={"LookSensitivity","AimSensitivity","AimAssist","AimAssistStrength","AimAssistSlowdown","AimAssistTracking","AimAssistCentering"},Analog={"LeftStickDeadzone","RightStickDeadzone","StickCurve","StickCurveStrength"},Audio={"MenuVolume","MatchMusicEnabled","MenuSFXVolume","GameSFXVolume","BeastProximityVolume"},Accessibility={"FontScale","HighContrast","ReducedMenuMotion","SimpleAnimations","WeaponAnimationIntensity","FOVTransitionSpeed","DamageFlash"},Interface={"InterfaceStyle","MenuScale","HUDScale","KillFeedVisible","EliminationNoticePosition"}}
categories.Reticle={"ReticleStyle","ReticleDynamic","ReticleColor","ReticleSize","ReticleThickness","ReticleGap","ReticleDot","ReticleOutline","ReticleOpacity"}
categories.Graphics={"GraphicsQuality","SniperSmokeEnabled","SniperSmokeDuration","SniperSmokeWidth"}
table.insert(categories.Audio,"HitmarkerVolume") table.insert(categories.Audio,"KillFeedbackVolume")
categories.Themes={"ThemePreset","AccentHue","AccentSaturation","AccentValue"}
Settings.Categories=categories
Settings.Groups={}
for _,entry in {{"Gameplay","GERAL"},{"Camera","CÂMERA"},{"Aim","MIRA"},{"Reticle","RETÍCULO"},{"Analog","ANALÓGICOS"},{"Interface","INTERFACE"},{"Audio","ÁUDIO"},{"Graphics","GRÁFICOS"},{"Accessibility","ACESSIBILIDADE"}} do table.insert(Settings.Groups,{Label=entry[2],Keys=categories[entry[1]]}) end
for category,keys in categories do for _,key in keys do Settings.Rules[key].Category=category end end
for key,rule in Settings.Rules do
 rule.Id=key rule.Category=rule.Category or (rule.MobileLayout and "Touch" or rule.Device and "Bindings" or "Gameplay")
 rule.PreferenceDevice=rule.PreferenceDevice or rule.Device or rule.MobileLayout and "Touch" or table.find(categories.Analog,key) and "Gamepad" or key=="AutoSprint" and "Touch" or nil
 rule.Scope=rule.PreferenceDevice and "Device" or rule.ModeOverride and "Global+Mode" or "Global"
 rule.Type=rule.Gesture and "gesture" or rule.Device and "binding" or rule.Choices and "choice" or typeof(rule.Default)=="boolean" and "boolean" or "number"
 rule.Modes=rule.ModeOverride and {"ctf","arena"} or nil rule.Local=true rule.Experimental=false
 rule.Persistent=true rule.Apply="Setting"..key
end
function Settings:Allows(key,scope)
 local rule=self.Rules[key] if not rule then return false end
 if rule.PreferenceDevice then return scope=="Device:"..rule.PreferenceDevice end
 return scope=="Global" or rule.ModeOverride and (scope=="Mode:ctf" or scope=="Mode:arena") or false
end
function Settings:PreferenceAttribute(key,scope)
 return "Preference"..scope:gsub(":","")..key
end
function Settings:Sanitize(key,value)
 local rule=self.Rules[key] if not rule then return end
 if rule.Gesture then return Controls:ValidGesture(rule.Gesture,rule.PreferenceDevice,value) and value or nil end
 if rule.Device then return Controls:IsAllowed(rule.Device,value,rule.Action) and value or nil end
 if typeof(rule.Default)=="boolean" then if typeof(value)=="boolean" then return value end return end
 if typeof(value)~="number" or value~=value or math.abs(value)==math.huge then return end
 if rule.Choices then return table.find(rule.Choices,value) and value or nil end
 return math.clamp(math.round((value-rule.Min)/rule.Step)*rule.Step+rule.Min,rule.Min,rule.Max)
end
function Settings:Format(key,value)
 local r=self.Rules[key] if r.Gesture then return tostring(value) end if r.Labels then return r.Labels[value] or tostring(value) end
 if typeof(value)=="boolean" then return value and "LIGADO" or "DESLIGADO" end
 if r.Percent or key=="MenuVolume" or key=="DamageFlash" or key=="CameraMotion" then return string.format("%d%%",value*100) end
 if key=="FieldOfView" then return string.format("%d°",value) end
 return string.format("%.2f",value)
end
return Settings
