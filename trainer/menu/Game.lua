-- ============================================================================
-- [4] MISIONES Y JUEGO (ASISTENTE REAL) - DedSec Trainer Pro v6.5.1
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
	SafeNotify(string.format("Zona limpia (%d enemigos neutralizados)", count))
end

local function OpenOrHackTarget()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ok, ent = pcall(GetReticleHitEntity)
	if not ok or not ent or ent == GetInvalidEntityId() then
		SafeNotify("Apunta a una puerta o terminal")
		return
	end
	pcall(OpenDoor, ent)
	pcall(SetDoorLockState, ent, 0)
	pcall(ForceHackOn, ent)
	pcall(ForceCompleteInteraction)
	SafeNotify("Puerta / Terminal hackeada")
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
	SafeNotify("Carrera Facil: Sin trafico + Veh God")
end

local function RestoreTrafficMode()
	if type(ScriptHook.IsWorldSpawnerEnabled) == "function" and type(ScriptHook.ToggleWorldSpawner) == "function" then
		local ok, on = pcall(ScriptHook.IsWorldSpawnerEnabled)
		if ok and not on then pcall(ScriptHook.ToggleWorldSpawner) end
	end
	SafeNotify("Trafico y peatones restaurados")
end

local function GameMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[4] MISIONES Y JUEGO")
	AddBackButton(menu)

	menu:AddButton("Modo Pasar Mision Rapido (1 Clic)", "God + BotNet + Municion + Sin Policia", function()
		ApplyPreset("Mision Rapida", {
			god = true, unlimitedAmmo = true, infiniteBattery = true,
			infiniteGrenades = true, neverWanted = true, autoRepair = true
		}, function()
			if Script().StateWatcher then Script().StateWatcher:ClearAllSearch() end
		end)
	end)
	menu:AddButton("Limpiar Zona de Mision (Enemigos)", "Neutraliza enemigos para coger objetivo", DedSecClearMissionEnemies)
	menu:AddButton("Hackear / Abrir Puerta en Mira", "Abre puertas y terminales cerradas", OpenOrHackTarget)
	menu:AddButton("Completar Interaccion Actual", "Fuerza completar hackeo en curso", function()
		if type(ForceCompleteInteraction) == "function" then
			pcall(ForceCompleteInteraction)
			SafeNotify("Interaccion completada")
		end
	end)
	menu:AddButton("Modo Carrera Facil (Oro Garantizado)", "Sin trafico + Veh God + Auto-Repair", EasyRaceMode)
	menu:AddButton("Restaurar Trafico Normal", "Reactiva trafico tras terminar carrera", RestoreTrafficMode)
	menu:AddButton("Guardar Partida Ahora", "Fuerza guardado inmediato", function()
		if type(SaveTheGame) == "function" then
			pcall(SaveTheGame)
			SafeNotify("Partida guardada")
		end
	end)
	menu:AddButton("Cargar Ultimo Checkpoint", "Recarga el ultimo punto de control", function()
		if type(LoadLastCheckpoint) == "function" then pcall(LoadLastCheckpoint) end
	end)
	menu:AddButton("Forzar Game Over", "Reinicia desde ultimo checkpoint", function() pcall(GameOver, 1) end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[4] Misiones y Juego", "Asistente real, limpiar zona y carreras", Script():CacheMenu(GameMenu) })
