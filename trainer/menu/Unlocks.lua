-- ============================================================================
-- [3] DESBLOQUEOS Y PROGRESO (100% COMPLETO) - DedSec Trainer Pro v6.7.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local function GiveItemSafe(itemId, qty)
	if type(itemId) ~= "string" or itemId == "" then return false end
	local amount = qty or 1
	local ok = pcall(ScriptHook.AddInventoryItem, itemId, amount)
	if type(AddItem) == "function" then
		pcall(AddItem, itemId, amount)
	end
	return ok
end

local function UnlockTable(tbl, label, filterFn, silent)
	if type(tbl) ~= "table" then
		if not silent then SafeNotify("Tabla no disponible: " .. tostring(label), "danger") end
		return 0
	end
	local count = 0
	for k, itemId in pairs(tbl) do
		if type(itemId) == "string" and (not filterFn or filterFn(tostring(k), itemId)) then
			GiveItemSafe(itemId, 1)
			count = count + 1
		end
	end
	if not silent then
		SafeNotify(string.format("%s: %d desbloqueados", tostring(label), count), "on")
	end
	return count
end

-- +100 Puntos de Investigacion (funciona incluso en Nivel 45+ con +0 RP por nivel)
local function GiveResearchPoints(amount, silent)
	local pts = amount or 100
	local rpId = (Items and Items["SkillPointReward.Skillpoint"]) or "D64BC2C602000080"
	GiveItemSafe(rpId, pts)
	-- Respaldo por progression ID 1 (Skill/Research Points en WD2)
	pcall(ScriptHook.SetProgression, 1, pts)
	if not silent then
		SafeNotify(string.format("+%d Puntos de Investigacion (RP)", pts), "on")
	end
end

-- Todos los Datos Clave (Key Data) para desbloquear nodos bloqueados del arbol
local function UnlockAllKeyData(silent)
	local n = 0
	n = n + UnlockTable(ItemComponents, "Datos Clave", function(k)
		return not string.find(k, "DONOTUSE", 1, true)
	end, true)
	n = n + UnlockTable(ItemAccessCodes, "Codigos Acceso", function(k)
		return k ~= "Template"
	end, true)
	n = n + UnlockTable(ItemAccessCodesCoop, "Codigos Coop", nil, true)
	if not silent then
		SafeNotify(string.format("Datos Clave y accesos: %d desbloqueados", n), "on")
	end
	return n
end

-- Todas las habilidades, mejoras de hackeo, BotNet y Gadgets
local function UnlockAllSkillsAndUpgrades(silent)
	local n = 0
	n = n + UnlockTable(ItemSkills, "Skill Tree", nil, true)
	n = n + UnlockTable(ItemUpgrades, "Mejoras Hack", nil, true)
	local extras = {
		"ToyCar.Drone.FlyingDrone",
		"ToyCar.Drone.Jumping",
		"ToyCar.ToyCar.Jumper",
		"Tech.WD2_MassHacks.MassDisruptComms",
		"Tech.WD2_MassHacks.MassSystemCrash",
		"Tech.WD2_MassHacks.MassVehicleHack",
	}
	if Items then
		for _, key in ipairs(extras) do
			if Items[key] then
				GiveItemSafe(Items[key], 1)
				n = n + 1
			end
		end
	end
	if type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
	if not silent then
		SafeNotify(string.format("Habilidades y mejoras: %d desbloqueadas", n), "on")
	end
	return n
end

-- Todas las armas (WD2 Impresora 3D + DLC, o todas incluyendo WD1)
local function UnlockAllWeapons(includeWD1, silent)
	if type(WeaponIDs) ~= "table" then
		if not silent then SafeNotify("Tabla WeaponIDs no disponible", "danger") end
		return 0
	end
	local count = 0
	for k, itemId in pairs(WeaponIDs) do
		local kl = string.lower(tostring(k))
		local isNpc = string.find(kl, "npc", 1, true) ~= nil
		local isMp = string.find(kl, "_mp", 1, true) ~= nil
		local isCut = string.find(kl, "zcut_", 1, true) ~= nil
		local isWD2 = string.find(kl, "wd2_weapon", 1, true) ~= nil
		if type(itemId) == "string" and not isNpc and not isMp and (includeWD1 or (isWD2 and not isCut)) then
			GiveItemSafe(itemId, 1)
			count = count + 1
		end
	end
	if not silent then
		SafeNotify(string.format("Armas desbloqueadas: %d (Impresora 3D/DLC)", count), "on")
	end
	return count
end

-- Todos los vehiculos + barcos + coches raros (App Coche a la Carta)
local function UnlockAllCarsAndBoats(silent)
	local count = 0
	if type(ItemCarHackingRewards) == "table" then
		for _, itemId in pairs(ItemCarHackingRewards) do
			if type(itemId) == "string" then
				if type(UnlockAndBuyCarOnDemand) == "function" then
					pcall(UnlockAndBuyCarOnDemand, itemId)
				end
				GiveItemSafe(itemId, 1)
				count = count + 1
			end
		end
	end
	count = count + UnlockTable(ItemYacht, "Barcos", nil, true)
	count = count + UnlockTable(ItemAccessCodesRareCar, "Coches Raros", nil, true)
	if not silent then
		SafeNotify(string.format("Vehiculos y barcos: %d desbloqueados", count), "on")
	end
	return count
end

