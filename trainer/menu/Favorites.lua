-- ============================================================================
-- [0] FAVORITOS (ACCESO RAPIDO 1 CLIC) - DedSec Trainer Pro v6.0.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local function FavoritesMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[0] FAVORITOS (1 CLIC)")
	AddBackButton(menu)

	menu:AddButton("Guardar Partida Ahora", "Guardado oficial inmediato", function()
		if type(SaveTheGame) == "function" then
			pcall(SaveTheGame)
			SafeNotify("Partida guardada")
		end
	end)
	menu:AddButton("Quitar Policia al Instante", "Elimina busqueda y patrullas", function()
		if AIOverlord then AIOverlord:ClearHeatTotal()
		elseif Script().StateWatcher then Script().StateWatcher:ClearPolice() end
	end)
	menu:AddButton("TP a donde Apuntas (Mira)", "Salto instantaneo a tu mira", function()
		if type(DedSecTeleportToReticle) == "function" then DedSecTeleportToReticle() end
	end)
	menu:AddButton("Reparar Mi Vehiculo 100%", "Repara el coche actual al instante", function()
		local plyId = GetValidPlayer()
		if not plyId then return end
		local okVeh, v = pcall(GetCurrentVehicleEntityId, plyId)
		if okVeh and v and v ~= GetInvalidEntityId() then
			pcall(ScriptHook.RepairVehicle, v)
			SafeNotify("Vehiculo reparado 100%")
		else
			SafeNotify("Sube a un vehiculo primero")
		end
	end)
	menu:AddButton("Limpiar Enemigos de Mision", "Desvanece enemigos y patrullas", function()
		if type(DedSecClearMissionEnemies) == "function" then DedSecClearMissionEnemies() end
	end)
	menu:AddButton("Modo Foto Pro (ON/OFF)", "FreeCam + Sin HUD + SlowMo + Lluvia", function()
		if type(DedSecTogglePhotoMode) == "function" then DedSecTogglePhotoMode() end
	end)
	menu:AddButton("Resetear Jugador (Full Reset)", "Restaura estados, camara y clima", function()
		ResetPlayerSafe()
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[0] Favoritos (1 Clic)", "Guardar, policia, TP, foto y limpiar", Script():CacheMenu(FavoritesMenu) })
