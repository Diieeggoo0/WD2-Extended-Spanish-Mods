-- ============================================================================
-- [4] MISIONES Y JUEGO (100% REAL Y VERIFICADO) - DedSec Trainer Pro v7.5.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

function DedSecClearMissionEnemies()
	local plyId = GetValidPlayer()
	if not plyId then return end
	local count = 0
	local ok, enemies = pcall(GetAllEnemies)
	if ok and type(enemies) == "table" then
		for _, npc in ipairs(enemies) do
			if npc and npc ~= GetInvalidEntityId() then
				pcall(SendDamageToEntity, npc, 99999.0)
				count = count + 1
			end
		end
	end
	if RealityBender and type(RealityBender.KillAllDronesAndRC) == "function" then
		pcall(function() RealityBender:KillAllDronesAndRC() end)
	end
	pcall(SquadForceVanishAll)
	pcall(FelonyForceVanishAll)
	if Script().StateWatcher then Script().StateWatcher:ClearAllSearch(plyId) end
	SafeNotify(string.format("Zona limpia (%d enemigos neutralizados)", count), "on")
end

local function PeaceAllMissionFactions()
	local plyId = GetValidPlayer()
	if not plyId or not Affiliation or not RelationShips then return end
	local safeRel = RelationShips["NotThreat"] or 1
	for _, affId in pairs(Affiliation) do
		pcall(SetSquadRelationship, affId, safeRel, plyId)
	end
	if Globals and Globals.FREEROAM then
		Globals.FREEROAM.Skill_ElectronicStealth = 2
		Globals.FREEROAM.Skill_Perks_DetectionSpeed = 2
	end
	if Script().StateWatcher then Script().StateWatcher:ClearAllSearch(plyId) end
	SafeNotify("Tregua Total + Sigilo WD2E activos", "on")
end

local function OpenOrHackTarget()
	local ent = nil
	if type(GetReticleHitEntity) == "function" then
		local ok, e = pcall(GetReticleHitEntity)
		if ok and e and e ~= GetInvalidEntityId() then ent = e end
	end
	if not ent and EntityManager and type(EntityManager.GetTargetOrNearest) == "function" then
		ent = EntityManager:GetTargetOrNearest()
	end
	if not ent or ent == GetInvalidEntityId() then
		if type(ForceCompleteInteraction) == "function" then pcall(ForceCompleteInteraction) end
		SafeNotify("Apunta a una puerta o terminal cercana", "danger")
		return
	end
	pcall(OpenDoor, ent)
	pcall(SetDoorLockState, ent, 0)
	pcall(ForceHackOn, ent)
	if type(ForceCompleteInteraction) == "function" then pcall(ForceCompleteInteraction) end
	SafeNotify("Puerta / Terminal hackeada y abierta", "on")
end

local function CompleteCurrentInteraction()
	local ran = false
	if type(ForceCompleteInteraction) == "function" then
		pcall(ForceCompleteInteraction)
		ran = true
	end
	if type(ForceEndIOP) == "function" then
		pcall(ForceEndIOP)
		ran = true
	end
	if type(ScriptUIIncrementCompletion) == "function" then
		pcall(ScriptUIIncrementCompletion)
	end
	SafeNotify(ran and "Interaccion / descarga / IOP completada" or "Sin interaccion activa", ran and "on" or "info")
end

local function CombatEmergencyBoost()
	local plyId = GetValidPlayer()
	if type(LooterAddAmmo) == "function" then pcall(LooterAddAmmo) end
	if type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
	if type(LooterAddGrenades) == "function" then pcall(LooterAddGrenades) end
	if type(ReloadWeaponPlayer) == "function" then pcall(ReloadWeaponPlayer) end
	if plyId then
		local okV, v = pcall(GetCurrentVehicleEntityId, plyId)
		if okV and v and v ~= GetInvalidEntityId() then
			pcall(ScriptHook.RepairVehicle, v)
		end
		if Script().StateWatcher then Script().StateWatcher:ClearAllSearch(plyId) end
	end
	SafeNotify("Equipo 100% + Coche reparado + Sin Poli", "on")
end

local function EasyRaceMode()
	ApplyPreset("Carrera Facil", {
		god = true, neverWanted = true, vehicleGod = true, autoRepair = true
	}, function()
		if Script().StateWatcher then Script().StateWatcher:ClearAllSearch() end
		if type(ScriptHook.IsWorldSpawnerEnabled) == "function" and type(ScriptHook.ToggleWorldSpawner) == "function" then
			local ok, on = pcall(ScriptHook.IsWorldSpawnerEnabled)
			if ok and on then pcall(ScriptHook.ToggleWorldSpawner) end
		end
		local p = GetValidPlayer()
		if p then
			if type(UnspawnAllPedestriansInRadius) == "function" then
				pcall(UnspawnAllPedestriansInRadius, p, 250.0)
			end
			local okV, v = pcall(GetCurrentVehicleEntityId, p)
			if okV and v and v ~= GetInvalidEntityId() then
				pcall(ScriptHook.RepairVehicle, v)
				pcall(ActivateInvincibility, v)
			end
		end
		if type(DedSecCleanSpawnedVehicles) == "function" then
			pcall(DedSecCleanSpawnedVehicles)
		end
	end)
	SafeNotify("Carrera Facil: Sin trafico + Veh God", "on")
