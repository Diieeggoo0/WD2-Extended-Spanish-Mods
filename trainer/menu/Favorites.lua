-- ============================================================================
-- [0] FAVORITOS EDITABLES Y PERFILES (1 CLIC) - DedSec Trainer Pro v6.6.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local PROFILE_KEYS = {
	"god", "unlimitedAmmo", "infiniteBattery", "infiniteGrenades",
	"neverWanted", "vehicleGod", "autoRepair", "noRecoil", "droneNoCooldown"
}

local DEFAULT_FAVS = {
	"save", "clear_search", "tp_reticle", "repair_veh",
	"clean_enemies", "easy_race", "photo_mode", "reset_player"
}

local FAVORITE_CATALOG = {
	{
		id = "save",
		title = "Guardar Partida Ahora",
		hint = "Guardado oficial inmediato",
		fn = function()
			if type(SaveTheGame) == "function" then
				pcall(SaveTheGame)
				SafeNotify("Partida guardada")
			end
		end
	},
	{
		id = "clear_search",
		title = "Quitar Policia / Bandas al Instante",
		hint = "Elimina busqueda y patrullas",
		fn = function()
			if AIOverlord then AIOverlord:ClearHeatTotal()
			elseif Script().StateWatcher then Script().StateWatcher:ClearAllSearch() end
		end
	},
	{
		id = "tp_reticle",
		title = "TP a donde Apuntas (Mira)",
		hint = "Salto instantaneo a tu mira",
		fn = function()
			if type(DedSecTeleportToReticle) == "function" then DedSecTeleportToReticle() end
		end
	},
	{
		id = "repair_veh",
		title = "Reparar Mi Vehiculo 100%",
		hint = "Repara el coche actual al instante",
		fn = function()
			local plyId = GetValidPlayer()
			if not plyId then return end
			local okVeh, v = pcall(GetCurrentVehicleEntityId, plyId)
			if okVeh and v and v ~= GetInvalidEntityId() then
				pcall(ScriptHook.RepairVehicle, v)
				SafeNotify("Vehiculo reparado 100%")
			else
				SafeNotify("Sube a un vehiculo primero")
			end
		end
	},
	{
		id = "clean_enemies",
		title = "Limpiar Enemigos de Mision",
		hint = "Desvanece enemigos y patrullas",
		fn = function()
			if type(DedSecClearMissionEnemies) == "function" then DedSecClearMissionEnemies() end
		end
	},
	{
		id = "easy_race",
		title = "Modo Carrera Facil (Sin Trafico)",
		hint = "Sin trafico + Veh God + Auto-Repair",
		fn = function()
			ApplyPreset("Carrera Facil", {
				god = true, neverWanted = true, vehicleGod = true, autoRepair = true
			}, function()
				if Script().StateWatcher then Script().StateWatcher:ClearAllSearch() end
				if type(ScriptHook.IsWorldSpawnerEnabled) == "function" and type(ScriptHook.ToggleWorldSpawner) == "function" then
					local ok, on = pcall(ScriptHook.IsWorldSpawnerEnabled)
					if ok and on then pcall(ScriptHook.ToggleWorldSpawner) end
				end
				local p = GetValidPlayer()
				if p and type(UnspawnAllPedestriansInRadius) == "function" then
					pcall(UnspawnAllPedestriansInRadius, p, 250.0)
				end
			end)
		end
	},
	{
		id = "restore_traffic",
		title = "Restaurar Trafico Normal",
		hint = "Reactiva trafico y peatones",
		fn = function()
			if type(ScriptHook.IsWorldSpawnerEnabled) == "function" and type(ScriptHook.ToggleWorldSpawner) == "function" then
				local ok, on = pcall(ScriptHook.IsWorldSpawnerEnabled)
				if ok and not on then pcall(ScriptHook.ToggleWorldSpawner) end
			end
			SafeNotify("Trafico restaurado")
		end
	},
	{
		id = "photo_mode",
		title = "Modo Foto Pro (ON/OFF)",
		hint = "FreeCam + Sin HUD + SlowMo + Lluvia",
		fn = function()
			if type(DedSecTogglePhotoMode) == "function" then DedSecTogglePhotoMode() end
		end
	},
	{
		id = "god_preset",
		title = "Preset DedSec God Mode (1 Clic)",
		hint = "God + Municion + BotNet + Sin Policia",
		fn = function()
			ApplyPreset("DedSec God", {
				god = true, unlimitedAmmo = true, infiniteBattery = true,
				infiniteGrenades = true, neverWanted = true, vehicleGod = true,
				autoRepair = true, noRecoil = true, droneNoCooldown = true
			}, function()
				if Script().StateWatcher then Script().StateWatcher:ClearAllSearch() end
			end)
		end
	},
	{
		id = "blackout",
		title = "Apagon Total (Blackout Max)",
		hint = "Apaga la ciudad con Power Glitch",
		fn = function()
			if RealityBender then RealityBender:BlackoutMax() end
		end
	},
	{
		id = "tag_all",
		title = "Marcar Todos los Enemigos",
		hint = "TagAllEnemies en toda la zona",
		fn = function()
			if AIOverlord then AIOverlord:TagAll() end
		end
	},
	{
		id = "clone_veh",
		title = "Clonar Vehiculo en Mira",
		hint = "Spawnea copia del coche que miras",
		fn = function()
			if type(DedSecCloneTargetVehicle) == "function" then DedSecCloneTargetVehicle() end
		end
	},
	{
		id = "noclip",
		title = "Volar / Noclip (ON/OFF)",
		hint = "Alterna vuelo libre sin colisiones",
		fn = function()
			if type(ScriptHook.HasLocalPlayerNoclip) == "function" and type(ScriptHook.SetLocalPlayerNoclip) == "function" then
				local ok, cur = pcall(ScriptHook.HasLocalPlayerNoclip)
				local nxt = not (ok and cur)
				pcall(ScriptHook.SetLocalPlayerNoclip, nxt)
				SafeNotify("Noclip: " .. (nxt and "ON" or "OFF"))
			end
		end
	},
	{
		id = "freecam",
		title = "Camara Libre / FreeCam (ON/OFF)",
		hint = "Mueve la camara libremente",
		fn = function()
			if type(ScriptHook.HasLocalPlayerFreeCamera) == "function" and type(ScriptHook.SetLocalPlayerFreeCamera) == "function" then
				local ok, cur = pcall(ScriptHook.HasLocalPlayerFreeCamera)
				local nxt = not (ok and cur)
				pcall(ScriptHook.SetLocalPlayerFreeCamera, nxt)
				SafeNotify("FreeCam: " .. (nxt and "ON" or "OFF"))
			end
		end
	},
	{
		id = "entity_gc",
		title = "Limpiar Entidades Spawneadas (GC)",
		hint = "Libera memoria y evita lag",
		fn = function()
			if type(RunEntityGC) == "function" then RunEntityGC() end
		end
	},
	{
		id = "reset_player",
		title = "Resetear Jugador (Full Reset)",
		hint = "Restaura estados, camara y clima",
		fn = function()
			ResetPlayerSafe()
		end
	}
}

