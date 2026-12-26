-- ============================================================================
-- Comandos de Consola PRO (F1) - DedSec Trainer Pro v7.3.0
-- ============================================================================

ScriptHook.RegisterCommand("admin", function()
	SafeNotify("Modo Solitario: acceso completo activo")
	print("DedSec Trainer Pro: acceso completo activo en modo Solitario.")
end, {}, "Confirma acceso completo en modo Solitario")

ScriptHook.RegisterCommand("god", function(state)
	local plyId = GetValidPlayer()
	if not plyId then return end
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
end, { { name = "on/off", type = CommandArgumentType.String } }, "Activa/desactiva Modo Dios persistente")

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
	local plyId = GetValidPlayer()
	if not plyId then return end
	if type(UnspawnAllPedestriansInRadius) == "function" then
		pcall(UnspawnAllPedestriansInRadius, plyId, 80.0)
		SafeNotify("Peatones cercanos eliminados")
	end
end, {}, "Limpia peatones cercanos (80m)")

ScriptHook.RegisterCommand("wanted", function(levelStr)
	local plyId = GetValidPlayer()
	if not plyId then return end
	local lvl = tonumber(levelStr)
	if not lvl then
		print("Uso: wanted <0-5>")
		return
	end
	if lvl < 0 then lvl = 0 end
	if lvl > 5 then lvl = 5 end
	local policeId = (Fractions and Fractions["Police"]) or 0
	if lvl == 0 then
		Script().StateWatcher:ClearAllSearch(plyId)
		SafeNotify("Busqueda limpia (Poli/Seg/Bandas)")
	else
		pcall(ScriptHook.SetHeatLevel, policeId, lvl)
		SafeNotify("Nivel de busqueda: " .. tostring(lvl))
	end
end, { { name = "nivel", type = CommandArgumentType.String } }, "Ajusta nivel de policia (0 limpia toda busqueda)")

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
	local plyId = GetValidPlayer()
	if not plyId then return end
	local sw = Script().StateWatcher
	sw:SetState("god", true)
	sw:ApplyPlayerGod(plyId, true)
	SafeNotify("Real God Tier: ACTIVADO")
end, {}, "Activa invencibilidad real persistente")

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

ScriptHook.RegisterCommand("camreset", function()
	pcall(ScriptHook.CameraReset)
	if type(ResetCameraPosition) == "function" then pcall(ResetCameraPosition) end
	SafeNotify("Camara restaurada")
end, {}, "Restaura la camara detras de Marcus")

