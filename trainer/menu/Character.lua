-- ============================================================================
-- [10] PERSONAJE, GADGETS Y CAMARA (MODO FOTO PRO) - DedSec Trainer Pro v6.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local CharRef = nil
local MinimapVisible = true
local PhotoModeActive = false

function DedSecIsPhotoModeActive()
	return PhotoModeActive == true
end

function DedSecResetPhotoModeState()
	PhotoModeActive = false
	MinimapVisible = true
end

function DedSecTogglePhotoMode()
	PhotoModeActive = not PhotoModeActive
	if PhotoModeActive then
		pcall(ScriptHook.SetLocalPlayerFreeCamera, true)
		pcall(SendShowOrHideAllUIEvent, 0)
		pcall(SetMinimapVisibility, 0)
		pcall(SetTimeScale, 0.05)
		pcall(StartAfterRain)
		MinimapVisible = false
		SafeNotify("MODO FOTO PRO: ON")
	else
		pcall(ScriptHook.SetLocalPlayerFreeCamera, false)
		pcall(SendShowOrHideAllUIEvent, 1)
		pcall(SetMinimapVisibility, 1)
		pcall(SetTimeScale, 1.0)
		pcall(StopAfterRain)
		MinimapVisible = true
		SafeNotify("MODO FOTO PRO: OFF")
	end
end

local function ModelPickerMenu(kitName)
	local menu = UI.SimpleMenu()
	menu:SetTitle("MODELO: " .. kitName)
	AddBackButton(menu, CharRef, "<< Atras (Personaje)")
	menu:AddSearch("Buscar modelo...", "Escribe para filtrar")
	if GraphicKitModels and GraphicKitModels[kitName] then
		for k, v in pairsByKeys(GraphicKitModels[kitName]) do
			menu:AddButton(k, v, function()
				pcall(ScriptHook.SetEntityGraphicKitModel, GetLocalPlayerEntityId(), v)
				SafeNotify("Modelo aplicado: " .. k)
			end)
		end
	end
	return menu
end

local function ModelsCategoriesMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("CAMBIAR MODELO (NPC / PERSONAJE)")
	AddBackButton(menu, CharRef, "<< Atras (Personaje)")
	if GraphicKits then
		for k, _ in pairsByKeys(GraphicKits) do
			menu:AddButton(k, "Modelos de " .. k, function() return ModelPickerMenu(k) end)
		end
	end
	return menu
end

local function FactionsRelMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("RELACION CON FACCIONES")
	AddBackButton(menu, CharRef, "<< Atras (Personaje)")
	if Affiliation then
		for affName, affId in pairsByKeys(Affiliation) do
			menu:AddButton(affName, "Cambiar relacion con " .. affName, function()
				local sub = UI.SimpleMenu()
				sub:SetTitle("Relacion: " .. affName)
				AddBackButton(sub, menu, "<< Atras (Facciones)")
				for relName, relId in pairsByKeys(RelationShips) do
					sub:AddButton(relName, "Poner " .. affName .. " en " .. relName, function()
						pcall(SetSquadRelationship, affId, relId, GetLocalPlayerEntityId())
						SafeNotify(affName .. " -> " .. relName)
					end)
				end
				return sub
			end)
		end
	end
	return menu
end

local function CinematicCamerasMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("CAMARAS CINEMATOGRAFICAS")
	AddBackButton(menu, CharRef, "<< Atras (Personaje)")

	menu:AddButton("Restaurar Camara (Volver a Marcus)", "Resetea la camara detras del jugador", function()
		pcall(ScriptHook.CameraReset)
		if type(ResetCameraPosition) == "function" then pcall(ResetCameraPosition) end
		SafeNotify("Camara restaurada")
	end)
	menu:AddButton("Desenfoque Fondo (DoF): ON", "Efecto cine Depth of Field", function()
		if type(EnableCameraDoF) == "function" then pcall(EnableCameraDoF, 1); SafeNotify("Camera DoF: ON") end
	end)
	menu:AddButton("Desenfoque Fondo (DoF): OFF", "Desactiva Depth of Field", function()
		if type(EnableCameraDoF) == "function" then pcall(EnableCameraDoF, 0); SafeNotify("Camera DoF: OFF") end
	end)
	if CameraSpots then
		for _, spot in ipairs(CameraSpots) do
			local name, c = spot[1], spot[2]
			if c then
				menu:AddButton("Vista: " .. name, "Camara fija en " .. name, function()
					pcall(ScriptHook.CameraSetCustom, c[1], c[2], c[3], c[4], c[5], c[6])
					SafeNotify("Camara: " .. name)
				end)
			end
		end
	end
	return menu