-- Toda la ropa del juego (las 13 tablas completas: tiendas, armario, DLC, recompensas)
local function UnlockAllClothing(silent)
	local tables = {
		ItemClothingBundles,
		ItemClothingKiosk,
		ItemClothingShopsBiker,
		ItemClothingShopsHighEndSuits,
		ItemClothingShopsHipHop,
		ItemClothingShopsHipster,
		ItemClothingShopsNormcore,
		ItemClothingShopsUrbanSkate,
		ItemClothingVendingMachines,
		ItemClothingCollectibles,
		ItemClothingDefaultSkin,
		ItemClothingULC,
		ItemClothingReward,
	}
	local total = 0
	for _, tbl in ipairs(tables) do
		total = total + UnlockTable(tbl, "Ropa", nil, true)
	end
	if not silent then
		SafeNotify(string.format("Ropa completa: %d prendas desbloqueadas", total), "on")
	end
	return total
end

-- Pinturas de coches, skins de armas y skins de Dron/Jumper RC
local function UnlockAllPaintsAndSkins(silent)
	local total = 0
	total = total + UnlockTable(ItemVehicleDecals, "Pinturas Vehiculos", nil, true)
	total = total + UnlockTable(ItemWeaponDecals, "Skins Armas", nil, true)
	total = total + UnlockTable(ItemsRCSkins, "Skins RC", nil, true)
	if not silent then
		SafeNotify(string.format("Pinturas y skins: %d desbloqueadas", total), "on")
	end
	return total
end

-- Emotes, guia de supervivencia, datos narrativos, carreras y objetos valiosos
local function UnlockAllExtras(silent)
	local total = 0
	total = total + UnlockTable(ItemEmotes, "Emotes", nil, true)
	total = total + UnlockTable(ItemsSurvivalGuide, "Guia", nil, true)
	total = total + UnlockTable(ItemsNarrative, "Narrativa", nil, true)
	total = total + UnlockTable(ItemValueables, "Valuables", nil, true)
	total = total + UnlockTable(ItemsRaces, "Carreras", nil, true)
	if not silent then
		SafeNotify(string.format("Emotes y coleccionables: %d desbloqueados", total), "on")
	end
	return total
end

local function UnlockEverything100()
	GiveResearchPoints(100, true)
	UnlockAllKeyData(true)
	UnlockAllSkillsAndUpgrades(true)
	UnlockAllWeapons(false, true)
	UnlockAllCarsAndBoats(true)
	UnlockAllClothing(true)
	UnlockAllPaintsAndSkins(true)
	UnlockAllExtras(true)
	pcall(ScriptHook.SetProgression, 0, 1000000)
	if type(SaveTheGame) == "function" then pcall(SaveTheGame) end
	SafeNotify("100% Desbloqueado (+100 RP + Todo + Guardado)", "on")
end

local function UnlocksCategoryMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[3] DESBLOQUEOS Y PROGRESO")
	AddBackButton(menu)

	AddSection(menu, "Desbloqueo Total")
	menu:AddButton("DESBLOQUEAR TODO EL JUEGO (100%)", "100 RP + Datos Clave + Armas + Ropa", UnlockEverything100)

	AddSection(menu, "Investigacion y Habilidades")
	menu:AddButton("+100 Puntos de Investigacion (RP)", "Anade 100 RP reales (funciona a Nivel 45+)", function()
		GiveResearchPoints(100, false)
	end)
	menu:AddButton("Todos los Datos Clave (41 Key Data)", "Quita el candado de nodos del arbol", function()
		UnlockAllKeyData(false)
	end)
	menu:AddButton("Todas las Habilidades + Mejoras + RC", "Skill Tree, BotNet, Dron y Mass Hacks", function()
		UnlockAllSkillsAndUpgrades(false)
	end)
	menu:AddButton("Subir Nivel (+2M Seguidores)", "Suma 2 millones de seguidores al perfil", function()
		pcall(ScriptHook.SetProgression, 3, 2000000)
		local total = (type(GetFollowers) == "function") and GetFollowers() or 0
		SafeNotify(string.format("+2M seguidores | Total: %d", math.floor(total)), "on")
	end)

	AddSection(menu, "Armas, Vehiculos y Ropa")
	menu:AddButton("Todas las Armas WD2 (Impresora 3D/DLC)", "Desbloquea todo el arsenal de Watch Dogs 2", function()
		UnlockAllWeapons(false, false)
	end)
	menu:AddButton("Todas las Armas (Incl. WD1/Especiales)", "Arsenal completo WD2 + WD1 + ULC", function()
		UnlockAllWeapons(true, false)
	end)
	menu:AddButton("Todos los Vehiculos + Barcos (App/DLC)", "Desbloquea y compra coches y barcos", function()
		UnlockAllCarsAndBoats(false)
	end)
	menu:AddButton("Toda la Ropa (Tiendas + DLC + Premios)", "Las 13 colecciones para el armario", function()
		UnlockAllClothing(false)
	end)
	menu:AddButton("Abrir Armario Aqui (Cambiar Ropa)", "Abre el armario en cualquier lugar", function()
		if type(OpenMenuPage) == "function" then
			pcall(OpenMenuPage, "UIMenuPageDB.9223372046350598820")
			SafeNotify("Armario abierto", "info")
		end
	end)

	AddSection(menu, "Cosmeticos y Coleccionables")
	menu:AddButton("Todas las Pinturas y Skins (Coches/Armas/RC)", "Pinturas de coches, armas y skins RC", function()
		UnlockAllPaintsAndSkins(false)
	end)
	menu:AddButton("Emotes, Guia, Narrativa y Coleccionables", "Gestos, tutoriales, datos intel y carreras", function()
		UnlockAllExtras(false)
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[3] Desbloqueos y Progreso", "100 RP, Datos Clave, armas, coches y ropa", Script():CacheMenu(UnlocksCategoryMenu) })
