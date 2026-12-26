-- ============================================================================
-- [6] GARAJE DEDSEC (SHOWROOM 3D EN MIRA + CUSTOMS ESTABLE) - v6.1.0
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

Script().WarpIntoSpawnedVehicles = (Storage and Storage.Data and Storage.Data.WarpIntoSpawnedVehicles ~= nil) and Storage.Data.WarpIntoSpawnedVehicles or true
Script().VehicleGod = false
Script().PreviewMode3D = (Storage and Storage.Data and Storage.Data.PreviewMode3D ~= nil) and Storage.Data.PreviewMode3D or true
local PreviewVehId = nil
local PreviewVehName = nil
local PreviewVehArch = nil
local LastSpawnedVehName = nil
local LastSpawnedVehArch = nil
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

-- Calcula siempre donde apunta la CAMARA (Reticle), con fallback seguro
local function GetLookSpawnCoords()
	local okPos, pos = pcall(GetReticleHitLocation)
	if okPos and type(pos) == "table" and not (pos[1] == 0 and pos[2] == 0 and pos[3] == 0) then
		local plyId = GetValidPlayer()
		if plyId then
			local _, px = pcall(GetEntityPosition, plyId, 0)
			local _, py = pcall(GetEntityPosition, plyId, 1)
			local dx = pos[1] - (px or 0)
			local dy = pos[2] - (py or 0)
			local dist = math.sqrt(dx * dx + dy * dy)
			-- Si apuntas muy lejos (> 25m), acerca el coche a 8m en esa misma direccion de camara
			if dist > 25.0 and dist > 0.1 then
				local ratio = 8.0 / dist
				return (px or 0) + dx * ratio, (py or 0) + dy * ratio, pos[3] + 0.5
			end
		end
		return pos[1], pos[2], pos[3] + 0.5
	end

	local plyId = GetValidPlayer()
	if not plyId then return nil end
	local _, x = pcall(GetEntityPosition, plyId, 0)
	local _, y = pcall(GetEntityPosition, plyId, 1)
	local _, z = pcall(GetEntityPosition, plyId, 2)
	return (x or 0) + 5.0, (y or 0) + 5.0, (z or 0) + 0.5
end

local function SpawnVehByArchetype(name, archetype)
	local x, y, z = GetLookSpawnCoords()
	if not x then return end

	if Script().PreviewMode3D then
		ClearPreviewVehicle()
		local ok, veh = pcall(SpawnEntityFromArchetype, archetype, x, y, z, 0, 0, 0)
		if not ok or not veh or veh == GetInvalidEntityId() then
			SafeNotify("No se pudo previsualizar: " .. name)
			return
		end
		pcall(SetVehicleLockState, veh, 1)
		pcall(ScriptHook.EnableVehicleEngine, veh, true)
		PreviewVehId = veh
		PreviewVehName = name
		PreviewVehArch = archetype
		LastSpawnedVehName = name
		LastSpawnedVehArch = archetype
		SafeNotify("Vista 3D en mira: " .. name)
		return
	end

	local ok, veh = pcall(SpawnEntityFromArchetype, archetype, x, y, z, 0, 0, 0)
	if not ok or not veh or veh == GetInvalidEntityId() then
		SafeNotify("No se pudo generar: " .. name)
		return
	end
	LastSpawnedVehName = name
	LastSpawnedVehArch = archetype
	if EntityManager then EntityManager:Track(veh, name) end
	pcall(SetVehicleLockState, veh, 1)
	if Script().VehicleGod then pcall(ActivateInvincibility, veh) end
	if Script().WarpIntoSpawnedVehicles then pcall(ScriptHook.PutPlayerInVehicleDelayed, veh, 200) end
	SafeNotify("Vehiculo generado: " .. name)
end

local function SpawnVehByHash(name, hash)
	local x, y, z = GetLookSpawnCoords()
	if not x then return end
	local ok, veh = pcall(ScriptHook.SpawnEntityFromArchetypeHash, hash, x, y, z + 0.5, 0, 0, 0)
	if not ok or not veh or veh == GetInvalidEntityId() then
		SafeNotify("No se pudo generar: " .. tostring(name))
		return
	end
	if EntityManager then EntityManager:Track(veh, tostring(name)) end
	pcall(SetVehicleLockState, veh, 1)
	if Script().VehicleGod then pcall(ActivateInvincibility, veh) end
	if Script().WarpIntoSpawnedVehicles then pcall(ScriptHook.PutPlayerInVehicleDelayed, veh, 200) end
	SafeNotify("Favorito generado: " .. tostring(name))
