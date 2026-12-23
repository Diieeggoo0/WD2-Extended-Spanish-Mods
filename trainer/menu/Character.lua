-- Personaje, Gadgets y Camara (DedSec Trainer v4.0)
local CharRef = nil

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

local BundleToULCPrefix = {
	["CustoPacks.Punk"]            = "Punk.",
	["CustoPacks.Trash"]           = "CustoPack3_Trash.",
	["CustoPacks.Homeless"]        = "Homeless.",
	["CustoPacks.8Bit"]            = "8Bit.",
	["CustoPacks.Fresh"]           = "CustoPack3_Fresh.",
	["CustoPacks.Football"]        = "Football.",
	["CustoPacks.Neon"]            = "CustoPack3_Neon.",
	["CustoPacks.FlowerPower"]     = "FlowerPower.",
	["CustoPacks.Pop"]             = "CustoPack3_Pop.",
	["CustoPacks.StreetArt"]       = "StreetArt.",
	["CustoPacks.DragQueen"]       = "DragQueen.",
	["CustoPacks.British"]         = "CustoPack3_British.",
	["CustoPacks.PrivateEye"]      = "PrivateEye.",
	["CustoPacks.70s"]             = "CustoPack3_70s.",
	["CustoPacks.BlackHat"]        = "BlackHat.",
	["CustoPacks.CultMember"]      = "CultMember.",
	["CustoPacks.Patriotic"]       = "Patriotic.",
	["CustoPacks.DLC3_Police"]     = "DLC3_Police.",
	["CustoPacks.DLC3_Fireman"]    = "DLC3_Fireman.",
	["CustoPacks.DLC3_Paramedic"]  = "DLC3_Paramedic.",
	["CustoPacks.BlackOps"]        = "BlackOps.",
	["CustoPacks.MadScientist"]    = "MadScientist.",
	["CustoPacks.UbisoftEmployee"] = "UbisoftEmployee."
}

