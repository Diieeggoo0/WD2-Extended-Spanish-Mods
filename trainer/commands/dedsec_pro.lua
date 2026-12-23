-- ============================================================================
-- Comandos de Consola PRO (F1) - DedSec Trainer Pro v5.1
-- ============================================================================

ScriptHook.RegisterCommand("save", function()
	if type(SaveTheGame) == "function" then
		pcall(SaveTheGame)
		ScriptHook.ShowNotification("Partida guardada")
		print("Partida guardada correctamente.")
	end
end, {}, "Guarda la partida al instante")

ScriptHook.RegisterCommand("blackout", function()
	local ok = false
	if type(StartBlackoutV2) == "function" then ok = pcall(StartBlackoutV2) end
	if not ok and type(StartBlackout) == "function" then ok = pcall(StartBlackout) end
	ScriptHook.ShowNotification(ok and "BLACKOUT activado!" or "Blackout no disponible")
end, {}, "Activa un apagon total en la ciudad")

ScriptHook.RegisterCommand("clearpolice", function()
	local plyId = GetLocalPlayerEntityId()
	if plyId == GetInvalidEntityId() then return end
	local policeId = (Fractions and Fractions["Police"]) or 0
	pcall(FelonyEndChaseOrSearch, plyId, policeId, 1)
	pcall(ScriptHook.ClearHeatLevel, policeId)
	ScriptHook.ShowNotification("Policia eliminada")
end, {}, "Quita la policia al instante")

ScriptHook.RegisterCommand("ammo", function()
	if type(LooterAddAmmo) == "function" then pcall(LooterAddAmmo) end
	if type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
	if type(LooterAddGrenades) == "function" then pcall(LooterAddGrenades) end
	if type(ReloadWeaponPlayer) == "function" then pcall(ReloadWeaponPlayer) end
	ScriptHook.ShowNotification("Municion, BotNet y granadas al 100%")
end, {}, "Rellena municion, bateria BotNet y explosivos")

ScriptHook.RegisterCommand("tag", function()
	if type(TagAllEnemies) == "function" then
		pcall(TagAllEnemies)
		ScriptHook.ShowNotification("Enemigos marcados")
	end
end, {}, "Marca todos los enemigos cercanos")

ScriptHook.RegisterCommand("tpme", function()
	if type(DedSecTeleportToReticle) == "function" then
		DedSecTeleportToReticle()
	end
end, {}, "Teletransporta al punto donde apuntas con la mira")

ScriptHook.RegisterCommand("boom", function()
	if type(DedSecExplodeTarget) == "function" then
		DedSecExplodeTarget()
	end
end, {}, "Explota el vehiculo al que apuntas con la mira")

ScriptHook.RegisterCommand("enter", function()
	if type(DedSecEnterTargetVehicle) == "function" then
		DedSecEnterTargetVehicle()
	end
end, {}, "Te sube al vehiculo al que apuntas con la mira")

ScriptHook.RegisterCommand("cleanvehs", function()
	if type(DedSecCleanSpawnedVehicles) == "function" then
		DedSecCleanSpawnedVehicles()
	end
end, {}, "Elimina todos los vehiculos spawneados por el trainer")

ScriptHook.RegisterCommand("traffic", function()
	if ScriptHook.ToggleWorldSpawner then
		ScriptHook.ToggleWorldSpawner()
		local st = ScriptHook.IsWorldSpawnerEnabled and ScriptHook.IsWorldSpawnerEnabled()
		ScriptHook.ShowNotification(st and "Trafico y Peatones: ON" or "Ciudad Vacia: ON")
		print("World Spawner: " .. tostring(st))
	end
end, {}, "Activa o desactiva el trafico y peatones (ciudad vacia)")

ScriptHook.RegisterCommand("minimap", function(state)
	local on = (string.lower(state or "on") == "on" or state == "1")
	if type(SetMinimapVisibility) == "function" then
		pcall(SetMinimapVisibility, on and 1 or 0)
		ScriptHook.ShowNotification(on and "Minimapa: ON" or "Minimapa: OFF")
	end
end, { { name = "on/off", type = CommandArgumentType.String } }, "Muestra u oculta el minimapa (minimap on/off)")

ScriptHook.RegisterCommand("timelapse", function(state)
	local on = (string.lower(state or "on") == "on" or state == "1")
	if on and type(StartTimeLapse) == "function" then
		pcall(StartTimeLapse)
		ScriptHook.ShowNotification("Timelapse: ON")
	elseif (not on) and type(StopTimeLapse) == "function" then
		pcall(StopTimeLapse)
		ScriptHook.ShowNotification("Timelapse: OFF")
	end
end, { { name = "on/off", type = CommandArgumentType.String } }, "Activa o detiene el timelapse dia/noche (timelapse on/off)")

ScriptHook.RegisterCommand("outfit", function(query)
	if not DedSecOutfitPresets then return end
	local q = string.lower(query or "")
	for _, entry in ipairs(DedSecOutfitPresets) do
		local name, modelPath = unpack(entry)
		if string.find(string.lower(name), q, 1, true) then
			ScriptHook.SetLocalPlayerGraphicKitModel(modelPath)
			ScriptHook.ShowNotification("Traje aplicado: " .. name)
			print("Traje aplicado: " .. name)
			return
		end
	end
	print("No se encontro ningun pack con: " .. query)
end, { { name = "nombre", type = CommandArgumentType.String } }, "Equipa un pack de ropa (ej: outfit policia, outfit aiden)")

ScriptHook.RegisterCommand("status", function()
	local sw = Script().StateWatcher
	local plyId = GetLocalPlayerEntityId()
	local x, y, z = 0, 0, 0
	if plyId ~= GetInvalidEntityId() then
		x = GetEntityPosition(plyId, 0)
		y = GetEntityPosition(plyId, 1)
		z = GetEntityPosition(plyId, 2)
	end
	print("=== DEDSEC TRAINER PRO v5.1 STATUS ===")
	print(string.format("God: %s | Ammo: %s | BotNet: %s | Grenades: %s",
		tostring(sw:GetState("god") == true),
		tostring(sw:GetState("unlimitedAmmo") == true),
		tostring(sw:GetState("infiniteBattery") == true),
		tostring(sw:GetState("infiniteGrenades") == true)))
	print(string.format("NeverWanted: %s | VehGod: %s | AutoRepair: %s | SpawnedVehs: %d",
		tostring(sw:GetState("neverWanted") == true),
		tostring(Script().VehicleGod == true),
		tostring(sw:GetState("autoRepair") == true),
		#(Script().Entities or {})))
	print(string.format("Pos: (%.1f, %.1f, %.1f) | Hora: %02d:%02d",
		x, y, z, GetTimeOfDayHour(), GetTimeOfDayMinute()))
end, {}, "Muestra el estado completo de DedSec Trainer Pro en consola")
