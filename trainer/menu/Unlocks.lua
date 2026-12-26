-- ============================================================================
-- [3] DESBLOQUEOS, XP, REPUTACION Y CLASIFICACION - DedSec Trainer Pro v7.2.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local UnlocksRef = nil

-- 39 ventajas (Perks) reales de WATCH_DOGS 2 Extended (WD2E_SkillConfig.txt)
-- Valores: 0 = Desactivada | 1 = Activa si comprada | 2 = Forzada Siempre Activa
local WD2E_SKILL_PERKS = {
	combat = {
		"Skill_ARClipSize", "Skill_Bruiser", "Skill_BruiserDamage",
		"Skill_LauncherDamage", "Skill_LauncherFireRate", "Skill_PistolDamage",
		"Skill_PistolStability", "Skill_BulletDamageReduction", "Skill_ExplosiveDamageReduction",
		"Skill_ShockTherapy", "Skill_ShotgunRange", "Skill_ShotgunStability",
		"Skill_SMGDamageVsArmor", "Skill_SMGStability", "Skill_SniperTaserUpgrade",
		"Skill_SniperRateOfFire", "Skill_Perks_ArmoredMelee"
	},
	stealth = {
		"Skill_ElectronicStealth", "Skill_ParkourMaster", "Skill_ParkourMasterUpgrade",
		"Skill_ProximityScannerUpgrade", "Skill_DroneRangeIncrease",
		"Skill_Perks_StealthMelee", "Skill_Perks_DetectionSpeed"
	},
	driving = {
		"Skill_Driving_BatteringRam", "Skill_Driving_CarefulDriver",
		"Skill_Driving_DefensiveDriver", "Skill_Driving_DrivingMaster",
		"Skill_Driving_EscapeSpecialist", "Skill_Driving_HideInCar",
		"Skill_Driving_Offroader", "Skill_Driving_OffroaderUpgrade"
	},
	looting = {
		"Skill_Looting_Appraiser", "Skill_Looting_CashCollector",
		"Skill_Looting_CashCollectorUpgrade", "Skill_Looting_CivilianHackBoost",
		"Skill_Looting_CivilianHackBoostUpgrade", "Skill_Looting_DedSecEventBonus",
		"Skill_Looting_DedSecOpBonus", "Skill_Looting_Looter",
		"Skill_Looting_LooterBattery"
	}
}

local function GiveItemSafe(itemId, qty)
	if type(itemId) ~= "string" or itemId == "" then return false end
	local amount = qty or 1
	local ok = pcall(ScriptHook.AddInventoryItem, itemId, amount)
	if type(AddItem) == "function" then
		pcall(AddItem, itemId, amount)
	end
	return ok
end

local function UnlockTable(tbl, label, filterFn, silent)
	if type(tbl) ~= "table" then
		if not silent then SafeNotify("Tabla no disponible: " .. tostring(label), "danger") end
		return 0
	end
	local count = 0
	for k, itemId in pairs(tbl) do
		if type(itemId) == "string" and (not filterFn or filterFn(tostring(k), itemId)) then
			GiveItemSafe(itemId, 1)
			count = count + 1
		end
	end
	if not silent then
		SafeNotify(string.format("%s: %d desbloqueados", tostring(label), count), "on")
	end
	return count
end

-- +Puntos de Investigacion reales (BotnetComponent + Progression 1/2 + Skillpoint)
local function GiveResearchPoints(amount, silent)
	local pts = math.max(1, math.floor(tonumber(amount) or 100))

	-- 1. Moneda real de Puntos de Investigacion en Watch Dogs 2 (GenericComponents.BotnetComponent)
	local botnetComp = (ItemComponents and ItemComponents["GenericComponents.BotnetComponent"]) or "A4C3212502000080"
	GiveItemSafe(botnetComp, pts)

	-- 2. Desbloquear componentes genericos requeridos por nodos del arbol
	if type(ItemComponents) == "table" then
		local reqComps = {
			"GenericComponents.ctOSBackdoor", "GenericComponents.RansomWare",
			"GenericComponents.SecuritySchematic", "GenericComponents.StolenTechnology",
			"GenericComponents.VPNAccess", "GenericComponents.ZeroDay"
		}
		for _, ck in ipairs(reqComps) do
			if ItemComponents[ck] then GiveItemSafe(ItemComponents[ck], 1) end
		end
	end

	-- 3. Progression IDs 1 y 2 + SkillPointReward en bucle real
	pcall(ScriptHook.SetProgression, 1, pts)
	pcall(ScriptHook.SetProgression, 2, pts)
	local rpId = (Items and Items["SkillPointReward.Skillpoint"]) or "D64BC2C602000080"
	local loops = math.min(pts, 25)
	for _ = 1, loops do
		pcall(ScriptHook.AddInventoryItem, rpId, 1)
	end

	if not silent then
		SafeNotify(string.format("+%d Puntos Investigacion (RP + BotnetComp)", pts), "on")
		print(string.format("[Syntex Labs] +%d RP aplicados (BotnetComponent + Progression 1/2 + Skillpoint)", pts))
	end