end

function DedSecSpawnFavoriteVehicle(query)
	local favs = (Storage and Storage.Data and type(Storage.Data.FavoriteVehicles) == "table") and Storage.Data.FavoriteVehicles or {}
	if #favs == 0 then
		SafeNotify("No tienes vehiculos favoritos guardados")
		return false
	end
	local q = string.lower(tostring(query or ""))
	for _, fv in ipairs(favs) do
		local fName = tostring(fv.name or "")
		if q == "" or string.find(string.lower(fName), q, 1, true) then
			if type(fv.archetype) == "string" and fv.archetype ~= "" then
				local prev = Script().PreviewMode3D
				Script().PreviewMode3D = false
				SpawnVehByArchetype(fName, fv.archetype)
				Script().PreviewMode3D = prev
				return true
			elseif fv.hash ~= nil then
				SpawnVehByHash(fName, fv.hash)
				return true
			end
		end
	end
	SafeNotify("Favorito no encontrado: " .. q)
	return false
end

local function SaveCurrentVehicleFavorite()
	local v = GetCurVeh()
	if v == GetInvalidEntityId() then
		SafeNotify("Sube a un vehiculo primero")
		return
	end
	local okHash, hash = pcall(ScriptHook.GetArchetypeHashByEntityId, v)
	if not okHash or not hash then
		SafeNotify("No se pudo leer el vehiculo")
		return
	end
	UI.SimpleTextInput("Nombre del vehiculo favorito", function(ok, text)
		if not ok then return end
		local name = (type(text) == "string" and text ~= "") and string.sub(text, 1, 24) or ("Coche_" .. tostring(hash))
		if Storage and Storage.Data then
			Storage.Data.FavoriteVehicles = Storage.Data.FavoriteVehicles or {}
			table.insert(Storage.Data.FavoriteVehicles, { name = name, hash = hash })
			Storage:Save()
			SafeNotify("Favorito guardado: " .. name)
		end
	end)
end

local function SaveLastShowroomFavorite()
	if not LastSpawnedVehName or not LastSpawnedVehArch then
		SafeNotify("Elige un coche en Showroom primero")
		return
	end
	if Storage and Storage.Data then
		Storage.Data.FavoriteVehicles = Storage.Data.FavoriteVehicles or {}
		for _, fv in ipairs(Storage.Data.FavoriteVehicles) do
			if fv.archetype == LastSpawnedVehArch then
				SafeNotify("Ya esta en favoritos: " .. LastSpawnedVehName)
				return
			end
		end
		table.insert(Storage.Data.FavoriteVehicles, { name = LastSpawnedVehName, archetype = LastSpawnedVehArch })
		Storage:Save()
		SafeNotify("Favorito guardado: " .. LastSpawnedVehName)
	end
end