local function FindCatalogItem(id)
	for _, item in ipairs(FAVORITE_CATALOG) do
		if item.id == id then return item end
	end
	return nil
end

local function IsPinned(id)
	if not Storage or type(Storage.Data.PinnedFavorites) ~= "table" then return false end
	for _, pid in ipairs(Storage.Data.PinnedFavorites) do
		if pid == id then return true end
	end
	return false
end

local function TogglePinned(id)
	if not Storage then return false end
	if type(Storage.Data.PinnedFavorites) ~= "table" then
		Storage.Data.PinnedFavorites = {}
	end
	for i, pid in ipairs(Storage.Data.PinnedFavorites) do
		if pid == id then
			table.remove(Storage.Data.PinnedFavorites, i)
			Storage:Save()
			return false
		end
	end
	table.insert(Storage.Data.PinnedFavorites, id)
	Storage:Save()
	return true
end

local function SaveProfileSlot(slot)
	local sw = Script().StateWatcher
	if not sw or not Storage then return end
	local existing = Storage.Data.Profiles[slot]
	local name = (type(existing) == "table" and existing.name) or ("Perfil " .. slot)
	local states = {}
	for _, k in ipairs(PROFILE_KEYS) do
		if k == "vehicleGod" then
			states[k] = (Script().VehicleGod == true)
		elseif k == "infiniteBattery" and type(Globals) == "table" and type(Globals.FREEROAM) == "table" then
			states[k] = (Globals.FREEROAM.Trainer_InfiniteBattery == true)
		elseif k == "noRecoil" and type(Globals) == "table" and type(Globals.FREEROAM) == "table" then
			states[k] = (Globals.FREEROAM.Trainer_NoRecoil == true)
		elseif k == "droneNoCooldown" and type(Globals) == "table" and type(Globals.FREEROAM) == "table" then
			states[k] = (Globals.FREEROAM.Trainer_DroneCooldown == true)
		else
			states[k] = (sw:GetState(k) == true)
		end
	end
	local outfit = ""
	local plyId = GetValidPlayer()
	if plyId and type(ScriptHook.GetGraphicKitModelByEntityId) == "function" then
		local ok, m = pcall(ScriptHook.GetGraphicKitModelByEntityId, plyId)
		if ok and type(m) == "string" then outfit = m end
	end
	Storage.Data.Profiles[slot] = { name = name, states = states, outfit = outfit }
	Storage:Save()
	SafeNotify(string.format("Perfil %d guardado (%s)", slot, name))