end

DedSecGiveRP = function(amount) GiveResearchPoints(amount or 100, false) end

local function GiveFollowersAmount(amount, silent)
	local pts = math.max(1, math.floor(tonumber(amount) or 250000))
	local before = (type(GetFollowers) == "function") and (select(2, pcall(GetFollowers)) or 0) or 0

	pcall(ScriptHook.SetProgression, 3, pts)
	local fComp = (ItemComponents and ItemComponents["GenericComponents.FollowersComponent"]) or "3C014EAD02000080"
	GiveItemSafe(fComp, pts)

	local after = (type(GetFollowers) == "function") and (select(2, pcall(GetFollowers)) or 0) or 0
	if after <= before then
		-- Fallback: recompensas reales de seguidores en bucle
		local fbId = (ItemFollowers and ItemFollowers["CoopStories.Coop.Elite"]) or "44479F8909000080"
		for _ = 1, 10 do
			pcall(ScriptHook.AddInventoryItem, fbId, 1)
			if type(ExecuteReward_V3) == "function" then pcall(ExecuteReward_V3, fbId) end
		end
		after = (type(GetFollowers) == "function") and (select(2, pcall(GetFollowers)) or 0) or 0
	end
	if type(RefreshFollowersWall) == "function" then pcall(RefreshFollowersWall) end

	if not silent then
		local delta = math.floor(after - before)
		if delta > 0 then
			SafeNotify(string.format("+%d Seguidores | Total: %d", delta, math.floor(after)), "on")
		else
			SafeNotify(string.format("+%d Seguidores enviados | Total: %d", pts, math.floor(after)), "on")
		end
		print(string.format("[Syntex Labs] Seguidores: %d -> %d (solicitado +%d)", math.floor(before), math.floor(after), pts))
	end
end

DedSecGiveFollowers = function(amount) GiveFollowersAmount(amount or 250000, false) end

local function GiveCashAmount(amount, silent)
	local pts = math.max(1, math.floor(tonumber(amount) or 100000))
	local before = 0
	if type(GetCash) == "function" then
		local ok, c = pcall(GetCash)
		if ok and type(c) == "number" then before = c end
	elseif type(GetLocalPlayerCash) == "function" then
		local ok, c = pcall(GetLocalPlayerCash)
		if ok and type(c) == "number" then before = c end
	end

	pcall(ScriptHook.SetProgression, 0, pts)

	local after = before
	if type(GetCash) == "function" then
		local ok, c = pcall(GetCash)
		if ok and type(c) == "number" then after = c end
	end
	if after <= before and type(ForceSetCash) == "function" then
		pcall(ForceSetCash, before + pts)
		if type(GetCash) == "function" then
			local ok, c = pcall(GetCash)
			if ok and type(c) == "number" then after = c end
		end
	end
	if after <= before then
		local milId = (ItemCash and ItemCash["Cash.Million"]) or "05BF319F03000080"
		GiveItemSafe(milId, 1)
	end

	if not silent then
		SafeNotify(string.format("+$%d Dinero | Total: $%d", pts, math.floor(after)), "on")
		print(string.format("[Syntex Labs] Dinero: $%d -> $%d (+$%d)", math.floor(before), math.floor(after), pts))
	end
end

DedSecGiveCash = function(amount) GiveCashAmount(amount or 100000, false) end

local function GiveBonusXPPack(mult, silent)
	local count = math.max(1, math.floor(tonumber(mult) or 1))
	local xpIds = {
		(ItemsProgression and ItemsProgression["Bonus.XP_5000"]) or "B84BC2C602000080",
		(Items and Items["SideMissionXP.Difficulty.Hard"]) or "D34BC2C602000080",
		(Items and Items["Vigilante.NonLethalXP"]) or "EA4CC2C602000080",
		(Items and Items["Vigilante.LethalXP"]) or "E94CC2C602000080",
	}
	for _, id in ipairs(xpIds) do
		GiveItemSafe(id, count)
	end
	pcall(ScriptHook.SetProgression, 2, 5000 * count)
	if not silent then
		SafeNotify(string.format("+%d XP Bonus (Mision/Vigilante)", 5000 * count), "on")
	end
