-- ============================================================================
-- [2] PODERES DEDSEC (HACKEO EN VIVO) - DedSec Trainer Pro v5.1
-- ============================================================================
function DedSecExplodeTarget()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ent = GetReticleHitEntity()
	if ent == nil or ent == GetInvalidEntityId() then
		ScriptHook.ShowNotification("Apunta a un vehiculo primero")
		return
	end
	if type(ExplodeVehicle) == "function" then
		pcall(ExplodeVehicle, ent)
		ScriptHook.ShowNotification("BOOM! Vehiculo objetivo detonado")
	end
end

function DedSecEnterTargetVehicle()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ent = GetReticleHitEntity()
	if ent == nil or ent == GetInvalidEntityId() then
		ScriptHook.ShowNotification("Apunta a un vehiculo primero")
		return
	end
	pcall(SetVehicleLockState, ent, 1)
	ScriptHook.PutPlayerInVehicleDelayed(ent, 100)
	ScriptHook.ShowNotification("Subiendo al vehiculo objetivo...")
end

local function DedSecRepairTarget()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ent = GetReticleHitEntity()
	if ent == nil or ent == GetInvalidEntityId() then
		ScriptHook.ShowNotification("Apunta a un vehiculo primero")
		return
	end
	pcall(ScriptHook.RepairVehicle, ent)
	ScriptHook.ShowNotification("Vehiculo objetivo reparado al 100%")
end

local function DedSecPowersMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[2] PODERES DEDSEC (HACKEO)")
	AddBackButton(menu)

	menu:AddButton("Explotar Vehiculo al que Apuntas", "Detona el coche en tu mira al instante", DedSecExplodeTarget)
	menu:AddButton("Subirse al Vehiculo que Apuntas", "Te teletransporta dentro del coche", DedSecEnterTargetVehicle)
	menu:AddButton("Reparar Vehiculo al que Apuntas", "Repara al 100% el coche de tu mira", DedSecRepairTarget)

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

	menu:AddButton("Restaurar Electricidad (Fin Blackout)", "Enciende toda la red electrica", function()
		if type(EndAllBlackoutsAfterFinished) == "function" then pcall(EndAllBlackoutsAfterFinished) end
		if type(ForceElectricPowerOn) == "function" then pcall(ForceElectricPowerOn) end
		ScriptHook.ShowNotification("Electricidad restaurada")
	end)

	menu:AddButton("Glitch Electrico Global: ACTIVAR", "Sobrecarga visual en toda la red", function()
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

table.insert(SimpleTrainerMenuItems, { "[2] Poderes DedSec", "Mira explosiva, blackout y hackeo", Script():CacheMenu(DedSecPowersMenu) })