end

local function FindWeatherByPattern(pattern)
	if type(WeatherIDs) ~= "table" then return nil end
	local lowPat = string.lower(pattern)
	for k, v in pairsByKeys(WeatherIDs) do
		if string.lower(tostring(k)):find(lowPat, 1, true) then
			return v
		end
	end
	return nil
end

local function ApplyPhotoAtmosphere(label, hour, minute, weatherPat, afterRain, dofOn)
	if type(SetTimeOfDayHourAndMinute) == "function" then
		pcall(SetTimeOfDayHourAndMinute, hour, minute)
	end
	if weatherPat then
		local wid = FindWeatherByPattern(weatherPat)
		if wid and type(PushEnvironmentWeatherOverride) == "function" then
			pcall(PushEnvironmentWeatherOverride, wid, 1)
		end
	elseif type(PopEnvironmentWeatherOverride) == "function" then
		pcall(PopEnvironmentWeatherOverride)
	end
	if afterRain then
		if type(StartAfterRain) == "function" then pcall(StartAfterRain) end
	else
		if type(StopAfterRain) == "function" then pcall(StopAfterRain) end
	end
	if type(EnableCameraDoF) == "function" then
		pcall(EnableCameraDoF, dofOn and 1 or 0)
	end
	SafeNotify("Foto Pro: " .. label)
end

function DedSecApplyPhotoPreset(name)
	local q = string.lower(tostring(name or ""))
	if q == "sunset" or q == "atardecer" or q == "golden" then
		ApplyPhotoAtmosphere("Atardecer Dorado", 19, 15, "clear", false, true)
		return true
	elseif q == "neon" or q == "cyberpunk" or q == "noche" then
		ApplyPhotoAtmosphere("Noche Neon", 23, 30, "rain", true, true)
		return true
	elseif q == "fog" or q == "niebla" then
		ApplyPhotoAtmosphere("Niebla SF", 6, 45, "fog", false, true)
		return true
	elseif q == "noon" or q == "mediodia" or q == "clean" then
		ApplyPhotoAtmosphere("Mediodia Limpio", 13, 0, "clear", false, false)
		if type(EnableMotionBlur) == "function" then pcall(EnableMotionBlur, 0) end
		return true
	elseif q == "storm" or q == "tormenta" then
		ApplyPhotoAtmosphere("Tormenta Dramatica", 18, 0, "storm", true, true)
		return true
	elseif q == "reset" or q == "normal" then
		if type(PopEnvironmentWeatherOverride) == "function" then pcall(PopEnvironmentWeatherOverride) end
		if type(StopAfterRain) == "function" then pcall(StopAfterRain) end
		if type(EnableCameraDoF) == "function" then pcall(EnableCameraDoF, 0) end
		if type(SetTimeScale) == "function" then pcall(SetTimeScale, 1.0) end
		SafeNotify("Atmosfera y optica restauradas")
		return true
	end
	return false
end

