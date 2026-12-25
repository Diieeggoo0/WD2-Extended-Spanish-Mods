-- ============================================================================
-- [6] GARAJE DEDSEC (SHOWROOM 3D + TALLER DE PARTES) - DedSec Trainer Pro v6.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local function GetCurVeh()
	local plyId = GetValidPlayer()
	if not plyId then return GetInvalidEntityId() end
	local ok, v = pcall(GetCurrentVehicleEntityId, plyId)
	if not ok or not v then return GetInvalidEntityId() end
	return v
end

local function IsPlayerInVehicle()
	return GetCurVeh() ~= GetInvalidEntityId()
end

Script().WarpIntoSpawnedVehicles = true
Script().VehicleGod = false
Script().PreviewMode3D = true
local PreviewVehId = nil
local PreviewVehName = nil
local VehAutonomousState = false
local VehMenuRef = nil

local function ClearPreviewVehicle()
	if PreviewVehId and PreviewVehId ~= GetInvalidEntityId() then
		pcall(RemoveEntity, PreviewVehId)
	end
	PreviewVehId = nil
	PreviewVehName = nil
end

function DedSecCleanSpawnedVehicles()
	ClearPreviewVehicle()
	RunEntityGC(0)
end

local function GetFrontCoords(dist)
	local plyId = GetValidPlayer()
	if not plyId then return nil end
	local _, x = pcall(GetEntityPosition, plyId, 0)
	local _, y = pcall(GetEntityPosition, plyId, 1)
	local _, z = pcall(GetEntityPosition, plyId, 2)
	local _, yaw = pcall(GetEntityAngle, plyId, 2)
	local rad = math.rad(yaw or 0)
	local d = dist or 6.0
	return (x or 0) + math.cos(rad) * d, (y or 0) + math.sin(rad) * d, (z or 0) + 0.5, (yaw or 0)
end

local function SpawnVehByArchetype(name, archetype)
	-- Si esta activo Showroom 3D, primero muestra vista previa delante de ti
	if Script().PreviewMode3D then
		ClearPreviewVehicle()
		local x, y, z, yaw = GetFrontCoords(6.5)
		if not x then return end
		local ok, veh = pcall(SpawnEntityFromArchetype, archetype, x, y, z, 0, 0, yaw + 90)
		if not ok or not veh or veh == GetInvalidEntityId() then
			SafeNotify("No se pudo previsualizar: " .. name)
			return
		end
		pcall(SetVehicleLockState, veh, 1)
		pcall(ScriptHook.EnableVehicleEngine, veh, true)
		PreviewVehId = veh
		PreviewVehName = name
		SafeNotify("Vista 3D: " .. name .. " (Confirma abajo)")
		return
	end

	local pos = GetReticleHitLocation()
	local x, y, z = pos[1], pos[2], pos[3]
	if x == 0 and y == 0 and z == 0 then
		x, y, z = GetFrontCoords(5.5)
	end
	if not x then return end
	local ok, veh = pcall(SpawnEntityFromArchetype, archetype, x, y, z, 0, 0, 0)
	if not ok or not veh or veh == GetInvalidEntityId() then
		SafeNotify("No se pudo generar: " .. name)
		return
	end
	if EntityManager then EntityManager:Track(veh, name) end
	pcall(SetVehicleLockState, veh, 1)
	if Script().VehicleGod then pcall(ActivateInvincibility, veh) end
	if Script().WarpIntoSpawnedVehicles then pcall(ScriptHook.PutPlayerInVehicleDelayed, veh, 200) end
	SafeNotify("Vehiculo generado: " .. name)
end

local function ConfirmPreviewVehicle()
	if not PreviewVehId or PreviewVehId == GetInvalidEntityId() then
		SafeNotify("Elige primero un vehiculo en Showroom")
		return
	end
	local veh = PreviewVehId
	local name = PreviewVehName or "Vehiculo"
	PreviewVehId = nil
	PreviewVehName = nil
	if EntityManager then EntityManager:Track(veh, name) end
	if Script().VehicleGod then pcall(ActivateInvincibility, veh) end
	if Script().WarpIntoSpawnedVehicles then
		pcall(ScriptHook.PutPlayerInVehicleDelayed, veh, 150)
	end
	SafeNotify("Confirmado: " .. name)
