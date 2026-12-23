-- entity/EntityManager.lua - Aggressive Entity Spawner, Tracker & GC (v5.5.0 EXP)
EntityManager = {
	List = {},
	MaxEntities = 25
}

local function IsValidEnt(ent)
	if not ent or ent == GetInvalidEntityId() then return false end
	if type(DoesEntityExist) == "function" then
		local ok, ex = pcall(DoesEntityExist, ent)
		if ok and ex == 0 then return false end
	end
	if type(IsEntityValid) == "function" then
		local ok, valid = pcall(IsEntityValid, ent)
		if ok and valid == 0 then return false end
	end
	return true
end

function EntityManager:PruneDead()
	for i = #self.List, 1, -1 do
		if not IsValidEnt(self.List[i].id) then
			table.remove(self.List, i)
		end
	end
end

function EntityManager:GarbageCollect(maxKeep)
	self:PruneDead()
	local limit = tonumber(maxKeep)
	if limit == nil or limit < 0 then limit = self.MaxEntities end
	local removed = 0
	while #self.List > limit do
		local entry = table.remove(self.List, 1)
		if entry and entry.id and entry.id ~= GetInvalidEntityId() then
			pcall(RemoveEntity, entry.id)
			removed = removed + 1
		end
	end
	local legacy = Script().Entities
	if type(legacy) == "table" then
		while #legacy > limit do
			local id = table.remove(legacy, 1)
			if id and id ~= GetInvalidEntityId() then
				pcall(RemoveEntity, id)
				removed = removed + 1
			end
		end
	end
	return removed
end

function EntityManager:Track(entId, label)
	if not entId or entId == GetInvalidEntityId() then return end
	table.insert(self.List, { id = entId, label = tostring(label or "Entity") })
	if #self.List > self.MaxEntities then
		self:GarbageCollect(self.MaxEntities)
	end
end

function EntityManager:GetSpawnCoords(mode)
	local plyId = GetValidPlayer()
	if not plyId then return nil end

	if mode == "reticle" then
		local ok, pos = pcall(GetReticleHitLocation)
		if ok and pos and not (pos[1] == 0 and pos[2] == 0 and pos[3] == 0) then
			return pos[1], pos[2], pos[3] + 0.5
		end
	end

	local _, x = pcall(GetEntityPosition, plyId, 0)
	local _, y = pcall(GetEntityPosition, plyId, 1)
	local _, z = pcall(GetEntityPosition, plyId, 2)
	if mode == "front" then
		local _, yaw = pcall(GetEntityAngle, plyId, 2)
		local rad = math.rad(yaw or 0)
		return (x or 0) + math.cos(rad) * 5.0, (y or 0) + math.sin(rad) * 5.0, (z or 0) + 0.5
	end
	return (x or 0), (y or 0), (z or 0) + 0.8
end

function EntityManager:SpawnByHash(hashStr, mode, label)
	local x, y, z = self:GetSpawnCoords(mode or "front")
	if not x then
		SafeNotify("Jugador no disponible")
		return nil
	end
	local ok, ent = pcall(ScriptHook.SpawnEntityFromArchetypeHash, tostring(hashStr), x, y, z, 0, 0, 0)
	if not ok or not ent or ent == GetInvalidEntityId() then
		ok, ent = pcall(SpawnEntityFromArchetype, tostring(hashStr), x, y, z, 0, 0, 0)
	end
	if not ok or not ent or ent == GetInvalidEntityId() then
		SafeNotify("Error al spawnear hash")
		return nil
	end
	self:Track(ent, label or hashStr)
	SafeNotify("Spawneado: " .. tostring(label or hashStr))
	return ent
end

function EntityManager:RemoveByIndex(idx)
	local entry = self.List[idx]
	if not entry then return false end
	pcall(RemoveEntity, entry.id)
	table.remove(self.List, idx)
	SafeNotify("Entidad eliminada")
	return true
end

function EntityManager:ClearAll()
	local n = self:GarbageCollect(0)
	SafeNotify(string.format("Limpiadas %d entidades", n))
	return n
end

function EntityManager:TeleportToEntity(entId)
	if not IsValidEnt(entId) then
		SafeNotify("Entidad ya no existe")
		return
	end
	local _, x = pcall(GetEntityPosition, entId, 0)
	local _, y = pcall(GetEntityPosition, entId, 1)
	local _, z = pcall(GetEntityPosition, entId, 2)
	if x and y and z then
		pcall(ScriptHook.Teleport, x, y, z + 1.5)
		SafeNotify("TP a entidad OK")
	end
end

function EntityManager:MakeFollowPlayer(entId)
	local plyId = GetValidPlayer()
	if not plyId or not IsValidEnt(entId) then
		SafeNotify("Entidad no valida")
		return
	end
	pcall(SendAICommand_FollowTarget, entId, plyId)
	SafeNotify("Entidad siguiendo al jugador")
end

function EntityManager:SetFrozen(entId, frozen)
	if not IsValidEnt(entId) then return end
	pcall(SetPhysicsEnabled, entId, frozen and 0 or 1)
	SafeNotify(frozen and "Entidad congelada" or "Fisicas restauradas")
end

function EntityManager:SetInvincible(entId, on)
	if not IsValidEnt(entId) then return end
	if on then
		pcall(ActivateInvincibility, entId)
	else
		pcall(RemoveInvincibility, entId)
	end
	SafeNotify(on and "Entidad invencible: ON" or "Entidad invencible: OFF")
end

function EntityManager:GetTargetOrNearest()
	local ok, ent = pcall(GetReticleHitEntity)
	if ok and IsValidEnt(ent) then return ent end
	local plyId = GetValidPlayer()
	if not plyId then return nil end
	local okList, list = pcall(ScriptHook.GetEntitiesInRange, plyId, 15.0)
	if okList and type(list) == "table" then
		for _, id in ipairs(list) do
			if id ~= plyId and IsValidEnt(id) then return id end
		end
	end
	return nil
end

function EntityManager:InspectReticleTarget()
	local ent = self:GetTargetOrNearest()
	if not ent then
		SafeNotify("Apunta a una entidad primero")
		return
	end
	local _, cls = pcall(ScriptHook.GetEntityClassName, ent)
	local _, hash = pcall(ScriptHook.GetArchetypeHashByEntityId, ent)
	print(string.format("[EntityMaster] ID=%s | Class=%s | Hash=%s", tostring(ent), tostring(cls), tostring(hash)))
	SafeNotify("Clase: " .. tostring(cls or "Unknown"))
end