end

local function GiveRecruitEventRewards(silent)
	local keys = {
		"DedSec_Events.Hack_The_Hacker", "DedSec_Events.The_Convoy",
		"DedSec_Events.The_Hunt", "DedSec_Events.The_Persecution",
		"DedSec_Events.The_Virus", "CivicActivities.Paramedic",
		"CoopStories.Coop.Elite", "CoopStories.Coop_Optional_objectives.Elite",
		"OnlineHacking.NotoriousAndWinStreakReward", "Showd0wn.Winner_Followers",
		"ULC.TwitchFollowers"
	}
	local n = 0
	if type(ItemFollowers) == "table" then
		for _, k in ipairs(keys) do
			if ItemFollowers[k] then
				GiveItemSafe(ItemFollowers[k], 1)
				n = n + 1
			end
		end
	end
	local bountyKeys = {
		"BountyMissionReward.Hunter.EventComplete",
		"BountyMissionReward.Hunter.MostWantedKilled",
		"BountyMissionReward.Target.EscapeSuccessfull",
		"Currency.Dedsec_Events.LootTruck_followers"
	}
	if type(Items) == "table" then
		for _, k in ipairs(bountyKeys) do
			if Items[k] then
				GiveItemSafe(Items[k], 1)
				n = n + 1
			end
		end
	end
	if type(RefreshFollowersWall) == "function" then pcall(RefreshFollowersWall) end
	if not silent then
		SafeNotify(string.format("Recompensas Recluta/Eventos: %d aplicadas", n), "on")
	end
end

function DedSecAddReputation(delta)
	local pts = math.floor(tonumber(delta) or 0)
	if Globals and Globals.FREEROAM then
		Globals.FREEROAM.Reputation_Enabled = 1
	end
	if type(EnableReputation) == "function" then pcall(EnableReputation, 1) end

	local beforeState = nil
	if type(GetCurrentReputationState) == "function" then
		local okB, stB = pcall(GetCurrentReputationState)
		if okB then beforeState = stB end
	end

	local ok = false
	if type(AddReputationPoints) == "function" then
		ok = pcall(AddReputationPoints, pts)
	end
	if type(AddReputationIncident) == "function" then
		pcall(AddReputationIncident, pts >= 0 and "Syntex Labs Bonus" or "Syntex Labs Penalty", pts)
	end
	if type(DisplayReputationBar) == "function" then pcall(DisplayReputationBar) end
	if type(ReputationBarFunc) == "function" then pcall(ReputationBarFunc) end

	local afterState = beforeState
	if type(GetCurrentReputationState) == "function" then
		local okA, stA = pcall(GetCurrentReputationState)
		if okA then afterState = stA end
	end

	if ok then
		local sign = pts >= 0 and "+" or ""
		SafeNotify(string.format("Reputacion WD2E: %s%d", sign, pts), pts >= 0 and "on" or "danger")
		print(string.format("[Syntex Labs Rep] %s%d | Estado: %s -> %s", sign, pts, tostring(beforeState), tostring(afterState)))
	else
		SafeNotify("Requiere WD2 Extended con Reputacion", "danger")
	end
	return ok
end

function DedSecShowReputation()
	if type(DisplayReputationBar) == "function" then
		pcall(DisplayReputationBar)
	end
	local stateTxt = nil
	if type(GetCurrentReputationState) == "function" then
		local ok, st = pcall(GetCurrentReputationState)
		if ok and st ~= nil then
			if type(ReputationToString) == "function" then
				local okS, s = pcall(ReputationToString, st)
				if okS and s then stateTxt = tostring(s) end
			end
			if not stateTxt then stateTxt = tostring(st) end
		end
	end
	if stateTxt then
		SafeNotify("Reputacion actual: " .. stateTxt, "info")
		print("[DedSec Rep] Estado actual: " .. stateTxt)
	else
		SafeNotify("Barra de Reputacion mostrada", "info")
	end
end

local function GiveRewardIds(ids, mult)
	local times = math.max(1, math.floor(tonumber(mult) or 1))
	local applied = 0
	for _, id in ipairs(ids) do
		if type(id) == "string" and id ~= "" then
			GiveItemSafe(id, times)
			if type(ExecuteReward_V3) == "function" then
				for _ = 1, math.min(times, 10) do
					pcall(ExecuteReward_V3, id)
				end
			elseif type(AddRewardIfExists) == "function" then
				pcall(AddRewardIfExists, id)
			end
			applied = applied + 1
		end
	end
	if type(RefreshFollowersWall) == "function" then pcall(RefreshFollowersWall) end
	return applied
