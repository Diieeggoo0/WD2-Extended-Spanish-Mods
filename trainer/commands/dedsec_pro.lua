-- ============================================================================
-- Comandos de Consola PRO (F1) - DedSec Trainer Pro v6.0.0
-- ============================================================================

ScriptHook.RegisterCommand("admin", function(password)
	if TryAdminLogin(password) then
		SafeNotify("Admin ACTIVADO en esta sesion")
		print("Admin login: OK")
	else
		SafeNotify("Contrasena Admin incorrecta")
		print("Admin login: FAILED")
	end
end, { { name = "password", type = CommandArgumentType.String } }, "Activa permisos Admin (admin <password>)")

ScriptHook.RegisterCommand("god", function(state)
	RequireAdmin(function()
		local plyId = GetLocalPlayerEntityId()
		if plyId == GetInvalidEntityId() then return end
		local arg = string.lower(state or "")
		if arg ~= "on" and arg ~= "off" and arg ~= "1" and arg ~= "0" and arg ~= "true" and arg ~= "false" then
			print("Uso: god <on/off>")
			return
		end
		local on = (arg == "on" or arg == "1" or arg == "true")
		local sw = Script().StateWatcher
		sw:SetState("god", on)
		sw:ApplyPlayerGod(plyId, on)
		SafeNotify(on and "Modo Dios: ON" or "Modo Dios: OFF")
	end)
end, { { name = "on/off", type = CommandArgumentType.String } }, "[ADMIN] Activa/desactiva Modo Dios")

ScriptHook.RegisterCommand("repair", function()
	local plyId = GetLocalPlayerEntityId()
	if plyId == GetInvalidEntityId() then return end
	local veh = GetCurrentVehicleEntityId(plyId)
	if veh == GetInvalidEntityId() then
		SafeNotify("No estas dentro de un vehiculo")
		return
	end
	pcall(ScriptHook.RepairVehicle, veh)
	SafeNotify("Vehiculo reparado al 100%")
end, {}, "Repara el vehiculo actual al 100%")

ScriptHook.RegisterCommand("battery", function()
	if type(LooterAddBattery) == "function" then
		pcall(LooterAddBattery)
		SafeNotify("BotNet recargada al 100%")
	end
end, {}, "Recarga la bateria BotNet al 100%")

ScriptHook.RegisterCommand("clearpeds", function()
	RequireAdmin(function()
		local plyId = GetLocalPlayerEntityId()
		if plyId == GetInvalidEntityId() then return end
		if type(UnspawnAllPedestriansInRadius) == "function" then
			local x = GetEntityPosition(plyId, 0)
			local y = GetEntityPosition(plyId, 1)
			local z = GetEntityPosition(plyId, 2)
			pcall(UnspawnAllPedestriansInRadius, x, y, z, 80.0)
			SafeNotify("Peatones cercanos eliminados")
		end
	end)
end, {}, "[ADMIN] Limpia peatones cercanos (80m)")

ScriptHook.RegisterCommand("wanted", function(levelStr)
	RequireAdmin(function()
		local plyId = GetLocalPlayerEntityId()
		if plyId == GetInvalidEntityId() then return end
		local lvl = tonumber(levelStr)
		if not lvl then
			print("Uso: wanted <0-5>")
			return
		end
		if lvl < 0 then lvl = 0 end
		if lvl > 5 then lvl = 5 end
		local policeId = (Fractions and Fractions["Police"]) or 0
		if lvl == 0 then
			pcall(FelonyEndChaseOrSearch, plyId, policeId, 1)
			pcall(ScriptHook.ClearHeatLevel, policeId)
			SafeNotify("Nivel de busqueda: 0 (Limpio)")
		else
			pcall(ScriptHook.SetHeatLevel, policeId, lvl)
			SafeNotify("Nivel de busqueda: " .. tostring(lvl))
		end
	end)
end, { { name = "nivel", type = CommandArgumentType.String } }, "[ADMIN] Ajusta nivel de policia (0-5)")

ScriptHook.RegisterCommand("save", function()
	if type(SaveTheGame) == "function" then
		pcall(SaveTheGame)
		SafeNotify("Partida guardada")
		print("Partida guardada correctamente.")
	end
end, {}, "Guarda la partida al instante")