local function PhotoStudioMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("ESTUDIO FOTO PRO (ATMOSFERA)")
	AddBackButton(menu, CharRef, "<< Atras (Personaje)")

	if menu.AddSeparator then menu:AddSeparator("Presets de Iluminacion y Clima") end
	menu:AddButton("Atardecer Dorado (Golden Hour)", "19:15 + cielo limpio + DoF cine", function()
		ApplyPhotoAtmosphere("Atardecer Dorado", 19, 15, "clear", false, true)
	end)
	menu:AddButton("Noche Neon + Lluvia (Cyberpunk)", "23:30 + lluvia + reflejos + DoF", function()
		ApplyPhotoAtmosphere("Noche Neon", 23, 30, "rain", true, true)
	end)
	menu:AddButton("Niebla San Francisco (Amanecer)", "06:45 + niebla + DoF suave", function()
		ApplyPhotoAtmosphere("Niebla SF", 6, 45, "fog", false, true)
	end)
	menu:AddButton("Mediodia Limpio (Estudio)", "13:00 + luz neutra sin motion blur", function()
		ApplyPhotoAtmosphere("Mediodia Limpio", 13, 0, "clear", false, false)
		if type(EnableMotionBlur) == "function" then pcall(EnableMotionBlur, 0) end
	end)
	menu:AddButton("Tormenta Dramatica", "18:00 + tormenta + asfalto mojado", function()
		ApplyPhotoAtmosphere("Tormenta Dramatica", 18, 0, "storm", true, true)
	end)
	menu:AddButton("Restaurar Clima y Optica Normal", "Vuelve a clima dinamico y 1.0x", function()
		if type(PopEnvironmentWeatherOverride) == "function" then pcall(PopEnvironmentWeatherOverride) end
		if type(StopAfterRain) == "function" then pcall(StopAfterRain) end
		if type(EnableCameraDoF) == "function" then pcall(EnableCameraDoF, 0) end
		if type(SetTimeScale) == "function" then pcall(SetTimeScale, 1.0) end
		SafeNotify("Atmosfera y optica restauradas")
	end)

	if menu.AddSeparator then menu:AddSeparator("Congelar / Velocidad de Escena") end
	menu:AddButton("Congelar Escena (0.01x)", "Pausa casi total para capturas", function()
		if type(SetTimeScale) == "function" then pcall(SetTimeScale, 0.01); SafeNotify("Escena congelada (0.01x)") end
	end)
	menu:AddButton("Ultra Lento (0.05x)", "Camara ultra lenta para accion", function()
		if type(SetTimeScale) == "function" then pcall(SetTimeScale, 0.05); SafeNotify("Velocidad Foto: 0.05x") end
	end)
	menu:AddButton("Lento Cinematografico (0.25x)", "Movimiento suave para video", function()
		if type(SetTimeScale) == "function" then pcall(SetTimeScale, 0.25); SafeNotify("Velocidad Foto: 0.25x") end
	end)
	menu:AddButton("Velocidad Normal (1.0x)", "Restaura velocidad normal", function()
		if type(SetTimeScale) == "function" then pcall(SetTimeScale, 1.0); SafeNotify("Velocidad: 1.0x") end
	end)

	if menu.AddSeparator then menu:AddSeparator("Optica y Reflejos") end
	menu:AddButton("DoF (Desenfoque Fondo): ON", "Activa Depth of Field de cine", function()
		if type(EnableCameraDoF) == "function" then pcall(EnableCameraDoF, 1); SafeNotify("Camera DoF: ON") end
	end)
	menu:AddButton("DoF (Desenfoque Fondo): OFF", "Desactiva Depth of Field", function()
		if type(EnableCameraDoF) == "function" then pcall(EnableCameraDoF, 0); SafeNotify("Camera DoF: OFF") end
	end)
	menu:AddButton("Calles Mojadas (Reflejos): ON", "Activa efecto lluvia en asfalto", function()
		if type(StartAfterRain) == "function" then pcall(StartAfterRain); SafeNotify("Reflejos: ON") end
	end)
	menu:AddButton("Calles Mojadas (Reflejos): OFF", "Desactiva reflejos de lluvia", function()
		if type(StopAfterRain) == "function" then pcall(StopAfterRain); SafeNotify("Reflejos: OFF") end
	end)
	return menu
end