end

function DedSecGiveLeaderboardPoints(category, mult, silent)
	local cat = string.lower(tostring(category or "coop"))
	local times = math.max(1, math.floor(tonumber(mult) or 1))
	local ids = {}
	local label = "Operaciones Coop."

	if cat == "coop" then
		label = "Operaciones Coop."
		ids = {
			(ItemFollowers and ItemFollowers["CoopStories.Coop.Elite"]) or "44479F8909000080",
			(ItemFollowers and ItemFollowers["CoopStories.Coop.Insane"]) or "9B606D6603000080",
			(ItemFollowers and ItemFollowers["CoopStories.Coop.Hard"]) or "F6CC17E303000080",
			(ItemFollowers and ItemFollowers["CoopStories.Coop_Optional_objectives.Elite"]) or "46479F8909000080",
			(ItemFollowers and ItemFollowers["CoopStories.Coop_Optional_objectives.Insane"]) or "9C606D6603000080",
		}
	elseif cat == "hacking" then
		label = "Invasiones Hackeo"
		ids = {
			(ItemFollowers and ItemFollowers["OnlineHacking.NotoriousAndWinStreakReward"]) or "7CED7B1E02000080",
			(ItemFollowers and ItemFollowers["OnlineHacking.Hacker_EventComplete"]) or "13ED7B1E02000080",
			(ItemFollowers and ItemFollowers["OnlineHacking.Hacker_DownloadComplete"]) or "15ED7B1E02000080",
			(ItemFollowers and ItemFollowers["OnlineHacking.WinningStreak"]) or "17ED7B1E02000080",
		}
	elseif cat == "bounty" then
		label = "Cazarrecompensas"
		ids = {
			(Items and Items["BountyMissionReward.Hunter.EventComplete"]) or "71ED7B1E02000080",
			(Items and Items["BountyMissionReward.Hunter.MostWantedKilled"]) or "F2EC7B1E02000080",
			(Items and Items["BountyMissionReward.Target.EventComplete"]) or "72ED7B1E02000080",
			(Items and Items["BountyMissionReward.Target.EscapeSuccessfull"]) or "EDEC7B1E02000080",
		}
	elseif cat == "showdown" then
		label = "Showd0wn"
		ids = {
			(ItemFollowers and ItemFollowers["Showd0wn.Winner_Followers"]) or "FB443FD909000080",
		}
	end

	GiveRewardIds(ids, times)
	if not silent then
		SafeNotify(string.format("Clasificacion %s (x%d) aplicada", label, times), "on")
	end
end

local function UnlockLeaderboardSeasonsBundle()
	local bundleId = (ItemClothingBundles and ItemClothingBundles["Leaderboard.Leaderboard_Bundle"]) or "A569DF8909000080"
	GiveItemSafe(bundleId, 1)
	local n = 1
	if type(ItemClothingReward) == "table" then
		for k, id in pairs(ItemClothingReward) do
			local kl = tostring(k)
			if type(id) == "string" and (string.find(kl, "OnlineSeason", 1, true) or string.find(kl, "OnlineBounty", 1, true) or string.find(kl, "OnlineHacker", 1, true)) then
				GiveItemSafe(id, 1)
				n = n + 1
			end
		end
	end
	SafeNotify(string.format("Premios Clasificacion/Temporadas: %d", n), "on")
end

function DedSecSetWD2EPerksCategory(catKey, modeVal, silent)
	if not (Globals and Globals.FREEROAM) then
		if not silent then SafeNotify("Requiere WD2 Extended activo", "danger") end
		return 0
	end
	local fr = Globals.FREEROAM
	local val = math.floor(tonumber(modeVal) or 2)
	local count = 0
	if catKey == "all" then
		for _, list in pairs(WD2E_SKILL_PERKS) do
			for _, k in ipairs(list) do
				fr[k] = val
				count = count + 1
			end
		end
		if Script().StateWatcher then
			Script().StateWatcher.LastWD2EPerksMode = val
			Script().StateWatcher:SaveSessionIfChanged(true)
		end
	elseif WD2E_SKILL_PERKS[catKey] then
		for _, k in ipairs(WD2E_SKILL_PERKS[catKey]) do
			fr[k] = val
			count = count + 1
		end
	end
	if not silent then
		local lbl = (val == 2 and "FORZADAS ALWAYS ON") or (val == 1 and "NORMAL (COMPRADAS)") or "DESACTIVADAS"
		SafeNotify(string.format("Ventajas WD2E (%d): %s", count, lbl), val == 0 and "off" or "on")
	end
	return count
end

