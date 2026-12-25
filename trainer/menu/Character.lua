-- ============================================================================
-- [10] PERSONAJE, GADGETS Y CAMARA (MODO FOTO PRO) - DedSec Trainer Pro v6.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local CharRef = nil
local MinimapVisible = true
local PhotoModeActive = false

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

local function CharacterMenu()
	local menu = UI.SimpleMenu()
	CharRef = menu
	menu:SetTitle("[10] PERSONAJE, GADGETS Y CAMARA")
	AddBackButton(menu)

	local photoIdx = menu:AddCheckbox("Modo Foto Pro (1 Clic)", "FreeCam + Sin HUD + SlowMo + Lluvia", function()
		DedSecTogglePhotoMode()
	end)
	menu:AddButton("Camaras Cinematograficas (13 Vistas)", "Angulos de pelicula + DoF + Reset", Script():CacheMenu(CinematicCamerasMenu))
	local freecamIdx = menu:AddCheckbox("Camara Libre (FreeCam)", "Mueve la camara libremente", function()
		pcall(ScriptHook.SetLocalPlayerFreeCamera, not ScriptHook.HasLocalPlayerFreeCamera())
	end)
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
	menu:AddButton("Cambiar Modelo de Personaje (NPC)", "Transformate en cualquier NPC", Script():CacheMenu(ModelsCategoriesMenu))
	menu:AddButton("Relaciones con Facciones", "Hazte aliado o enemigo de bandas", Script():CacheMenu(FactionsRelMenu))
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
