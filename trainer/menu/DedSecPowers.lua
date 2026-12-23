-- ============================================================================
-- [2] PODERES DEDSEC (HACKEO EN VIVO) - DedSec Trainer Pro v5.0
-- ============================================================================
local function DedSecPowersMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[2] PODERES DEDSEC (HACKEO)")
	AddBackButton(menu)

	menu:AddButton("Apagon Total de la Ciudad (Blackout)", "Corta la energia en toda la zona", function()
		local ok = false
		if type(StartBlackoutV2) == "function" then
			ok = pcall(StartBlackoutV2)
		end
		if not ok and type(StartBlackout) == "function" then
			ok = pcall(StartBlackout)
		end
		ScriptHook.ShowNotification(ok and "BLACKOUT: Apagon activado!" or "Blackout no disponible aqui")
	end)

	menu:AddButton("Terminar Apagones Activos", "Restaura la electricidad de la ciudad", function()
		if type(EndAllBlackoutsAfterFinished) == "function" then
			pcall(EndAllBlackoutsAfterFinished)
		end
		ScriptHook.ShowNotification("Electricidad restaurada")
	end)

	menu:AddButton("Glitch Electrico Global: ACTIVAR", "Efecto de sobrecarga en toda la red", function()
		if type(StartGlobalPowerGlitch) == "function" then
			pcall(StartGlobalPowerGlitch)
			ScriptHook.ShowNotification("Glitch Electrico Global: ON")
		end
	end)

	menu:AddButton("Glitch Electrico Global: DETENER", "Detiene el glitch electrico", function()
		if type(StopGlobalPowerGlitch) == "function" then
			pcall(StopGlobalPowerGlitch)
			ScriptHook.ShowNotification("Glitch Electrico Global: OFF")
		end
	end)

	menu:AddButton("Marcar Todos los Enemigos Cercanos", "Etiqueta enemigos a traves de paredes", function()
		if type(TagAllEnemies) == "function" then
			pcall(TagAllEnemies)
			ScriptHook.ShowNotification("Enemigos marcados en el radar")
		end
	end)

	menu:AddButton("Recargar BotNet + Municion + Granadas", "Rellena todo tu equipo al 100%", function()
		if type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
		if type(LooterAddAmmo) == "function" then pcall(LooterAddAmmo) end
		if type(LooterAddGrenades) == "function" then pcall(LooterAddGrenades) end
		if type(ReloadWeaponPlayer) == "function" then pcall(ReloadWeaponPlayer) end
		ScriptHook.ShowNotification("BotNet, municion y explosivos al 100%")
	end)

	menu:AddButton("Desvanecer Escuadrones Enemigos", "Elimina refuerzos y patrullas activas", function()
		if type(SquadForceVanishAll) == "function" then
			pcall(SquadForceVanishAll)
			ScriptHook.ShowNotification("Escuadrones cercanos eliminados")
		end
	end)

	menu:AddButton("Limpiar Peatones Cercanos (80m)", "Despeja la calle para fotos o carreras", function()
		local plyId = GetLocalPlayerEntityId()
		if plyId ~= GetInvalidEntityId() and type(UnspawnAllPedestriansInRadius) == "function" then
			local x = GetEntityPosition(plyId, 0)
			local y = GetEntityPosition(plyId, 1)
			local z = GetEntityPosition(plyId, 2)
			pcall(UnspawnAllPedestriansInRadius, x, y, z, 80.0)
			ScriptHook.ShowNotification("Peatones cercanos limpiados")
		end
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[2] Poderes DedSec", "Blackout, glitch, marcar enemigos y mas", Script():CacheMenu(DedSecPowersMenu) })
