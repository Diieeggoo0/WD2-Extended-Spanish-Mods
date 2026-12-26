-- ============================================================================
-- [7] ARMERIA DEDSEC - DedSec Trainer Pro v5.0
-- ============================================================================
local ArmoryRef = nil

local function GiveAndEquipWeapon(label, itemId)
	local plyId = GetLocalPlayerEntityId()
	if plyId == GetInvalidEntityId() then return end
	if type(AddItem) == "function" then pcall(AddItem, itemId, 1) end
	if type(EquipItem) == "function" then pcall(EquipItem, itemId) end
	ScriptHook.AddInventoryItem(itemId, 1)
	ScriptHook.ShowNotification("Arma equipada: " .. label)
end

local function BuildFilteredWeaponMenu(title, pattern)
	local menu = UI.SimpleMenu()
	menu:SetTitle(title)
	AddBackButton(menu, ArmoryRef, "<< Atras (Armeria)")
	menu:AddSearch("Buscar arma...", "Escribe para filtrar")
	if WeaponIDs then
		for k, id in pairsByKeys(WeaponIDs) do
			if pattern == nil or string.find(string.lower(k), pattern) then
				local shortName = k:gsub("^WD1_Weapon%.", ""):gsub("^Weapon%.", "")
				menu:AddButton(shortName, "Equipar " .. shortName, function() GiveAndEquipWeapon(shortName, id) end)
			end
		end
	end
	return menu
end

local function SpecialWeaponsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("ARMAS ESPECIALES / SILENCIADAS")
	AddBackButton(menu, ArmoryRef, "<< Atras (Armeria)")
	menu:AddSearch("Buscar especial...", "SpecOps, ULC, Gold, Taser...")
	if WeaponIDs then
		for k, id in pairsByKeys(WeaponIDs) do
			local kl = string.lower(k)
			if string.find(kl, "specops") or string.find(kl, "ulc") or string.find(kl, "gold") or string.find(kl, "chrome") or string.find(kl, "clara") or string.find(kl, "taser") or string.find(kl, "dedsec") or string.find(kl, "biometric") or string.find(kl, "cyberpunk") then
				local shortName = k:gsub("^WD1_Weapon%.", ""):gsub("^Weapon%.", "")
				menu:AddButton(shortName, "Variante especial: " .. shortName, function() GiveAndEquipWeapon(shortName, id) end)
			end
		end
	end
	return menu
end

local function ArmoryMenu()
	local menu = UI.SimpleMenu()
	ArmoryRef = menu
	menu:SetTitle("[7] ARMERIA DEDSEC")
	AddBackButton(menu)

	AddSection(menu, "Recarga y Armas Especiales")
	menu:AddButton("Rellenar Municion, BotNet y Granadas", "Recarga todo tu arsenal al 100%", function()
		if type(LooterAddAmmo) == "function" then pcall(LooterAddAmmo) end
		if type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
		if type(LooterAddGrenades) == "function" then pcall(LooterAddGrenades) end
		if type(ReloadWeaponPlayer) == "function" then pcall(ReloadWeaponPlayer) end
		SafeNotify("Municion, BotNet y granadas al 100%", "on")
	end)
	menu:AddButton("Armas Especiales / Silenciadas / DLC >", "SpecOps, Doradas, Biometric, Taser...", Script():CacheMenu(SpecialWeaponsMenu))

	AddSection(menu, "Arsenal por Categoria")
	menu:AddButton("Pistolas >", "Todas las pistolas", Script():CacheMenu(function() return BuildFilteredWeaponMenu("PISTOLAS", "pistol") end))
	menu:AddButton("Subfusiles (SMG) >", "Todos los subfusiles", Script():CacheMenu(function() return BuildFilteredWeaponMenu("SUBFUSILES (SMG)", "smg") end))
	menu:AddButton("Escopetas >", "Todas las escopetas", Script():CacheMenu(function() return BuildFilteredWeaponMenu("ESCOPETAS", "shotgun") end))
	menu:AddButton("Rifles de Asalto >", "Todos los rifles de asalto", Script():CacheMenu(function() return BuildFilteredWeaponMenu("RIFLES DE ASALTO", "assault") end))
	menu:AddButton("Francotiradores >", "Todos los rifles de francotirador", Script():CacheMenu(function() return BuildFilteredWeaponMenu("FRANCOTIRADORES", "sniper") end))
	menu:AddButton("Lanzagranadas >", "Lanzagranadas y explosivos", Script():CacheMenu(function() return BuildFilteredWeaponMenu("LANZAGRANADAS", "grenade") end))
	menu:AddButton("Todas las Armas (Buscador) >", "Lista completa de armas del juego", Script():CacheMenu(function() return BuildFilteredWeaponMenu("TODAS LAS ARMAS", nil) end))
	return menu
end

table.insert(SimpleTrainerMenuItems, { "[7] Armeria DedSec", "Armas por categoria y especiales", Script():CacheMenu(ArmoryMenu) })
