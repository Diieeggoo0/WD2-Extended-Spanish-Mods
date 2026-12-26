-- ============================================================================
-- police/SFPDMod.lua - SFPD First Response (LSPDFR for Watch Dogs 2) v7.3.0
-- Rangos progresivos, uniforme/flota/armas por rango, 5 tipos de avisos reales,
-- radio en vivo, GPS 3D, controles 10-11, arrestos y refuerzos SFPD.
-- ============================================================================

SFPDMod = {
	OnDuty = false,
	ActiveCall = nil,
	LastTick = 0,
	LastDutyEnforce = 0,
	NextAutoCallTime = 0,
	CallCounter = 0,
	BackupUnits = {},
	SavedPreDutyModel = nil
}

-- 5 Rangos oficiales con desbloqueos progresivos reales
SFPDMod.Ranks = {
	{
		level = 1,
		name = "Cadete SFPD",
		minXP = 0,
		outfit = "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Police",
		outfitName = "Uniforme Oficial SFPD",
		vehicleKey = "Police.01",
		vehicleName = "Patrulla SFPD",
		weapons = { "WD1_Weapon.Pistols.Taser", "WD1_Weapon.Pistols.P9mm" }
	},
	{
		level = 2,
		name = "Oficial de Patrulla",
		minXP = 150,
		outfit = "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Police",
		outfitName = "Uniforme Oficial SFPD",
		vehicleKey = "Police.01.01_Oak",
		vehicleName = "Patrulla Oakland PD",
		weapons = { "WD1_Weapon.Pistols.Taser", "WD1_Weapon.Pistols.PX4", "WD1_Weapon.Shotguns.SG590" }
	},
	{
		level = 3,
		name = "Sargento Interceptor",
		minXP = 400,
		outfit = "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Police",
		outfitName = "Uniforme Sargento SFPD",
		vehicleKey = "Police.02",
		vehicleName = "Interceptor Policial SFPD",
		weapons = { "WD1_Weapon.Pistols.Taser", "WD1_Weapon.Pistols.1911.SpecOps", "WD1_Weapon.SMGs.MP5" }
	},
	{
		level = 4,
		name = "Detective / FBI",
		minXP = 800,
		outfit = "_W2CH_MOD_AVATARPRESETS_DONOTUSE.BRONZE_PrivateEye",
		outfitName = "Gabardina Detective / FBI",
		vehicleKey = "Offroad.05.05_FBI",
		vehicleName = "SUV Tactico FBI",
		weapons = { "WD1_Weapon.Pistols.Taser", "WD1_Weapon.SMGs.Vector45ACP.SpecOps", "WD1_Weapon.AssaultRifles.416" }
	},
	{
		level = 5,
		name = "Comandante SWAT",
		minXP = 1400,
		outfit = "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_BlackOps",
		outfitName = "Equipo Tactico SWAT",
		vehicleKey = "Police.SWAT",
		vehicleName = "Blindado Tactico SWAT",
		weapons = { "WD1_Weapon.Pistols.Taser", "WD1_Weapon.AssaultRifles.Goblin.SpecOps", "WD1_Weapon.Shotguns.M1014", "WD1_Weapon.SniperRifles.M107" }
	}
}

-- Flota policial completa (desbloqueable segun rango)
SFPDMod.Fleet = {
	{ key = "Police.01",           name = "Patrulla SFPD Estandar",   minRank = 1 },
	{ key = "Police.01.01_Oak",    name = "Patrulla Oakland PD",      minRank = 2 },
	{ key = "Traffic.Large_03.Police", name = "Furgoneta Policial",   minRank = 2 },
	{ key = "Police.02",           name = "Interceptor Policial",     minRank = 3 },
	{ key = "Police.02.02_Oak",    name = "Interceptor Oakland PD",   minRank = 3 },
	{ key = "Offroad.05.05_FBI",   name = "SUV Tactico FBI",          minRank = 4 },
	{ key = "Heavy.BoxVan_01.FBI", name = "Furgon Vigilancia FBI",    minRank = 4 },
	{ key = "Police.SWAT",         name = "Blindado Tactico SWAT",    minRank = 5 },
	{ key = "Police.Boat",         name = "Lancha Guardacostas SFPD", minRank = 5 },
	{ key = "Heavy.Ambulance_01",  name = "Ambulancia (Paramedico)",  minRank = 1 },
	{ key = "Heavy.Firetruck",     name = "Camion de Bomberos",       minRank = 1 }
}