function DedSecSetAllWD2EPerks(modeVal, silent)
	return DedSecSetWD2EPerksCategory("all", modeVal, silent)
end

-- Todos los Datos Clave (Key Data) para desbloquear nodos bloqueados del arbol
local function UnlockAllKeyData(silent)
	local n = 0
	n = n + UnlockTable(ItemComponents, "Datos Clave", function(k)
		return not string.find(k, "DONOTUSE", 1, true)
	end, true)
	n = n + UnlockTable(ItemAccessCodes, "Codigos Acceso", function(k)
		return k ~= "Template"
	end, true)
	n = n + UnlockTable(ItemAccessCodesCoop, "Codigos Coop", nil, true)
	if not silent then
		SafeNotify(string.format("Datos Clave y accesos: %d desbloqueados", n), "on")
	end
	return n
end

-- Todas las habilidades, mejoras de hackeo, BotNet y Gadgets
local function UnlockAllSkillsAndUpgrades(silent)
	local n = 0
	n = n + UnlockTable(ItemSkills, "Skill Tree", nil, true)
	n = n + UnlockTable(ItemUpgrades, "Mejoras Hack", nil, true)
	local extras = {
		"ToyCar.Drone.FlyingDrone",
		"ToyCar.Drone.Jumping",
		"ToyCar.ToyCar.Jumper",
		"Tech.WD2_MassHacks.MassDisruptComms",
		"Tech.WD2_MassHacks.MassSystemCrash",
		"Tech.WD2_MassHacks.MassVehicleHack",
	}
	if Items then
		for _, key in ipairs(extras) do
			if Items[key] then
				GiveItemSafe(Items[key], 1)
				n = n + 1
			end
		end
	end
	if type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
	if not silent then
		SafeNotify(string.format("Habilidades y mejoras: %d desbloqueadas", n), "on")
	end
	return n
end

-- Todas las armas (WD2 Impresora 3D + DLC, o todas incluyendo WD1)
local function UnlockAllWeapons(includeWD1, silent)
	if type(WeaponIDs) ~= "table" then
		if not silent then SafeNotify("Tabla WeaponIDs no disponible", "danger") end
		return 0
	end
	local count = 0
	for k, itemId in pairs(WeaponIDs) do
		local kl = string.lower(tostring(k))
		local isNpc = string.find(kl, "npc", 1, true) ~= nil
		local isMp = string.find(kl, "_mp", 1, true) ~= nil
		local isCut = string.find(kl, "zcut_", 1, true) ~= nil
		local isWD2 = string.find(kl, "wd2_weapon", 1, true) ~= nil
		if type(itemId) == "string" and not isNpc and not isMp and (includeWD1 or (isWD2 and not isCut)) then
			GiveItemSafe(itemId, 1)
			count = count + 1
		end
	end
	if not silent then
		SafeNotify(string.format("Armas desbloqueadas: %d (Impresora 3D/DLC)", count), "on")
	end
	return count
end

-- Todos los vehiculos + barcos + coches raros (App Coche a la Carta)
local function UnlockAllCarsAndBoats(silent)
	local count = 0
	if type(ItemCarHackingRewards) == "table" then
		for _, itemId in pairs(ItemCarHackingRewards) do
			if type(itemId) == "string" then
				if type(UnlockAndBuyCarOnDemand) == "function" then
					pcall(UnlockAndBuyCarOnDemand, itemId)
				end
				GiveItemSafe(itemId, 1)
				count = count + 1
			end
		end
	end
	count = count + UnlockTable(ItemYacht, "Barcos", nil, true)
	count = count + UnlockTable(ItemAccessCodesRareCar, "Coches Raros", nil, true)
	if not silent then
		SafeNotify(string.format("Vehiculos y barcos: %d desbloqueados", count), "on")
	end
	return count
end

-- Toda la ropa del juego (las 13 tablas completas: tiendas, armario, DLC, recompensas)
local function UnlockAllClothing(silent)
	local tables = {
		ItemClothingBundles,
		ItemClothingKiosk,
		ItemClothingShopsBiker,
		ItemClothingShopsHighEndSuits,
		ItemClothingShopsHipHop,
		ItemClothingShopsHipster,
		ItemClothingShopsNormcore,
		ItemClothingShopsUrbanSkate,
		ItemClothingVendingMachines,
		ItemClothingCollectibles,
		ItemClothingDefaultSkin,
		ItemClothingULC,
		ItemClothingReward,
	}
	local total = 0
	for _, tbl in ipairs(tables) do
		total = total + UnlockTable(tbl, "Ropa", nil, true)
	end
	if not silent then
		SafeNotify(string.format("Ropa completa: %d prendas desbloqueadas", total), "on")
	end
	return total
