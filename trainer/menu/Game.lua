-- ============================================================================
-- [4] MISIONES Y JUEGO (ASISTENTE INFALIBLE) - DedSec Trainer Pro v6.0.0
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
	if Script().StateWatcher then Script().StateWatcher:ClearPolice(plyId) end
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

local function CompleteMissionCall()
	-- Secuencia completa: interaccion + objetivo + exito de mision + guardado
	if type(ForceCompleteInteraction) == "function" then pcall(ForceCompleteInteraction) end
	if type(ScriptUIObjectiveSuccess) == "function" then pcall(ScriptUIObjectiveSuccess) end
	local ok = false
	if type(SucceedMission_v2) == "function" then
		ok = pcall(SucceedMission_v2, 1)
	end
	if not ok and type(SucceedMission) == "function" then
		ok = pcall(SucceedMission, 1)
	end
	if ok then
		pcall(ScriptUIMissionSuccess_v2)
		pcall(MissionEnded)
		if type(SaveTheGame) == "function" then pcall(SaveTheGame) end
		SafeNotify("Mision completada y guardada")
	else
		SafeNotify("Usa Asistente de Mision para fases")
	end
end

local function CompleteAllRacesCall()
	pcall(CompletedOneBoatRace)
	pcall(CompletedOneDroneRace)
	pcall(CompletedOneEKartRace)
	pcall(CompletedOneMotocrossRace)
	pcall(CompletedOneTimeTrialRace)
	SafeNotify("Carreras marcadas como completadas")
end

local function GameMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[4] MISIONES Y JUEGO")
	AddBackButton(menu)

	menu:AddButton("Modo Pasar Mision Rapido (1 Clic)", "God + BotNet + Sin Policia", function()
		ApplyPreset("Mision Rapida", {
			god = true, unlimitedAmmo = true, infiniteBattery = true,
			infiniteGrenades = true, neverWanted = true, autoRepair = true
		}, function()
			if Script().StateWatcher then Script().StateWatcher:ClearPolice() end
		end)
	end)
	menu:AddButton("Limpiar Zona de Mision (Enemigos)", "Neutraliza enemigos para coger rehen", DedSecClearMissionEnemies)
	menu:AddButton("Hackear / Abrir Puerta en Mira", "Abre puertas y terminales cerradas", OpenOrHackTarget)
	menu:AddButton("Completar Mision Actual (Forzar)", "Finaliza mision directa y guarda", CompleteMissionCall)
	menu:AddButton("Completar Interaccion Actual", "Fuerza completar hackeo en curso", function()
		if type(ForceCompleteInteraction) == "function" then
			pcall(ForceCompleteInteraction)
			SafeNotify("Interaccion completada")
		end
	end)
	menu:AddButton("Completar Carreras (Dron/Kart/Moto)", "Marca logros de carreras", CompleteAllRacesCall)
	menu:AddButton("Guardar Partida Ahora", "Fuerza guardado inmediato", function()
		if type(SaveTheGame) == "function" then
			pcall(SaveTheGame)
			SafeNotify("Partida guardada")
		end
	end)
	menu:AddButton("Cargar Ultimo Checkpoint", "Recarga el ultimo punto de control", function()
		if type(LoadLastCheckpoint) == "function" then pcall(LoadLastCheckpoint) end
	end)
	menu:AddButton("Abortar Mision Actual", "Cancela la mision en curso", function()
		pcall(AbortMission_v2, 1)
		pcall(MissionEnded)
		SafeNotify("Mision abortada")
	end)
	menu:AddButton("Forzar Game Over", "Reinicia desde ultimo checkpoint", function() pcall(GameOver, 1) end)
	menu:AddButton("Limpiar Recompensas", "Reinicia recompensas activas", function()
		pcall(ClearRewards, 1)
		SafeNotify("Recompensas limpiadas")
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[4] Misiones y Juego", "Asistente 100%, limpiar zona y mision", Script():CacheMenu(GameMenu) })