local function FavoriteVehiclesMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("VEHICULOS FAVORITOS (DISCO)")
	AddBackButton(menu, VehMenuRef, "<< Atras (Garaje)")

	if menu.AddSeparator then menu:AddSeparator("Guardar Nuevo Favorito") end
	menu:AddButton("Guardar Mi Vehiculo Actual", "Guarda el coche que conduces ahora", SaveCurrentVehicleFavorite)
	menu:AddButton("Guardar Ultimo del Showroom", "Guarda el ultimo modelo previsualizado", SaveLastShowroomFavorite)

	local favs = (Storage and Storage.Data and type(Storage.Data.FavoriteVehicles) == "table") and Storage.Data.FavoriteVehicles or {}
	if menu.AddSeparator then menu:AddSeparator("Mis Favoritos (" .. #favs .. ")") end

	if #favs == 0 then
		menu:AddButton("(Sin vehiculos favoritos)", "Sube a un coche y guardalo arriba", function() end)
	else
		for idx, fv in ipairs(favs) do
			local fName = tostring(fv.name or ("Favorito " .. idx))
			menu:AddButton(fName, "Spawnear favorito: " .. string.sub(fName, 1, 20), function()
				if type(fv.archetype) == "string" and fv.archetype ~= "" then
					local prev = Script().PreviewMode3D
					Script().PreviewMode3D = false
					SpawnVehByArchetype(fName, fv.archetype)
					Script().PreviewMode3D = prev
				elseif fv.hash ~= nil then
					SpawnVehByHash(fName, fv.hash)
				end
			end)
		end

		if menu.AddSeparator then menu:AddSeparator("Gestion") end
		menu:AddButton("Eliminar un Favorito >", "Quita coches guardados de la lista", function()
			local sub = UI.SimpleMenu()
			sub:SetTitle("ELIMINAR FAVORITO")
			AddBackButton(sub, menu, "<< Atras (Favoritos)")
			for idx, fv in ipairs(favs) do
				local fName = tostring(fv.name or ("Favorito " .. idx))
				sub:AddButton("Borrar: " .. fName, "Elimina este coche de favoritos", function()
					table.remove(Storage.Data.FavoriteVehicles, idx)
					Storage:Save()
					SafeNotify("Eliminado: " .. fName)
				end)
			end
			return sub
		end)
	end
	return menu
end

local function ConfirmPreviewVehicle()
	if not PreviewVehId or PreviewVehId == GetInvalidEntityId() then
		SafeNotify("Elige primero un coche en Showroom")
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
	local x, y, z = GetLookSpawnCoords()
	if not x then return end
	local okSp, veh = pcall(ScriptHook.SpawnEntityFromArchetypeHash, hash, x, y, z + 0.5, 0, 0, 0)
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
			menu:AddButton(k, "Ver donde apuntas: " .. k, function() SpawnVehByArchetype(k, v) end)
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

	local prevIdx = menu:AddCheckbox("Vista Previa 3D (Donde Miras)", "Aparece en tu mira antes de subir", function(_, _, _, _, en)
		Script().PreviewMode3D = en
		if Storage then Storage.Data.PreviewMode3D = en; Storage:Save() end
		if not en then ClearPreviewVehicle() end
		SafeNotify(en and "Showroom 3D: ON" or "Spawn Directo: ON")
	end)
	menu:AddButton(">> CONFIRMAR COCHE EN VISTA 3D", "Sube y guarda el coche mostrado", ConfirmPreviewVehicle)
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
	menu:SetTitle("DEDSEC CUSTOMS (MI COCHE)")
	AddBackButton(menu, VehMenuRef, "<< Atras (Garaje)")

	AddSection(menu, "Taller y Personalizacion")
	menu:AddButton("Reparar al 100%", "Repara carroceria y motor", function()
		local v = GetCurVeh()
		if v ~= GetInvalidEntityId() then pcall(ScriptHook.RepairVehicle, v); SafeNotify("Vehiculo reparado 100%", "on")
		else SafeNotify("Sube a un vehiculo primero", "danger") end
	end)
	menu:AddButton("Desbloquear 75+ Pinturas Oficiales", "Aplica pinturas en Coche a la Carta", function()
		if ItemVehicleDecals then
			local n = 0
			for _, id in pairs(ItemVehicleDecals) do
				if type(id) == "string" then pcall(ScriptHook.AddInventoryItem, id, 1); n = n + 1 end
			end
			SafeNotify(string.format("Desbloqueadas %d pinturas", n), "on")
		end
	end)
	menu:AddButton("Cambiar Matricula", "Matricula personalizada (max 6)", function()
		UI.SimpleTextInput("Matricula Personalizada", function(success, text)
			if success then
				local v = GetCurVeh()
				if v ~= GetInvalidEntityId() then pcall(ScriptHook.SetVehicleLicensePlateText, v, text); SafeNotify("Matricula: " .. text, "on")
				else SafeNotify("Sube a un vehiculo primero", "danger") end
			end
		end)
	end)

	AddSection(menu, "Proteccion y Motor")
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
	local engineIdx = menu:AddCheckbox("Motor Encendido", "Enciende o apaga el motor", function(_, _, _, _, enabled) local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ScriptHook.EnableVehicleEngine, v, enabled) end end)
	local sirenIdx = menu:AddCheckbox("Sirena Policial", "Activa o desactiva la sirena", function(_, _, _, _, enabled) local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ScriptHook.EnableVehicleSiren, v, enabled) end end)

	AddSection(menu, "Controles y Luces")
	menu:AddButton("Luces del Vehiculo >", "Largas, emergencias y foco", Script():CacheMenu(VehicleLightsCleanMenu))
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
	menu:AddButton("Desbloquear Puertas", "Abre el cierre centralizado", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(SetVehicleLockState, v, 1); SafeNotify("Puertas desbloqueadas") end end)
	menu:AddButton("Frenar en Seco", "Detiene el vehiculo al instante", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ForceVehicleStop, v) end end)
	menu:AddButton("Activar Alarma", "Hace sonar la alarma", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ForceVehicleAlaram, v) end end)
	menu:AddButton("Explotar Vehiculo", "Detona el vehiculo actual", function() local v = GetCurVeh(); if v ~= GetInvalidEntityId() then pcall(ExplodeVehicle, v) end end)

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

	AddSection(menu, "Showroom y Favoritos")
	local warpIdx = menu:AddCheckbox("Entrar al Spawnear / Confirmar", "Te sube automaticamente al coche", function(_, _, _, _, enabled)
		Script().WarpIntoSpawnedVehicles = enabled
		if Storage then Storage.Data.WarpIntoSpawnedVehicles = enabled; Storage:Save() end
	end)
	menu:AddButton("Showroom 3D / Spawnear Vehiculo >", "Vista previa 3D donde apuntas", Script():CacheMenu(SpawnCategoriesMenu))
	menu:AddButton("Mis Vehiculos Favoritos (Disco) >", "Guarda y spawnea tus coches favoritos", FavoriteVehiclesMenu)
	menu:AddButton("TP a Mi Ultimo Vehiculo", "Vuelve al ultimo coche que condujiste", function()
		if type(DedSecTeleportToLastVehicle) == "function" then DedSecTeleportToLastVehicle() end
	end)

	AddSection(menu, "Mi Vehiculo Actual (Customs)")
	menu:AddButton("DedSec Customs (Taller Completo) >", "Indestructible, pinturas, luces y motor", Script():CacheMenu(DedSecCustomsMenu))
	menu:AddButton("Reparar Mi Vehiculo 100%", "Repara tu coche actual al instante", function()
		local v = GetCurVeh()
		if v ~= GetInvalidEntityId() then
			pcall(ScriptHook.RepairVehicle, v)
			SafeNotify("Vehiculo reparado 100%", "on")
		else
			SafeNotify("Sube a un vehiculo primero", "danger")
		end
	end)

	AddSection(menu, "Acciones en Mira e IA")
	menu:AddButton("Clonar Vehiculo al que Apuntas", "Copia exacta del coche en mira", DedSecCloneTargetVehicle)
	menu:AddButton("Invocar Coche Autonomo en Calle", "Spawnea coche IA conduciendo cerca", function()
		local x, y, z = GetLookSpawnCoords()
		if not x then return end
		local arch = (VehicleArchetype and VehicleArchetype["Muscle.02.02_Bratva"]) or "Muscle.02.02_Bratva"
		local ok, veh = pcall(SpawnEntityFromArchetype, arch, x, y, z + 0.5, 0, 0, 0)
		if ok and veh and veh ~= GetInvalidEntityId() then
			if EntityManager then EntityManager:Track(veh, "Escolta_IA") end
			pcall(ActivateInvincibility, veh)
			pcall(SetVehicleLockState, veh, 1)
			pcall(SetIsVehicleAutonomous, veh, 1)
			SafeNotify("Coche autonomo invocado", "on")
		else
			SafeNotify("No se pudo invocar coche IA", "danger")
		end
	end)

	AddSection(menu, "Mantenimiento")
	menu:AddButton("Limpiar Vehiculos Spawneados (GC)", "Elimina coches generados (+FPS)", DedSecCleanSpawnedVehicles)

	menu:OnUpdate(function()
		menu:SetChecked(warpIdx, Script().WarpIntoSpawnedVehicles)
	end)
	return menu
end

table.insert(SimpleTrainerMenuItems, { "[6] Garaje DedSec", "Showroom 3D en mira, clonador y customs", Script():CacheMenu(VehicleMenu) })
