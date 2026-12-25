-- ============================================================================
-- [5] TELETRANSPORTE (50+ Y 3 SLOTS) - DedSec Trainer Pro v5.0
-- ============================================================================
function tablelength(T)
	local count = 0
	for _ in pairs(T) do count = count + 1 end
	return count
end

include("teleporter_loader.lua")
include("teleporter_data.lua")

Script().SavedSlots = Script().SavedSlots or {}

local function SavePosSlot(slot)
	local plyId = GetLocalPlayerEntityId()
	if plyId == GetInvalidEntityId() then return end
	local x = GetEntityPosition(plyId, 0)
	local y = GetEntityPosition(plyId, 1)
	local z = GetEntityPosition(plyId, 2)
	Script().SavedSlots[slot] = { x, y, z }
	ScriptHook.ShowNotification(string.format("Slot %d guardado (%.0f, %.0f, %.0f)", slot, x, y, z))
end

local function LoadPosSlot(slot)
	local pos = Script().SavedSlots[slot]
	if not pos then
		ScriptHook.ShowNotification("Slot " .. slot .. " vacio: guarda una posicion primero")
		return
	end
	ScriptHook.Teleport(pos[1], pos[2], pos[3])
	ScriptHook.ShowNotification("TP al Slot " .. slot)
end

function DedSecTeleportToReticle()
	local pos = GetReticleHitLocation()
	if pos == nil or (pos[1] == 0 and pos[2] == 0 and pos[3] == 0) then
		ScriptHook.ShowNotification("Apunta a un suelo, tejado o carretera primero")
		return
	end
	ScriptHook.Teleport(pos[1], pos[2], pos[3] + 1.0)
	ScriptHook.ShowNotification("Teletransportado a donde apuntas")
end

local WorldTeleportMenuRef = nil

local function SavedSlotsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("SLOTS DE POSICIONES (1-3)")
	AddBackButton(menu, WorldTeleportMenuRef, "<< Atras (Teletransporte)")

	for s = 1, 3 do
		menu:AddButton("Guardar Posicion -> Slot " .. s, "Guarda tus coordenadas en el Slot " .. s, function() SavePosSlot(s) end)
		menu:AddButton("Ir a Posicion -> Slot " .. s, "Teletransporta al Slot " .. s, function() LoadPosSlot(s) end)
	end
	return menu
end

local function SecretInteriorsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("INTERIORES Y ZONAS SECRETAS")
	AddBackButton(menu, WorldTeleportMenuRef, "<< Atras (Teletransporte)")
	menu:AddSearch("Buscar categoria...", "Escribe para filtrar")

	if DATA ~= nil then
		for catName, locations in pairsByKeys(DATA) do
			menu:AddButton(catName, "Ubicaciones de " .. catName, function()
				local sub = UI.SimpleMenu()
				sub:SetTitle(catName)
				AddBackButton(sub, menu, "<< Atras (Interiores)")
				sub:AddSearch("Buscar lugar...", "Escribe para filtrar")

				for locName, locData in pairsByKeys(locations) do
					local layer, x, y, z, is_mission, description = unpack(locData)
					local layer_len = tablelength(layer)
					local hint = description or ("Teletransportar a " .. locName)
					if layer_len == 0 then
						sub:AddButton(locName, hint, function()
							just_tp(x, y, z)
							ScriptHook.ShowNotification("TP: " .. locName)
						end)
					else
						sub:AddButton(locName, hint, function()
							for idx, tmp_layer in pairsByKeys(layer) do
								if idx == layer_len then
									Script().tp_state:LoadLayer_and_tp(tmp_layer, x, y, z, is_mission)
								else
									Script().tp_state:LoadLayer(tmp_layer)
								end
							end
						end)
					end
				end
				return sub
			end)
		end
	end
	return menu
end

local function SanFranciscoSpotsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("LUGARES DE SAN FRANCISCO")
	AddBackButton(menu, WorldTeleportMenuRef, "<< Atras (Teletransporte)")
	menu:AddSearch("Buscar lugar...", "Escribe para filtrar")

	for _, v in pairs(TeleportSpots) do
		local name, pos = unpack(v)
		menu:AddButton(name, "Teletransportar a " .. name, function()
			ScriptHook.Teleport(pos[1], pos[2], pos[3])
			ScriptHook.ShowNotification("TP: " .. name)
		end)
	end
	return menu
end

DedSecKeyLocations = {
	{ "Auto Elite (Concesionario SF)",   1142.0,  295.0,  49.0, "Compra coches deportivos WD2E" },
	{ "Total Motors (Concesionario)",     235.0,  615.0,  16.0, "Compra motos y coches estandar" },
	{ "Yacht Club (Barcos SF)",          1465.0, -790.0,   5.0, "Compra barcos y veleros" },
	{ "Hackerspace SF (Principal)",       562.0,  160.0,  15.0, "Base principal de DedSec" },
	{ "Hackerspace Oakland",            -2338.0, -435.0,  15.0, "Base DedSec en Oakland" },
	{ "Alcatraz (Isla)",                  315.0,-1420.0,  28.0, "Isla de Alcatraz" }
}

