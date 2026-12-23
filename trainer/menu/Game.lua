-- ============================================================================
-- [4] MISIONES Y JUEGO - DedSec Trainer Pro v5.0
-- ============================================================================
local function CompleteMissionCall()
	local ok = false
	if type(SucceedMission_v2) == "function" then
		ok = pcall(SucceedMission_v2, 1)
	end
	if not ok and type(SucceedMission) == "function" then
		ok = pcall(SucceedMission, 1)
	end
	if ok then
		pcall(MissionEnded)
		ScriptHook.ShowNotification("Mision marcada como completada")
	else
		ScriptHook.ShowNotification("No hay mision activa para completar")
	end
end

local function CompleteAllRacesCall()
	pcall(CompletedOneBoatRace)
	pcall(CompletedOneDroneRace)
	pcall(CompletedOneEKartRace)
	pcall(CompletedOneMotocrossRace)
	pcall(CompletedOneTimeTrialRace)
	ScriptHook.ShowNotification("Carreras marcadas como completadas")
end

local function GameMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[4] MISIONES Y JUEGO")
	AddBackButton(menu)

	menu:AddButton("Guardar Partida Ahora", "Fuerza guardado inmediato del juego", function()
		if type(SaveTheGame) == "function" then
			pcall(SaveTheGame)
			ScriptHook.ShowNotification("Partida guardada correctamente")
		end
	end)
	menu:AddButton("Completar Mision Actual", "Marca la mision activa como completada", CompleteMissionCall)
	menu:AddButton("Completar Carreras (Dron/Kart/Moto/Barco)", "Marca logros de carreras completadas", CompleteAllRacesCall)
	menu:AddButton("Completar Interaccion Actual", "Fuerza completar hackeo en curso", function()
		if type(ForceCompleteInteraction) == "function" then
			pcall(ForceCompleteInteraction)
			ScriptHook.ShowNotification("Interaccion completada")
		end
	end)
	menu:AddButton("Cargar Ultimo Punto de Control", "Recarga el ultimo checkpoint", function()
		if type(LoadLastCheckpoint) == "function" then pcall(LoadLastCheckpoint) end
	end)
	menu:AddButton("Abortar Mision Actual", "Cancela la mision en curso", function()
		pcall(AbortMission_v2, 1)
		pcall(MissionEnded)
		ScriptHook.ShowNotification("Mision abortada")
	end)
	menu:AddButton("Forzar Game Over", "Reinicia desde el ultimo checkpoint", function() pcall(GameOver, 1) end)
	menu:AddButton("Limpiar Recompensas", "Reinicia recompensas activas", function()
		pcall(ClearRewards, 1)
		ScriptHook.ShowNotification("Recompensas limpiadas")
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[4] Misiones y Juego", "Guardar, completar misiones y carreras", Script():CacheMenu(GameMenu) })
