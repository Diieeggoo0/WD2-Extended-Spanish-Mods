-- ============================================================================
-- [1] ACCIONES RAPIDAS - DedSec Trainer Pro v5.2.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local function QuickHasState(key)
	return Script().StateWatcher:GetState(key) == true
end

local function QuickClearPolice()
	local sw = Script().StateWatcher
	if sw then sw:ClearPolice() end
	SafeNotify("Policia y busqueda eliminadas")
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

	menu:AddButton("Preset: Stealth Mode", "BotNet + Sin Policia (libre)", function()
		ApplyPreset("Stealth Mode", {
			god = false,
			unlimitedAmmo = false,
			infiniteBattery = true,
			infiniteGrenades = false,
			neverWanted = true,
			autoRepair = false
		}, function()
			local sw = Script().StateWatcher
			if sw then sw:ClearPolice() end
		end)
	end)

	AdminOnlyButton(menu, "Preset: DedSec Mode", "God + Ammo + BotNet + VehGod", function()
		ApplyPreset("DedSec Mode", {
			god = true,
			unlimitedAmmo = true,
			infiniteBattery = true,
			infiniteGrenades = true,
			neverWanted = true,
			vehicleGod = true,
			autoRepair = true
		}, function()
			if type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
			if type(LooterAddGrenades) == "function" then pcall(LooterAddGrenades) end
		end)
	end)

	AdminOnlyButton(menu, "Preset: Chaos Mode", "DedSec + Blackout + TagAll", function()
		ApplyPreset("Chaos Mode", {
			god = true,
			unlimitedAmmo = true,
			infiniteBattery = true,
			infiniteGrenades = true,
			neverWanted = false,
			vehicleGod = true,
			autoRepair = true
		}, function()
			if RealityBender then
				RealityBender:BlackoutMax()
			else
				local ok = false
				if type(StartBlackoutV2) == "function" then ok = pcall(StartBlackoutV2) end
				if not ok and type(StartBlackout) == "function" then pcall(StartBlackout) end
			end
			if AIOverlord then AIOverlord:TagAll() elseif type(TagAllEnemies) == "function" then pcall(TagAllEnemies) end
		end)
	end)

	menu:AddButton("Resetear Jugador (1 Clic)", "Restaura estados, camara y HUD", function()
		ResetPlayerSafe()
	end)

	menu:AddButton("Limpiar Entidades Spawneadas (GC)", "Libera coches generados (+FPS)", function()
		RunEntityGC(0)
	end)

	local godIdx = menu:AddCheckbox("Modo Dios (Persistente)", "Invencibilidad total permanente", function()
		ToggleState("god", "Modo Dios", function(on)
			local plyId = GetLocalPlayerEntityId()
			Script().StateWatcher:ApplyPlayerGod(plyId, on)
		end)
	end)

	local ammoIdx = menu:AddCheckbox("Municion Infinita", "Cargador y reserva infinitos", function()
		ToggleState("unlimitedAmmo", "Municion Infinita", function(on)
			if on then Script().StateWatcher:UnlimitedAmmo() end
		end)
	end)

	local batIdx = menu:AddCheckbox("BotNet (Bateria) Infinita", "Mantiene bateria de hackeo al 100%", function()
		ToggleState("infiniteBattery", "BotNet Infinita", function(on)
			if on and type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
		end)
	end)

	local grenIdx = menu:AddCheckbox("Explosivos / Granadas Infinitas", "Recarga IEDs y descargas", function()
		ToggleState("infiniteGrenades", "Explosivos Infinitos", function(on)
			if on and type(LooterAddGrenades) == "function" then pcall(LooterAddGrenades) end
		end)
	end)

	local noclipIdx = menu:AddCheckbox("Volar (Noclip)", "Atraviesa edificios y vuela libre", function()
		pcall(ScriptHook.SetLocalPlayerNoclip, not ScriptHook.HasLocalPlayerNoclip())
	end)

	local noPolIdx = menu:AddCheckbox("Nunca Buscado (Sin Policia)", "Limpia cualquier busqueda siempre", function()
		ToggleState("neverWanted", "Nunca Buscado", function(on)
			if on then Script().StateWatcher:ClearPolice() end
		end)
	end)

	menu:AddButton("Quitar Policia Ahora", "Elimina persecucion al instante", QuickClearPolice)

	menu:AddButton("Guardar Partida Ahora", "Fuerza guardado oficial del juego", function()
		if type(SaveTheGame) == "function" then
			pcall(SaveTheGame)
			SafeNotify("Partida guardada correctamente")
		else
			SafeNotify("Usa Viaje Rapido para guardar")
		end
	end)

	menu:AddButton("+100.000 $ (Dinero)", "Anade $100.000 a tu cartera", function()
		pcall(ScriptHook.SetProgression, 0, 100000)
		SafeNotify("+$100.000 anadidos")
	end)

	menu:AddButton("+1.000.000 $ (Dinero)", "Anade $1.000.000 a tu cartera", function()
		pcall(ScriptHook.SetProgression, 0, 1000000)
		SafeNotify("+$1.000.000 anadidos")
	end)

	menu:AddButton("+100.000 Seguidores", "Suma 100.000 seguidores", function()
		GiveFollowersClean(100000)
	end)

	menu:AddButton("+1.000.000 Seguidores", "Suma 1.000.000 seguidores", function()
		GiveFollowersClean(1000000)
	end)

	menu:OnUpdate(function()
		menu:SetChecked(godIdx, QuickHasState("god"))
		menu:SetChecked(ammoIdx, QuickHasState("unlimitedAmmo"))
		menu:SetChecked(batIdx, QuickHasState("infiniteBattery"))
		menu:SetChecked(grenIdx, QuickHasState("infiniteGrenades"))
		menu:SetChecked(noclipIdx, ScriptHook.HasLocalPlayerNoclip())
		menu:SetChecked(noPolIdx, QuickHasState("neverWanted"))
		menu:SetEntryEnabled(noclipIdx, not ScriptHook.HasLocalPlayerFreeCamera())
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[1] Acciones Rapidas", "Presets, God, BotNet, policia y guardar", Script():CacheMenu(QuickActionsMenu) })
