-- Acciones Rapidas (DedSec Trainer v4.0)
local function QuickHasGod()
	return Script().StateWatcher:GetState("god") == true
end

local function QuickSetGod(on)
	local playerid = GetLocalPlayerEntityId()
	if playerid == GetInvalidEntityId() then return end
	Script().StateWatcher:SetState("god", on)
	if on then
		ActivateInvincibility(playerid)
		SetPawnImmuneToDeath(playerid, 1)
		ScriptHook.ShowNotification("Modo Dios: ACTIVADO")
	else
		RemoveInvincibility(playerid)
		SetPawnImmuneToDeath(playerid, 0)
		ScriptHook.ShowNotification("Modo Dios: DESACTIVADO")
	end
end

local function QuickHasUnlAmmo()
	return Script().StateWatcher:GetState("unlimitedAmmo") == true
end

local function QuickSetUnlAmmo(on)
	Script().StateWatcher:SetState("unlimitedAmmo", on)
	Script().StateWatcher:UnlimitedAmmo()
	ScriptHook.ShowNotification(on and "Municion Infinita: ACTIVADA" or "Municion Infinita: DESACTIVADA")
end

local function QuickClearPolice()
	local plyId = GetLocalPlayerEntityId()
	if plyId == GetInvalidEntityId() then return end
	local policeId = (Fractions and Fractions["Police"]) or 0
	FelonyEndChaseOrSearch(plyId, policeId, 1)
	ScriptHook.ClearHeatLevel(policeId)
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
	menu:SetTitle("ACCIONES RAPIDAS")
	AddBackButton(menu)

	local godIdx = menu:AddCheckbox("Modo Dios", "Invencibilidad total", function()
		QuickSetGod(not QuickHasGod())
	end)

	local ammoIdx = menu:AddCheckbox("Municion Infinita", "Sin recargar nunca", function()
		QuickSetUnlAmmo(not QuickHasUnlAmmo())
	end)

	local noclipIdx = menu:AddCheckbox("Volar (Noclip)", "Atraviesa edificios y llega rapido a cualquier mision", function()
		ScriptHook.SetLocalPlayerNoclip(not ScriptHook.HasLocalPlayerNoclip())
	end)

	menu:AddButton("Quitar Policia al Instante", "Elimina cualquier persecucion o busqueda policial", QuickClearPolice)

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
		menu:SetChecked(godIdx, QuickHasGod())
		menu:SetChecked(ammoIdx, QuickHasUnlAmmo())
		menu:SetChecked(noclipIdx, ScriptHook.HasLocalPlayerNoclip())
		menu:SetEntryEnabled(noclipIdx, not ScriptHook.HasLocalPlayerFreeCamera())
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "Acciones Rapidas", "Modo Dios, volar, policia y dinero", Script():CacheMenu(QuickActionsMenu) })