-- ============================================================================
-- [1] ACCIONES RAPIDAS (100% FUNCIONALES + WD2E NATIVO) - DedSec Trainer Pro v6.4.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local function QuickHasState(key)
	return Script().StateWatcher:GetState(key) == true
end

local function QuickClearAllSearch()
	local sw = Script().StateWatcher
	if sw then sw:ClearAllSearch() end
	SafeNotify("Policia, Seguridad y Bandas limpiadas")
end

local function QuickPeaceAllFactions()
	local plyId = GetValidPlayer()
	if not plyId or not Affiliation or not RelationShips then return end
	local safeRel = RelationShips["NotThreat"] or 1
	local n = 0
	for _, affId in pairs(Affiliation) do
		pcall(SetSquadRelationship, affId, safeRel, plyId)
		n = n + 1
	end
	if Script().StateWatcher then Script().StateWatcher:ClearAllSearch(plyId) end
	SafeNotify("Paz con todas las facciones (" .. n .. ")")
end

local function UnlockMaxBotNet()
	if ItemUpgrades then
		local keys = { "BatteryStartPack", "BatteryUp1Pack", "BatteryUp2Pack", "BatteryUp3Pack" }
		for _, k in ipairs(keys) do
			if ItemUpgrades[k] then
				pcall(ScriptHook.AddInventoryItem, ItemUpgrades[k], 1)
			end
		end
	end
	if type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
	SafeNotify("BotNet al maximo desbloqueada")
end

local function GiveFollowersClean(amount)
	pcall(ScriptHook.SetProgression, 3, amount)
	local total = (type(GetFollowers) == "function") and GetFollowers() or nil
	if total then
		SafeNotify(string.format("+%d seguidores | Total: %d", amount, total))
	else
		SafeNotify(string.format("+%d seguidores anadidos", amount))
	end
end

