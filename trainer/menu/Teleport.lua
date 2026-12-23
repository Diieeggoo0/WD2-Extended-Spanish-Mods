-- Teletransporte Unificado (DedSec Trainer v4.0)
function tablelength(T)
	local count = 0
	for _ in pairs(T) do count = count + 1 end
	return count
end

include("teleporter_loader.lua")
include("teleporter_data.lua")

local function SaveCurrentPos()
	local plyId = GetLocalPlayerEntityId()
	if plyId == GetInvalidEntityId() then return end
	local x = GetEntityPosition(plyId, 0)
	local y = GetEntityPosition(plyId, 1)
	local z = GetEntityPosition(plyId, 2)
	Script().SavedPosition = { x, y, z }
	ScriptHook.ShowNotification(string.format("Posicion guardada (%.0f, %.0f, %.0f)", x, y, z))
end

local function LoadSavedPos()
	local pos = Script().SavedPosition
	if not pos then
		ScriptHook.ShowNotification("Primero guarda una posicion")
		return
	end
	ScriptHook.Teleport(pos[1], pos[2], pos[3])
	ScriptHook.ShowNotification("Teletransportado a tu posicion guardada")
end

local function TeleportToReticle()
	local pos = GetReticleHitLocation()
	if pos == nil or (pos[1] == 0 and pos[2] == 0 and pos[3] == 0) then
		ScriptHook.ShowNotification("Apunta a un suelo, tejado o carretera primero")
		return
	end
	ScriptHook.Teleport(pos[1], pos[2], pos[3] + 1.0)
	ScriptHook.ShowNotification("Teletransportado a donde apuntas")
end

local WorldTeleportMenuRef = nil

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

local function WorldTeleportMenu()
	local menu = UI.SimpleMenu()
	WorldTeleportMenuRef = menu
	menu:SetTitle("TELETRANSPORTE")
	AddBackButton(menu)

	menu:AddButton("TP a donde apuntas (Mira)", "Teletransporte instantaneo al punto donde apunta tu camara", TeleportToReticle)
	menu:AddButton("Guardar Posicion Actual", "Guarda tus coordenadas actuales", SaveCurrentPos)
	menu:AddButton("Volver a Posicion Guardada", "Salta a la ubicacion que guardaste", LoadSavedPos)
	menu:AddButton("Interiores y Zonas Secretas (30+)", "Alcatraz, Blume, FBI, Dusan, DedSec, Yate...", Script():CacheMenu(SecretInteriorsMenu))
	menu:AddButton("Lugares de San Francisco (20)", "Golden Gate, Pier 39, Marin, Stanford...", Script():CacheMenu(SanFranciscoSpotsMenu))
	menu:AddButton("Ver Coordenadas en Consola (F1)", "Imprime X, Y, Z en la consola F1", function()
		ScriptHook.GetPlayerPosition()
		ScriptHook.ShowNotification("Coordenadas enviadas a consola F1")
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "Teletransporte (50+)", "TP a la mira e interiores secretos", Script():CacheMenu(WorldTeleportMenu) })