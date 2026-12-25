-- ============================================================================
-- [3] DESBLOQUEOS Y PROGRESO - DedSec Trainer Pro v5.0
-- ============================================================================
local function UnlockTable(tbl, label)
	if not tbl then
		ScriptHook.ShowNotification("Tabla no disponible: " .. label)
		return
	end
	local count = 0
	for _, itemId in pairs(tbl) do
		if type(itemId) == "string" then
			ScriptHook.AddInventoryItem(itemId, 1)
			count = count + 1
		end
	end
	ScriptHook.ShowNotification(string.format("Desbloqueados %d elementos (%s)", count, label))
end

local function UnlockAllCarsAndBoats()
	local count = 0
	if ItemCarHackingRewards then
		for _, itemId in pairs(ItemCarHackingRewards) do
			if type(itemId) == "string" then
				if type(UnlockAndBuyCarOnDemand) == "function" then
					pcall(UnlockAndBuyCarOnDemand, itemId)
				end
				ScriptHook.AddInventoryItem(itemId, 1)
				count = count + 1
			end
		end
	end
	if ItemYacht then
		for _, itemId in pairs(ItemYacht) do
			if type(itemId) == "string" then
				ScriptHook.AddInventoryItem(itemId, 1)
				count = count + 1
			end
		end
	end
	if ItemAccessCodesRareCar then
		for _, itemId in pairs(ItemAccessCodesRareCar) do
			if type(itemId) == "string" then
				ScriptHook.AddInventoryItem(itemId, 1)
			end
		end
	end
	ScriptHook.ShowNotification(string.format("Desbloqueados %d vehiculos/barcos (App + DLC + Yacht)", count))
end

local function UnlocksCategoryMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[3] DESBLOQUEOS Y PROGRESO")
	AddBackButton(menu)

	menu:AddButton("Todos los Vehiculos + Barcos (App/DLC)", "Desbloquea 84 coches, barcos y garajes", UnlockAllCarsAndBoats)
	menu:AddButton("Todas las Habilidades + Mejoras Hack", "Skill Tree + mejoras de BotNet y hackeo", function()
		UnlockTable(ItemSkills, "Skill Tree")
		if ItemUpgrades then
			for _, id in pairs(ItemUpgrades) do
				if type(id) == "string" then ScriptHook.AddInventoryItem(id, 1) end
			end
		end
	end)
	menu:AddButton("Subir Nivel (+2M Seguidores = +10/11 RP)", "Recibe puntos de investigacion al subir", function()
		ScriptHook.SetProgression(3, 2000000)
		local total = (type(GetFollowers) == "function") and GetFollowers() or 0
		ScriptHook.ShowNotification(string.format("+2.000.000 seguidores | Total: %d", total))
	end)
	menu:AddButton("Todas las Pinturas de Vehiculos", "Pinturas y vinilos de Coche a la Carta", function()
		UnlockTable(ItemVehicleDecals, "Pinturas Vehiculos")
	end)
	menu:AddButton("Todas las Skins de Armas", "Vinilos de armas (Impresora 3D)", function()
		UnlockTable(ItemWeaponDecals, "Skins Armas")
	end)
	menu:AddButton("Todas las Skins de Dron y Jumper RC", "Skins del cuadricoptero y jumper", function()
		UnlockTable(ItemRCSkins, "Skins RC")
	end)
	menu:AddButton("Toda la Ropa de Tiendas y Coleccionables", "Todas las tiendas y coleccionables", function()
		local tables = {
			ItemClothingBundles, ItemClothingKiosk, ItemClothingShopsBiker,
			ItemClothingShopsHighEndSuits, ItemClothingShopsHipHop,
			ItemClothingShopsHipster, ItemClothingShopsNormcore,
			ItemClothingShopsUrbanSkate, ItemClothingVendingMachines,
			ItemClothingCollectibles
		}
		local total = 0
		for _, tbl in ipairs(tables) do
			if tbl then
				for _, itemId in pairs(tbl) do
					if type(itemId) == "string" then
						ScriptHook.AddInventoryItem(itemId, 1)
						total = total + 1
					end
				end
			end
		end
		ScriptHook.ShowNotification("Desbloqueadas " .. total .. " prendas de todas las tiendas")
	end)
	menu:AddButton("Toda la Ropa DLC / ULC", "Packs de ropa DLC y ULC", function()
		UnlockTable(ItemClothingULC, "Ropa DLC/ULC")
	end)
	menu:AddButton("Toda la Ropa de Recompensas", "Ropa de eventos y recompensas", function()
		UnlockTable(ItemClothingReward, "Ropa Recompensas")
	end)
	menu:AddButton("Todos los Emotes", "Todos los gestos de Marcus", function()
		UnlockTable(ItemEmotes, "Emotes")
	end)
	menu:AddButton("Guia Supervivencia y Datos Narrativos", "Desbloquea tutoriales y datos intel", function()
		UnlockTable(ItemsSurvivalGuide, "Guia Supervivencia")
		if ItemsNarrative then UnlockTable(ItemsNarrative, "Datos Narrativos") end
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[3] Desbloqueos y Progreso", "Coches, barcos, Skill Tree, RP y ropa", Script():CacheMenu(UnlocksCategoryMenu) })
