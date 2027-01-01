local Bootstrap={}
local started=false
function Bootstrap:Start(ctfRoot)
 if started then return end started=true
 local config=require(game.ServerStorage.CrossgroundsConfiguration)
 assert(table.find({"combinedPrototype","hub","ctf","arena","legacy"},config.PlaceRole),"PlaceRole inválido.")
 workspace:SetAttribute("CrossgroundsEnabled",true)
 workspace:SetAttribute("CrossgroundsPlaceRole",config.PlaceRole)
 workspace:SetAttribute("CrossgroundsBootstrapCount",(workspace:GetAttribute("CrossgroundsBootstrapCount") or 0)+1)
 local context=require(script.Parent.PlayerContext)context:Prepare(config)
 local root=game.ReplicatedStorage.Crossgrounds
 local remotes=root:FindFirstChild("Remotes") or Instance.new("Folder") remotes.Name="Remotes" remotes.Parent=root
 local function remote(name,class) local value=remotes:FindFirstChild(name) or Instance.new(class) assert(value.ClassName==class,"Remote incompatível: "..name) value.Name=name value.Parent=remotes return value end
 local handles={Command=remote("Command","RemoteEvent"),State=remote("State","RemoteEvent"),GetState=remote("GetState","RemoteFunction"),RequestState=remote("RequestState","RemoteEvent")}
 require(script.Parent.SceneLoadService):Start(context)
 if workspace:FindFirstChild("ArenaSpawnEditor")then
  workspace:SetAttribute("CrossgroundsBootPhase","Guardando prévias do editor")
  require(game.ServerStorage.Development.Tools.ArenaSpawnEditor).ParkForPlay()
 end
 workspace:SetAttribute("CrossgroundsBootPhase","Preparando o lobby")
 local scene
 if config.PlaceRole=="combinedPrototype" or config.PlaceRole=="hub" or config.GroupTransferEnabled then scene=require(script.Parent.HubScene):Ensure() end
 if scene then
  local count=0 for _,obj in scene:GetDescendants()do if obj:IsA("BasePart")then count+=1 end end
  workspace:SetAttribute("HubSceneParts",count)
 end
 context:Initialize(config,scene)
 workspace:SetAttribute("CrossgroundsBootPhase","Preparando modalidades e controles")
 local coordinator=require(script.Parent.SessionCoordinator).new(context,require(script.Parent.TravelService).new(config),require(script.Parent.PreferenceAdapter),handles)
 if config.PlaceRole~="hub" then require(script.Parent.WeaponRig):Start() end
 local ctfAdapter
 if config.PlaceRole~="hub" and config.PlaceRole~="arena" then
  local adapter=require(script.Parent.CTFAdapter).new(ctfRoot,context)
  coordinator:Register(adapter) adapter:Start() ctfAdapter=adapter
 else
  -- Keeps the existing preference service/schema without loading CTF gameplay.
  require(ctfRoot.SettingsService)
 end
 if config.PlaceRole=="combinedPrototype" or config.PlaceRole=="arena" then
  local arena=require(script.Parent.ArenaAdapter).new(context,ctfRoot,config)
  coordinator:Register(arena) arena:Start(ctfAdapter and ctfAdapter.players)
 end
 if config.PlaceRole=="combinedPrototype" and config.EnableLocalGetOutPrototype then
  local getOut=require(script.Parent.GetOutAdapter).new(context,config)
  coordinator:Register(getOut) getOut:Start(ctfAdapter and ctfAdapter.players)
 end
 require(script.Parent.CombatMovementService):Start()
 require(script.Parent.SpawnProtectionService):Start()
 require(script.Parent.ComfortLighting):Start()
 coordinator:Start()
 require(script.Parent.LoadoutService):Start()
 require(script.Parent.EquipmentService):Start()
 require(script.Parent.CharacterOutlines).Start()
 require(script.Parent.StandingsService):Start()
 local function optional(name,start)
  task.spawn(function()
   local ok,err=xpcall(start,debug.traceback)
   workspace:SetAttribute("ServiceReady_"..name,ok)
   if not ok then workspace:SetAttribute("ServiceError_"..name,tostring(err):sub(1,1000)) warn("Crossgrounds service "..name..": "..tostring(err)) end
  end)
 end
 optional("Progression",function() require(script.Parent.ProgressionService):Start() end)
 optional("Social",function()
  local directory=require(script.Parent.SocialDirectory)
  directory.SetSession(require(script.Parent.PartyService).Session) directory.Start()
 end)
 optional("Clans",function() require(script.Parent.ClanService).Start() end)
 optional("Development",function() require(script.Parent.DevelopmentService):Start(coordinator,ctfRoot) end)
 optional("Admin",function() require(script.Parent.AdminService):Start(coordinator) end)
 optional("Version",function() require(script.Parent.ServerUpdateService):Start() end)
 self.Coordinator=coordinator
 workspace:SetAttribute("CrossgroundsBootPhase","Pronto")
 workspace:SetAttribute("CrossgroundsBootReady",true)
end
return Bootstrap
