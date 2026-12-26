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

local function RecordRecentTeleport(name, x, y, z)
	if not Storage or not Storage.Data or not x or not y or not z then return end
	Storage.Data.RecentTeleports = Storage.Data.RecentTeleports or {}
	local label = string.sub(tostring(name or "Ubicacion"), 1, 28)
	for i = #Storage.Data.RecentTeleports, 1, -1 do
		if Storage.Data.RecentTeleports[i].name == label then
			table.remove(Storage.Data.RecentTeleports, i)
		end
	end
	table.insert(Storage.Data.RecentTeleports, 1, { name = label, x = x, y = y, z = z })
	while #Storage.Data.RecentTeleports > 8 do
		table.remove(Storage.Data.RecentTeleports)
	end
	Storage:Save()
end

DedSecRecordRecentTeleport = RecordRecentTeleport

local function SavePosSlot(slot)
	if type(QuickSave) == "function" then
		QuickSave(slot)
		return
	end
	local plyId = GetLocalPlayerEntityId()
	if plyId == GetInvalidEntityId() then return end
	local x = GetEntityPosition(plyId, 0)
	local y = GetEntityPosition(plyId, 1)
	local z = GetEntityPosition(plyId, 2)
	Script().SavedSlots[slot] = { x, y, z }
	ScriptHook.ShowNotification(string.format("Slot %d guardado (%.0f, %.0f, %.0f)", slot, x, y, z))
end

local function LoadPosSlot(slot)
	if type(QuickLoad) == "function" then
		QuickLoad(slot)
		return
	end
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
	RecordRecentTeleport("Mira (" .. math.floor(pos[1]) .. ", " .. math.floor(pos[2]) .. ")", pos[1], pos[2], pos[3] + 1.0)
	ScriptHook.ShowNotification("Teletransportado a donde apuntas")
end

local WorldTeleportMenuRef = nil

local function RecentTeleportsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("HISTORIAL RECIENTE (8)")
	AddBackButton(menu, WorldTeleportMenuRef, "<< Atras (Teletransporte)")

	local recents = (Storage and Storage.Data and type(Storage.Data.RecentTeleports) == "table") and Storage.Data.RecentTeleports or {}
	if #recents == 0 then
		menu:AddButton("(Historial vacio)", "Usa cualquier TP para rellenarlo", function() end)
	else
		for _, rt in ipairs(recents) do
			local rName, rx, ry, rz = rt.name, rt.x, rt.y, rt.z
			menu:AddButton(rName, string.format("TP (%.0f, %.0f, %.0f)", rx, ry, rz), function()
				pcall(ScriptHook.Teleport, rx, ry, rz)
				RecordRecentTeleport(rName, rx, ry, rz)
				SafeNotify("TP: " .. rName)
			end)
		end
		if menu.AddSeparator then menu:AddSeparator("Gestion") end
		menu:AddButton("Borrar Historial Reciente", "Limpia la lista de ultimos TPs", function()
			if Storage and Storage.Data then
				Storage.Data.RecentTeleports = {}
				Storage:Save()
				SafeNotify("Historial de TP limpiado")
			end
		end)
	end
	return menu
end

