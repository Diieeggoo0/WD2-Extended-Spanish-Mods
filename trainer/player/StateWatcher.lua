-- StateWatcher v5.3.0 - Throttled persistent states, Admin session & Entity GC
local StateWatcher = {
	EventIDs = {},
	State = {},
	Dirty = {},
	PlayerId = nil,
	VehicleId = nil,
	LastUpdateTime = 0,
	ThrottleSeconds = 0.25,
	FallbackTicks = 0,
	AdminPassword = "dedsec",
	IsAdminSession = false,
	MaxSpawnedEntities = 12
}

Script().StateWatcher = StateWatcher
StateWatcher._type = StateWatcher

local function SafeGetTime()
	if type(GetGameTime) == "function" then
		local ok, t = pcall(GetGameTime)
		if ok and type(t) == "number" then
			return t
		end
	end
	return nil
end

function StateWatcher:Init()
	self.LastUpdateTime = SafeGetTime() or 0
end

function StateWatcher:Shutdown()
end

function StateWatcher:IsAdmin()
	return self.IsAdminSession == true
end

function StateWatcher:SetAdmin(enabled)
	self.IsAdminSession = (enabled == true)
end

function StateWatcher:TryAdminLogin(password)
	if type(password) == "string" and password == self.AdminPassword then
		self.IsAdminSession = true
		return true
	end
	return false
end

function StateWatcher:SetState(key, val)
	if self.State[key] ~= val then
		self.State[key] = val
		self.Dirty[key] = true
	end
end

function StateWatcher:GetState(key)
	return self.State[key]
end

function StateWatcher:GetAllStates()
	local copy = {}
	for k, v in pairs(self.State) do
		copy[k] = v
	end
	return copy
end

function StateWatcher:ToggleStateKey(key)
	local nextVal = not (self.State[key] == true)
	self:SetState(key, nextVal)
	return nextVal
end

function StateWatcher:UnlimitedAmmo(plyId)
	local target = plyId or self.PlayerId
	if not target or target == GetInvalidEntityId() then return end
	for i = 0, 5, 1 do
		pcall(ModifyBulletsInClip, target, i, 999, 9999)
	end
end

function StateWatcher:ClearPolice(plyId)
	local target = plyId or self.PlayerId
	if not target or target == GetInvalidEntityId() then return end
	local policeId = (Fractions and Fractions["Police"]) or 0
	pcall(FelonyEndChaseOrSearch, target, policeId, 1)
	pcall(ScriptHook.ClearHeatLevel, policeId)
end

function StateWatcher:ApplyPlayerGod(plyId, enabled)
	if not plyId or plyId == GetInvalidEntityId() then return end
	if enabled then
		pcall(ActivateInvincibility, plyId)
		pcall(SetPawnImmuneToDeath, plyId, 1)
	else
		pcall(RemoveInvincibility, plyId)
		pcall(SetPawnImmuneToDeath, plyId, 0)
	end
end

function StateWatcher:CollectEntities(maxKeep)
	local ents = Script().Entities
	if type(ents) ~= "table" then return 0 end
	local limit = tonumber(maxKeep)
	if limit == nil or limit < 0 then limit = 0 end
	local removed = 0
	while #ents > limit do
		local oldest = table.remove(ents, 1)
		if oldest and oldest ~= GetInvalidEntityId() then
			pcall(RemoveEntity, oldest)
			removed = removed + 1
		end
	end
	return removed
end

function StateWatcher:BuildStatusString()
	local g = (self.State["god"] == true) and 1 or 0
	local a = (self.State["unlimitedAmmo"] == true) and 1 or 0
	local b = (self.State["infiniteBattery"] == true) and 1 or 0
	local w = (self.State["neverWanted"] == true) and 0 or 1
	local v = (Script().VehicleGod == true) and 1 or 0
	local adm = self:IsAdmin() and 1 or 0
	return string.format("DedSec v5.3.0 | G:%d A:%d B:%d W:%d V:%d Admin:%d", g, a, b, w, v, adm)
end

function StateWatcher:OnUpdate()
	local okPly, curPlyId = pcall(GetLocalPlayerEntityId)
	if not okPly or not curPlyId or curPlyId == GetInvalidEntityId() then return end

	local respawned = (self.PlayerId ~= nil and curPlyId ~= self.PlayerId)
	self.PlayerId = curPlyId

	if self.State["unlimitedAmmo"] == true then
		self:UnlimitedAmmo(curPlyId)
	end

	local now = SafeGetTime()
	local shouldRun = respawned or next(self.Dirty) ~= nil
	if not shouldRun then
		if now then
			if (now - self.LastUpdateTime) >= self.ThrottleSeconds or now < self.LastUpdateTime then
				self.LastUpdateTime = now
				shouldRun = true
			end
		else
			self.FallbackTicks = self.FallbackTicks + 1
			if self.FallbackTicks >= 15 then
				self.FallbackTicks = 0
				shouldRun = true
			end
		end
	elseif now then
		self.LastUpdateTime = now
	end

	if not shouldRun then return end

	if self.Dirty["god"] or respawned or self.State["god"] == true then
		if self.State["god"] == true then
			self:ApplyPlayerGod(curPlyId, true)
		elseif self.Dirty["god"] then
			self:ApplyPlayerGod(curPlyId, false)
		end
		self.Dirty["god"] = nil
	end

	if self.State["infiniteBattery"] == true and type(LooterAddBattery) == "function" then
		pcall(LooterAddBattery)
	end

	if self.State["infiniteGrenades"] == true and type(LooterAddGrenades) == "function" then
		pcall(LooterAddGrenades)
	end

	if self.State["neverWanted"] == true then
		self:ClearPolice(curPlyId)
	end

	local okVeh, curVeh = pcall(GetCurrentVehicleEntityId, curPlyId)
	if okVeh and curVeh and curVeh ~= GetInvalidEntityId() then
		local vehChanged = (curVeh ~= self.VehicleId)
		self.VehicleId = curVeh

		if Script().VehicleGod == true and (vehChanged or self.Dirty["vehicleGod"]) then
			pcall(ActivateInvincibility, curVeh)
		elseif self.Dirty["vehicleGod"] and Script().VehicleGod ~= true then
			pcall(RemoveInvincibility, curVeh)
		end

		if self.State["autoRepair"] == true then
			if type(GetVehicleHealthPercentage) == "function" then
				local okHp, hp = pcall(GetVehicleHealthPercentage, curVeh)
				if okHp and type(hp) == "number" and hp < 0.99 then
					pcall(ScriptHook.RepairVehicle, curVeh)
				end
			else
				pcall(ScriptHook.RepairVehicle, curVeh)
			end
		end
	else
		self.VehicleId = nil
	end

	if type(Script().Entities) == "table" and #Script().Entities > self.MaxSpawnedEntities then
		self:CollectEntities(self.MaxSpawnedEntities)
	end

	self.Dirty = {}
end

function StateWatcher:OnDie()
end

function IsAdmin()
	local sw = Script().StateWatcher
	return sw ~= nil and sw:IsAdmin()
end

function SetAdmin(enabled)
	local sw = Script().StateWatcher
	if sw then sw:SetAdmin(enabled) end
end

function TryAdminLogin(password)
	local sw = Script().StateWatcher
	if not sw then return false end
	return sw:TryAdminLogin(password)
end

function BuildStatusString()
	local sw = Script().StateWatcher
	if sw then return sw:BuildStatusString() end
	return "DedSec v5.3.0"
end
