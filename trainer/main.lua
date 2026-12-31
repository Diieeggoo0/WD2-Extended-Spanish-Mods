-- ============================================================================
-- DEDSEC TRAINER PRO v7.7.0 by Syntex Labs - Main Entry Point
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
	print("DedSec Trainer Pro v7.7.0 by Syntex Labs cargado correctamente!")
end

function script:OnUpdate()
	self.StateWatcher:OnUpdate()
end

function script:InitCallbacks()
	self.StateWatcher:Init()
end

function script:OnUnload()
	self.StateWatcher:Shutdown()
	if EntityManager then
		EntityManager:ClearAll()
	end
	for _, v in pairs(self.Entities) do
		pcall(RemoveEntity, v)
	end
end
