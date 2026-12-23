-- menu/utils.lua - Shared UI, State, Preset, Admin, GC and Reset helpers (v5.3.0)

function SafeNotify(msg)
	local text = tostring(msg or "")
	if #text > 42 then
		text = string.sub(text, 1, 39) .. "..."
	end
	pcall(ScriptHook.ShowNotification, text)
end

function AddBackButton(submenu, targetMenu, label)
	submenu:AddButton(label or "<< Atras (Menu Principal)", "Volver atras (teclado 60%)", function()
		local dst = targetMenu or SimpleTrainerMenu
		if dst then dst:Activate() end
	end)
end

function RequireAdmin(callback, denyMsg)
	if IsAdmin() then
		if type(callback) == "function" then
			return callback()
		end
		return true
	end
	SafeNotify(denyMsg or "Admin requerido: F1 -> admin <pass>")
	return false
end

function AdminOnlyButton(menu, title, hint, callback)
	local safeHint = tostring(hint or "Requiere permiso Admin")
	if #safeHint > 42 then
		safeHint = string.sub(safeHint, 1, 39) .. "..."
	end
	return menu:AddButton("[ADMIN] " .. title, safeHint, function(...)
		local args = { ... }
		RequireAdmin(function()
			if type(callback) == "function" then
				callback(unpack(args))
			end
		end)
	end)
end

function ToggleState(key, label, onApply)
	local sw = Script().StateWatcher
	if not sw then return false end
	local nextVal = sw:ToggleStateKey(key)
	if type(onApply) == "function" then
		pcall(onApply, nextVal)
	end
	SafeNotify(string.format("%s: %s", label, nextVal and "ON" or "OFF"))
	return nextVal
end

function ApplyPreset(presetName, stateMap, extraAction)
	local sw = Script().StateWatcher
	if not sw then return end
	if type(stateMap) == "table" then
		for k, v in pairs(stateMap) do
			if k == "vehicleGod" then
				Script().VehicleGod = (v == true)
				sw.Dirty["vehicleGod"] = true
			else
				sw:SetState(k, v)
			end
		end
	end
	if type(extraAction) == "function" then
		pcall(extraAction)
	end
	SafeNotify("Preset activo: " .. tostring(presetName))
end

function RunEntityGC(maxKeep)
	local sw = Script().StateWatcher
	if not sw then return 0 end
	local removed = sw:CollectEntities(maxKeep or 0)
	SafeNotify(string.format("GC: %d entidades limpiadas", removed))
	return removed
end

function ResetPlayerSafe()
	local okPly, plyId = pcall(GetLocalPlayerEntityId)
	if not okPly or not plyId or plyId == GetInvalidEntityId() then
		SafeNotify("Jugador no disponible")
		return false
	end

	local sw = Script().StateWatcher
	if sw then
		sw:SetState("god", false)
		sw:SetState("unlimitedAmmo", false)
		sw:SetState("infiniteBattery", false)
		sw:SetState("infiniteGrenades", false)
		sw:SetState("neverWanted", false)
		sw:SetState("autoRepair", false)
		sw:ApplyPlayerGod(plyId, false)
		sw:ClearPolice(plyId)
	end

	Script().VehicleGod = false
	local okVeh, veh = pcall(GetCurrentVehicleEntityId, plyId)
	if okVeh and veh and veh ~= GetInvalidEntityId() then
		pcall(RemoveInvincibility, veh)
	end

	if ScriptHook.HasLocalPlayerNoclip and ScriptHook.HasLocalPlayerNoclip() then
		pcall(ScriptHook.SetLocalPlayerNoclip, false)
	end
	if ScriptHook.HasLocalPlayerFreeCamera and ScriptHook.HasLocalPlayerFreeCamera() then
		pcall(ScriptHook.SetLocalPlayerFreeCamera, false)
	end

	if type(SetTimeScale) == "function" then pcall(SetTimeScale, 1.0) end
	if type(SendShowOrHideAllUIEvent) == "function" then pcall(SendShowOrHideAllUIEvent, 1) end
	if type(SetMinimapVisibility) == "function" then pcall(SetMinimapVisibility, 1) end
	if type(FelonySystemEnable) == "function" then pcall(FelonySystemEnable, true) end
	if type(FixPlayerCamera) == "function" then pcall(FixPlayerCamera) end

	SafeNotify("Jugador restaurado a estado normal")
	return true
end
