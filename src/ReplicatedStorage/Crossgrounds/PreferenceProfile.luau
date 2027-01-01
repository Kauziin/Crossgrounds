local Definition=require(game.ReplicatedStorage.ExperienceSettings)
local Profile={}
function Profile.New() return {Version=2,ControlBindingVersion=3,Global={},Modes={ctf={},arena={}},Devices={Keyboard={},Gamepad={},Touch={}}} end
function Profile.Container(profile,scope)
 if scope=="Global" then return profile.Global end
 local kind,id=scope:match("^(%w+):(%w+)$")
 if kind=="Mode" then return typeof(profile.Modes)=="table" and profile.Modes[id] elseif kind=="Device" then return typeof(profile.Devices)=="table" and profile.Devices[id] end
end
function Profile.Resolve(profile,key,mode)
 local rule=Definition.Rules[key] if not rule then return end
 local value=profile.Global[key] local source=value~=nil and "Global" or "Default"
 if value==nil then value=rule.Default end
 if rule.ModeOverride and profile.Modes[mode] and profile.Modes[mode][key]~=nil then value=profile.Modes[mode][key] source="Mode:"..mode end
 if rule.PreferenceDevice and profile.Devices[rule.PreferenceDevice][key]~=nil then value=profile.Devices[rule.PreferenceDevice][key] source="Device:"..rule.PreferenceDevice end
 return value,source
end
function Profile.Set(profile,scope,key,value,inherit)
 if not Definition:Allows(key,scope) then return false end
 local container=Profile.Container(profile,scope) if not container then return false end
 if inherit then container[key]=nil return true end
 local clean=Definition:Sanitize(key,value) if clean==nil then return false end
 container[key]=clean return true
end
function Profile.Migrate(saved)
 local profile=Profile.New() if typeof(saved)~="table" then return profile end
 if saved.Version==nil then
  for key,value in saved do local rule=Definition.Rules[key] if rule then Profile.Set(profile,rule.PreferenceDevice and "Device:"..rule.PreferenceDevice or "Global",key,key=='InterfaceStyle' and value==2 and 1 or value) end end
 else
  for _,scope in {"Global","Mode:ctf","Mode:arena","Device:Keyboard","Device:Gamepad","Device:Touch"} do
   local container=Profile.Container(saved,scope)
   if typeof(container)=="table" then local count=0 for key,value in container do count+=1 if count>256 then break end if typeof(key)=="string" then Profile.Set(profile,scope,key,key=='InterfaceStyle' and value==2 and 1 or value) end end end
  end
 end
 -- Preserve legacy accent choices as the nearest free preset.
 local legacy=saved.Version==nil and saved or typeof(saved.Global)=='table' and saved.Global
 if legacy and legacy.ThemePreset==nil and typeof(legacy.AccentHue)=='number' and legacy.AccentHue==legacy.AccentHue and math.abs(legacy.AccentHue)<math.huge then
  Profile.Set(profile,'Global','ThemePreset',require(game.ReplicatedStorage.Crossgrounds.ThemeCatalog).NearestHue(legacy.AccentHue))
 end
 -- One-time recovery from the old collision normalizer. Later custom choices
 -- retain this marker and are preserved, including shared keys.
 if not saved.ControlBindingVersion then Profile.Set(profile,'Device:Gamepad','BindSwitchWeaponGamepad',Definition.Rules.BindSwitchWeaponGamepad.Default) end
 if (tonumber(saved.ControlBindingVersion) or 0)<2 then
  -- Only replace bindings that still match the previous preset.
  local oldDefaults={
   Keyboard={Sprint="LeftControl",ShiftLock="LeftShift",SwitchWeapon="G",Shoulder="Q"},
   Gamepad={Slide="ButtonB",Leave="ButtonB"},
  }
  for device,bindings in oldDefaults do
   local savedKeys=profile.Devices[device]
   for action,old in bindings do
    local key="Bind"..action..device
    if savedKeys[key]==old then savedKeys[key]=nil end
   end
  end
 end
 if (tonumber(saved.ControlBindingVersion) or 0)<3 then
  -- M used to vote. Move the stock keys together, retaining custom assignments.
  local controls=require(game.ReplicatedStorage.ControlDefinitions)
  local keys=profile.Devices.Keyboard
  local previous={Menu="F2",KitMenu="K",VoteMenu="M",MenuPrevious="LeftBracket",MenuNext="RightBracket",GetOutCrawl="C"}
  local defaults={}
  for action,old in previous do
   local key=controls:Attribute(action,"Keyboard")
   if keys[key]==nil or keys[key]==old then defaults[action]=old keys[key]=nil end
  end
  -- Give existing custom bindings priority. Reserve M for pause before
  -- selecting a fallback for vote, whose previous key was also M.
  local function available(action,name)
   for other in controls.Actions do
    if other~=action and controls:Conflicts(action,other) and keys[controls:Attribute(other,"Keyboard")]==name then return false end
   end
   return true
  end
  for _,action in {"Menu","VoteMenu","KitMenu","MenuPrevious","MenuNext","GetOutCrawl"} do
   local old=defaults[action]
   if not old then continue end
   local target=controls.Actions[action].Keyboard
   for _,name in {target,old,"F2","K","LeftBracket","RightBracket","J","P","U","H"} do
    if available(action,name) then
     keys[controls:Attribute(action,"Keyboard")]=name
     break
    end
   end
  end
 end
 return profile
end
return Profile