local FALLBACK_ZONES = {
	{ "Chinatown",           850.0,   240.0,  28.0 },
	{ "Embarcadero",        1390.0,   120.0,   8.0 },
	{ "Mission District",    430.0,  -620.0,  16.0 },
	{ "Downtown SF",         950.0,   -80.0,  15.0 },
	{ "Castro",             -180.0,  -690.0,  34.0 },
	{ "Pier 39",             920.0,   840.0,   6.0 },
	{ "Civic Center",        350.0,   -40.0,  22.0 },
	{ "Oakland Downtown",  -2210.0,  -380.0,  16.0 }
}

local CRIMINAL_VEHICLES = {
	"Muscle.Retro_01_Lowrider.Retro_01_Lowrider_Tezcas",
	"Muscle.02.02_Bratva",
	"Muscle.Retro_05.Retro_05_Tezcas",
	"Speed_01"
}

local CALLOUT_TYPES = {
	{
		id = "pursuit",
		code = "10-80",
		title = "Robo de Vehiculo / Persecucion",
		desc = "Intercepta y frena el coche robado en fuga",
		rewardXP = 90,
		rewardCash = 7500,
		rewardRep = 35,
		autonomous = true
	},
	{
		id = "shooting",
		code = "10-71",
		title = "Asalto / Tiroteo de Bandas",
		desc = "Acude a la zona y neutraliza la amenaza",
		rewardXP = 110,
		rewardCash = 10000,
		rewardRep = 45,
		autonomous = false
	},
	{
		id = "suspect_veh",
		code = "10-32",
		title = "Vehiculo Sospechoso / Contrabando",
		desc = "Acercate y haz Control 10-11 o confisca",
		rewardXP = 75,
		rewardCash = 6000,
		rewardRep = 30,
		autonomous = false
	},
	{
		id = "highspeed",
		code = "10-54",
		title = "Fuga a Alta Velocidad (Codigo 3)",
		desc = "Intercepta el deportivo fugado a toda velocidad",
		rewardXP = 130,
		rewardCash = 12000,
		rewardRep = 50,
		autonomous = true
	},
	{
		id = "ambush",
		code = "10-66",
		title = "Apoyo a Unidad / Emboscada Activa",
		desc = "Responde al codigo 3 y controla el perimetro",
		rewardXP = 150,
		rewardCash = 15000,
		rewardRep = 60,
		autonomous = false
	}
}

function SFPDMod:GetCareer()
	if Storage and Storage.Data then
		if type(Storage.Data.PoliceCareer) ~= "table" then
			Storage.Data.PoliceCareer = { xp = 0, calls = 0, arrests = 0, stops = 0, autoDispatch = true }
		end
		return Storage.Data.PoliceCareer
	end
	return { xp = 0, calls = 0, arrests = 0, stops = 0, autoDispatch = true }
end

function SFPDMod:SaveCareer()
	if Storage then Storage:Save() end
end

function SFPDMod:GetRankInfo()
	local career = self:GetCareer()
	local xp = math.floor(tonumber(career.xp) or 0)
	local current = self.Ranks[1]
	local nextRank = self.Ranks[2]
	for i, r in ipairs(self.Ranks) do
		if xp >= r.minXP then
			current = r
			nextRank = self.Ranks[i + 1]
		end
	end
	return current, nextRank, xp
end