local function CharacterMenu()
	local menu = UI.SimpleMenu()
	CharRef = menu
	menu:SetTitle("[10] PERSONAJE, GADGETS Y CAMARA")
	AddBackButton(menu)

	AddSection(menu, "Modo Foto y Camaras")
	local photoIdx = menu:AddCheckbox("Modo Foto Pro (1 Clic)", "FreeCam + Sin HUD + SlowMo + Lluvia", function()
		DedSecTogglePhotoMode()
	end)
	menu:AddButton("Estudio Foto Pro (Atmosfera) >", "Presets luz/clima, congelar y DoF", Script():CacheMenu(PhotoStudioMenu))
	menu:AddButton("Camaras Cinematograficas (13 Vistas) >", "Angulos de pelicula + DoF + Reset", Script():CacheMenu(CinematicCamerasMenu))
	local freecamIdx = menu:AddCheckbox("Camara Libre (FreeCam)", "Mueve la camara libremente", function()
		pcall(ScriptHook.SetLocalPlayerFreeCamera, not ScriptHook.HasLocalPlayerFreeCamera())
	end)

	AddSection(menu, "Interfaz (HUD y Minimapa)")
	local hudIdx = menu:AddCheckbox("Mostrar HUD Completo", "Oculta toda la interfaz para fotos", function()
		if ScriptHook.IsIngameUIEnabled() then
			pcall(SendShowOrHideAllUIEvent, 0)
		else
			pcall(SendShowOrHideAllUIEvent, 1)
		end
	end)
	local mapIdx = menu:AddCheckbox("Mostrar Minimapa", "Oculta o muestra solo el minimapa", function()
		MinimapVisible = not MinimapVisible
		pcall(SetMinimapVisibility, MinimapVisible and 1 or 0)
		SafeNotify(MinimapVisible and "Minimapa: ON" or "Minimapa: OFF")
	end)

	AddSection(menu, "Personaje, Facciones y Gadgets RC")
	menu:AddButton("Cambiar Modelo de Personaje (NPC) >", "Transformate en cualquier NPC", Script():CacheMenu(ModelsCategoriesMenu))
	menu:AddButton("Relaciones con Facciones >", "Hazte aliado o enemigo de bandas", Script():CacheMenu(FactionsRelMenu))
	menu:AddButton("Conectar al Dron (Cuadricoptero)", "Despliega y controla el dron", function()
		pcall(SetFlyingDroneAvailable, 1); pcall(SetFlyingDroneCannotDeploy, 0); pcall(MakeRCEntityDisconnectAvailable, 1); pcall(ConnectToFlyingDrone, GetLocalPlayerEntityId())
	end)
	menu:AddButton("Desconectar Dron", "Recoge el cuadricoptero", function()
		local p = GetLocalPlayerEntityId()
		pcall(DisconnectFromFlyingDrone, p); pcall(CallBackFlyingDrone, p)
	end)
	menu:AddButton("Conectar al Jumper RC", "Despliega y controla el Jumper RC", function()
		pcall(SetToyCarAvailable, 1); pcall(SetToyCarCannotDeploy, 0); pcall(MakeRCEntityDisconnectAvailable, 1); pcall(ConnectToToyCar, GetLocalPlayerEntityId())
	end)
	menu:AddButton("Desconectar Jumper RC", "Recoge el Jumper RC", function()
		local p = GetLocalPlayerEntityId()
		pcall(DisconnectFromToyCar, p); pcall(CallBackToyCar, p)
	end)

	menu:OnUpdate(function()
		menu:SetChecked(photoIdx, PhotoModeActive)
		menu:SetChecked(freecamIdx, ScriptHook.HasLocalPlayerFreeCamera())
		menu:SetEntryEnabled(freecamIdx, not ScriptHook.HasLocalPlayerNoclip())
		menu:SetChecked(mapIdx, MinimapVisible)
		if ScriptHook.IsIngameUIEnabled then
			menu:SetChecked(hudIdx, ScriptHook.IsIngameUIEnabled())
		end
	end)
	return menu
end

table.insert(SimpleTrainerMenuItems, { "[10] Personaje, Gadgets y Camara", "Modo Foto Pro, FreeCam, HUD y RC", Script():CacheMenu(CharacterMenu) })