local function EquipULCPrefix(prefix, label)
	if not ItemClothingULC then return 0 end
	local n = 0
	for k, id in pairs(ItemClothingULC) do
		-- Solo prendas individuales (Prefix.Slot.Prenda, con 2 puntos)
		if type(id) == "string" and string.sub(k, 1, #prefix) == prefix then
			local _, dots = string.gsub(k, "%.", "")
			if dots >= 2 then
				ScriptHook.AddInventoryItem(id, 1)
				if type(EquipItem) == "function" then pcall(EquipItem, id) end
				n = n + 1
			end
		end
	end
	return n
end

local function EquipBundleByKey(bundleKey, label)
	local bId = ItemClothingBundles and ItemClothingBundles[bundleKey]
	if bId then
		ScriptHook.AddInventoryItem(bId, 1)
	end
	local prefix = BundleToULCPrefix[bundleKey]
	local pieces = 0
	if prefix then
		pieces = EquipULCPrefix(prefix, label)
	end
	if pieces > 0 then
		ScriptHook.ShowNotification(string.format("Pack %s desbloqueado (%d prendas en tu Armario)", label, pieces))
	else
		ScriptHook.ShowNotification("Pack " .. label .. " desbloqueado en tu Armario")
	end
end

local StylesMenuRef = nil

local function RecreatedWD2EStoresMenu()
	local menu = UI.SimpleMenu()
	StylesMenuRef = menu
	menu:SetTitle("TIENDAS Y PACKS WD2E (RECREADOS)")
	AddBackButton(menu, CharRef, "<< Atras (Personaje)")

	menu:AddButton(">> Desbloquear TODOS los 25 Conjuntos Completos", "Desbloquea todos los packs completos para ponertelos en 1 clic en Armario > Estilos", function()
		local total = 0
		if ItemClothingBundles then
			for _, id in pairs(ItemClothingBundles) do
				if type(id) == "string" then
					ScriptHook.AddInventoryItem(id, 1)
					total = total + 1
				end
			end
		end
		if ItemClothingULC then
			for _, id in pairs(ItemClothingULC) do
				if type(id) == "string" then
					ScriptHook.AddInventoryItem(id, 1)
				end
			end
		end
		ScriptHook.ShowNotification("Desbloqueados " .. total .. " conjuntos completos en Armario > Estilos")
	end)
	menu:AddButton("Abrir Armario Aqui (Cualquier Lugar)", "Abre el guardarropa sin ir a una tienda", function()
		if type(OpenMenuPage) == "function" then
			pcall(OpenMenuPage, "UIMenuPageDB.9223372046350598820")
		end
	end)

	menu:AddButton("The Pirate's Chest (Rebelde / Cuero)", "Packs Punk, Trash y Homeless", function()
		local sub = UI.SimpleMenu()
		sub:SetTitle("THE PIRATE'S CHEST")
		AddBackButton(sub, StylesMenuRef, "<< Atras (Tiendas)")
		sub:AddButton("Equipar Pack Punk", "Estilo rebelde / cuero", function() EquipBundleByKey("CustoPacks.Punk", "Punk") end)
		sub:AddButton("Equipar Pack Trash", "Estilo callejero desgastado", function() EquipBundleByKey("CustoPacks.Trash", "Trash") end)
		sub:AddButton("Equipar Pack Homeless", "Capas y abrigos gastados", function() EquipBundleByKey("CustoPacks.Homeless", "Homeless") end)
		return sub
	end)

	menu:AddButton("Robbie's Tee's (Camisetas Graficas)", "Packs 8-Bit, Fresh, Football y Camisetas Ubisoft", function()
		local sub = UI.SimpleMenu()
		sub:SetTitle("ROBBIE'S TEE'S")
		AddBackButton(sub, StylesMenuRef, "<< Atras (Tiendas)")
		sub:AddButton("Equipar Pack 8-Bit", "Camisetas y estilo retro 8-Bit", function() EquipBundleByKey("CustoPacks.8Bit", "8-Bit") end)
		sub:AddButton("Equipar Pack Fresh", "Estilo streetwear fresco", function() EquipBundleByKey("CustoPacks.Fresh", "Fresh") end)
		sub:AddButton("Equipar Pack Football", "Camisetas deportivas", function() EquipBundleByKey("CustoPacks.Football", "Football") end)
		sub:AddButton("Equipar Camisetas Ubisoft", "Coleccion UbisoftShirts", function() EquipULCPrefix("UbisoftShirts.", "Ubisoft Shirts") end)
		return sub
	end)

	menu:AddButton("Sergeant Rainbow (Color / Neon / Pop)", "Packs FlowerPower, Neon, Pop, DragQueen y StreetArt", function()
		local sub = UI.SimpleMenu()
		sub:SetTitle("SERGEANT RAINBOW")
		AddBackButton(sub, StylesMenuRef, "<< Atras (Tiendas)")
		sub:AddButton("Equipar Pack Neon", "Colores neon brillantes", function() EquipBundleByKey("CustoPacks.Neon", "Neon") end)
		sub:AddButton("Equipar Pack Flower Power", "Estilo colorido / psicodelico", function() EquipBundleByKey("CustoPacks.FlowerPower", "Flower Power") end)
		sub:AddButton("Equipar Pack Pop", "Estilo Pop colorido", function() EquipBundleByKey("CustoPacks.Pop", "Pop") end)
		sub:AddButton("Equipar Pack Street Art", "Graffiti y colores vivos", function() EquipBundleByKey("CustoPacks.StreetArt", "Street Art") end)
		sub:AddButton("Equipar Pack Drag Queen", "Estilo extravagante", function() EquipBundleByKey("CustoPacks.DragQueen", "Drag Queen") end)
		return sub
	end)

	menu:AddButton("Walker & South (Elegante / Britanico)", "Packs British, Private Eye y 70s", function()
		local sub = UI.SimpleMenu()
		sub:SetTitle("WALKER & SOUTH")
		AddBackButton(sub, StylesMenuRef, "<< Atras (Tiendas)")
		sub:AddButton("Equipar Pack British", "Estilo britanico clasico", function() EquipBundleByKey("CustoPacks.British", "British") end)
		sub:AddButton("Equipar Pack Private Eye", "Gabardina y sombrero detective", function() EquipBundleByKey("CustoPacks.PrivateEye", "Private Eye") end)
		sub:AddButton("Equipar Pack 70s", "Estilo elegante anos 70", function() EquipBundleByKey("CustoPacks.70s", "70s") end)
		return sub
	end)

	menu:AddButton("Chinatown Clothing Store (Urbano / Oscuro)", "Packs BlackHat y Cult Member", function()
		local sub = UI.SimpleMenu()
		sub:SetTitle("CHINATOWN CLOTHING STORE")
		AddBackButton(sub, StylesMenuRef, "<< Atras (Tiendas)")
		sub:AddButton("Equipar Pack BlackHat", "Estilo hacker oscuro", function() EquipBundleByKey("CustoPacks.BlackHat", "BlackHat") end)
		sub:AddButton("Equipar Pack Cult Member", "Tunica y mascara oscura", function() EquipBundleByKey("CustoPacks.CultMember", "Cult Member") end)
		return sub
	end)

	menu:AddButton("Garments & Textiles (Clasico / DedSec)", "Packs Patriotic, DedSec y Default", function()
		local sub = UI.SimpleMenu()
		sub:SetTitle("GARMENTS & TEXTILES")
		AddBackButton(sub, StylesMenuRef, "<< Atras (Tiendas)")
		sub:AddButton("Equipar Pack Patriotic", "Estilo clasico americano", function() EquipBundleByKey("CustoPacks.Patriotic", "Patriotic") end)
		sub:AddButton("Equipar Ropa DedSec", "Conjunto oficial DedSec", function() EquipBundleByKey("Default.DedsecClothes", "DedSec") end)
		sub:AddButton("Equipar Ropa Inicial", "Conjunto clasico de Marcus", function() EquipBundleByKey("Default.Default", "Inicial") end)
		return sub
	end)

	menu:AddButton("Geek Store (Cosplay / Tactico / WD1)", "Policia, Bombero, Paramedico, BlackOps, MadScientist, Aiden WD1", function()
		local sub = UI.SimpleMenu()
		sub:SetTitle("GEEK STORE (COSPLAY GEAR)")
		AddBackButton(sub, StylesMenuRef, "<< Atras (Tiendas)")
		sub:AddButton("Equipar Traje Policia", "Uniforme oficial SFPD (DLC3)", function() EquipBundleByKey("CustoPacks.DLC3_Police", "Policia") end)
		sub:AddButton("Equipar Traje Bombero", "Uniforme de bombero (DLC3)", function() EquipBundleByKey("CustoPacks.DLC3_Fireman", "Bombero") end)
		sub:AddButton("Equipar Traje Paramedico", "Uniforme de paramedico (DLC3)", function() EquipBundleByKey("CustoPacks.DLC3_Paramedic", "Paramedico") end)
		sub:AddButton("Equipar Traje BlackOps", "Equipo tactico militar", function() EquipBundleByKey("CustoPacks.BlackOps", "BlackOps") end)
		sub:AddButton("Equipar Traje Cientifico Loco", "Cosplay Mad Scientist", function() EquipBundleByKey("CustoPacks.MadScientist", "Mad Scientist") end)
		sub:AddButton("Equipar Empleado Ubisoft", "Conjunto Ubisoft Employee", function() EquipBundleByKey("CustoPacks.UbisoftEmployee", "Ubisoft Employee") end)
		sub:AddButton("Equipar Traje Aiden Pearce (WD1)", "Gabardina y gorra de Watch Dogs 1", function() EquipULCPrefix("WD1_Clothing_ULC.", "Aiden Pearce WD1") end)
		return sub
	end)

	return menu
end

local function CharacterMenu()
	local menu = UI.SimpleMenu()
	CharRef = menu
	menu:SetTitle("PERSONAJE, GADGETS Y CAMARA")
	AddBackButton(menu)

	local freecamIdx = menu:AddCheckbox("Camara Libre (FreeCam)", "Mueve la camara libremente por el mapa", function()
		ScriptHook.SetLocalPlayerFreeCamera(not ScriptHook.HasLocalPlayerFreeCamera())
	end)
	local hudIdx = menu:AddCheckbox("Mostrar HUD del Juego", "Oculta o muestra la interfaz para fotos", function()
		if ScriptHook.IsIngameUIEnabled() then
			SendShowOrHideAllUIEvent(0)
		else
			SendShowOrHideAllUIEvent(1)
		end
	end)
	menu:AddButton("Cambiar Modelo de Personaje (NPC)", "Transformate en cualquier NPC o faccion", Script():CacheMenu(ModelsCategoriesMenu))
	menu:AddButton("Relaciones con Facciones", "Hazte aliado o enemigo de policia y bandas", Script():CacheMenu(FactionsRelMenu))
	menu:AddButton("Conectar al Dron (Cuadricoptero)", "Despliega y controla el dron", function()
		SetFlyingDroneAvailable(1); SetFlyingDroneCannotDeploy(0); MakeRCEntityDisconnectAvailable(1); ConnectToFlyingDrone(GetLocalPlayerEntityId())
	end)
	menu:AddButton("Conectar al Jumper RC", "Despliega y controla el Jumper RC", function()
		SetToyCarAvailable(1); SetToyCarCannotDeploy(0); MakeRCEntityDisconnectAvailable(1); ConnectToToyCar(GetLocalPlayerEntityId())
	end)

	menu:OnUpdate(function()
		menu:SetChecked(freecamIdx, ScriptHook.HasLocalPlayerFreeCamera())
		menu:SetEntryEnabled(freecamIdx, not ScriptHook.HasLocalPlayerNoclip())
		if ScriptHook.IsIngameUIEnabled then
			menu:SetChecked(hudIdx, ScriptHook.IsIngameUIEnabled())
		end
	end)
	return menu
end

table.insert(SimpleTrainerMenuItems, { "Personaje, Gadgets y Camara", "Camara libre, HUD, NPCs y gadgets", Script():CacheMenu(CharacterMenu) })