ScriptHook.RegisterCommand("blackout", function()
	local ok = false
	if type(StartBlackoutV2) == "function" then ok = pcall(StartBlackoutV2) end
	if not ok and type(StartBlackout) == "function" then ok = pcall(StartBlackout) end
	SafeNotify(ok and "BLACKOUT activado!" or "Blackout no disponible")
end, {}, "Activa un apagon total en la ciudad")

ScriptHook.RegisterCommand("clearpolice", function()
	local sw = Script().StateWatcher
	if sw then sw:ClearPolice() end
	SafeNotify("Policia eliminada")
end, {}, "Quita la policia al instante")

ScriptHook.RegisterCommand("ammo", function()
	if type(LooterAddAmmo) == "function" then pcall(LooterAddAmmo) end
	if type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
	if type(LooterAddGrenades) == "function" then pcall(LooterAddGrenades) end
	if type(ReloadWeaponPlayer) == "function" then pcall(ReloadWeaponPlayer) end
	SafeNotify("Municion, BotNet y granadas al 100%")
end, {}, "Rellena municion, bateria BotNet y explosivos")

ScriptHook.RegisterCommand("tag", function()
	if type(TagAllEnemies) == "function" then
		pcall(TagAllEnemies)
		SafeNotify("Enemigos marcados")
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
		SafeNotify(st and "Trafico y Peatones: ON" or "Ciudad Vacia: ON")
		print("World Spawner: " .. tostring(st))
	end
end, {}, "Activa o desactiva el trafico y peatones (ciudad vacia)")

ScriptHook.RegisterCommand("minimap", function(state)
	local on = (string.lower(state or "on") == "on" or state == "1")
	if type(SetMinimapVisibility) == "function" then
		pcall(SetMinimapVisibility, on and 1 or 0)
		SafeNotify(on and "Minimapa: ON" or "Minimapa: OFF")
	end
end, { { name = "on/off", type = CommandArgumentType.String } }, "Muestra u oculta el minimapa (minimap on/off)")

ScriptHook.RegisterCommand("timelapse", function(state)
	local on = (string.lower(state or "on") == "on" or state == "1")
	if on and type(StartTimeLapse) == "function" then
		pcall(StartTimeLapse)
		SafeNotify("Timelapse: ON")
	elseif (not on) and type(StopTimeLapse) == "function" then
		pcall(StopTimeLapse)
		SafeNotify("Timelapse: OFF")
	end
end, { { name = "on/off", type = CommandArgumentType.String } }, "Activa o detiene el timelapse dia/noche (timelapse on/off)")

ScriptHook.RegisterCommand("outfit", function(query)
	if not DedSecOutfitPresets then return end
	local q = string.lower(query or "")
	for _, entry in ipairs(DedSecOutfitPresets) do
		local name, modelPath = unpack(entry)
		if string.find(string.lower(name), q, 1, true) then
			pcall(ScriptHook.SetLocalPlayerGraphicKitModel, modelPath)
			SafeNotify("Traje aplicado: " .. name)
			print("Traje aplicado: " .. name)
			return
		end
	end
	print("No se encontro ningun pack con: " .. tostring(query))
end, { { name = "nombre", type = CommandArgumentType.String } }, "Equipa un pack de ropa (ej: outfit policia, outfit aiden)")

ScriptHook.RegisterCommand("qs", function(slot)
	if type(QuickSave) == "function" then
		QuickSave(slot)
	end
end, { { name = "slot", type = CommandArgumentType.String } }, "Guarda posicion rapida en slot 1-3 (qs 1)")

ScriptHook.RegisterCommand("ql", function(slot)
	if type(QuickLoad) == "function" then
		QuickLoad(slot)
	end
end, { { name = "slot", type = CommandArgumentType.String } }, "Carga posicion rapida de slot 1-3 (ql 1)")

ScriptHook.RegisterCommand("resetplayer", function()
	ResetPlayerSafe()
end, {}, "Restaura el jugador y limpia estados activos")