end

function DedSecCloneTargetVehicle()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ok, ent = pcall(GetReticleHitEntity)
	if not ok or not ent or ent == GetInvalidEntityId() then
		SafeNotify("Apunta a un coche primero")
		return
	end
	local okHash, hash = pcall(ScriptHook.GetArchetypeHashByEntityId, ent)
	if not okHash or not hash then
		SafeNotify("No se pudo leer el coche")
		return
	end
	local x, y, z = GetFrontCoords(6.0)
	if not x then return end
	local okSp, veh = pcall(ScriptHook.SpawnEntityFromArchetypeHash, hash, x, y, z, 0, 0, 0)
	if okSp and veh and veh ~= GetInvalidEntityId() then
		if EntityManager then EntityManager:Track(veh, "Clon_" .. tostring(hash)) end
		pcall(SetVehicleLockState, veh, 1)
		if Script().WarpIntoSpawnedVehicles then pcall(ScriptHook.PutPlayerInVehicleDelayed, veh, 200) end
		SafeNotify("Vehiculo clonado al instante")
	else
		SafeNotify("Error al clonar vehiculo")
	end
end

local function BuildFilteredVehicleMenu(title, filterFn, parentMenu)
	local menu = UI.SimpleMenu()
	menu:SetTitle(title)
	AddBackButton(menu, parentMenu or VehMenuRef, "<< Atras (Garaje)")
	menu:AddSearch("Buscar coche...", "Escribe el nombre del vehiculo")
	menu:AddButton(">> CONFIRMAR VISTA PREVIA 3D", "Quedarte y subir al coche mostrado", ConfirmPreviewVehicle)
	menu:AddButton("Cancelar Vista Previa 3D", "Elimina el coche de muestra", function()
		ClearPreviewVehicle()
		SafeNotify("Vista previa cancelada")
	end)
	for k, v in pairsByKeys(VehicleArchetype) do
		if filterFn == nil or filterFn(string.lower(k)) then
			menu:AddButton(k, "Ver / Generar " .. k, function() SpawnVehByArchetype(k, v) end)
		end
	end
	return menu
end

local SpawnerCatRef = nil
local function SpawnCategoriesMenu()
	local menu = UI.SimpleMenu()
	SpawnerCatRef = menu
	menu:SetTitle("SHOWROOM 3D / SPAWNER")
	AddBackButton(menu, VehMenuRef, "<< Atras (Garaje)")

	local prevIdx = menu:AddCheckbox("Vista Previa 3D antes de Subir", "Muestra el coche delante para verlo", function(_, _, _, _, en)
		Script().PreviewMode3D = en
		if not en then ClearPreviewVehicle() end
		SafeNotify(en and "Showroom 3D: ON" or "Spawn Directo: ON")
	end)
	menu:AddButton(">> CONFIRMAR COCHE EN VISTA 3D", "Sube y guarda el coche previsualizado", ConfirmPreviewVehicle)
	menu:AddButton("Todos los Vehiculos (Buscador)", "Lista completa con vista previa 3D", Script():CacheMenu(function()
		return BuildFilteredVehicleMenu("TODOS LOS VEHICULOS", nil, SpawnerCatRef)
	end))
	menu:AddButton("Deportivos y Supercoches", "Speed, Agile, Racing, Sport", Script():CacheMenu(function()
		return BuildFilteredVehicleMenu("DEPORTIVOS", function(s) return s:find("speed") or s:find("agile") or s:find("sport") or s:find("race") end, SpawnerCatRef)
	end))
	menu:AddButton("Muscle y Clasicos", "Muscle, Retro, Lowrider", Script():CacheMenu(function()
		return BuildFilteredVehicleMenu("MUSCLE / CLASICOS", function(s) return s:find("muscle") or s:find("retro") or s:find("lowrider") end, SpawnerCatRef)
	end))
	menu:AddButton("Motos y Offroad", "Bikes, Motocross, Offroad, Truck", Script():CacheMenu(function()
		return BuildFilteredVehicleMenu("MOTOS Y OFFROAD", function(s) return s:find("bike") or s:find("moto") or s:find("offroad") or s:find("truck") end, SpawnerCatRef)
	end))
	menu:AddButton("Policia y Emergencias", "Police, SWAT, Ambulance, Fire", Script():CacheMenu(function()
		return BuildFilteredVehicleMenu("POLICIA / EMERGENCIAS", function(s) return s:find("police") or s:find("swat") or s:find("ambulance") or s:find("fire") or s:find("fbi") end, SpawnerCatRef)
	end))
	menu:AddButton("Barcos y Embarcaciones", "Boats, Sailboats, Yacht", Script():CacheMenu(function()
		return BuildFilteredVehicleMenu("BARCOS", function(s) return s:find("boat") or s:find("yacht") or s:find("sail") or s:find("ship") end, SpawnerCatRef)
	end))

	menu:OnUpdate(function()
		menu:SetChecked(prevIdx, Script().PreviewMode3D == true)
	end)
	return menu
