-- ============================================================================
-- DEDSEC TRAINER PRO v5.5.0 EXP (Menu unico F4 | 12 Categorias | Teclado 60%)
-- ============================================================================
local script = Script()

function script:CacheMenu(menu_callback)
	local menu_cached = nil
	return function()
		menu_cached = menu_cached or menu_callback()
		return menu_cached
	end
end

-- Menu Principal con barra de estado dinamica
local menu = UI.SimpleMenu()
SimpleTrainerMenu = menu
menu:SetTitle(BuildStatusString())

menu:OnUpdate(function()
	menu:SetTitle(BuildStatusString())
end)

-- 12 Categorias ordenadas y sin duplicados
SimpleTrainerMenuItems = {}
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

if type(EntityMasterMenu) == "function" then
	table.insert(SimpleTrainerMenuItems, { "[11] Entity Master", "Spawn hash, lista, IA y Entity GC", Script():CacheMenu(EntityMasterMenu) })
end
if type(RealityBenderMenu) == "function" then
	table.insert(SimpleTrainerMenuItems, { "[12] Reality Bender", "Blackout Max, glitch, slowmo y AI", Script():CacheMenu(RealityBenderMenu) })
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
