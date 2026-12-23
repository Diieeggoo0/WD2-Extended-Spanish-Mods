-- ============================================================================
-- DEDSEC TRAINER PRO v5.3.1 - Main Entry Point
-- ============================================================================

-- Watchdog de estados persistentes, permisos Admin y Entity GC
include("player/StateWatcher.lua")

-- Utilidades compartidas (SafeNotify, AddBackButton, Admin, Presets, Reset, GC)
include("menu/utils.lua")

-- Quick Save / Quick Load (3 slots)
include("player/QuickSave.lua")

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

-- Menu unico F4
include("menu/menu.lua")

local script = Script()
script.Entities = {}

function script:OnLoad()
	print("DedSec Trainer Pro v5.3.1 cargado correctamente!")
end

function script:OnUpdate()
	self.StateWatcher:OnUpdate()
end

function script:InitCallbacks()
	self.StateWatcher:Init()
end

function script:OnUnload()
	self.StateWatcher:Shutdown()
	for _, v in pairs(self.Entities) do
		RemoveEntity(v)
	end
end