end

local CustomsRef = nil

-- Taller Real de Partes del Vehiculo (GetVehiclePartCount / SetVehiclePartPosition/Rotation)
local function PartAdjustSubmenu(partIdx, partHash, parentMenu)
	local sub = UI.SimpleMenu()
	sub:SetTitle(string.format("PARTE #%d", partIdx))
	AddBackButton(sub, parentMenu, "<< Atras (Partes)")

	local function MovePart(dx, dy, dz, msg)
		local v = GetCurVeh()
		if v == GetInvalidEntityId() then return end
		local ok, pos = pcall(ScriptHook.GetVehiclePartPosition, v, partIdx)
		if ok and type(pos) == "table" then
			pcall(ScriptHook.SetVehiclePartPosition, v, partIdx, (pos[1] or 0) + dx, (pos[2] or 0) + dy, (pos[3] or 0) + dz)
			SafeNotify(msg)
		end
	end

	local function RotatePart(rx, ry, rz, msg)
		local v = GetCurVeh()
		if v == GetInvalidEntityId() then return end
		local ok, rot = pcall(ScriptHook.GetVehiclePartRotation, v, partIdx)
		if ok and type(rot) == "table" then
			pcall(ScriptHook.SetVehiclePartRotation, v, partIdx, (rot[1] or 0) + rx, (rot[2] or 0) + ry, (rot[3] or 0) + rz)
			SafeNotify(msg)
		end
	end

	sub:AddButton("Elevar Parte (+0.25m Z)", "Sube aleron/capo/parachoques", function() MovePart(0, 0, 0.25, "Parte elevada +0.25m") end)
	sub:AddButton("Bajar Parte (-0.25m Z)", "Baja la parte seleccionada", function() MovePart(0, 0, -0.25, "Parte bajada -0.25m") end)
	sub:AddButton("Adelantar (+0.25m Y)", "Mueve hacia delante", function() MovePart(0, 0.25, 0, "Parte adelantada") end)
	sub:AddButton("Retrasar (-0.25m Y)", "Mueve hacia atras", function() MovePart(0, -0.25, 0, "Parte retrasada") end)
	sub:AddButton("Abrir / Inclinar (+30 deg)", "Abre puerta/capo/aleron", function() RotatePart(0.5, 0, 0, "Parte inclinada") end)
	sub:AddButton("Desmontar / Ocultar Parte", "Quita parachoques/capo/puerta", function() MovePart(0, 0, -25.0, "Parte desmontada") end)
	sub:AddButton("Restaurar Todas las Partes", "Repara y recoloca todo original", function()
		local v = GetCurVeh()
		if v ~= GetInvalidEntityId() then pcall(ScriptHook.RepairVehicle, v); SafeNotify("Partes restauradas") end
	end)
	return sub
end

