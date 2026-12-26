-- ============================================================================
-- DEDSEC TRAINER PRO v7.3.0 - Main Entry Point
-- ============================================================================

-- Persistencia primero para aplicar tema y modo UI al iniciar
include("player/Storage.lua")

-- Interfaz Red Engine x DedSec Pro (d3d)
include("ui/Menu.lua")

-- Nucleo: Watchdog, Utilidades, QuickSave, EntityMaster y Poderes
include("player/StateWatcher.lua")
include("menu/utils.lua")
include("player/QuickSave.lua")
include("player/OutfitManager.lua")
include("entity/EntityManager.lua")
include("powers/AIOverlord.lua")
include("entity/EntityBrowser.lua")
include("powers/RealityBender.lua")
include("police/SFPDMod.lua")

-- Comandos de consola (F1)
include("commands/spawn.lua")
include("commands/teleport.lua")
include("commands/skin.lua")
include("commands/time.lua")
include("commands/timescale.lua")
include("commands/cash.lua")
include("commands/felony.lua")
include("commands/weather.lua")
include("commands/repairVehicle.lua")
include("commands/progression.lua")
include("commands/getpos.lua")
include("commands/camera.lua")
include("commands/hud.lua")
include("commands/dedsec_pro.lua")
include("commands/dev_dumper.lua")

-- Menu unico F4 (12 categorias)
include("menu/menu.lua")

local script = Script()
script.Entities = {}

function script:OnLoad()
	print("DedSec Trainer Pro v7.3.0 cargado correctamente!")
end

function script:OnUpdate()
	self.StateWatcher:OnUpdate()
	if SFPDMod and type(SFPDMod.OnUpdate) == "function" then
		SFPDMod:OnUpdate()
	end
end

function script:InitCallbacks()
	self.StateWatcher:Init()
end

function script:OnUnload()
	if SFPDMod and type(SFPDMod.ClearActiveCall) == "function" then
		SFPDMod:ClearActiveCall(true)
	end
	self.StateWatcher:Shutdown()
	if EntityManager then
		EntityManager:ClearAll()
	end
	for _, v in pairs(self.Entities) do
		pcall(RemoveEntity, v)
	end
end