ScriptHook.RegisterCommand("gc", function()
	RunEntityGC(0)
end, {}, "Limpia todas las entidades spawneadas (+FPS)")

ScriptHook.RegisterCommand("clearents", function()
	RunEntityGC(0)
end, {}, "Elimina todas las entidades spawneadas (Entity GC)")

ScriptHook.RegisterCommand("glitch", function()
	if RealityBender then RealityBender:GlobalPowerGlitch(true) end
end, {}, "Activa Global Power Glitch en la ciudad")

ScriptHook.RegisterCommand("blackoutmax", function()
	if RealityBender then RealityBender:BlackoutMax() end
end, {}, "Lanza BlackoutV2 + Global Power Glitch")

ScriptHook.RegisterCommand("killdrones", function()
	if RealityBender then RealityBender:KillAllDronesAndRC() end
end, {}, "Destruye Drone, Jumper y RC activos")

ScriptHook.RegisterCommand("slowmo", function()
	if RealityBender then RealityBender:SetExtremeSlowMo(0.15) end
end, {}, "Activa Extreme Slow-Mo (0.15x)")

ScriptHook.RegisterCommand("normaltime", function()
	if RealityBender then RealityBender:SetExtremeSlowMo(1.0) end
end, {}, "Restaura el tiempo a velocidad normal (1.0x)")

ScriptHook.RegisterCommand("tagall", function()
	if AIOverlord then AIOverlord:TagAll() end
end, {}, "Marca todos los enemigos cercanos")

ScriptHook.RegisterCommand("vanish", function()
	if AIOverlord then AIOverlord:VanishAllSquads() end
end, {}, "Desvanece todos los escuadrones y patrullas")

ScriptHook.RegisterCommand("clearheat", function()
	if AIOverlord then AIOverlord:ClearHeatTotal() end
end, {}, "Elimina nivel de busqueda y perseguidores")

ScriptHook.RegisterCommand("realgod", function()
	RequireAdmin(function()
		local plyId = GetValidPlayer()
		if not plyId then return end
		local sw = Script().StateWatcher
		sw:SetState("god", true)
		sw:ApplyPlayerGod(plyId, true)
		SafeNotify("Real God Tier: ACTIVADO")
	end)
end, {}, "[ADMIN] Activa invencibilidad real persistente")

ScriptHook.RegisterCommand("ungod", function()
	local plyId = GetValidPlayer()
	if not plyId then return end
	local sw = Script().StateWatcher
	sw:SetState("god", false)
	sw:ApplyPlayerGod(plyId, false)
	SafeNotify("Real God Tier: DESACTIVADO")
end, {}, "Desactiva invencibilidad real")

ScriptHook.RegisterCommand("photomode", function()
	if type(DedSecTogglePhotoMode) == "function" then DedSecTogglePhotoMode() end
end, {}, "Activa o desactiva Modo Foto Pro en 1 clic")

ScriptHook.RegisterCommand("cloneveh", function()
	if type(DedSecCloneTargetVehicle) == "function" then DedSecCloneTargetVehicle() end
end, {}, "Clona delante de ti el vehiculo al que apuntas")

ScriptHook.RegisterCommand("cleanmission", function()
	if type(DedSecClearMissionEnemies) == "function" then DedSecClearMissionEnemies() end
end, {}, "Limpia enemigos y policia de la zona de mision")

ScriptHook.RegisterCommand("status", function()
	print(BuildStatusString())
	local okPly, plyId = pcall(GetLocalPlayerEntityId)
	local x, y, z = 0, 0, 0
	if okPly and plyId and plyId ~= GetInvalidEntityId() then
		_, x = pcall(GetEntityPosition, plyId, 0)
		_, y = pcall(GetEntityPosition, plyId, 1)
		_, z = pcall(GetEntityPosition, plyId, 2)
	end
	print(string.format("SpawnedEnts: %d | Pos: (%.1f, %.1f, %.1f) | Hora: %02d:%02d",
		#(Script().Entities or {}), x or 0, y or 0, z or 0, GetTimeOfDayHour(), GetTimeOfDayMinute()))
end, {}, "Muestra barra de estado, entidades y posicion")
