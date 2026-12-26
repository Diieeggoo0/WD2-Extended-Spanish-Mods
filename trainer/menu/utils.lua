-- menu/utils.lua - Shared UI, State, Preset, GC and Reset helpers (v6.9.0)

function SafeNotify(msg, kind)
	local text = tostring(msg or "")
	if type(DedSecNotify) == "function" then
		pcall(DedSecNotify, text, kind)
		return
	end
	if #text > 42 then
		text = string.sub(text, 1, 39) .. "..."
	end
	pcall(ScriptHook.ShowNotification, text)
end

function AddSection(submenu, title)
	if submenu and type(submenu.AddSeparator) == "function" then
		submenu:AddSeparator(title)
	end
end

function AddBackButton(submenu, targetMenu, label)
	submenu:AddButton(label or "<< Atras (Menu Principal)", "Volver atras (teclado 60%)", function()
		local dst = targetMenu or SimpleTrainerMenu
		if dst then dst:Activate() end
	end)
end

function GetValidPlayer()
	local ok, plyId = pcall(GetLocalPlayerEntityId)
	if not ok or not plyId or plyId == GetInvalidEntityId() then
		return nil
	end
	return plyId
end

function ToggleState(key, label, onApply)
	local sw = Script().StateWatcher
	if not sw then return false end
	local nextVal = sw:ToggleStateKey(key)
	if type(onApply) == "function" then pcall(onApply, nextVal) end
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
			elseif k == "infiniteBattery" then
				if Globals and Globals.FREEROAM then Globals.FREEROAM.Trainer_InfiniteBattery = (v == true) end
			elseif k == "noRecoil" then
				if Globals and Globals.FREEROAM then Globals.FREEROAM.Trainer_NoRecoil = (v == true) end
			elseif k == "droneNoCooldown" then
				if Globals and Globals.FREEROAM then Globals.FREEROAM.Trainer_DroneCooldown = (v == true) end
			else
				sw:SetState(k, v)
				if k == "unlimitedAmmo" and Globals and Globals.FREEROAM then
					Globals.FREEROAM.Trainer_InfiniteAmmo = (v == true)
				end
			end
		end
	end
	if type(extraAction) == "function" then pcall(extraAction) end
	SafeNotify("Preset activo: " .. tostring(presetName))
end

function RunEntityGC(maxKeep)
	local sw = Script().StateWatcher
	if not sw then return 0 end
	local removed = sw:CollectEntities(maxKeep or 0)
	SafeNotify(string.format("GC: %d entidades eliminadas", removed))
	return removed
end

function ResetPlayerSafe()
	local plyId = GetValidPlayer()
	if not plyId then
		SafeNotify("Jugador no disponible")
		return false
	end

	local sw = Script().StateWatcher
	if sw then
		sw:SetState("god", false)
		sw:SetState("unlimitedAmmo", false)
		sw:SetState("neverWanted", false)
		sw:SetState("autoRepair", false)
		sw:ApplyPlayerGod(plyId, false)
		sw:ClearAllSearch(plyId)
	end

	Script().VehicleGod = false
	local okVeh, veh = pcall(GetCurrentVehicleEntityId, plyId)
	if okVeh and veh and veh ~= GetInvalidEntityId() then
		pcall(RemoveInvincibility, veh)
	end

	if Globals and Globals.FREEROAM then
		Globals.FREEROAM.Trainer_InfiniteBattery = false
		Globals.FREEROAM.Trainer_NoRecoil = false
		Globals.FREEROAM.Trainer_DroneCooldown = false
		Globals.FREEROAM.Trainer_InfiniteAmmo = false
	end

	if ScriptHook.HasLocalPlayerNoclip and ScriptHook.HasLocalPlayerNoclip() then
		pcall(ScriptHook.SetLocalPlayerNoclip, false)
	end
	if ScriptHook.HasLocalPlayerFreeCamera and ScriptHook.HasLocalPlayerFreeCamera() then
		pcall(ScriptHook.SetLocalPlayerFreeCamera, false)
	end
	if type(DedSecResetPhotoModeState) == "function" then
		pcall(DedSecResetPhotoModeState)
	end

	if type(ScriptHook.IsWorldSpawnerEnabled) == "function" and type(ScriptHook.ToggleWorldSpawner) == "function" then
		local okSp, spOn = pcall(ScriptHook.IsWorldSpawnerEnabled)
		if okSp and not spOn then pcall(ScriptHook.ToggleWorldSpawner) end
	end

	pcall(SetTimeScale, 1.0)
	pcall(SendShowOrHideAllUIEvent, 1)
	pcall(SetMinimapVisibility, 1)
	pcall(FelonySystemEnable, true)
	pcall(StopGlobalPowerGlitch)
	pcall(StopCameraShake)
	pcall(StopAfterRain)
	if type(PopEnvironmentWeatherOverride) == "function" then pcall(PopEnvironmentWeatherOverride) end
	if type(EnableCameraDoF) == "function" then pcall(EnableCameraDoF, 0) end
	if type(EnableMotionBlur) == "function" then pcall(EnableMotionBlur, 1) end
	pcall(SetSandstormIntensity, 0.0)
	pcall(FixPlayerCamera)

	if sw then
		sw.LastWD2EPerksMode = nil
		sw:SaveSessionIfChanged(true)
	end

	SafeNotify("Jugador y mundo restaurados")
	return true
end
