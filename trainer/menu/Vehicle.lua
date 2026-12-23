-- ============================================================================
-- [6] GARAJE DEDSEC - DedSec Trainer Pro v5.1
-- ============================================================================
local function GetCurVeh()
	local plyId = GetLocalPlayerEntityId()
	if plyId == GetInvalidEntityId() then return GetInvalidEntityId() end
	return GetCurrentVehicleEntityId(plyId)
end

local function IsPlayerInVehicle()
	return GetCurVeh() ~= GetInvalidEntityId()
end

Script().WarpIntoSpawnedVehicles = true
Script().VehicleGod = false
local VehMenuRef = nil

function DedSecCleanSpawnedVehicles()
	local ents = Script().Entities or {}
	local count = 0
	for i = #ents, 1, -1 do
		local id = ents[i]
		if id and id ~= GetInvalidEntityId() then
			pcall(RemoveEntity, id)
			count = count + 1
		end
		ents[i] = nil
	end
	ScriptHook.ShowNotification(string.format("Limpiados %d vehiculos spawneados", count))
end

local function SpawnVehByArchetype(name, archetype)
	local pos = GetReticleHitLocation()
	local x, y, z = pos[1], pos[2], pos[3]
	if x == 0 and y == 0 and z == 0 then
		local plyId = GetLocalPlayerEntityId()
		x = GetEntityPosition(plyId, 0) + 4.0
		y = GetEntityPosition(plyId, 1) + 4.0
		z = GetEntityPosition(plyId, 2) + 0.5
	end
	local veh = SpawnEntityFromArchetype(archetype, x, y, z, 0, 0, 0)
	if veh == GetInvalidEntityId() then
		ScriptHook.ShowNotification("No se pudo generar: " .. name)
		return
	end
	if EntityManager then
		EntityManager:Track(veh, name)
	else
		Script().Entities = Script().Entities or {}
		table.insert(Script().Entities, veh)
	end
	SetVehicleLockState(veh, 1)
	if Script().VehicleGod then
		pcall(ActivateInvincibility, veh)
	end
	if Script().WarpIntoSpawnedVehicles then
		ScriptHook.PutPlayerInVehicleDelayed(veh, 200)
	end
	ScriptHook.ShowNotification("Vehiculo generado: " .. name)
end

local function SpawnVehicleMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("SPAWNEAR VEHICULO")
	AddBackButton(menu, VehMenuRef, "<< Atras (Garaje)")
	menu:AddSearch("Buscar coche...", "Escribe el nombre del vehiculo")
	for k, v in pairsByKeys(VehicleArchetype) do
		menu:AddButton(k, "Generar " .. k, function() SpawnVehByArchetype(k, v) end)
	end
	return menu
end

local CustomsRef = nil

local function VehicleLightsCleanMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("LUCES DEL VEHICULO")
	AddBackButton(menu, CustomsRef, "<< Atras (Customs)")

	menu:AddButton("Luces Largas: Encender", "Activa luces largas", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then ScriptHook.EnableVehicleHighBeamLights(v, true) end end)
	menu:AddButton("Luces Largas: Apagar", "Desactiva luces largas", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then ScriptHook.EnableVehicleHighBeamLights(v, false) end end)
	menu:AddButton("Emergencias: Encender", "Activa balizas / emergencias", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then ScriptHook.EnableVehicleEmergencyLight(v, true) end end)
	menu:AddButton("Emergencias: Apagar", "Desactiva balizas / emergencias", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then ScriptHook.EnableVehicleEmergencyLight(v, false) end end)
	menu:AddButton("Foco Policial: Encender", "Enciende el foco lateral", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then ScriptHook.EnableVehicleSpotLight(v, true) end end)
	menu:AddButton("Foco Policial: Apagar", "Apaga el foco lateral", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then ScriptHook.EnableVehicleSpotLight(v, false) end end)
	menu:AddButton("Apagar Todas las Luces y Sirena", "Modo sigilo total", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() and type(TurnAllVehicleLightAndSirenOff) == "function" then pcall(TurnAllVehicleLightAndSirenOff, v) end end)
	return menu
end

