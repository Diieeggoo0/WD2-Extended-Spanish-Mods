-- ============================================================================
-- [10] PERSONAJE, GADGETS Y CAMARA - DedSec Trainer Pro v5.1
-- ============================================================================
local CharRef = nil
local MinimapVisible = true

local function ModelPickerMenu(kitName)
	local menu = UI.SimpleMenu()
	menu:SetTitle("MODELO: " .. kitName)
	AddBackButton(menu, CharRef, "<< Atras (Personaje)")
	menu:AddSearch("Buscar modelo...", "Escribe para filtrar")
	if GraphicKitModels and GraphicKitModels[kitName] then
		for k, v in pairsByKeys(GraphicKitModels[kitName]) do
			menu:AddButton(k, v, function()
				ScriptHook.SetEntityGraphicKitModel(GetLocalPlayerEntityId(), v)
				ScriptHook.ShowNotification("Modelo aplicado: " .. k)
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
						SetSquadRelationship(affId, relId, GetLocalPlayerEntityId())
						ScriptHook.ShowNotification(affName .. " ahora es: " .. relName)
					end)
				end
				return sub
			end)
		end
	end
	return menu
end

local function CharacterMenu()
	local menu = UI.SimpleMenu()
	CharRef = menu
	menu:SetTitle("[10] PERSONAJE, GADGETS Y CAMARA")
	AddBackButton(menu)

	local freecamIdx = menu:AddCheckbox("Camara Libre (FreeCam)", "Mueve la camara libremente", function()
		ScriptHook.SetLocalPlayerFreeCamera(not ScriptHook.HasLocalPlayerFreeCamera())
	end)
	local hudIdx = menu:AddCheckbox("Mostrar HUD Completo", "Oculta toda la interfaz para fotos", function()
		if ScriptHook.IsIngameUIEnabled() then
			SendShowOrHideAllUIEvent(0)
		else
			SendShowOrHideAllUIEvent(1)
		end
	end)
	local mapIdx = menu:AddCheckbox("Mostrar Minimapa", "Oculta o muestra solo el minimapa", function()
		MinimapVisible = not MinimapVisible
		if type(SetMinimapVisibility) == "function" then
			pcall(SetMinimapVisibility, MinimapVisible and 1 or 0)
			ScriptHook.ShowNotification(MinimapVisible and "Minimapa: ON" or "Minimapa: OFF")
		end
	end)
	menu:AddButton("Cambiar Modelo de Personaje (NPC)", "Transformate en cualquier NPC", Script():CacheMenu(ModelsCategoriesMenu))
	menu:AddButton("Relaciones con Facciones", "Hazte aliado o enemigo de bandas", Script():CacheMenu(FactionsRelMenu))
	menu:AddButton("Conectar al Dron (Cuadricoptero)", "Despliega y controla el dron", function()
		SetFlyingDroneAvailable(1); SetFlyingDroneCannotDeploy(0); MakeRCEntityDisconnectAvailable(1); ConnectToFlyingDrone(GetLocalPlayerEntityId())
	end)
	menu:AddButton("Desconectar Dron", "Recoge el cuadricoptero", function()
		local p = GetLocalPlayerEntityId()
		pcall(DisconnectFromFlyingDrone, p); pcall(CallBackFlyingDrone, p)
	end)
	menu:AddButton("Conectar al Jumper RC", "Despliega y controla el Jumper RC", function()
		SetToyCarAvailable(1); SetToyCarCannotDeploy(0); MakeRCEntityDisconnectAvailable(1); ConnectToToyCar(GetLocalPlayerEntityId())
	end)
	menu:AddButton("Desconectar Jumper RC", "Recoge el Jumper RC", function()
		local p = GetLocalPlayerEntityId()
		pcall(DisconnectFromToyCar, p); pcall(CallBackToyCar, p)
	end)

	menu:OnUpdate(function()
		menu:SetChecked(freecamIdx, ScriptHook.HasLocalPlayerFreeCamera())
		menu:SetEntryEnabled(freecamIdx, not ScriptHook.HasLocalPlayerNoclip())
		menu:SetChecked(mapIdx, MinimapVisible)
		if ScriptHook.IsIngameUIEnabled then
			menu:SetChecked(hudIdx, ScriptHook.IsIngameUIEnabled())
		end
	end)
	return menu
end

table.insert(SimpleTrainerMenuItems, { "[10] Personaje, Gadgets y Camara", "FreeCam, HUD, minimapa, NPCs y RC", Script():CacheMenu(CharacterMenu) })