function SFPDMod:AddCareerXP(xpDelta, cashDelta, repDelta, reason)
	local career = self:GetCareer()
	local oldRank = self:GetRankInfo()
	career.xp = math.max(0, math.floor((tonumber(career.xp) or 0) + (tonumber(xpDelta) or 0)))
	self:SaveCareer()

	if cashDelta and cashDelta > 0 then
		pcall(ScriptHook.SetProgression, 0, math.floor(cashDelta))
	end
	if repDelta and repDelta ~= 0 and type(AddReputationPoints) == "function" then
		pcall(AddReputationPoints, math.floor(repDelta))
		if type(DisplayReputationBar) == "function" then pcall(DisplayReputationBar) end
	end

	local newRank = self:GetRankInfo()
	if newRank.level > oldRank.level then
		SafeNotify(string.format("ASCENSO SFPD! Nuevo rango: %s", newRank.name), "on")
		print("[SFPD] ASCENSO DE RANGO -> " .. newRank.name)
		if self.OnDuty then
			self:EquipRankLoadout(true)
		end
	elseif reason then
		SafeNotify(string.format("%s (+%d XP SFPD | +$%d)", reason, math.floor(xpDelta or 0), math.floor(cashDelta or 0)), "on")
	end
end

function SFPDMod:ApplyPoliceFactions()
	local plyId = GetValidPlayer()
	if not plyId then return end
	if Affiliation and RelationShips then
		local friendRel = RelationShips["Friend"] or 8
		local threatRel = RelationShips["Threat"] or 4
		if Affiliation["Police"] then
			pcall(SetSquadRelationship, Affiliation["Police"], friendRel, plyId)
		end
		local gangs = { "T_13", "Bratva", "Boys", "Ridaz", "Wolves", "Prime_Eight" }
		for _, g in ipairs(gangs) do
			if Affiliation[g] then
				pcall(SetSquadRelationship, Affiliation[g], threatRel, plyId)
			end
		end
	end
	pcall(FelonySystemEnable, false)
	if Script().StateWatcher then
		Script().StateWatcher:ClearAllSearch(plyId)
	end
end

function SFPDMod:EquipRankLoadout(silent)
	local rank = self:GetRankInfo()
	if OutfitManager then
		OutfitManager:ApplyModel(rank.outfit, rank.outfitName)
	else
		pcall(ScriptHook.SetLocalPlayerGraphicKitModel, rank.outfit)
	end
	if WeaponIDs then
		for _, wKey in ipairs(rank.weapons) do
			local wid = WeaponIDs[wKey]
			if wid then
				if type(AddItem) == "function" then pcall(AddItem, wid, 1) end
				pcall(ScriptHook.AddInventoryItem, wid, 1)
				if type(EquipItem) == "function" then pcall(EquipItem, wid) end
			end
		end
	end
	if type(LooterAddAmmo) == "function" then pcall(LooterAddAmmo) end
	if type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
	if not silent then
		SafeNotify(string.format("Equipo reglamentario: %s", rank.name), "on")
	end
end

local function GetFrontSpawnPos(dist)
	local plyId = GetValidPlayer()
	if not plyId then return nil end
	local _, x = pcall(GetEntityPosition, plyId, 0)
	local _, y = pcall(GetEntityPosition, plyId, 1)
	local _, z = pcall(GetEntityPosition, plyId, 2)
	local _, yaw = pcall(GetEntityAngle, plyId, 2)
	local rad = math.rad(yaw or 0)
	local d = dist or 6.0
	return (x or 0) + math.cos(rad) * d, (y or 0) + math.sin(rad) * d, (z or 0) + 0.6
end