local function KeyLocationsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("CONCESIONARIOS Y BASES")
	AddBackButton(menu, WorldTeleportMenuRef, "<< Atras (Teletransporte)")
	for _, loc in ipairs(DedSecKeyLocations) do
		local name, x, y, z, hint = loc[1], loc[2], loc[3], loc[4], loc[5]
		menu:AddButton(name, hint, function()
			pcall(ScriptHook.Teleport, x, y, z)
			SafeNotify("TP: " .. name)
		end)
	end
	return menu
end

function DedSecGetMapAreaIcons()
	local list = {}
	local ok, ents = pcall(ScriptHook.GetAllEntities)
	if not ok or type(ents) ~= "table" then return list end
	local seen = {}
	for _, id in ipairs(ents) do
		local _, ename = pcall(GetEntityName, id)
		if type(ename) == "string" and string.sub(ename, 1, 23) == "MapIcon.AreaOfInterest." then
			local shortName = string.sub(ename, 24)
			if not seen[shortName] then
				seen[shortName] = true
				local _, x = pcall(GetEntityPosition, id, 0)
				local _, y = pcall(GetEntityPosition, id, 1)
				local _, z = pcall(GetEntityPosition, id, 2)
				if x and y and z then
					table.insert(list, { shortName, x, y, z + 2.0 })
				end
			end
		end
	end
	table.sort(list, function(a, b) return a[1] < b[1] end)
	return list
end

local function MapAreaIconsMenu()
	local icons = DedSecGetMapAreaIcons()
	local menu = UI.SimpleMenu()
	menu:SetTitle("BARRIOS Y MONUMENTOS (" .. #icons .. ")")
	AddBackButton(menu, WorldTeleportMenuRef, "<< Atras (Teletransporte)")
	menu:AddSearch("Buscar barrio/zona...", "Chinatown, Castro, Alcatraz, Nudle...")
	for _, entry in ipairs(icons) do
		local name, x, y, z = entry[1], entry[2], entry[3], entry[4]
		menu:AddButton(name, "TP a " .. name, function()
			pcall(ScriptHook.Teleport, x, y, z)
			SafeNotify("TP: " .. name)
		end)
	end
	return menu
end

local function WorldTeleportMenu()
	local menu = UI.SimpleMenu()
	WorldTeleportMenuRef = menu
	menu:SetTitle("[5] TELETRANSPORTE")
	AddBackButton(menu)

	menu:AddButton("TP a donde apuntas (Mira)", "Salta al punto donde apunta tu camara", DedSecTeleportToReticle)
	menu:AddButton("Barrios y Monumentos del Mapa (80+)", "Todo SF, Oakland, Marin y Silicon Valley", MapAreaIconsMenu)
	menu:AddButton("Concesionarios y Bases Clave", "Auto Elite, Total Motors, Yacht, HQ", Script():CacheMenu(KeyLocationsMenu))
	menu:AddButton("Guardar Posicion Rapida (Slot 1)", "Guarda tu posicion en disco (Slot 1)", function() QuickSave(1) end)
	menu:AddButton("Volver a Posicion Rapida (Slot 1)", "Regresa al Slot 1 guardado", function() QuickLoad(1) end)
	menu:AddButton("Gestionar 3 Slots de Posicion", "Guarda y carga hasta 3 ubicaciones", Script():CacheMenu(SavedSlotsMenu))
	menu:AddButton("Interiores y Zonas Secretas (30+)", "Alcatraz, Blume, FBI, Dusan, Yate...", Script():CacheMenu(SecretInteriorsMenu))
	menu:AddButton("Lugares de San Francisco (20)", "Golden Gate, Pier 39, Marin, Stanford", Script():CacheMenu(SanFranciscoSpotsMenu))
	menu:AddButton("Ver Coordenadas en Consola (F1)", "Imprime X, Y, Z en la consola F1", function()
		ScriptHook.GetPlayerPosition()
		ScriptHook.ShowNotification("Coordenadas enviadas a consola F1")
	end)

	menu:OnUpdate(function()
		local plyId = GetLocalPlayerEntityId()
		if plyId ~= GetInvalidEntityId() then
			local x = GetEntityPosition(plyId, 0)
			local y = GetEntityPosition(plyId, 1)
			local z = GetEntityPosition(plyId, 2)
			menu:SetTitle(string.format("[5] TP (%.0f, %.0f, %.0f)", x, y, z))
		end
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[5] Teletransporte (130+)", "TP mira, 80+ barrios, 3 slots e interiores", Script():CacheMenu(WorldTeleportMenu) })
