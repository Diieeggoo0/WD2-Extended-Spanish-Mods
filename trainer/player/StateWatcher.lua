-- StateWatcher v7.1.0 - Throttled persistent states, auto-profile & LastVehicle
local StateWatcher = {
	EventIDs = {},
	State = {},
	Dirty = {},
	PlayerId = nil,
	VehicleId = nil,
	LastVehicleId = nil,
	LastUpdateTime = 0,
	ThrottleSeconds = 0.25,
	FallbackTicks = 0,
	MaxSpawnedEntities = 25,
	AutoProfileApplied = false
}

Script().StateWatcher = StateWatcher
StateWatcher._type = StateWatcher

local function SafeGetTime()
	if type(GetGameTime) == "function" then
		local ok, t = pcall(GetGameTime)
		if ok and type(t) == "number" then return t end
	end
	return nil
end

function StateWatcher:Init()
	self.LastUpdateTime = SafeGetTime() or 0
end

function StateWatcher:Shutdown()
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
	for k, v in pairs(self.State) do copy[k] = v end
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

-- Limpia TODA busqueda: Policia (Felony) + Seguridad (AFI/Umeni) + Tezcas + Bandas (Squads)
function StateWatcher:ClearAllSearch(plyId)
	local target = plyId or self.PlayerId
	if not target or target == GetInvalidEntityId() then return end
	local policeId = (Fractions and Fractions["Police"]) or 0
	pcall(FelonyEndChaseOrSearch, target, policeId, 1)
	if type(FelonyEndScan) == "function" then pcall(FelonyEndScan) end
	pcall(ScriptHook.ClearHeatLevel, policeId)
	if type(FelonyForceVanishAll) == "function" then pcall(FelonyForceVanishAll) end
	if type(SquadForceVanishAll) == "function" then pcall(SquadForceVanishAll) end
end

-- Alias de compatibilidad
function StateWatcher:ClearPolice(plyId)
	self:ClearAllSearch(plyId)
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
	if EntityManager and type(EntityManager.GarbageCollect) == "function" then
		return EntityManager:GarbageCollect(maxKeep)
	end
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
	local ver = (DedSecTheme and DedSecTheme.version) or "v6.9"
	local g = (self.State["god"] == true) and 1 or 0
	local a = (self.State["unlimitedAmmo"] == true) and 1 or 0
	local b = (Globals and Globals.FREEROAM and Globals.FREEROAM.Trainer_InfiniteBattery == true) and 1 or 0
	local nr = (Globals and Globals.FREEROAM and Globals.FREEROAM.Trainer_NoRecoil == true) and 1 or 0
	local w = (self.State["neverWanted"] == true) and 0 or 1
	local v = (Script().VehicleGod == true) and 1 or 0
	return string.format("DedSec %s | G:%d A:%d B:%d NR:%d W:%d V:%d", ver, g, a, b, nr, w, v)
end

function StateWatcher:OnUpdate()
	local okPly, curPlyId = pcall(GetLocalPlayerEntityId)
	if not okPly or not curPlyId or curPlyId == GetInvalidEntityId() then return end

	if not self.AutoProfileApplied then
		self.AutoProfileApplied = true
		local autoSlot = (Storage and Storage.Data and tonumber(Storage.Data.AutoLoadProfile)) or 0
		if autoSlot >= 1 and autoSlot <= 3 and type(DedSecLoadProfileSlot) == "function" then
			pcall(DedSecLoadProfileSlot, autoSlot)
		end
	end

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

	if self.State["neverWanted"] == true then
		self:ClearAllSearch(curPlyId)
	end

	local okVeh, curVeh = pcall(GetCurrentVehicleEntityId, curPlyId)
	if okVeh and curVeh and curVeh ~= GetInvalidEntityId() then
		local vehChanged = (curVeh ~= self.VehicleId)
		self.VehicleId = curVeh
		self.LastVehicleId = curVeh

		if Script().VehicleGod == true and (vehChanged or self.Dirty["vehicleGod"]) then
			pcall(ActivateInvincibility, curVeh)
		elseif self.Dirty["vehicleGod"] and Script().VehicleGod ~= true then
			pcall(RemoveInvincibility, curVeh)
		end

		if self.State["autoRepair"] == true then
			local okHp, hp = pcall(GetVehicleHealthPercentage, curVeh)
			if not okHp or type(hp) ~= "number" or hp < 0.99 then
				pcall(ScriptHook.RepairVehicle, curVeh)
			end
		end
	else
		self.VehicleId = nil
	end

	self:CollectEntities(self.MaxSpawnedEntities)
	self.Dirty = {}
end

function StateWatcher:OnDie()
end

-- Compatibilidad global (sin bloqueos artificiales en modo Solitario)
function IsAdmin() return true end
function SetAdmin() end
function TryAdminLogin() return true end

function BuildStatusString()
	local sw = Script().StateWatcher
	return sw and sw:BuildStatusString() or "DedSec v7.1"
end

function DedSecTeleportToLastVehicle()
	local sw = Script().StateWatcher
	local veh = sw and sw.LastVehicleId
	if not veh or veh == GetInvalidEntityId() then
		SafeNotify("Sube primero a un vehiculo")
		return false
	end
	if type(DoesEntityExist) == "function" then
		local ok, ex = pcall(DoesEntityExist, veh)
		if ok and ex == 0 then
			sw.LastVehicleId = nil
			SafeNotify("Tu ultimo vehiculo ya no existe")
			return false
		end
	end
	local okX, x = pcall(GetEntityPosition, veh, 0)
	local okY, y = pcall(GetEntityPosition, veh, 1)
	local okZ, z = pcall(GetEntityPosition, veh, 2)
	if okX and okY and okZ and x and y and z then
		pcall(ScriptHook.Teleport, x, y, z + 1.5)
		pcall(SetVehicleLockState, veh, 1)
		pcall(ScriptHook.PutPlayerInVehicleDelayed, veh, 150)
		SafeNotify("Teletransportado a tu ultimo vehiculo")
		return true
	end
	SafeNotify("No se pudo localizar tu vehiculo")
	return false
end
