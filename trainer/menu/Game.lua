-- ============================================================================
-- [4] MISIONES Y JUEGO (COMPLETO Y CLASIFICADO) - DedSec Trainer Pro v6.7.0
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
	if Script().StateWatcher then Script().StateWatcher:ClearAllSearch(plyId) end
	SafeNotify("Enemigos y facciones en paz (sigilo)", "on")
end

local function OpenOrHackTarget()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ok, ent = pcall(GetReticleHitEntity)
	if not ok or not ent or ent == GetInvalidEntityId() then
		SafeNotify("Apunta a una puerta o terminal", "danger")
		return
	end
	pcall(OpenDoor, ent)
	pcall(SetDoorLockState, ent, 0)
	pcall(ForceHackOn, ent)
	pcall(ForceCompleteInteraction)
	SafeNotify("Puerta / Terminal hackeada", "on")
end

local function CompleteCurrentInteraction()
	local ran = false
	if type(ForceCompleteInteraction) == "function" then
		pcall(ForceCompleteInteraction)
		ran = true
	end
	if type(ForceEndIOP) == "function" then
		pcall(ForceEndIOP)
	end
	if type(ScriptUIIncrementCompletion) == "function" then
		pcall(ScriptUIIncrementCompletion)
	end
	SafeNotify(ran and "Interaccion / hackeo completado" or "Sin interaccion activa", ran and "on" or "info")
end

local function ForceCompleteMissionAttempt()
	local inMission = (Globals and Globals.FREEROAM and Globals.FREEROAM.InMission == 1)
	if type(ForceCompleteInteraction) == "function" then pcall(ForceCompleteInteraction) end
	if type(ForceEndIOP) == "function" then pcall(ForceEndIOP) end
	if type(ScriptUIObjectiveSuccess) == "function" then pcall(ScriptUIObjectiveSuccess) end
	if type(ScriptUIMissionSuccess_v2) == "function" then pcall(ScriptUIMissionSuccess_v2) end

	local succeeded = false
	if type(SucceedMission_v2) == "function" then
		local ok = pcall(SucceedMission_v2)
		if ok then succeeded = true end
	end
	if not succeeded and type(SucceedMission) == "function" then
		local ok = pcall(SucceedMission)
		if ok then succeeded = true end
	end
	if type(SaveTheGame) == "function" then pcall(SaveTheGame) end

	if inMission and succeeded then
		SafeNotify("Objetivo/Mision marcada como cumplida", "on")
	else
		SafeNotify("Senal enviada (si no salta, limpia zona)", "info")
	end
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
		if type(UnspawnAllPedestriansInRadius) == "function" then
			local p = GetValidPlayer()
			if p then pcall(UnspawnAllPedestriansInRadius, p, 250.0) end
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

	AddSection(menu, "Asistente de Mision")
	menu:AddButton("Modo Pasar Mision Rapido (1 Clic)", "God + Municion + BotNet + Sin Policia", function()
		ApplyPreset("Mision Rapida", {
			god = true, unlimitedAmmo = true, neverWanted = true, autoRepair = true
		}, function()
			if Globals and Globals.FREEROAM then
				Globals.FREEROAM.Trainer_InfiniteBattery = true
				Globals.FREEROAM.Trainer_InfiniteAmmo = true
				Globals.FREEROAM.Trainer_NoRecoil = true
				Globals.FREEROAM.Trainer_DroneCooldown = true
			end
			if Script().StateWatcher then Script().StateWatcher:ClearAllSearch() end
		end)
	end)
	menu:AddButton("Limpiar Zona de Mision (Enemigos)", "Neutraliza enemigos y patrullas del area", DedSecClearMissionEnemies)
	menu:AddButton("Tregua Total (Enemigos Pacificos)", "Pone facciones en paz para sigilo total", PeaceAllMissionFactions)
	menu:AddButton("Hackear / Abrir Puerta en Mira", "Abre puertas y terminales cerradas", OpenOrHackTarget)
	menu:AddButton("Completar Interaccion / Hackeo", "Finaliza interaccion, IOP o descarga", CompleteCurrentInteraction)
	menu:AddButton("Dar por Cumplida Mision / Objetivo", "Envia senal de exito de objetivo y guarda", ForceCompleteMissionAttempt)

	AddSection(menu, "Carreras y Actividades")
	menu:AddButton("Modo Carrera Facil (Oro Garantizado)", "Sin trafico + Veh God + Auto-Repair", EasyRaceMode)
	menu:AddButton("Marcar Hitos de Carreras (Todas)", "Barco, Dron, eKart, Motocross y Crono", CompleteRaceMilestones)
	menu:AddButton("Restaurar Trafico Normal", "Reactiva trafico tras terminar carrera", RestoreTrafficMode)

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
	menu:AddButton("Abortar Mision Actual", "Cancela la mision activa actual", function()
		if type(AbortMission_v2) == "function" then pcall(AbortMission_v2) end
		if type(AbortMission) == "function" then pcall(AbortMission) end
		SafeNotify("Senal de abortar mision enviada", "info")
	end)
	menu:AddButton("Forzar Game Over", "Reinicia desde el ultimo checkpoint", function()
		pcall(GameOver, 1)
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[4] Misiones y Juego", "Asistente real, objetivos y carreras", Script():CacheMenu(GameMenu) })
