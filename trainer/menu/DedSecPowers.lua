-- ============================================================================
-- [2] PODERES DEDSEC, CAOS, BROADCASTS Y RETOS - DedSec Trainer Pro v6.2.0
-- Fusiona Poderes DedSec + Reality Bender + AI Overlord + Pantallas + Retos
-- ============================================================================
if not SafeNotify then include("utils.lua") end

function DedSecExplodeTarget()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ok, ent = pcall(GetReticleHitEntity)
	if not ok or not ent or ent == GetInvalidEntityId() then
		SafeNotify("Apunta a un vehiculo primero")
		return
	end
	pcall(ExplodeVehicle, ent)
	SafeNotify("BOOM! Vehiculo objetivo detonado")
end

function DedSecEnterTargetVehicle()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ok, ent = pcall(GetReticleHitEntity)
	if not ok or not ent or ent == GetInvalidEntityId() then
		SafeNotify("Apunta a un vehiculo primero")
		return
	end
	pcall(SetVehicleLockState, ent, 1)
	pcall(ScriptHook.PutPlayerInVehicleDelayed, ent, 100)
	SafeNotify("Subiendo al vehiculo objetivo...")
end

local function DedSecRepairTarget()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ok, ent = pcall(GetReticleHitEntity)
	if not ok or not ent or ent == GetInvalidEntityId() then
		SafeNotify("Apunta a un vehiculo primero")
		return
	end
	pcall(ScriptHook.RepairVehicle, ent)
	SafeNotify("Vehiculo objetivo reparado 100%")
end

local PowersRef = nil

local function BroadcastsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("PANTALLAS DE LA CIUDAD (BROADCAST)")
	AddBackButton(menu, PowersRef, "<< Atras (Poderes)")
	menu:AddSearch("Buscar video...", "Dedsec, Scary, Lenni, Nuudle...")
	menu:AddButton("Restaurar Pantallas (Normal)", "Vuelve a anuncios normales", function()
		if ScriptHook.ResetBroadcastToDefault then
			pcall(ScriptHook.ResetBroadcastToDefault)
			SafeNotify("Pantallas restauradas")
		end
	end)
	if Broadcasts then
		for name, id in pairsByKeys(Broadcasts) do
			menu:AddButton(name, "Emitir en carteles de la ciudad", function()
				if ScriptHook.PlayBroadcast then
					pcall(ScriptHook.PlayBroadcast, id)
					SafeNotify("Emitiendo: " .. name)
				end
			end)
		end
	end
	return menu
end

local function SandboxChallengesMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("RETOS SANDBOX (MODOS ESPECIALES)")
	AddBackButton(menu, PowersRef, "<< Atras (Poderes)")

	menu:AddButton("Reto: Supervivencia Oleada (Nivel 5)", "Policia 5 + Guerra Bandas + Sin God", function()
		local plyId = GetValidPlayer()
		if not plyId then return end
		local sw = Script().StateWatcher
		if sw then
			sw:SetState("god", false)
			sw:SetState("neverWanted", false)
			sw:ApplyPlayerGod(plyId, false)
		end
		local policeId = (Fractions and Fractions["Police"]) or 0
		pcall(ScriptHook.SetHeatLevel, policeId, 5)
		if Affiliation and RelationShips then
			local threatId = RelationShips["Threat"] or 4
			for _, affId in pairs(Affiliation) do
				pcall(SetSquadRelationship, affId, threatId, plyId)
			end
		end
		SafeNotify("RETO SUPERVIVENCIA: Sobrevive!")
	end)

	menu:AddButton("Reto: Sigilo Cinematografico", "Noche 23:30 + Lluvia + Apagon + Sin Mapa", function()
		pcall(SetTimeOfDayHourAndMinute, 23, 30)
		pcall(StartAfterRain)
		if RealityBender then RealityBender:BlackoutMax() end
		pcall(SetMinimapVisibility, 0)
		SafeNotify("MODO SIGILO CINEMATOGRAFICO ON")
	end)

	menu:AddButton("Terminar Reto (Restaurar Todo)", "Limpia busqueda, clima y HUD", function()
		ResetPlayerSafe()
	end)
	return menu
end

local function DedSecPowersMenu()
	local menu = UI.SimpleMenu()
	PowersRef = menu
	menu:SetTitle("[2] PODERES DEDSEC Y CAOS")
	AddBackButton(menu)

	menu:AddButton("Explotar Vehiculo al que Apuntas", "Detona el coche en tu mira", DedSecExplodeTarget)
	menu:AddButton("Subirse al Vehiculo que Apuntas", "Te teletransporta dentro del coche", DedSecEnterTargetVehicle)
	menu:AddButton("Reparar Vehiculo al que Apuntas", "Repara al 100% el coche en mira", DedSecRepairTarget)
	menu:AddButton("Pantallas de la Ciudad (32 Videos)", "Hackea carteles con Broadcasts", Script():CacheMenu(BroadcastsMenu))
	menu:AddButton("Retos Sandbox (Supervivencia/Sigilo)", "Modos especiales en 1 clic", Script():CacheMenu(SandboxChallengesMenu))
	if type(RealityBenderMenu) == "function" then
		menu:AddButton("Reality Bender (Blackout/SlowMo/Caos)", "Apagon Max, tormenta y guerra", Script():CacheMenu(RealityBenderMenu))
	end
	if AIOverlord and type(AIOverlord.BuildMenu) == "function" then
		menu:AddButton("AI Overlord (Control Masivo NPCs)", "Tag, vanish, follow, flee, shoot", function()
			return AIOverlord:BuildMenu(PowersRef)
		end)
	end
	menu:AddButton("Recargar Municion y Granadas", "Rellena equipo al 100%", function()
		pcall(LooterAddAmmo); pcall(LooterAddGrenades); pcall(ReloadWeaponPlayer)
		SafeNotify("Municion y granadas recargadas")
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[2] Poderes DedSec y Caos", "Mira, Broadcasts, Reality, AI y Retos", Script():CacheMenu(DedSecPowersMenu) })
