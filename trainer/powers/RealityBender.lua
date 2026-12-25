-- powers/RealityBender.lua - [12] Reality Bender + AI Overlord (v5.5.0 EXP)
RealityBender = {}

function RealityBender:GlobalPowerGlitch(on)
	if on then
		pcall(StartGlobalPowerGlitch)
		SafeNotify("Global Power Glitch: ON")
	else
		pcall(StopGlobalPowerGlitch)
		SafeNotify("Global Power Glitch: OFF")
	end
end

function RealityBender:BlackoutMax()
	local ok = false
	if type(StartBlackoutV2) == "function" then ok = pcall(StartBlackoutV2) end
	if not ok and type(StartBlackout) == "function" then pcall(StartBlackout) end
	pcall(StartGlobalPowerGlitch)
	SafeNotify("BLACKOUT MAX + POWER GLITCH!")
end

function RealityBender:RestorePower()
	pcall(EndAllBlackoutsAfterFinished)
	pcall(StopGlobalPowerGlitch)
	pcall(ForceElectricPowerOn)
	SafeNotify("Red electrica restaurada")
end

function RealityBender:KillAllDronesAndRC()
	local plyId = GetValidPlayer()
	if not plyId then return end
	pcall(ForceDestroyFlyingDrone, plyId)
	pcall(ForceDestroyToycar, plyId)
	pcall(ForceDestroyRCEntity, plyId)
	SafeNotify("Drones, Jumper y RC destruidos")
end

function RealityBender:ClearPedsMassive(radius)
	local plyId = GetValidPlayer()
	if not plyId then return end
	local _, x = pcall(GetEntityPosition, plyId, 0)
	local _, y = pcall(GetEntityPosition, plyId, 1)
	local _, z = pcall(GetEntityPosition, plyId, 2)
	pcall(UnspawnAllPedestriansInRadius, x or 0, y or 0, z or 0, radius or 250.0)
	SafeNotify("Peatones limpiados (250m)")
end

function RealityBender:SetExtremeSlowMo(scale)
	pcall(SetTimeScale, scale or 0.15)
	SafeNotify(string.format("Tiempo: %.2fx", scale or 0.15))
end

function RealityBender:ExtremeStorm(on)
	if on then
		pcall(SetSandstormIntensity, 1.0)
		pcall(StartAfterRain)
		pcall(StartCameraShake)
		SafeNotify("Tormenta Extrema + Temblor ON")
	else
		pcall(SetSandstormIntensity, 0.0)
		pcall(StopAfterRain)
		pcall(StopCameraShake)
		SafeNotify("Tormenta Extrema: OFF")
	end
end

local RealityRef = nil

function RealityBenderMenu()
	local menu = UI.SimpleMenu()
	RealityRef = menu
	menu:SetTitle("[12] REALITY BENDER (EXP)")
	AddBackButton(menu)

	menu:AddButton("BLACKOUT MAX (V2 + Glitch)", "Apagon total + sobrecarga red", function()
		RealityBender:BlackoutMax()
	end)
	menu:AddButton("Global Power Glitch: ON", "Efecto glitch electrico global", function()
		RealityBender:GlobalPowerGlitch(true)
	end)
	menu:AddButton("Restaurar Energia Total", "Detiene apagon y glitch global", function()
		RealityBender:RestorePower()
	end)
	menu:AddButton("Destruir Todos los Drones y RC", "Kill Drone + Jumper + RC", function()
		RealityBender:KillAllDronesAndRC()
	end)
	menu:AddButton("Limpiar Peatones (Radio 250m)", "Vacia toda la zona de NPCs", function()
		RealityBender:ClearPedsMassive(250.0)
	end)
	menu:AddButton("Extreme Slow-Mo (0.10x)", "Tiempo casi congelado", function()
		RealityBender:SetExtremeSlowMo(0.10)
	end)
	menu:AddButton("Extreme Slow-Mo (0.20x)", "Camara ultra lenta", function()
		RealityBender:SetExtremeSlowMo(0.20)
	end)
	menu:AddButton("Tiempo Normal (1.00x)", "Restaura velocidad normal", function()
		RealityBender:SetExtremeSlowMo(1.0)
	end)
	menu:AddButton("Tormenta Extrema + Terremoto", "Arena 100% + lluvia + temblor", function()
		RealityBender:ExtremeStorm(true)
	end)
	menu:AddButton("Detener Tormenta y Terremoto", "Restaura clima y camara", function()
		RealityBender:ExtremeStorm(false)
	end)
	menu:AddButton("GUERRA DE BANDAS (Caos Total)", "Pone facciones hostiles al instante", function()
		local plyId = GetValidPlayer()
		if not plyId or not Affiliation or not RelationShips then return end
		local hostileId = RelationShips["Hostile"] or RelationShips["Enemy"]
		local n = 0
		if hostileId then
			for _, affId in pairs(Affiliation) do
				pcall(SetSquadRelationship, affId, hostileId, plyId)
				n = n + 1
			end
		end
		SafeNotify("Guerra de Bandas activa (" .. n .. " fac.)")
	end)
	if AIOverlord and type(AIOverlord.BuildMenu) == "function" then
		menu:AddButton(">> AI Overlord (Control NPCs)", "Facciones, vanish y ordenes IA", function()
			return AIOverlord:BuildMenu(RealityRef)
		end)
	end

	return menu
end
