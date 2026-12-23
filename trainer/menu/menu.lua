-- ============================================================================
-- DEDSEC TRAINER PRO v5.3.0 (Menu unico F4 | Sin duplicados | Apto teclado 60%)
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

-- 10 Categorias ordenadas y sin duplicados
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