function SFPDMod:SpawnPoliceVehicle(vehKey, label, minRank)
	local rank = self:GetRankInfo()
	if minRank and rank.level < minRank then
		local req = self.Ranks[minRank]
		SafeNotify("Requiere rango: " .. (req and req.name or ("Nivel " .. minRank)), "danger")
		return nil
	end
	local arch = (VehicleArchetype and VehicleArchetype[vehKey]) or vehKey
	local x, y, z = GetFrontSpawnPos(6.5)
	if not x then return nil end
	local ok, veh = pcall(SpawnEntityFromArchetype, arch, x, y, z, 0, 0, 0)
	if not ok or not veh or veh == GetInvalidEntityId() then
		SafeNotify("No se pudo desplegar: " .. tostring(label or vehKey), "danger")
		return nil
	end
	if EntityManager then EntityManager:Track(veh, "SFPD_" .. tostring(label or vehKey)) end
	pcall(SetVehicleLockState, veh, 1)
	pcall(ScriptHook.EnableVehicleEngine, veh, true)
	pcall(ScriptHook.EnableVehicleEmergencyLight, veh, true)
	if Script().VehicleGod then pcall(ActivateInvincibility, veh) end
	pcall(ScriptHook.PutPlayerInVehicleDelayed, veh, 200)
	SafeNotify("Unidad desplegada: " .. tostring(label or vehKey), "on")
	return veh
end

function SFPDMod:GoOnDuty()
	if self.OnDuty then
		SafeNotify("Ya estas de servicio SFPD", "info")
		return
	end
	if OutfitManager then
		self.SavedPreDutyModel = OutfitManager:GetCurrentModel()
	end
	self.OnDuty = true
	self:ApplyPoliceFactions()
	self:EquipRankLoadout(true)
	local rank = self:GetRankInfo()
	self:SpawnPoliceVehicle(rank.vehicleKey, rank.vehicleName, 1)
	self.NextAutoCallTime = os.clock() + 35
	SafeNotify(string.format("EN SERVICIO SFPD (%s) | Radio activa", rank.name), "on")
end

function SFPDMod:GoOffDuty()
	if not self.OnDuty then
		SafeNotify("No estas de servicio", "info")
		return
	end
	self:ClearActiveCall(true)
	self.OnDuty = false
	pcall(FelonySystemEnable, true)
	if Affiliation and RelationShips then
		local plyId = GetValidPlayer()
		if plyId then
			local neutral = RelationShips["NotThreat"] or 1
			for _, affId in pairs(Affiliation) do
				pcall(SetSquadRelationship, affId, neutral, plyId)
			end
		end
	end
	if OutfitManager then
		if self.SavedPreDutyModel and #self.SavedPreDutyModel > 0 then
			OutfitManager:ApplyModel(self.SavedPreDutyModel, "Civil")
		else
			OutfitManager:ResetMarcus()
		end
	end
	SafeNotify("FUERA DE SERVICIO SFPD (Modo Civil)", "off")
end

function SFPDMod:ToggleDuty()
	if self.OnDuty then self:GoOffDuty() else self:GoOnDuty() end
end