end

local function CompleteRaceMilestones()
	local fns = {
		CompletedOneBoatRace,
		CompletedOneDroneRace,
		CompletedOneEKartRace,
		CompletedOneMotocrossRace,
		CompletedOneTimeTrialRace,
	}
	for _, fn in ipairs(fns) do
		if type(fn) == "function" then pcall(fn) end
	end
	if type(ItemsRaces) == "table" then
		for _, id in pairs(ItemsRaces) do
			if type(id) == "string" then pcall(ScriptHook.AddInventoryItem, id, 1) end
		end
	end
	SafeNotify("Hitos y recompensas de carreras activados", "on")
end

local function RestoreTrafficMode()
	if type(ScriptHook.IsWorldSpawnerEnabled) == "function" and type(ScriptHook.ToggleWorldSpawner) == "function" then
		local ok, on = pcall(ScriptHook.IsWorldSpawnerEnabled)
		if ok and not on then pcall(ScriptHook.ToggleWorldSpawner) end
	end
	SafeNotify("Trafico y peatones restaurados", "info")
end

local function GameMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[4] MISIONES Y JUEGO")
	AddBackButton(menu)

	AddSection(menu, "Asistente Real de Mision")
	menu:AddButton("Modo Pasar Mision Rapido (1 Clic)", "God + Municion + BotNet + Sin Policia", function()
		ApplyPreset("Mision Rapida", {
			god = true, unlimitedAmmo = true, infiniteBattery = true,
			noRecoil = true, droneNoCooldown = true, neverWanted = true,
			vehicleGod = true, autoRepair = true
		}, function()
			CombatEmergencyBoost()
			pcall(SquadForceVanishAll)
		end)
	end)
	menu:AddButton("Limpiar Zona (Enemigos + Drones)", "Neutraliza enemigos, drones y patrullas", DedSecClearMissionEnemies)
	menu:AddButton("Tregua Total (Sigilo sin Deteccion)", "Facciones en paz + perks sigilo WD2E", PeaceAllMissionFactions)
	menu:AddButton("Hackear / Abrir Puerta o Terminal", "Abre puertas y terminales en mira", OpenOrHackTarget)
	menu:AddButton("Completar Interaccion / Descarga / IOP", "Finaliza interaccion o hackeo activo", CompleteCurrentInteraction)
	menu:AddButton("Recarga Total + Quitar Busqueda", "Municion, BotNet, reparar y sin poli", CombatEmergencyBoost)

	AddSection(menu, "Carreras y Actividades")
	menu:AddButton("Modo Carrera Facil (Oro Garantizado)", "Sin trafico + Veh God + Auto-Repair", EasyRaceMode)
	menu:AddButton("Restaurar Trafico Normal", "Reactiva trafico tras terminar carrera", RestoreTrafficMode)
	menu:AddButton("Marcar Hitos y Premios de Carreras", "Barco, Dron, eKart, Motocross y Crono", CompleteRaceMilestones)

	AddSection(menu, "Control de Partida")
	menu:AddButton("Guardar Partida Ahora", "Fuerza guardado inmediato en disco", function()
		if type(SaveTheGame) == "function" then
			pcall(SaveTheGame)
			SafeNotify("Partida guardada", "on")
		end
	end)
	menu:AddButton("Cargar Ultimo Checkpoint", "Recarga el ultimo punto de control", function()
		if type(LoadLastCheckpoint) == "function" then
			pcall(LoadLastCheckpoint)
			SafeNotify("Cargando checkpoint...", "info")
		end
	end)
	menu:AddDangerButton("Abortar Mision Actual", "Cancela la mision activa actual", function()
		if type(AbortMission_v2) == "function" then pcall(AbortMission_v2) end
		if type(AbortMission) == "function" then pcall(AbortMission) end
		SafeNotify("Senal de abortar mision enviada", "info")
	end)
	menu:AddDangerButton("Forzar Game Over", "Reinicia desde el ultimo checkpoint", function()
		pcall(GameOver, 1)
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[4] Misiones y Juego", "Asistente real, sigilo, puertas y carreras", Script():CacheMenu(GameMenu) })
