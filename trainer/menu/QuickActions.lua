-- ============================================================================
-- [1] ACCIONES RAPIDAS - DedSec Trainer Pro v5.0
-- ============================================================================
local function QuickHasState(key)
	return Script().StateWatcher:GetState(key) == true
end

local function QuickSetGod(on)
	local playerid = GetLocalPlayerEntityId()
	if playerid == GetInvalidEntityId() then return end
	Script().StateWatcher:SetState("god", on)
	if on then
		ActivateInvincibility(playerid)
		SetPawnImmuneToDeath(playerid, 1)
		ScriptHook.ShowNotification("Modo Dios: ACTIVADO (persistente)")
	else
		RemoveInvincibility(playerid)
		SetPawnImmuneToDeath(playerid, 0)
		ScriptHook.ShowNotification("Modo Dios: DESACTIVADO")
	end
end

local function QuickClearPolice()
	local plyId = GetLocalPlayerEntityId()
	if plyId == GetInvalidEntityId() then return end
	local policeId = (Fractions and Fractions["Police"]) or 0
	pcall(FelonyEndChaseOrSearch, plyId, policeId, 1)
	pcall(ScriptHook.ClearHeatLevel, policeId)
	ScriptHook.ShowNotification("Policia y nivel de busqueda eliminados")
end

local function GiveFollowersClean(amount)
	ScriptHook.SetProgression(3, amount)
	local total = (type(GetFollowers) == "function") and GetFollowers() or nil
	if total then
		ScriptHook.ShowNotification(string.format("+%d seguidores | Total: %d", amount, total))
	else
		ScriptHook.ShowNotification(string.format("+%d seguidores anadidos", amount))
	end
end

local function QuickActionsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[1] ACCIONES RAPIDAS")
	AddBackButton(menu)

	local godIdx = menu:AddCheckbox("Modo Dios (Persistente)", "Invencibilidad total permanente", function()
		QuickSetGod(not QuickHasState("god"))
	end)

	local ammoIdx = menu:AddCheckbox("Municion Infinita", "Cargador y reserva infinitos", function()
		local nextVal = not QuickHasState("unlimitedAmmo")
		Script().StateWatcher:SetState("unlimitedAmmo", nextVal)
		if nextVal then Script().StateWatcher:UnlimitedAmmo() end
		ScriptHook.ShowNotification(nextVal and "Municion Infinita: ON" or "Municion Infinita: OFF")
	end)

	local batIdx = menu:AddCheckbox("BotNet (Bateria) Infinita", "Mantiene tu bateria de hackeo al 100%", function()
		local nextVal = not QuickHasState("infiniteBattery")
		Script().StateWatcher:SetState("infiniteBattery", nextVal)
		if nextVal and type(LooterAddBattery) == "function" then pcall(LooterAddBattery) end
		ScriptHook.ShowNotification(nextVal and "BotNet Infinita: ON" or "BotNet Infinita: OFF")
	end)

	local grenIdx = menu:AddCheckbox("Explosivos / Granadas Infinitas", "Recarga IEDs y descargas automaticamente", function()
		local nextVal = not QuickHasState("infiniteGrenades")
		Script().StateWatcher:SetState("infiniteGrenades", nextVal)
		if nextVal and type(LooterAddGrenades) == "function" then pcall(LooterAddGrenades) end
		ScriptHook.ShowNotification(nextVal and "Explosivos Infinitos: ON" or "Explosivos Infinitos: OFF")
	end)

	local noclipIdx = menu:AddCheckbox("Volar (Noclip)", "Atraviesa edificios y vuela libre", function()
		ScriptHook.SetLocalPlayerNoclip(not ScriptHook.HasLocalPlayerNoclip())
	end)

	local noPolIdx = menu:AddCheckbox("Nunca Buscado (Sin Policia)", "Limpia cualquier busqueda automaticamente", function()
		local nextVal = not QuickHasState("neverWanted")
		Script().StateWatcher:SetState("neverWanted", nextVal)
		if nextVal then QuickClearPolice() end
		ScriptHook.ShowNotification(nextVal and "Nunca Buscado: ON" or "Nunca Buscado: OFF")
	end)

	menu:AddButton("Quitar Policia Ahora", "Elimina persecucion al instante", QuickClearPolice)

	menu:AddButton("Guardar Partida Ahora", "Fuerza el guardado oficial del juego", function()
		if type(SaveTheGame) == "function" then
			pcall(SaveTheGame)
			ScriptHook.ShowNotification("Partida guardada correctamente")
		else
			ScriptHook.ShowNotification("Usa Viaje Rapido para guardar")
		end
	end)

	menu:AddButton("+100.000 $ (Dinero)", "Anade $100.000 a tu cartera", function()
		ScriptHook.SetProgression(0, 100000)
		ScriptHook.ShowNotification("+$100.000 anadidos")
	end)

	menu:AddButton("+1.000.000 $ (Dinero)", "Anade $1.000.000 a tu cartera", function()
		ScriptHook.SetProgression(0, 1000000)
		ScriptHook.ShowNotification("+$1.000.000 anadidos")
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

table.insert(SimpleTrainerMenuItems, { "[1] Acciones Rapidas", "God, BotNet, volar, policia y guardar", Script():CacheMenu(QuickActionsMenu) })