local function PickCalloutLocation()
	local plyId = GetValidPlayer()
	local px, py = 0, 0
	if plyId then
		_, px = pcall(GetEntityPosition, plyId, 0)
		_, py = pcall(GetEntityPosition, plyId, 1)
		px, py = px or 0, py or 0
	end

	local candidates = {}
	if type(DedSecGetMapAreaIcons) == "function" then
		for _, entry in ipairs(DedSecGetMapAreaIcons()) do
			local dx, dy = entry[2] - px, entry[3] - py
			local d = math.sqrt(dx * dx + dy * dy)
			if d >= 160 and d <= 650 then
				table.insert(candidates, entry)
			end
		end
	end

	if #candidates > 0 then
		local pick = candidates[math.random(1, #candidates)]
		return pick[1], pick[2], pick[3], pick[4]
	end

	local fb = FALLBACK_ZONES[math.random(1, #FALLBACK_ZONES)]
	return fb[1], fb[2], fb[3], fb[4]
end

function SFPDMod:ClearActiveCall(silent)
	if self.ActiveCall then
		if self.ActiveCall.entity and self.ActiveCall.entity ~= GetInvalidEntityId() then
			pcall(RemoveEntity, self.ActiveCall.entity)
		end
		self.ActiveCall = nil
	end
	if type(ClearGPS3DTarget) == "function" then pcall(ClearGPS3DTarget) end
	if not silent then SafeNotify("Aviso policial cancelado (10-22)", "off") end
end

function SFPDMod:CompleteActiveCall(customReason)
	if not self.ActiveCall then return end
	local call = self.ActiveCall
	self.ActiveCall = nil
	if type(ClearGPS3DTarget) == "function" then pcall(ClearGPS3DTarget) end

	local career = self:GetCareer()
	career.calls = (career.calls or 0) + 1
	self:AddCareerXP(call.rewardXP, call.rewardCash, call.rewardRep, customReason or ("Codigo 4: " .. call.code .. " resuelto"))
	self.NextAutoCallTime = os.clock() + math.random(65, 110)
end

function SFPDMod:TriggerCallout(typeId)
	if not self.OnDuty then
		SafeNotify("Entra de servicio SFPD primero", "danger")
		return false
	end
	self:ClearActiveCall(true)

	local def = nil
	if typeId then
		for _, c in ipairs(CALLOUT_TYPES) do
			if c.id == typeId then def = c; break end
		end
	end
	if not def then
		def = CALLOUT_TYPES[math.random(1, #CALLOUT_TYPES)]
	end

	local zoneName, tx, ty, tz = PickCalloutLocation()
	local vehKey = CRIMINAL_VEHICLES[math.random(1, #CRIMINAL_VEHICLES)]
	local arch = (VehicleArchetype and VehicleArchetype[vehKey]) or vehKey
	local ent = nil
	local ok, spawned = pcall(SpawnEntityFromArchetype, arch, tx, ty, tz + 0.6, 0, 0, 0)
	if ok and spawned and spawned ~= GetInvalidEntityId() then
		ent = spawned
		if EntityManager then EntityManager:Track(ent, "Suspect_" .. def.code) end
		pcall(ScriptHook.EnableVehicleEngine, ent, true)
		if def.autonomous then
			pcall(SetIsVehicleAutonomous, ent, 1)
		end
	end

	if def.id == "ambush" and Globals and Globals.FREEROAM then
		Globals.FREEROAM.TriggerAmbushNow = 1
	end

	if type(SetGPS3DTarget) == "function" then
		pcall(SetGPS3DTarget, tx, ty, tz)
	end

	self.CallCounter = self.CallCounter + 1
	self.ActiveCall = {
		id = def.id,
		code = def.code,
		title = def.title,
		desc = def.desc,
		zone = zoneName,
		x = tx, y = ty, z = tz,
		entity = ent,
		arrived = false,
		rewardXP = def.rewardXP,
		rewardCash = def.rewardCash,
		rewardRep = def.rewardRep,
		startedAt = os.clock(),
		dist = 0
	}

	SafeNotify(string.format("RADIO [%s] %s en %s", def.code, def.title, zoneName), "info")
	print(string.format("[SFPD RADIO] %s - %s en %s (%.0f, %.0f, %.0f)", def.code, def.title, zoneName, tx, ty, tz))
	return true
end

function SFPDMod:TeleportToActiveCall()
	if not self.ActiveCall then
		SafeNotify("No hay aviso activo ahora", "danger")
		return
	end
	local tx, ty, tz = self.ActiveCall.x, self.ActiveCall.y, self.ActiveCall.z
	if self.ActiveCall.entity and self.ActiveCall.entity ~= GetInvalidEntityId() then
		local okX, ex = pcall(GetEntityPosition, self.ActiveCall.entity, 0)
		local okY, ey = pcall(GetEntityPosition, self.ActiveCall.entity, 1)
		local okZ, ez = pcall(GetEntityPosition, self.ActiveCall.entity, 2)
		if okX and okY and okZ and ex and ey and ez then
			tx, ty, tz = ex - 10.0, ey - 10.0, ez + 1.0
		end
	end
	pcall(ScriptHook.Teleport, tx, ty, tz)
	SafeNotify("Desplazado al aviso " .. self.ActiveCall.code, "info")
end

-- 10-11 Control de Trafico (apunta a un vehiculo para darle el alto)
function SFPDMod:TrafficStopTarget()
	if not self.OnDuty then
		SafeNotify("Entra de servicio SFPD primero", "danger")
		return
	end
	local ent = nil
	if type(GetReticleHitEntity) == "function" then
		local ok, e = pcall(GetReticleHitEntity)
		if ok and e and e ~= GetInvalidEntityId() then ent = e end
	end
	if not ent and self.ActiveCall and self.ActiveCall.entity and self.ActiveCall.dist <= 35 then
		ent = self.ActiveCall.entity
	end
	if not ent then
		SafeNotify("Apunta a un vehiculo para darle el alto", "danger")
		return
	end

	pcall(SetIsVehicleAutonomous, ent, 0)
	pcall(ForceVehicleStop, ent)
	pcall(ScriptHook.EnableVehicleEngine, ent, false)
	pcall(SetVehicleLockState, ent, 1)

	local career = self:GetCareer()
	career.stops = (career.stops or 0) + 1

	if self.ActiveCall and self.ActiveCall.entity == ent then
		self:CompleteActiveCall("Vehiculo interceptado (10-11)")
		return
	end
	self:AddCareerXP(25, 1500, 10, "Control 10-11 completado")
end

-- Arrestar / Reducir sospechoso en mira
function SFPDMod:ArrestTarget()
	if not self.OnDuty then
		SafeNotify("Entra de servicio SFPD primero", "danger")
		return
	end
	local ent = EntityManager and EntityManager:GetTargetOrNearest() or nil
	if not ent or ent == GetInvalidEntityId() then
		SafeNotify("Apunta a un sospechoso primero", "danger")
		return
	end

	pcall(SendDamageToEntity, ent, 99999.0)
	pcall(RemoveEntity, ent)

	local career = self:GetCareer()
	career.arrests = (career.arrests or 0) + 1

	if self.ActiveCall and self.ActiveCall.entity == ent then
		self:CompleteActiveCall("Sospechoso arrestado (Codigo 4)")
		return
	end
	self:AddCareerXP(40, 2500, 25, "Sospechoso arrestado")
end

-- Pedir refuerzos / patrulla de apoyo SFPD
function SFPDMod:CallBackup()
	if not self.OnDuty then
		SafeNotify("Entra de servicio SFPD primero", "danger")
		return
	end
	local x, y, z = GetFrontSpawnPos(9.0)
	if not x then return end
	local arch = (VehicleArchetype and VehicleArchetype["Police.01"]) or "Police.01"
	local ok, veh = pcall(SpawnEntityFromArchetype, arch, x, y, z, 0, 0, 0)
	if ok and veh and veh ~= GetInvalidEntityId() then
		if EntityManager then EntityManager:Track(veh, "SFPD_Refuerzos") end
		pcall(ActivateInvincibility, veh)
		pcall(ScriptHook.EnableVehicleEmergencyLight, veh, true)
		pcall(ScriptHook.EnableVehicleSiren, veh, true)
		pcall(SetIsVehicleAutonomous, veh, 1)
		SafeNotify("Refuerzos SFPD desplegados (Codigo 3)", "on")
	end
	local near = EntityManager and EntityManager:GetTargetOrNearest() or nil
	if near and near ~= GetInvalidEntityId() then
		pcall(ActivateInvincibility, near)
		local plyId = GetValidPlayer()
		if plyId then pcall(SendAICommand_FollowTarget, near, plyId) end
	end
end

-- Alternar Sirena + Balizas + Foco (Codigo 3) en tu patrulla actual
function SFPDMod:ToggleCode3()
	local plyId = GetValidPlayer()
	if not plyId then return end
	local okV, v = pcall(GetCurrentVehicleEntityId, plyId)
	if not okV or not v or v == GetInvalidEntityId() then
		SafeNotify("Sube a tu patrulla primero", "danger")
		return
	end
	local okS, cur = pcall(ScriptHook.IsVehicleSirenEnabled, v)
	local nxt = not (okS and cur == true)
	pcall(ScriptHook.EnableVehicleSiren, v, nxt)
	pcall(ScriptHook.EnableVehicleEmergencyLight, v, nxt)
	pcall(ScriptHook.EnableVehicleSpotLight, v, nxt)
	SafeNotify(nxt and "Codigo 3: Sirena y Balizas ON" or "Codigo 3: OFF", nxt and "on" or "off")
end

-- Datos listos para el banner de Radio SFPD en Menu.lua
function SFPDMod:GetRadioBanner()
	if not self.OnDuty then return nil end
	local rank, nextRank, xp = self:GetRankInfo()
	if self.ActiveCall then
		local c = self.ActiveCall
		return {
			alert = true,
			line1 = string.format("RADIO SFPD [%s] %s (%s)", c.code, c.title, c.zone),
			line2 = string.format("Distancia: %.0fm  |  %s  |  Rango: %s", c.dist or 0, c.desc, rank.name)
		}
	end
	local nextStr = nextRank and string.format("%d/%d XP", xp, nextRank.minXP) or string.format("%d XP MAX", xp)
	return {
		alert = false,
		line1 = string.format("SFPD EN SERVICIO | %s (%s)", rank.name, nextStr),
		line2 = "Patrullando San Francisco | F4 > Policia SFPD o F1 'call' para aviso"
	}
end

function SFPDMod:OnUpdate()
	if not self.OnDuty then return end
	local now = os.clock()
	if (now - self.LastTick) < 0.5 then return end
	self.LastTick = now

	local plyId = GetValidPlayer()
	if not plyId then return end

	-- Mantener alianza policial cada 2s
	if (now - self.LastDutyEnforce) >= 2.0 then
		self.LastDutyEnforce = now
		self:ApplyPoliceFactions()
	end

	-- Seguimiento en vivo del aviso activo
	if self.ActiveCall then
		local c = self.ActiveCall
		local _, px = pcall(GetEntityPosition, plyId, 0)
		local _, py = pcall(GetEntityPosition, plyId, 1)
		px, py = px or 0, py or 0

		if c.entity and c.entity ~= GetInvalidEntityId() then
			local exists = true
			if type(DoesEntityExist) == "function" then
				local okE, ex = pcall(DoesEntityExist, c.entity)
				if okE and ex == 0 then exists = false end
			end
			if not exists then
				self:CompleteActiveCall("Objetivo neutralizado (" .. c.code .. ")")
				return
			end
			local okHp, hp = pcall(GetVehicleHealthPercentage, c.entity)
			if okHp and type(hp) == "number" and hp <= 0.05 then
				self:CompleteActiveCall("Vehiculo sospechoso neutralizado")
				return
			end
			local okX, ex = pcall(GetEntityPosition, c.entity, 0)
			local okY, ey = pcall(GetEntityPosition, c.entity, 1)
			local okZ, ez = pcall(GetEntityPosition, c.entity, 2)
			if okX and okY and okZ and ex and ey and ez then
				c.x, c.y, c.z = ex, ey, ez
				if type(SetGPS3DTarget) == "function" then pcall(SetGPS3DTarget, ex, ey, ez) end
			end
			local okCur, curV = pcall(GetCurrentVehicleEntityId, plyId)
			if okCur and curV == c.entity then
				self:CompleteActiveCall("Vehiculo recuperado por SFPD")
				return
			end
		end

		local dx, dy = (c.x or 0) - px, (c.y or 0) - py
		c.dist = math.sqrt(dx * dx + dy * dy)
		if not c.arrived and c.dist <= 35.0 then
			c.arrived = true
			SafeNotify(string.format("En escena [%s]: usa Control 10-11 o Arrestar", c.code), "info")
		end
	else
		-- Auto-Dispatch mientras patrullas
		local career = self:GetCareer()
		if career.autoDispatch ~= false and self.NextAutoCallTime > 0 and now >= self.NextAutoCallTime then
			self:TriggerCallout(nil)
		end
	end
end