end

local function LoadProfileSlot(slot)
	local sw = Script().StateWatcher
	if not sw or not Storage then return end
	local pr = Storage.Data.Profiles[slot]
	if type(pr) ~= "table" or type(pr.states) ~= "table" then
		SafeNotify("Perfil " .. slot .. " vacio (guarda primero)")
		return
	end
	for _, k in ipairs(PROFILE_KEYS) do
		local val = (pr.states[k] == true)
		if k == "vehicleGod" then
			Script().VehicleGod = val
			sw.Dirty["vehicleGod"] = true
		else
			sw:SetState(k, val)
		end
	end
	if type(Globals) == "table" and type(Globals.FREEROAM) == "table" then
		Globals.FREEROAM.Trainer_InfiniteBattery = (pr.states.infiniteBattery == true)
		Globals.FREEROAM.Trainer_NoRecoil = (pr.states.noRecoil == true)
		Globals.FREEROAM.Trainer_DroneCooldown = (pr.states.droneNoCooldown == true)
		Globals.FREEROAM.Trainer_InfiniteAmmo = (pr.states.unlimitedAmmo == true)
	end
	if pr.states.neverWanted then sw:ClearAllSearch() end
	if type(pr.outfit) == "string" and pr.outfit ~= "" and type(ScriptHook.SetLocalPlayerGraphicKitModel) == "function" then
		pcall(ScriptHook.SetLocalPlayerGraphicKitModel, pr.outfit)
	end
	SafeNotify(string.format("Perfil %d cargado (%s)", slot, pr.name or ("Perfil " .. slot)))
end

DedSecLoadProfileSlot = LoadProfileSlot