local function CustomTeleportsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("MIS LUGARES FAVORITOS (DISCO)")
	AddBackButton(menu, WorldTeleportMenuRef, "<< Atras (Teletransporte)")

	menu:AddButton("Guardar Posicion Actual con Nombre", "Guarda un marcador personalizado", function()
		local plyId = GetLocalPlayerEntityId()
		if plyId == GetInvalidEntityId() then return end
		local x = GetEntityPosition(plyId, 0)
		local y = GetEntityPosition(plyId, 1)
		local z = GetEntityPosition(plyId, 2)
		UI.SimpleTextInput("Nombre del lugar favorito", function(ok, text)
			if not ok then return end
			local name = (type(text) == "string" and text ~= "") and string.sub(text, 1, 24) or string.format("Lugar %.0f,%.0f", x, y)
			if Storage and Storage.Data then
				Storage.Data.CustomTeleports = Storage.Data.CustomTeleports or {}
				if #Storage.Data.CustomTeleports >= 12 then
					SafeNotify("Maximo 12 lugares: borra uno primero")
					return
				end
				table.insert(Storage.Data.CustomTeleports, { name = name, x = x, y = y, z = z })
				Storage:Save()
				SafeNotify("Lugar guardado: " .. name)
			end
		end)
	end)

	local customs = (Storage and Storage.Data and type(Storage.Data.CustomTeleports) == "table") and Storage.Data.CustomTeleports or {}
	if menu.AddSeparator then menu:AddSeparator("Lugares Guardados (" .. #customs .. "/12)") end

	if #customs == 0 then
		menu:AddButton("(Sin lugares guardados)", "Pulsa arriba para guardar el actual", function() end)
	else
		for _, ct in ipairs(customs) do
			local cName, cx, cy, cz = ct.name, ct.x, ct.y, ct.z
			menu:AddButton(cName, string.format("TP (%.0f, %.0f, %.0f)", cx, cy, cz), function()
				pcall(ScriptHook.Teleport, cx, cy, cz)
				RecordRecentTeleport(cName, cx, cy, cz)
				SafeNotify("TP: " .. cName)
			end)
		end
		if menu.AddSeparator then menu:AddSeparator("Gestion") end
		menu:AddButton("Eliminar un Lugar Guardado >", "Quita marcadores de la lista", function()
			local sub = UI.SimpleMenu()
			sub:SetTitle("ELIMINAR LUGAR FAVORITO")
			AddBackButton(sub, menu, "<< Atras (Favoritos)")
			for idx, ct in ipairs(customs) do
				local cName = tostring(ct.name or ("Lugar " .. idx))
				sub:AddButton("Borrar: " .. cName, "Elimina este lugar guardado", function()
					table.remove(Storage.Data.CustomTeleports, idx)
					Storage:Save()
					SafeNotify("Eliminado: " .. cName)
				end)
			end
			return sub
		end)
	end
	return menu
end

local function SavedSlotsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("SLOTS DE POSICIONES (DISCO 1-3)")
	AddBackButton(menu, WorldTeleportMenuRef, "<< Atras (Teletransporte)")

	local slots = (Storage and Storage.Data and Storage.Data.QuickSaveSlots) or {}
	for s = 1, 3 do
		local q = slots[s]
		local status = (type(q) == "table" and q[1] and q[2]) and string.format("%.0f, %.0f", q[1], q[2]) or "Vacio"
		menu:AddButton("Guardar Posicion -> Slot " .. s, "Guarda en disco en el Slot " .. s, function() SavePosSlot(s) end)
		menu:AddButton(string.format("Ir a Slot %d [%s]", s, status), "Teletransporta al Slot " .. s, function() LoadPosSlot(s) end)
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
							RecordRecentTeleport(locName, x, y, z)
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
							RecordRecentTeleport(locName, x, y, z)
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
			RecordRecentTeleport(name, pos[1], pos[2], pos[3])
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
			RecordRecentTeleport(name, x, y, z)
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
			RecordRecentTeleport(name, x, y, z)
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

	AddSection(menu, "Acceso Rapido y Favoritos")
	menu:AddButton("TP a donde apuntas (Mira)", "Salta al punto donde apunta tu camara", DedSecTeleportToReticle)
	menu:AddButton("Mis Lugares Favoritos (Disco) >", "Guarda hasta 12 ubicaciones con nombre", CustomTeleportsMenu)
	menu:AddButton("Historial Reciente (Ultimos 8) >", "Vuelve rapido a tus ultimos destinos", RecentTeleportsMenu)

	AddSection(menu, "Mapa, Concesionarios e Interiores")
	menu:AddButton("Barrios y Monumentos del Mapa (80+) >", "Todo SF, Oakland, Marin y Silicon Valley", MapAreaIconsMenu)
	menu:AddButton("Concesionarios y Bases Clave >", "Auto Elite, Total Motors, Yacht, HQ", Script():CacheMenu(KeyLocationsMenu))
	menu:AddButton("Interiores y Zonas Secretas (30+) >", "Alcatraz, Blume, FBI, Dusan, Yate...", Script():CacheMenu(SecretInteriorsMenu))
	menu:AddButton("Lugares de San Francisco (20) >", "Golden Gate, Pier 39, Marin, Stanford", Script():CacheMenu(SanFranciscoSpotsMenu))

	AddSection(menu, "Slots Rapidos (Disco 1-3)")
	menu:AddButton("Guardar Posicion Rapida (Slot 1)", "Guarda tu posicion en disco (Slot 1)", function() QuickSave(1) end)
	menu:AddButton("Volver a Posicion Rapida (Slot 1)", "Regresa al Slot 1 guardado", function() QuickLoad(1) end)
	menu:AddButton("Gestionar 3 Slots de Posicion >", "Guarda y carga hasta 3 ubicaciones", Script():CacheMenu(SavedSlotsMenu))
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