local function VehiclePartsTunerMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("TALLER DE PARTES (TUNEO)")
	AddBackButton(menu, CustomsRef, "<< Atras (Customs)")

	local v = GetCurVeh()
	if v == GetInvalidEntityId() then
		menu:AddButton("(Sube a un vehiculo primero)", "Necesitas estar dentro del coche", function() end)
		return menu
	end

	local okCnt, count = pcall(ScriptHook.GetVehiclePartCount, v)
	count = (okCnt and type(count) == "number") and count or 0

	menu:AddButton("Restaurar Todo (Reparar Chasis)", "Recoloca todas las partes", function()
		local cv = GetCurVeh()
		if cv ~= GetInvalidEntityId() then pcall(ScriptHook.RepairVehicle, cv); SafeNotify("Chasis restaurado") end
	end)
	menu:AddButton("Desbloquear 75+ Pinturas Oficiales", "Disponible en app Coche a la Carta", function()
		if ItemVehicleDecals then
			local n = 0
			for _, id in pairs(ItemVehicleDecals) do
				if type(id) == "string" then pcall(ScriptHook.AddInventoryItem, id, 1); n = n + 1 end
			end
			SafeNotify(string.format("Desbloqueadas %d pinturas", n))
		end
	end)

	if count == 0 then
		menu:AddButton("(Este vehiculo no expone partes)", "Prueba con otro coche", function() end)
	else
		local maxShow = math.min(count, 24)
		for i = 0, maxShow - 1 do
			local okH, h = pcall(ScriptHook.GetVehiclePartHash, v, i)
			local label = string.format("Parte #%d (%s)", i, okH and tostring(h) or "Part")
			menu:AddButton(label, "Mover, inclinar o desmontar parte", function()
				return PartAdjustSubmenu(i, h, menu)
			end)
		end
	end
	return menu
end

local function VehicleLightsCleanMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("LUCES DEL VEHICULO")
	AddBackButton(menu, CustomsRef, "<< Atras (Customs)")

	menu:AddButton("Luces Largas: Encender", "Activa luces largas", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ScriptHook.EnableVehicleHighBeamLights, v, true) end end)
	menu:AddButton("Luces Largas: Apagar", "Desactiva luces largas", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ScriptHook.EnableVehicleHighBeamLights, v, false) end end)
	menu:AddButton("Emergencias: Encender", "Activa balizas / emergencias", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ScriptHook.EnableVehicleEmergencyLight, v, true) end end)
	menu:AddButton("Emergencias: Apagar", "Desactiva balizas / emergencias", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ScriptHook.EnableVehicleEmergencyLight, v, false) end end)
	menu:AddButton("Foco Policial: Encender", "Enciende el foco lateral", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ScriptHook.EnableVehicleSpotLight, v, true) end end)
	menu:AddButton("Foco Policial: Apagar", "Apaga el foco lateral", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ScriptHook.EnableVehicleSpotLight, v, false) end end)
	menu:AddButton("Apagar Todas las Luces y Sirena", "Modo sigilo total", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(TurnAllVehicleLightAndSirenOff, v) end end)
	return menu
end