end

-- Pinturas de coches, skins de armas y skins de Dron/Jumper RC
local function UnlockAllPaintsAndSkins(silent)
	local total = 0
	total = total + UnlockTable(ItemVehicleDecals, "Pinturas Vehiculos", nil, true)
	total = total + UnlockTable(ItemWeaponDecals, "Skins Armas", nil, true)
	total = total + UnlockTable(ItemsRCSkins, "Skins RC", nil, true)
	if not silent then
		SafeNotify(string.format("Pinturas y skins: %d desbloqueadas", total), "on")
	end
	return total
end

-- Emotes, guia de supervivencia, datos narrativos, carreras y objetos valiosos
local function UnlockAllExtras(silent)
	local total = 0
	total = total + UnlockTable(ItemEmotes, "Emotes", nil, true)
	total = total + UnlockTable(ItemsSurvivalGuide, "Guia", nil, true)
	total = total + UnlockTable(ItemsNarrative, "Narrativa", nil, true)
	total = total + UnlockTable(ItemValueables, "Valuables", nil, true)
	total = total + UnlockTable(ItemsRaces, "Carreras", nil, true)
	if not silent then
		SafeNotify(string.format("Emotes y coleccionables: %d desbloqueados", total), "on")
	end
	return total
end

local function UnlockEverything100()
	GiveResearchPoints(100, true)
	UnlockAllKeyData(true)
	UnlockAllSkillsAndUpgrades(true)
	UnlockAllWeapons(false, true)
	UnlockAllCarsAndBoats(true)
	UnlockAllClothing(true)
	UnlockAllPaintsAndSkins(true)
	UnlockAllExtras(true)
	pcall(ScriptHook.SetProgression, 0, 1000000)
	if type(SaveTheGame) == "function" then pcall(SaveTheGame) end
	SafeNotify("100% Desbloqueado (+100 RP + Todo + Guardado)", "on")
end