local function DedSecCustomsMenu()
	local menu = UI.SimpleMenu()
	CustomsRef = menu
	menu:SetTitle("DEDSEC CUSTOMS (MI COCHE)")
	AddBackButton(menu, VehMenuRef, "<< Atras (Garaje)")

	menu:AddButton("Reparar al 100%", "Repara carroceria y motor al instante", function()
		local v = GetCurVeh()
		if v ~= GetInvalidEntityId() then ScriptHook.RepairVehicle(v); ScriptHook.ShowNotification("Vehiculo reparado al 100%") end
	end)
	menu:AddButton("Enderezar / Voltear Vehiculo", "Pone el coche sobre sus ruedas", function()
		local v = GetCurVeh()
		if v ~= GetInvalidEntityId() then
			local x = GetEntityPosition(v, 0)
			local y = GetEntityPosition(v, 1)
			local z = GetEntityPosition(v, 2)
			local yaw = GetEntityAngle(v, 2)
			pcall(SetEntityPosition, v, x, y, z + 1.2)
			pcall(SetEntityAngle, v, 0, 0, yaw)
			pcall(ScriptHook.RepairVehicle, v)
			ScriptHook.ShowNotification("Vehiculo enderezado")
		end
	end)
	local godIdx = menu:AddCheckbox("Vehiculo Indestructible (Persistente)", "Inmune a choques, balas y cambios coche", function(_, _, _, _, enabled)
		Script().VehicleGod = enabled
		local v = GetCurVeh()
		if v ~= GetInvalidEntityId() then
			if enabled then ActivateInvincibility(v) else RemoveInvincibility(v) end
		end
		ScriptHook.ShowNotification(enabled and "Vehiculo Indestructible: ON" or "Vehiculo Indestructible: OFF")
	end)
	local autoRepIdx = menu:AddCheckbox("Auto-Reparacion Continua", "Repara automaticamente cualquier dano", function(_, _, _, _, enabled)
		Script().StateWatcher:SetState("autoRepair", enabled)
		ScriptHook.ShowNotification(enabled and "Auto-Reparacion: ON" or "Auto-Reparacion: OFF")
	end)
	menu:AddButton("Cambiar Matricula", "Matricula personalizada (max 6 chars)", function()
		UI.SimpleTextInput("Matricula Personalizada", function(success, text)
			if success then
				local v = GetCurVeh()
				if v ~= GetInvalidEntityId() then ScriptHook.SetVehicleLicensePlateText(v, text); ScriptHook.ShowNotification("Matricula: " .. text) end
			end
		end, "Maximo 6 caracteres", 6)
	end)
	local engineIdx = menu:AddCheckbox("Motor Encendido", "Enciende o apaga el motor", function(_, _, _, _, enabled) local v = GetCurVeh(); if v ~= GetInvalidEntityId() then ScriptHook.EnableVehicleEngine(v, enabled) end end)
	local sirenIdx = menu:AddCheckbox("Sirena Policial", "Activa o desactiva la sirena", function(_, _, _, _, enabled) local v = GetCurVeh(); if v ~= GetInvalidEntityId() then ScriptHook.EnableVehicleSiren(v, enabled) end end)
	menu:AddButton("Luces del Vehiculo", "Luces largas, emergencias y foco", Script():CacheMenu(VehicleLightsCleanMenu))
	menu:AddButton("Modo Autonomo (Conduccion IA)", "Convierte tu coche en autonomo", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(SetIsVehicleAutonomous, v, 1); SafeNotify("Vehiculo autonomo: ON") end end)
	menu:AddButton("Desbloquear Puertas", "Abre el cierre centralizado", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(SetVehicleLockState, v, 1); ScriptHook.ShowNotification("Puertas desbloqueadas") end end)
	menu:AddButton("Frenar en Seco", "Detiene el vehiculo inmediatamente", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() and type(ForceVehicleStop) == "function" then pcall(ForceVehicleStop, v) end end)
	menu:AddButton("Activar Alarma", "Hace sonar la alarma del vehiculo", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() and type(ForceVehicleAlaram) == "function" then pcall(ForceVehicleAlaram, v) end end)
	menu:AddButton("Explotar Vehiculo", "Detona el vehiculo actual", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() and type(ExplodeVehicle) == "function" then pcall(ExplodeVehicle, v) end end)

	menu:OnUpdate(function()
		local v = GetCurVeh()
		local inVeh = (v ~= GetInvalidEntityId())
		menu:SetChecked(godIdx, Script().VehicleGod == true)
		menu:SetChecked(autoRepIdx, Script().StateWatcher:GetState("autoRepair") == true)
		menu:SetChecked(engineIdx, inVeh and ScriptHook.IsVehicleEngineEnabled(v) or false)
		menu:SetChecked(sirenIdx, inVeh and ScriptHook.IsVehicleSirenEnabled(v) or false)
	end)
	return menu
end

local function VehicleMenu()
	local menu = UI.SimpleMenu()
	VehMenuRef = menu
	menu:SetTitle("[6] GARAJE DEDSEC")
	AddBackButton(menu)

	local warpIdx = menu:AddCheckbox("Entrar al Spawnear", "Te sube automaticamente al coche", function(_, _, _, _, enabled) Script().WarpIntoSpawnedVehicles = enabled end)
	menu:AddButton("Spawnear Vehiculo (Buscador)", "Cualquier coche, moto, barco o avion", Script():CacheMenu(SpawnVehicleMenu))
	local customsIdx = menu:AddButton("DedSec Customs (Mi Vehiculo)", "Reparar, voltear, matricula y luces", Script():CacheMenu(DedSecCustomsMenu))
	menu:AddButton("Limpiar Vehiculos Spawneados", "Elimina los coches generados (+FPS)", DedSecCleanSpawnedVehicles)

	menu:OnUpdate(function()
		menu:SetChecked(warpIdx, Script().WarpIntoSpawnedVehicles)
		menu:SetEntryEnabled(customsIdx, IsPlayerInVehicle())
	end)
	return menu
end

table.insert(SimpleTrainerMenuItems, { "[6] Garaje DedSec", "Spawnear, voltear, auto-reparar y mas", Script():CacheMenu(VehicleMenu) })