local function QuickActionsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[1] ACCIONES RAPIDAS")
	AddBackButton(menu)

	AddSection(menu, "Presets Pro (1 Clic)")
	menu:AddButton("Preset: DedSec God Mode (Total)", "God + Municion + BotNet + NoRecoil + Veh", function()
		ApplyPreset("DedSec God Total", {
			god = true, unlimitedAmmo = true, infiniteBattery = true,
			noRecoil = true, droneNoCooldown = true, neverWanted = true,
			vehicleGod = true, autoRepair = true
		}, function()
			if Globals and Globals.FREEROAM then
				Globals.FREEROAM.Skill_BulletDamageReduction = 2
				Globals.FREEROAM.Skill_ExplosiveDamageReduction = 2
			end
			UnlockMaxBotNet()
			if type(LooterAddAmmo) == "function" then pcall(LooterAddAmmo) end
			if type(LooterAddGrenades) == "function" then pcall(LooterAddGrenades) end
			QuickClearAllSearch()
		end)
	end)

	menu:AddButton("Preset: Sigilo Fantasma (Stealth Pro)", "Paz + Sin Poli + Armas Silenciadas + Perks", function()
		ApplyPreset("Sigilo Fantasma", {
			god = false, unlimitedAmmo = true, infiniteBattery = true,
			noRecoil = true, droneNoCooldown = true, neverWanted = true,
			vehicleGod = false, autoRepair = false
		}, function()
			if Globals and Globals.FREEROAM then
				Globals.FREEROAM.ctOSChaos_Toggle = 0
				Globals.FREEROAM.Skill_ElectronicStealth = 2
				Globals.FREEROAM.Skill_Perks_StealthMelee = 2
				Globals.FREEROAM.Skill_Perks_DetectionSpeed = 2
			end
			if WeaponIDs then
				local stealthW = { "WD2_Weapon.Tasers.DedSecTaser", "WD2_Weapon.AssaultRifles.DedSecSpecOps" }
				for _, wk in ipairs(stealthW) do
					if WeaponIDs[wk] then
						pcall(ScriptHook.AddInventoryItem, WeaponIDs[wk], 1)
						if type(EquipItem) == "function" then pcall(EquipItem, WeaponIDs[wk]) end
					end
				end
			end
			QuickPeaceAllFactions()
		end)
	end)

	menu:AddButton("Preset: Caos Total (ctOS + Guerra)", "God + BotNet + ctOS Chaos + Blackout", function()
		ApplyPreset("Caos Total", {
			god = true, unlimitedAmmo = true, infiniteBattery = true,
			noRecoil = true, droneNoCooldown = true, neverWanted = false,
			vehicleGod = true, autoRepair = true
		}, function()
			if Globals and Globals.FREEROAM then
				Globals.FREEROAM.ctOSChaos_Toggle = 1
				Globals.FREEROAM.TriggerAmbushNow = 1
			end
			if RealityBender then
				RealityBender:BlackoutMax()
				if type(RealityBender.StartGangWar) == "function" then RealityBender:StartGangWar() end
			end
			if AIOverlord then AIOverlord:TagAll() end
		end)
	end)

	menu:AddButton("Preset: Piloto / Carrera Pro", "Sin Trafico + Veh God + Auto-Repair", function()
		ApplyPreset("Piloto / Carrera Pro", {
			god = true, neverWanted = true, vehicleGod = true, autoRepair = true
		}, function()
			QuickClearAllSearch()
			if type(ScriptHook.IsWorldSpawnerEnabled) == "function" and type(ScriptHook.ToggleWorldSpawner) == "function" then
				local ok, on = pcall(ScriptHook.IsWorldSpawnerEnabled)
				if ok and on then pcall(ScriptHook.ToggleWorldSpawner) end
			end
			local p = GetValidPlayer()
			if p then
				local okV, v = pcall(GetCurrentVehicleEntityId, p)
				if okV and v and v ~= GetInvalidEntityId() then
					pcall(ScriptHook.RepairVehicle, v)
					pcall(ActivateInvincibility, v)
				end
			end
		end)
	end)

	menu:AddButton("Preset: Cine / Fotografo Pro", "Atardecer Dorado + DoF + Modo Foto", function()
		if type(DedSecApplyPhotoPreset) == "function" then DedSecApplyPhotoPreset("sunset") end
		if type(DedSecIsPhotoModeActive) == "function" and not DedSecIsPhotoModeActive() and type(DedSecTogglePhotoMode) == "function" then
			DedSecTogglePhotoMode()
		end
	end)

	menu:AddButton("Preset: Modo Normal (Limpiar Todo)", "Desactiva cheats y restaura el juego", function()
		ResetPlayerSafe()
	end)

	AddSection(menu, "Busqueda y Facciones")
	menu:AddButton("Limpiar Toda Busqueda (Poli/Seg/Bandas)", "Quita Policia, Umeni, Tezcas, Bratva", QuickClearAllSearch)
	menu:AddButton("Tregua Total (Facciones No Atacan)", "Pone Policia, Seguridad y Bandas en paz", QuickPeaceAllFactions)

	AddSection(menu, "Estados Persistentes")
	local godIdx = menu:AddCheckbox("Modo Dios (Persistente)", "Invencibilidad total permanente", function()
		ToggleState("god", "Modo Dios", function(on)
			local plyId = GetValidPlayer()
			if plyId then Script().StateWatcher:ApplyPlayerGod(plyId, on) end
		end)
	end)

	local ammoIdx = menu:AddCheckbox("Municion Infinita", "Cargador y reserva infinitos", function()
		ToggleState("unlimitedAmmo", "Municion Infinita", function(on)
			if Globals and Globals.FREEROAM then Globals.FREEROAM.Trainer_InfiniteAmmo = on end
			if on then Script().StateWatcher:UnlimitedAmmo() end
		end)
	end)

	local batIdx = menu:AddCheckbox("BotNet (Bateria) Infinita REAL", "Activa Trainer_InfiniteBattery de WD2E", function(_, _, _, _, en)
		if Globals and Globals.FREEROAM then
			Globals.FREEROAM.Trainer_InfiniteBattery = en
			SafeNotify(en and "BotNet Infinita REAL: ON" or "BotNet Infinita REAL: OFF")
		else
			SafeNotify("Requiere WD2 Extended activo")
		end
	end)

	local recoilIdx = menu:AddCheckbox("Sin Retroceso (No Recoil)", "Elimina el retroceso de todas las armas", function(_, _, _, _, en)
		if Globals and Globals.FREEROAM then
			Globals.FREEROAM.Trainer_NoRecoil = en
			SafeNotify(en and "No Recoil: ON" or "No Recoil: OFF")
		else
			SafeNotify("Requiere WD2 Extended activo")
		end
	end)

	local droneCdIdx = menu:AddCheckbox("Dron Sin Cooldown (Instantaneo)", "Sin espera al destruir o recoger dron", function(_, _, _, _, en)
		if Globals and Globals.FREEROAM then
			Globals.FREEROAM.Trainer_DroneCooldown = en
			SafeNotify(en and "Dron Sin Cooldown: ON" or "Dron Sin Cooldown: OFF")
		else
			SafeNotify("Requiere WD2 Extended activo")
		end
	end)

	local noclipIdx = menu:AddCheckbox("Volar (Noclip)", "Atraviesa edificios y vuela libre", function()
		local nextVal = not ScriptHook.HasLocalPlayerNoclip()
		pcall(ScriptHook.SetLocalPlayerNoclip, nextVal)
		SafeNotify(nextVal and "Volar (Noclip): ON" or "Volar (Noclip): OFF", nextVal and "on" or "off")
	end)

	local noPolIdx = menu:AddCheckbox("Nunca Buscado (Poli + Bandas)", "Limpia cualquier busqueda automatico", function()
		ToggleState("neverWanted", "Nunca Buscado", function(on)
			if on then QuickClearAllSearch() end
		end)
	end)

	AddSection(menu, "Utilidades y Riesgo")
	menu:AddButton("Desbloquear BotNet Maxima (Bateria)", "Activa todas las mejoras de bateria", UnlockMaxBotNet)
	menu:AddButton("Guardar Partida Ahora", "Fuerza guardado oficial del juego", function()
		if type(SaveTheGame) == "function" then
			pcall(SaveTheGame)
			SafeNotify("Partida guardada correctamente")
		end
	end)
	menu:AddButton("Resetear Jugador (1 Clic)", "Restaura estados, camara y HUD", ResetPlayerSafe)
	menu:AddButton("Limpiar Entidades Spawneadas (GC)", "Libera coches generados (+FPS)", function() RunEntityGC(0) end)

	AddSection(menu, "Dinero y Seguidores")
	menu:AddButton("+100.000 $ (Dinero)", "Anade $100.000 a tu cartera", function()
		if type(DedSecGiveCash) == "function" then DedSecGiveCash(100000) else pcall(ScriptHook.SetProgression, 0, 100000) end
	end)
	menu:AddButton("+1.000.000 $ (Dinero)", "Anade $1.000.000 a tu cartera", function()
		if type(DedSecGiveCash) == "function" then DedSecGiveCash(1000000) else pcall(ScriptHook.SetProgression, 0, 1000000) end
	end)
	menu:AddButton("+100.000 Seguidores", "Suma 100.000 seguidores", function()
		if type(DedSecGiveFollowers) == "function" then DedSecGiveFollowers(100000) else GiveFollowersClean(100000) end
	end)
	menu:AddButton("+1.000.000 Seguidores", "Suma 1.000.000 seguidores", function()
		if type(DedSecGiveFollowers) == "function" then DedSecGiveFollowers(1000000) else GiveFollowersClean(1000000) end
	end)

	menu:OnUpdate(function()
		menu:SetChecked(godIdx, QuickHasState("god"))
		menu:SetChecked(ammoIdx, QuickHasState("unlimitedAmmo"))
		menu:SetChecked(batIdx, Globals and Globals.FREEROAM and Globals.FREEROAM.Trainer_InfiniteBattery == true or false)
		menu:SetChecked(recoilIdx, Globals and Globals.FREEROAM and Globals.FREEROAM.Trainer_NoRecoil == true or false)
		menu:SetChecked(droneCdIdx, Globals and Globals.FREEROAM and Globals.FREEROAM.Trainer_DroneCooldown == true or false)
		menu:SetChecked(noclipIdx, ScriptHook.HasLocalPlayerNoclip())
		menu:SetChecked(noPolIdx, QuickHasState("neverWanted"))
		menu:SetEntryEnabled(noclipIdx, not ScriptHook.HasLocalPlayerFreeCamera())
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[1] Acciones Rapidas", "Presets, God, limpiar busqueda y dinero", Script():CacheMenu(QuickActionsMenu) })