local function XPAndReputationMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("XP, REPUTACION Y DIVISAS")
	AddBackButton(menu, UnlocksRef, "<< Atras (Desbloqueos)")

	AddSection(menu, "Reputacion WD2E (Arriba Derecha)")
	menu:AddButton("Ver Barra / Estado de Reputacion", "Muestra barra de reputacion en pantalla", DedSecShowReputation)
	menu:AddButton("+100 Reputacion (Buena / Vigilante)", "Sube reputacion positiva en vivo", function() DedSecAddReputation(100) end)
	menu:AddButton("+500 Reputacion (Heroe / Max)", "Gran impulso de reputacion positiva", function() DedSecAddReputation(500) end)
	menu:AddButton("-100 Reputacion (Mala / Amenaza)", "Baja reputacion hacia lado oscuro", function() DedSecAddReputation(-100) end)
	menu:AddButton("-500 Reputacion (Enemigo Publico)", "Gran penalizacion de reputacion", function() DedSecAddReputation(-500) end)

	local repOnIdx = menu:AddCheckbox("Sistema de Reputacion WD2E", "Activa o pausa notificaciones de rep", function(_, _, _, _, en)
		if Globals and Globals.FREEROAM then
			Globals.FREEROAM.Reputation_Enabled = en and 1 or 0
			SafeNotify(en and "Reputacion WD2E: ON" or "Reputacion WD2E: OFF")
		end
	end)
	local repVehIdx = menu:AddCheckbox("Sin Penalizacion al Robar Coches", "Desactiva Auto Theft negativo en WD2E", function(_, _, _, _, en)
		if Globals and Globals.FREEROAM then
			Globals.FREEROAM.Reputation_Vehicle = en and 0 or 1
			SafeNotify(en and "Robo de coche sin penalizacion: ON" or "Penalizacion robo coche: ON")
		end
	end)

	AddSection(menu, "Rango en Clasificacion (Recluta-Maestro)")
	menu:AddButton("+Puntos Operaciones Coop. (x1)", "Recompensa Coop Elite/Insane/Hard", function() DedSecGiveLeaderboardPoints("coop", 1, false) end)
	menu:AddButton("+Puntos Operaciones Coop. (x10)", "Impulso x10 de rango Operaciones Coop.", function() DedSecGiveLeaderboardPoints("coop", 10, false) end)
	menu:AddButton("+Puntos Invasiones Hackeo (x10)", "Sube rango de Invasiones de Hackeo", function() DedSecGiveLeaderboardPoints("hacking", 10, false) end)
	menu:AddButton("+Puntos Cazarrecompensas (x10)", "Sube rango de Cazarrecompensas", function() DedSecGiveLeaderboardPoints("bounty", 10, false) end)
	menu:AddButton("+Puntos Showd0wn (x10)", "Sube rango de Showd0wn", function() DedSecGiveLeaderboardPoints("showdown", 10, false) end)
	menu:AddButton("Premios Clasificacion y Temporadas 1-12", "Leaderboard_Bundle + ropa OnlineSeason", UnlockLeaderboardSeasonsBundle)

	AddSection(menu, "Seguidores / Rango de Recluta")
	menu:AddButton("+50.000 Seguidores (Subir Rango)", "Aumenta rango de Recluta DedSec", function() GiveFollowersAmount(50000, false) end)
	menu:AddButton("+250.000 Seguidores", "Suma 250K seguidores al perfil", function() GiveFollowersAmount(250000, false) end)
	menu:AddButton("+1.000.000 Seguidores", "Suma 1M seguidores al perfil", function() GiveFollowersAmount(1000000, false) end)
	menu:AddButton("+5.000.000 Seguidores (Rango Max)", "Impulso masivo de seguidores", function() GiveFollowersAmount(5000000, false) end)
	menu:AddButton("Recompensas Eventos DedSec / Coop", "Seguidores de eventos, bounty y paramed", function() GiveRecruitEventRewards(false) end)

	AddSection(menu, "Puntos Investigacion (RP) y XP")
	menu:AddButton("+10 Puntos de Investigacion (RP)", "Anade 10 RP reales al arbol", function() GiveResearchPoints(10, false) end)
	menu:AddButton("+50 Puntos de Investigacion (RP)", "Anade 50 RP reales al arbol", function() GiveResearchPoints(50, false) end)
	menu:AddButton("+100 Puntos de Investigacion (RP)", "Anade 100 RP reales (Nivel 45+ OK)", function() GiveResearchPoints(100, false) end)
	menu:AddButton("+5.000 XP Bonus (Mision / Vigilante)", "Aplica Bonus.XP_5000 + Vigilante XP", function() GiveBonusXPPack(1, false) end)
	menu:AddButton("+25.000 XP Bonus (Pack x5)", "Aplica 5x XP de misiones y vigilante", function() GiveBonusXPPack(5, false) end)

	AddSection(menu, "Dinero (Cartera)")
	menu:AddButton("+$100.000 Dinero", "Anade $100.000 a tu cuenta", function() GiveCashAmount(100000, false) end)
	menu:AddButton("+$1.000.000 Dinero", "Anade $1.000.000 a tu cuenta", function() GiveCashAmount(1000000, false) end)
	menu:AddButton("+$10.000.000 Dinero (Millonario)", "Anade $10M para comprar todo", function() GiveCashAmount(10000000, false) end)

	menu:OnUpdate(function()
		local fr = Globals and Globals.FREEROAM
		menu:SetChecked(repOnIdx, fr ~= nil and fr.Reputation_Enabled == 1)
		menu:SetChecked(repVehIdx, fr ~= nil and fr.Reputation_Vehicle == 0)
	end)
	return menu
end

local function WD2EPerksMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("VENTAJAS / PERKS WD2E (41)")
	AddBackButton(menu, UnlocksRef, "<< Atras (Desbloqueos)")

	AddSection(menu, "Control Global (41 Ventajas WD2E)")
	menu:AddButton("FORZAR TODAS LAS VENTAJAS (41 ON)", "Activa las 41 ventajas siempre (Modo 2)", function()
		DedSecSetAllWD2EPerks(2)
	end)
	menu:AddButton("Restaurar Ventajas a Normal (Modo 1)", "Solo activas las compradas en arbol", function()
		DedSecSetAllWD2EPerks(1)
	end)
	menu:AddButton("Desactivar Todas las Ventajas (0)", "Apaga los 41 perks extra de WD2E", function()
		DedSecSetAllWD2EPerks(0)
	end)

	AddSection(menu, "Forzar por Categoria (Always ON)")
	menu:AddButton("Combate y Armas (17 Ventajas ON)", "Dano, estabilidad, blindaje y recarga", function()
		DedSecSetWD2EPerksCategory("combat", 2)
	end)
	menu:AddButton("Parkour, Sigilo y Dron (7 ON)", "Parkour Master, sigilo y alcance dron", function()
		DedSecSetWD2EPerksCategory("stealth", 2)
	end)
	menu:AddButton("Conduccion y Huida (8 Ventajas ON)", "Ariete, offroad, evasion y resistencia", function()
		DedSecSetWD2EPerksCategory("driving", 2)
	end)
	menu:AddButton("Botin, Dinero y Eventos (9 ON)", "Mas dinero, hack civil y bonus DedSec", function()
		DedSecSetWD2EPerksCategory("looting", 2)
	end)

	AddSection(menu, "Perks Especiales del Motor")
	menu:AddButton("Activar Cheat Perks (Engine/RC)", "EngineOverride + EnvironmentRCs", function()
		local ids = {
			(Items and Items["Perks.CheatPerks.EngineOverride"]) or "E5F1726A04000080",
			(Items and Items["Perks.CheatPerks.EnvironmentRCs"]) or "A0A8428D03000080",
		}
		for _, id in ipairs(ids) do
			GiveItemSafe(id, 1)
			if type(AddPerkWithDbObjToPlayer) == "function" then
				pcall(AddPerkWithDbObjToPlayer, id)
			end
		end
		SafeNotify("Cheat Perks del motor activados", "on")
	end)
	return menu