local function RenameProfileSlot(slot)
	if not Storage or not UI or type(UI.SimpleTextInput) ~= "function" then return end
	local pr = Storage.Data.Profiles[slot]
	if type(pr) ~= "table" then
		SafeNotify("Guarda el Perfil " .. slot .. " primero")
		return
	end
	UI.SimpleTextInput("Nombre Perfil " .. slot, function(ok, text)
		if ok and type(text) == "string" and text ~= "" then
			pr.name = string.sub(text, 1, 20)
			Storage:Save()
			SafeNotify("Perfil " .. slot .. ": " .. pr.name)
		end
	end, "Maximo 20 caracteres", 20)
end

local function ProfilesSubMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("PERFILES GUARDADOS (3 SLOTS)")
	AddBackButton(menu)

	if menu.AddSeparator then menu:AddSeparator("Inicio Automatico") end
	local autoIdx = menu:AddButton("Auto-Cargar al Iniciar: OFF", "Cicla entre OFF y Slot 1, 2 o 3", function()
		if not Storage or not Storage.Data then return end
		local cur = math.floor(tonumber(Storage.Data.AutoLoadProfile) or 0)
		local nxt = (cur + 1) % 4
		Storage.Data.AutoLoadProfile = nxt
		Storage:Save()
		SafeNotify(nxt == 0 and "Auto-Carga de Perfil: OFF" or ("Auto-Carga: Slot " .. nxt))
	end)

	if menu.AddSeparator then menu:AddSeparator("Gestion de Slots (Disco)") end
	for i = 1, 3 do
		local pr = Storage and Storage.Data.Profiles[i]
		local lbl = (type(pr) == "table" and pr.name) and pr.name or "Vacio"
		menu:AddButton(string.format("Cargar Slot %d [%s]", i, lbl), "Aplica poderes y outfit del perfil", function()
			LoadProfileSlot(i)
		end)
		menu:AddButton(string.format("Guardar Actual en Slot %d", i), "Guarda toggles activos + outfit", function()
			SaveProfileSlot(i)
		end)
		menu:AddButton(string.format("Renombrar Slot %d", i), "Pon un nombre a este perfil", function()
			RenameProfileSlot(i)
		end)
	end

	menu:OnUpdate(function()
		local cur = (Storage and Storage.Data and math.floor(tonumber(Storage.Data.AutoLoadProfile) or 0)) or 0
		local tag = (cur >= 1 and cur <= 3) and ("Slot " .. cur) or "OFF"
		menu:SetEntryText(autoIdx, "Auto-Cargar al Iniciar: " .. tag)
	end)

	return menu
end

local function CustomizeFavoritesMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("PERSONALIZAR FAVORITOS")
	AddBackButton(menu)

	menu:AddButton("Restaurar Favoritos por Defecto", "Vuelve a los 8 accesos iniciales", function()
		if Storage then
			Storage.Data.PinnedFavorites = {}
			for _, id in ipairs(DEFAULT_FAVS) do
				table.insert(Storage.Data.PinnedFavorites, id)
			end
			Storage:Save()
			SafeNotify("Favoritos restaurados (8)")
		end
	end)

	for _, item in ipairs(FAVORITE_CATALOG) do
		local tag = IsPinned(item.id) and "[ON] " or "[OFF] "
		menu:AddButton(tag .. item.title, "Pulsa Enter para anadir o quitar", function()
			local nowOn = TogglePinned(item.id)
			SafeNotify((nowOn and "+ " or "- ") .. string.sub(item.title, 1, 34))
		end)
	end

	return menu
end

