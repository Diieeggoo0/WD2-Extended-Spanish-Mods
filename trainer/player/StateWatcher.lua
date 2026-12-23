-- ============================================================================
-- StateWatcher v5.0 - Estados persistentes (God, Ammo, BotNet, VehGod, AutoRep)
-- ============================================================================
local StateWatcher = {
	EventIDs = {},
	State = {},
	LastVehId = nil,
	TickCounter = 0
}
Script().StateWatcher = StateWatcher
StateWatcher._type = StateWatcher

function StateWatcher:Init()
end

function StateWatcher:Shutdown()
end

function StateWatcher:OnUpdate()
	local curPlyId = GetLocalPlayerEntityId()
	if curPlyId == GetInvalidEntityId() then return end

	local respawned = (curPlyId ~= self.PlayerId)
	self.PlayerId = curPlyId
	self.TickCounter = self.TickCounter + 1

	-- Reaplicar Modo Dios si el jugador reaparece o recarga
	if self:GetState("god") and (respawned or (self.TickCounter % 60 == 0)) then
		pcall(ActivateInvincibility, curPlyId)
		pcall(SetPawnImmuneToDeath, curPlyId, 1)
	end

	-- Municion Infinita
	if self:GetState("unlimitedAmmo") then
		self:UnlimitedAmmo()
	end

	-- BotNet (Bateria) y Granadas Infinitas (cada ~30 frames para 0 impacto FPS)
	if self.TickCounter % 30 == 0 then
		if self:GetState("infiniteBattery") and type(LooterAddBattery) == "function" then
			pcall(LooterAddBattery)
		end
		if self:GetState("infiniteGrenades") and type(LooterAddGrenades) == "function" then
			pcall(LooterAddGrenades)
		end
		if self:GetState("neverWanted") then
			local policeId = (Fractions and Fractions["Police"]) or 0
			pcall(FelonyEndChaseOrSearch, curPlyId, policeId, 1)
			pcall(ScriptHook.ClearHeatLevel, policeId)
		end
	end

	-- Vehiculo Indestructible y Auto-Reparacion persistentes
	local curVeh = GetCurrentVehicleEntityId(curPlyId)
	if curVeh ~= GetInvalidEntityId() then
		if Script().VehicleGod and (curVeh ~= self.LastVehId or self.TickCounter % 60 == 0) then
			pcall(ActivateInvincibility, curVeh)
		end
		if self:GetState("autoRepair") and (self.TickCounter % 45 == 0) then
			if type(GetVehicleHealthPercentage) == "function" then
				local ok, hp = pcall(GetVehicleHealthPercentage, curVeh)
				if ok and type(hp) == "number" and hp < 0.99 then
					pcall(ScriptHook.RepairVehicle, curVeh)
				end
			else
				pcall(ScriptHook.RepairVehicle, curVeh)
			end
		end
	end
	self.LastVehId = curVeh
end

function StateWatcher:OnDie()
end

function StateWatcher:SetState(key, val)
	self.State[key] = val
end

function StateWatcher:GetState(key)
	return self.State[key]
end

function StateWatcher:UnlimitedAmmo()
	local plyId = GetLocalPlayerEntityId()
	if plyId == GetInvalidEntityId() then return end
	for i = 0, 5, 1 do
		ModifyBulletsInClip(plyId, i, 999, 9999)
	end
end