end

local function UnlocksCategoryMenu()
	local menu = UI.SimpleMenu()
	UnlocksRef = menu
	menu:SetTitle("[3] DESBLOQUEOS Y PROGRESO")
	AddBackButton(menu)

	AddSection(menu, "XP, Reputacion y Ventajas")
	menu:AddButton("XP, Reputacion, Recluta y Divisas >", "Reputacion WD2E, XP, RP, Seguidores, $", Script():CacheMenu(XPAndReputationMenu))
	menu:AddButton("Ventajas / Perks WD2 Extended (41) >", "Forzar 41 perks (combate/sigilo/botin)", Script():CacheMenu(WD2EPerksMenu))

	AddSection(menu, "Desbloqueo Total")
	menu:AddButton("DESBLOQUEAR TODO EL JUEGO (100%)", "100 RP + Datos Clave + Armas + Ropa", UnlockEverything100)

	AddSection(menu, "Investigacion y Habilidades")
	menu:AddButton("+100 Puntos de Investigacion (RP)", "Anade 100 RP reales (funciona a Nivel 45+)", function()
		GiveResearchPoints(100, false)
	end)
	menu:AddButton("Todos los Datos Clave (41 Key Data)", "Quita el candado de nodos del arbol", function()
		UnlockAllKeyData(false)
	end)
	menu:AddButton("Todas las Habilidades + Mejoras + RC", "Skill Tree, BotNet, Dron y Mass Hacks", function()
		UnlockAllSkillsAndUpgrades(false)
	end)
	menu:AddButton("Subir Nivel (+2M Seguidores)", "Suma 2 millones de seguidores al perfil", function()
		pcall(ScriptHook.SetProgression, 3, 2000000)
		local total = (type(GetFollowers) == "function") and GetFollowers() or 0
		SafeNotify(string.format("+2M seguidores | Total: %d", math.floor(total)), "on")
	end)

	AddSection(menu, "Armas, Vehiculos y Ropa")
	menu:AddButton("Todas las Armas WD2 (Impresora 3D/DLC)", "Desbloquea todo el arsenal de Watch Dogs 2", function()
		UnlockAllWeapons(false, false)
	end)
	menu:AddButton("Todas las Armas (Incl. WD1/Especiales)", "Arsenal completo WD2 + WD1 + ULC", function()
		UnlockAllWeapons(true, false)
	end)
	menu:AddButton("Todos los Vehiculos + Barcos (App/DLC)", "Desbloquea y compra coches y barcos", function()
		UnlockAllCarsAndBoats(false)
	end)
	menu:AddButton("Toda la Ropa (Tiendas + DLC + Premios)", "Las 13 colecciones para el armario", function()
		UnlockAllClothing(false)
	end)
	menu:AddButton("Abrir Armario Aqui (Cambiar Ropa)", "Abre el armario en cualquier lugar", function()
		if type(OpenMenuPage) == "function" then
			pcall(OpenMenuPage, "UIMenuPageDB.9223372046350598820")
			SafeNotify("Armario abierto", "info")
		end
	end)

	AddSection(menu, "Cosmeticos y Coleccionables")
	menu:AddButton("Todas las Pinturas y Skins (Coches/Armas/RC)", "Pinturas de coches, armas y skins RC", function()
		UnlockAllPaintsAndSkins(false)
	end)
	menu:AddButton("Emotes, Guia, Narrativa y Coleccionables", "Gestos, tutoriales, datos intel y carreras", function()
		UnlockAllExtras(false)
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[3] Desbloqueos y Progreso", "100 RP, Datos Clave, armas, coches y ropa", Script():CacheMenu(UnlocksCategoryMenu) })