local function UISettingsSubMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("AJUSTES DE INTERFAZ (UI PRO)")
	AddBackButton(menu)

	if menu.AddSeparator then menu:AddSeparator("Tema Visual (En Vivo)") end

	local themeItems = {
		{ key = "syntex",    title = "Tema: Syntex Labs (Oficial)",     hint = "Carbon obsidiana + Esmeralda Syntex" },
		{ key = "dedsec",    title = "Tema: DedSec Cyan",               hint = "Obsidiana + Cian electrico" },
		{ key = "redengine", title = "Tema: Red Engine (Carmesi)",      hint = "Obsidiana + Rojo carmesi" },
		{ key = "violet",    title = "Tema: DedSec Violet (Neon)",      hint = "Oscuro + Violeta neon" },
		{ key = "matrix",    title = "Tema: Terminal Green (Matrix)",   hint = "Terminal oscura + Verde Matrix" },
	}
	local themeIndices = {}
	for _, t in ipairs(themeItems) do
		local idx = menu:AddButton(t.title, t.hint, function()
			if type(DedSecApplyTheme) == "function" then
				local ok, label = DedSecApplyTheme(t.key, true)
				if ok then
					SafeNotify("Tema guardado: " .. tostring(label))
				end
			elseif Storage and Storage.Data then
				Storage.Data.UITheme = t.key
				Storage:Save()
				SafeNotify("Tema guardado: " .. t.key)
			end
		end)
		themeIndices[t.key] = { idx = idx, title = t.title }
	end

	if menu.AddSeparator then menu:AddSeparator("HUD y Escala") end

	local hudBarIdx = menu:AddCheckbox("Mini HUD Telemetria (Cerrado)", "Hora, km/h, coords y badges al cerrar", function(_, _, _, _, enabled)
		if Storage and Storage.Data then
			Storage.Data.ShowTelemetryHUD = enabled
			Storage:Save()
		end
		SafeNotify(enabled and "Mini HUD Telemetria: ON" or "Mini HUD Telemetria: OFF")
	end)

	local autoSaveIdx = menu:AddCheckbox("Auto-Guardar Ultimos Ajustes", "Restaura God/cheats al reiniciar/reload", function(_, _, _, _, enabled)
		if Storage and Storage.Data then
			Storage.Data.AutoRestoreLastSession = enabled
			Storage:Save()
		end
		SafeNotify(enabled and "Auto-Guardar Ajustes: ON" or "Auto-Guardar Ajustes: OFF")
	end)

	local scaleIdx = menu:AddButton("Escala de Interfaz: 100%", "Cicla entre 85%, 100% y 115%", function()
		local cur = (Storage and Storage.Data and tonumber(Storage.Data.UIScale)) or 1.0
		local nxt = 1.0
		if cur < 0.95 then nxt = 1.0
		elseif cur < 1.10 then nxt = 1.15
		else nxt = 0.85 end
		if type(DedSecSetUIScale) == "function" then DedSecSetUIScale(nxt, true)
		elseif Storage and Storage.Data then Storage.Data.UIScale = nxt; Storage:Save() end
		SafeNotify(string.format("Escala UI: %d%%", math.floor(nxt * 100 + 0.5)))
	end)

	local boldIdx = menu:AddCheckbox("Fuente Gruesa (Alta Legibilidad)", "Engrosa la letra con sombra nitida", function(_, _, _, _, enabled)
		if Storage and Storage.Data then
			Storage.Data.UIBoldFont = enabled
			Storage:Save()
		end
		if DedSecTheme then DedSecTheme.boldFont = enabled end
		SafeNotify(enabled and "Fuente Gruesa: ON" or "Fuente Fina: ON")
	end)

	if menu.AddSeparator then menu:AddSeparator("Modo de Interfaz") end

	local classicIdx = menu:AddCheckbox("Modo Clasico (UI.SimpleMenu)", "Usa menu clasico al recargar scripts", function(_, _, _, _, enabled)
		if Storage and Storage.Data then
			Storage.Data.UIClassicMode = enabled
			Storage:Save()
		end
		if DedSecTheme then DedSecTheme.classic = enabled end
		SafeNotify(enabled and "Modo clasico ON (recarga ScriptHook)" or "UI Pro ON (recarga ScriptHook)")
	end)

	if menu.AddSeparator then menu:AddSeparator("Utilidades UI") end

	menu:AddButton("Probar Notificacion Toast", "Muestra una alerta con el tema actual", function()
		SafeNotify("Syntex Labs UI Pro v7.6: Vista previa OK")
	end)
	menu:AddButton("Restaurar Ajustes UI por Defecto", "Vuelve a Syntex Labs, 100% y UI Pro", function()
		if Storage and Storage.Data then
			Storage.Data.UITheme = "syntex"
			Storage.Data.UIClassicMode = false
			Storage.Data.UIScale = 1.0
			Storage.Data.UIBoldFont = true
			Storage.Data.ShowTelemetryHUD = false
			Storage:Save()
		end
		if type(DedSecApplyTheme) == "function" then DedSecApplyTheme("syntex", false) end
		if type(DedSecSetUIScale) == "function" then DedSecSetUIScale(1.0, false) end
		if DedSecTheme then DedSecTheme.classic = false; DedSecTheme.boldFont = true end
		SafeNotify("Ajustes UI restaurados (Syntex Labs)")
	end)

	if menu.AddSeparator then menu:AddSeparator("Creditos / Acerca de") end
	menu:AddButton("Syntex Labs - Creditos Oficiales", "Diieeggoo0 | github.com/Diieeggoo0", function()
		print("====================================================")
		print("  SYNTEX LABS - DedSec Trainer Pro v7.6.0")
		print("  Autor: Diieeggoo0 (Syntex Labs Community)")
		print("  Repo:  https://github.com/Diieeggoo0/WD2-Extended-Spanish-Mods")
		print("  Mod Policia: github.com/Diieeggoo0/Watch-Dogs-2-Police-Mod-SFPDFR")
		print("  Motor: Nomad ScriptHook r185 (Watch Dogs 2 PC)")
		print("====================================================")
		SafeNotify("Hecho por Syntex Labs (Diieeggoo0)", "on")
	end)

	menu:OnUpdate(function()
		local cur = (DedSecTheme and DedSecTheme.preset) or (Storage and Storage.Data and Storage.Data.UITheme) or "dedsec"
		for k, info in pairs(themeIndices) do
			menu:SetEntryText(info.idx, (cur == k and "[ON] " or "") .. info.title)
		end
		local sc = (Storage and Storage.Data and tonumber(Storage.Data.UIScale)) or 1.0
		menu:SetEntryText(scaleIdx, string.format("Escala de Interfaz: %d%%", math.floor(sc * 100 + 0.5)))
		menu:SetChecked(hudBarIdx, Storage and Storage.Data and Storage.Data.ShowTelemetryHUD == true or false)
		menu:SetChecked(boldIdx, not (Storage and Storage.Data and Storage.Data.UIBoldFont == false))
		menu:SetChecked(autoSaveIdx, not (Storage and Storage.Data and Storage.Data.AutoRestoreLastSession == false))
		local isClassic = (Storage and Storage.Data and Storage.Data.UIClassicMode == true)
		menu:SetChecked(classicIdx, isClassic)
	end)
	return menu
end

local function FavoritesMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[0] FAVORITOS Y PERFILES")
	AddBackButton(menu)

	menu:AddButton("Perfiles Guardados (3 Slots) >", "Guarda tus poderes + outfit en 1 clic", ProfilesSubMenu)
	menu:AddButton("Personalizar Favoritos >", "Anade o quita accesos de esta lista", CustomizeFavoritesMenu)
	menu:AddButton("Ajustes de Interfaz (UI Pro) >", "Temas en vivo, modo clasico y toasts", UISettingsSubMenu)

	local pinned = (Storage and type(Storage.Data.PinnedFavorites) == "table") and Storage.Data.PinnedFavorites or DEFAULT_FAVS
	for _, id in ipairs(pinned) do
		local item = FindCatalogItem(id)
		if item then
			menu:AddButton(item.title, item.hint, item.fn)
		end
	end

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[0] Favoritos y Perfiles", "Accesos editables + 3 perfiles en disco", FavoritesMenu })