ScriptHook.RegisterCommand("tp", function(query)
	local q = string.lower(tostring(query or ""))
	if #q == 0 then
		print("Uso: tp <lugar> (ej: tp alcatraz, tp auto, tp golden, tp nudle)")
		return
	end
	local function rec(name, x, y, z)
		if type(DedSecRecordRecentTeleport) == "function" then
			DedSecRecordRecentTeleport(name, x, y, z)
		end
	end
	-- 0. Mis Lugares Favoritos guardados en disco
	if Storage and Storage.Data and type(Storage.Data.CustomTeleports) == "table" then
		for _, ct in ipairs(Storage.Data.CustomTeleports) do
			if ct.name and string.find(string.lower(ct.name), q, 1, true) then
				pcall(ScriptHook.Teleport, ct.x, ct.y, ct.z)
				rec(ct.name, ct.x, ct.y, ct.z)
				SafeNotify("TP Favorito: " .. ct.name)
				print("TP Favorito -> " .. ct.name)
				return
			end
		end
	end
	-- 1. Concesionarios y Bases Clave
	if DedSecKeyLocations then
		for _, loc in ipairs(DedSecKeyLocations) do
			if string.find(string.lower(loc[1]), q, 1, true) then
				pcall(ScriptHook.Teleport, loc[2], loc[3], loc[4])
				rec(loc[1], loc[2], loc[3], loc[4])
				SafeNotify("TP: " .. loc[1])
				print("TP -> " .. loc[1])
				return
			end
		end
	end
	-- 2. Barrios y Monumentos del Mapa (80+ MapIcon.AreaOfInterest)
	if type(DedSecGetMapAreaIcons) == "function" then
		for _, entry in ipairs(DedSecGetMapAreaIcons()) do
			if string.find(string.lower(entry[1]), q, 1, true) then
				pcall(ScriptHook.Teleport, entry[2], entry[3], entry[4])
				rec(entry[1], entry[2], entry[3], entry[4])
				SafeNotify("TP: " .. entry[1])
				print("TP Mapa -> " .. entry[1])
				return
			end
		end
	end
	-- 3. Lugares de San Francisco
	if TeleportSpots then
		for _, spot in pairs(TeleportSpots) do
			local name, pos = spot[1], spot[2]
			if name and pos and string.find(string.lower(name), q, 1, true) then
				pcall(ScriptHook.Teleport, pos[1], pos[2], pos[3])
				rec(name, pos[1], pos[2], pos[3])
				SafeNotify("TP: " .. name)
				print("TP -> " .. name)
				return
			end
		end
	end
	-- 4. Interiores secretos (DATA)
	if DATA then
		for _, locs in pairs(DATA) do
			for locName, locData in pairs(locs) do
				if string.find(string.lower(locName), q, 1, true) then
					local layer, x, y, z, is_mission = unpack(locData)
					if layer and tablelength(layer) > 0 and Script().tp_state then
						local n = tablelength(layer)
						for idx, l in pairsByKeys(layer) do
							if idx == n then Script().tp_state:LoadLayer_and_tp(l, x, y, z, is_mission)
							else Script().tp_state:LoadLayer(l) end
						end
					else
						pcall(ScriptHook.Teleport, x, y, z)
					end
					rec(locName, x, y, z)
					SafeNotify("TP Interior: " .. locName)
					print("TP Interior -> " .. locName)
					return
				end
			end
		end
	end
	print("Lugar no encontrado para: " .. q)
	SafeNotify("TP no encontrado: " .. q)
end, { { name = "lugar", type = CommandArgumentType.String } }, "Teletransporte por nombre (favoritos, mapa, SF e interiores)")

ScriptHook.RegisterCommand("profile", function(slotStr)
	local s = tonumber(slotStr)
	if not s or s < 1 or s > 3 then
		print("Uso: profile <1-3>")
		return
	end
	if type(DedSecLoadProfileSlot) == "function" then
		DedSecLoadProfileSlot(math.floor(s))
	end
end, { { name = "slot", type = CommandArgumentType.String } }, "Carga un perfil guardado (profile 1..3)")

ScriptHook.RegisterCommand("favveh", function(query)
	if type(DedSecSpawnFavoriteVehicle) == "function" then
		DedSecSpawnFavoriteVehicle(query)
	end
end, { { name = "nombre", type = CommandArgumentType.String } }, "Spawnea un vehiculo favorito guardado por nombre")

ScriptHook.RegisterCommand("photo", function(preset)
	if type(DedSecApplyPhotoPreset) == "function" then
		if not DedSecApplyPhotoPreset(preset) then
			print("Presets foto: sunset, neon, fog, noon, storm, reset")
			SafeNotify("Presets: sunset, neon, fog, noon, storm, reset")
		end
	end
end, { { name = "preset", type = CommandArgumentType.String } }, "Aplica atmosfera de Estudio Foto Pro (sunset/neon/fog/noon/storm/reset)")

ScriptHook.RegisterCommand("hudbar", function()
	if Storage and Storage.Data then
		Storage.Data.ShowTelemetryHUD = not (Storage.Data.ShowTelemetryHUD == true)
		Storage:Save()
		SafeNotify(Storage.Data.ShowTelemetryHUD and "Mini HUD Telemetria: ON" or "Mini HUD Telemetria: OFF")
	end
end, {}, "Activa o desactiva la barra Mini HUD de telemetria")

ScriptHook.RegisterCommand("uiscale", function(val)
	local sc = tonumber(val)
	if sc and type(DedSecSetUIScale) == "function" and DedSecSetUIScale(sc, true) then
		SafeNotify(string.format("Escala UI: %d%%", math.floor(sc * 100 + 0.5)))
	else
		print("Uso: uiscale <0.85 | 1.0 | 1.15>")
		SafeNotify("Escala valida: 0.75 a 1.35")
	end
end, { { name = "escala", type = CommandArgumentType.String } }, "Cambia la escala de la interfaz (ej: uiscale 0.85, 1.0, 1.15)")

