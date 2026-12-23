-- menu/utils.lua - Shared UI, State, Preset and Admin helpers (v5.2.0)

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
	SafeNotify(denyMsg or "Admin requerido: usa F1 -> admin <pass>")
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
