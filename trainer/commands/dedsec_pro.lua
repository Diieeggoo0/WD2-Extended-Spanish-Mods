-- ============================================================================
-- Comandos de Consola PRO (F1) - DedSec Trainer Pro v5.0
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
