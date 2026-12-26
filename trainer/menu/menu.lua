-- ============================================================================
-- DEDSEC TRAINER PRO v6.7.0 (Interfaz Red Engine x DedSec Pro | Teclado 60%)
-- ============================================================================
local script = Script()

function script:CacheMenu(menu_callback)
	local menu_cached = nil
	local open = function()
		menu_cached = menu_cached or menu_callback()
		return menu_cached
	end
	if DedSecSubmenus then DedSecSubmenus[open] = true end
	return open
end

-- Menu Principal con barra de estado dinamica
local menu = UI.SimpleMenu()
SimpleTrainerMenu = menu
menu:SetTitle(BuildStatusString())

menu:OnUpdate(function()
	menu:SetTitle(BuildStatusString())
end)

-- 11 Categorias compactas (Reality Bender + AI integrados en [2] Poderes DedSec y Caos)
SimpleTrainerMenuItems = {}
include("Favorites.lua")
include("QuickActions.lua")
include("DedSecPowers.lua")
include("Unlocks.lua")
include("Game.lua")
include("Teleport.lua")
include("Vehicle.lua")
include("Armory.lua")
include("Packs.lua")
include("WorldQuick.lua")
include("Character.lua")
include("CombatAI.lua")

if type(EntityMasterMenu) == "function" then
	table.insert(SimpleTrainerMenuItems, { "[12] Entity Master", "Spawn rapido/hash, mira y Entity GC", Script():CacheMenu(EntityMasterMenu) })
end

for _, data in ipairs(SimpleTrainerMenuItems) do
	menu:AddButton(unpack(data))
end

-- Unico menu en F4
ScriptHook.RegisterKeyHandler("menu", function()
	menu:Toggle()
end)

if __isdebugbuild() then
	menu:Activate()
end