ScriptHook.RegisterCommand("mycar", function()
	if type(DedSecTeleportToLastVehicle) == "function" then
		DedSecTeleportToLastVehicle()
	end
end, {}, "Te teletransporta de vuelta a tu ultimo vehiculo conducido")

ScriptHook.RegisterCommand("rep", function(amount)
	local pts = tonumber(amount)
	if not pts then
		print("Uso: rep <cantidad> (ej: rep 500, rep -250)")
		return
	end
	if type(DedSecAddReputation) == "function" then
		DedSecAddReputation(pts)
	end
end, { { name = "puntos", type = CommandArgumentType.String } }, "Suma o resta Reputacion WD2E en vivo (ej: rep 500, rep -100)")

ScriptHook.RegisterCommand("repbar", function()
	if type(DedSecShowReputation) == "function" then
		DedSecShowReputation()
	end
end, {}, "Muestra la barra y estado actual de Reputacion WD2E")

ScriptHook.RegisterCommand("rp", function(amount)
	if type(DedSecGiveRP) == "function" then
		DedSecGiveRP(tonumber(amount) or 100)
	end
end, { { name = "puntos", type = CommandArgumentType.String } }, "Anade Puntos de Investigacion (ej: rp 100)")

ScriptHook.RegisterCommand("followers", function(amount)
	if type(DedSecGiveFollowers) == "function" then
		DedSecGiveFollowers(tonumber(amount) or 250000)
	end
end, { { name = "cantidad", type = CommandArgumentType.String } }, "Anade Seguidores / Rango Recluta (ej: followers 1000000)")

ScriptHook.RegisterCommand("perks", function(mode)
	local m = string.lower(tostring(mode or "on"))
	local val = (m == "off" or m == "0") and 0 or ((m == "normal" or m == "1") and 1 or 2)
	if type(DedSecSetAllWD2EPerks) == "function" then
		DedSecSetAllWD2EPerks(val)
	end
end, { { name = "on/normal/off", type = CommandArgumentType.String } }, "Controla las 41 ventajas WD2E (perks on|normal|off)")

ScriptHook.RegisterCommand("cooprank", function(mult)
	if type(DedSecGiveLeaderboardPoints) == "function" then
		DedSecGiveLeaderboardPoints("coop", tonumber(mult) or 10, false)
	end
end, { { name = "veces", type = CommandArgumentType.String } }, "Otorga puntos de clasificacion Operaciones Coop. (ej: cooprank 10)")

ScriptHook.RegisterCommand("rankall", function()
	if type(DedSecGiveLeaderboardPoints) == "function" then
		DedSecGiveLeaderboardPoints("coop", 10, true)
		DedSecGiveLeaderboardPoints("hacking", 10, true)
		DedSecGiveLeaderboardPoints("bounty", 10, true)
		DedSecGiveLeaderboardPoints("showdown", 10, true)
		SafeNotify("Puntos de Clasificacion (x10) en todos los modos", "on")
	end
end, {}, "Otorga puntos de clasificacion x10 en Coop, Hackeo, Bounty y Showd0wn")

ScriptHook.RegisterCommand("duty", function()
	if SFPDMod then SFPDMod:ToggleDuty() end
end, {}, "Entra o sale de servicio SFPD (modo LSPDFR)")

ScriptHook.RegisterCommand("call", function(kind)
	if SFPDMod then SFPDMod:TriggerCallout((kind and #kind > 0) and kind or nil) end
end, {}, "Lanza un aviso policial SFPD por radio ahora")

ScriptHook.RegisterCommand("stop", function()
	if SFPDMod then SFPDMod:TrafficStopTarget() end
end, {}, "Da el alto (10-11) al vehiculo al que apuntas")

ScriptHook.RegisterCommand("arrest", function()
	if SFPDMod then SFPDMod:ArrestTarget() end
end, {}, "Arresta o neutraliza al sospechoso en tu mira")

ScriptHook.RegisterCommand("backup", function()
	if SFPDMod then SFPDMod:CallBackup() end
end, {}, "Pide refuerzos SFPD (patrulla de apoyo IA)")

ScriptHook.RegisterCommand("code3", function()
	if SFPDMod then SFPDMod:ToggleCode3() end
end, {}, "Enciende o apaga sirena, balizas y foco policial")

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
