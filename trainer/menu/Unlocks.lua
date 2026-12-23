-- Desbloqueos y Progreso (DedSec Trainer v4.0)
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

local function UnlockAllCarsOnDemand()
	if not ItemCarHackingRewards then return end
	local count = 0
	for _, itemId in pairs(ItemCarHackingRewards) do
		if type(itemId) == "string" then
			if type(UnlockAndBuyCarOnDemand) == "function" then
				pcall(UnlockAndBuyCarOnDemand, itemId)
			end
			ScriptHook.AddInventoryItem(itemId, 1)
			count = count + 1
		end
	end
	ScriptHook.ShowNotification(string.format("Desbloqueados %d vehiculos (App + DLC + Policia)", count))
end

local function UnlocksCategoryMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("DESBLOQUEOS Y PROGRESO")
	AddBackButton(menu)

	menu:AddButton("Todos los Vehiculos (App + DLC + Policia)", "Desbloquea y compra los 84 coches en Coche a la Carta", UnlockAllCarsOnDemand)
	menu:AddButton("Desbloquear TODAS las Habilidades (Skill Tree)", "Anade las habilidades del arbol tecnologico", function()
		UnlockTable(ItemSkills, "Habilidades Skill Tree")
	end)
	menu:AddButton("Subir Nivel (+2M Seguidores = +10/11 RP)", "Sube de nivel para recibir puntos de investigacion", function()
		ScriptHook.SetProgression(3, 2000000)
		local total = (type(GetFollowers) == "function") and GetFollowers() or 0
		ScriptHook.ShowNotification(string.format("+2.000.000 seguidores | Total: %d", total))
	end)
	menu:AddButton("Todas las Pinturas de Vehiculos", "Desbloquea pinturas y vinilos para Coche a la Carta", function()
		UnlockTable(ItemVehicleDecals, "Pinturas Vehiculos")
	end)
	menu:AddButton("Todas las Skins de Armas", "Desbloquea todos los vinilos de armas (Impresora 3D)", function()
		UnlockTable(ItemWeaponDecals, "Skins Armas")
	end)
	menu:AddButton("Todas las Skins de Dron y Jumper RC", "Desbloquea skins del cuadricoptero y jumper", function()
		UnlockTable(ItemRCSkins, "Skins RC")
	end)
	menu:AddButton("Toda la Ropa de Tiendas y Coleccionables", "Desbloquea toda la ropa real del juego (todas las tiendas)", function()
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
	menu:AddButton("Toda la Ropa DLC / ULC", "Desbloquea packs de ropa DLC y ULC", function()
		UnlockTable(ItemClothingULC, "Ropa DLC/ULC")
	end)
	menu:AddButton("Toda la Ropa de Recompensas", "Desbloquea ropa de eventos y recompensas", function()
		UnlockTable(ItemClothingReward, "Ropa Recompensas")
	end)
	menu:AddButton("Todos los Emotes", "Desbloquea todos los gestos de Marcus", function()
		UnlockTable(ItemEmotes, "Emotes")
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "Desbloqueos y Progreso", "Coches, Skill Tree, RP, skins y ropa", Script():CacheMenu(UnlocksCategoryMenu) })