-- ============================================================================
-- DEDSEC TRAINER PRO v5.0 (Menu unico F4 | Sin duplicados | Apto teclado 60%)
-- ============================================================================
local script = Script()

function script:CacheMenu(menu_callback)
	local menu_cached = nil
	return function()
		menu_cached = menu_cached or menu_callback()
		return menu_cached
	end
end

-- Menu Principal
local menu = UI.SimpleMenu()
SimpleTrainerMenu = menu
menu:SetTitle("DEDSEC TRAINER PRO v5.0")

-- Helper para teclado 60%: boton "<< Volver" sin necesitar Supr/Escape
function AddBackButton(submenu, targetMenu, label)
	submenu:AddButton(label or "<< Volver al Menu Principal", "Volver atras (apto teclado 60%)", function()
		local dst = targetMenu or SimpleTrainerMenu
		if dst then dst:Activate() end
	end)
end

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