local function DedSecCustomsMenu()
	local menu = UI.SimpleMenu()
	CustomsRef = menu
	menu:SetTitle("DEDSEC CUSTOMS (TUNEO)")
	AddBackButton(menu, VehMenuRef, "<< Atras (Garaje)")

	menu:AddButton("Taller de Partes (Parachoques/Capo)", "Ajustar, abrir o desmontar partes", VehiclePartsTunerMenu)
	menu:AddButton("Reparar al 100%", "Repara carroceria y motor", function()
		local v = GetCurVeh()
		if v ~= GetInvalidEntityId() then pcall(ScriptHook.RepairVehicle, v); SafeNotify("Vehiculo reparado 100%") end
	end)
	menu:AddButton("Enderezar / Voltear Vehiculo", "Pone el coche sobre sus ruedas", function()
		local v = GetCurVeh()
		if v ~= GetInvalidEntityId() then
			local _, x = pcall(GetEntityPosition, v, 0)
			local _, y = pcall(GetEntityPosition, v, 1)
			local _, z = pcall(GetEntityPosition, v, 2)
			local _, yaw = pcall(GetEntityAngle, v, 2)
			pcall(SetEntityPosition, v, x, y, (z or 0) + 1.2)
			pcall(SetEntityAngle, v, 0, 0, yaw or 0)
			pcall(ScriptHook.RepairVehicle, v)
			SafeNotify("Vehiculo enderezado")
		end
	end)
	local godIdx = menu:AddCheckbox("Vehiculo Indestructible", "Inmune a choques y balas", function(_, _, _, _, enabled)
		Script().VehicleGod = enabled
		local v = GetCurVeh()
		if v ~= GetInvalidEntityId() then
			if enabled then pcall(ActivateInvincibility, v) else pcall(RemoveInvincibility, v) end
		end
		SafeNotify(enabled and "Vehiculo Indestructible: ON" or "Vehiculo Indestructible: OFF")
	end)
	local autoRepIdx = menu:AddCheckbox("Auto-Reparacion Continua", "Repara cualquier dano al instante", function(_, _, _, _, enabled)
		Script().StateWatcher:SetState("autoRepair", enabled)
		SafeNotify(enabled and "Auto-Reparacion: ON" or "Auto-Reparacion: OFF")
	end)
	local autoDrvIdx = menu:AddCheckbox("Modo Autonomo (Piloto IA)", "Activa o desactiva conduccion IA", function(_, _, _, _, enabled)
		VehAutonomousState = enabled
		local v = GetCurVeh()
		if v ~= GetInvalidEntityId() then
			pcall(SetIsVehicleAutonomous, v, enabled and 1 or 0)
			SafeNotify(enabled and "Piloto Autonomo: ON" or "Piloto Autonomo: OFF")
		end
	end)
	menu:AddButton("Cambiar Matricula", "Matricula personalizada (max 6)", function()
		UI.SimpleTextInput("Matricula Personalizada", function(success, text)
			if success then
				local v = GetCurVeh()
				if v ~= GetInvalidEntityId() then pcall(ScriptHook.SetVehicleLicensePlateText, v, text); SafeNotify("Matricula: " .. text) end
			end
		end, "Maximo 6 caracteres", 6)
	end)
	local engineIdx = menu:AddCheckbox("Motor Encendido", "Enciende o apaga el motor", function(_, _, _, _, enabled) local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ScriptHook.EnableVehicleEngine, v, enabled) end end)
	local sirenIdx = menu:AddCheckbox("Sirena Policial", "Activa o desactiva la sirena", function(_, _, _, _, enabled) local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ScriptHook.EnableVehicleSiren, v, enabled) end end)
	menu:AddButton("Luces del Vehiculo", "Largas, emergencias y foco", Script():CacheMenu(VehicleLightsCleanMenu))
	menu:AddButton("Desbloquear Puertas", "Abre el cierre centralizado", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(SetVehicleLockState, v, 1); SafeNotify("Puertas desbloqueadas") end end)
	menu:AddButton("Frenar en Seco", "Detiene el vehiculo al instante", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ForceVehicleStop, v) end end)
	menu:AddButton("Activar Alarma", "Hace sonar la alarma", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ForceVehicleAlaram, v) end end)
	menu:AddButton("Explotar Vehiculo", "Detona el vehiculo actual", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ExplodeVehicle, v) end end)

	menu:OnUpdate(function()
		local v = GetCurVeh()
		local inVeh = (v ~= GetInvalidEntityId())
		menu:SetChecked(godIdx, Script().VehicleGod == true)
		menu:SetChecked(autoRepIdx, Script().StateWatcher:GetState("autoRepair") == true)
		menu:SetChecked(autoDrvIdx, VehAutonomousState == true)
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

	local warpIdx = menu:AddCheckbox("Entrar al Spawnear / Confirmar", "Te sube automaticamente al coche", function(_, _, _, _, enabled) Script().WarpIntoSpawnedVehicles = enabled end)
	menu:AddButton("Showroom 3D / Spawnear Vehiculo", "Vista previa 3D antes de spawnear", Script():CacheMenu(SpawnCategoriesMenu))
	menu:AddButton("Clonar Vehiculo al que Apuntas", "Copia exacta del coche en mira", DedSecCloneTargetVehicle)
	local customsIdx = menu:AddButton("DedSec Customs (Tuneo y Partes)", "Partes, matricula, luces y piloto IA", Script():CacheMenu(DedSecCustomsMenu))
	menu:AddButton("Limpiar Vehiculos Spawneados", "Elimina coches generados (+FPS)", DedSecCleanSpawnedVehicles)

	menu:OnUpdate(function()
		menu:SetChecked(warpIdx, Script().WarpIntoSpawnedVehicles)
		menu:SetEntryEnabled(customsIdx, IsPlayerInVehicle())
	end)
	return menu
end

table.insert(SimpleTrainerMenuItems, { "[6] Garaje DedSec", "Showroom 3D, clonador y taller partes", Script():CacheMenu(VehicleMenu) })
