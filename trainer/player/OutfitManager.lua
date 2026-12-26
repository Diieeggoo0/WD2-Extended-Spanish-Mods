-- player/OutfitManager.lua - 5-slot Outfit Saver & Model Manager (v5.6.0)
OutfitManager = {
	Slots = (Storage and Storage.Data and Storage.Data.OutfitSlots) or {},
	MaxSlots = 5,
	DefaultMarcusModel = "_W2CH_MOD_AVATARPRESETS_DONOTUSE.avatar_Dedsec",
	LastAppliedModel = nil
}

Script().OutfitManager = OutfitManager

local function ValidPlayer()
	local ok, plyId = pcall(GetLocalPlayerEntityId)
	if not ok or not plyId or plyId == GetInvalidEntityId() then
		return nil
	end
	return plyId
end

function OutfitManager:GetCurrentModel()
	local plyId = ValidPlayer()
	if not plyId then return nil end
	if ScriptHook.GetGraphicKitModelByEntityId then
		local ok, model = pcall(ScriptHook.GetGraphicKitModelByEntityId, plyId)
		if ok and type(model) == "string" and #model > 0 then
			return model
		end
	end
	return self.LastAppliedModel
end

function OutfitManager:ApplyModel(modelPath, label)
	local plyId = ValidPlayer()
	if not plyId then
		SafeNotify("Jugador no disponible")
		return false
	end
	if type(modelPath) ~= "string" or #modelPath == 0 then
		SafeNotify("Modelo invalido")
		return false
	end

	local ok = pcall(ScriptHook.SetLocalPlayerGraphicKitModel, modelPath)
	if not ok then
		ok = pcall(ScriptHook.SetEntityGraphicKitModel, plyId, modelPath)
	end
	if not ok and type(ChangeGraphicKitModel) == "function" then
		ok = pcall(ChangeGraphicKitModel, plyId, modelPath)
	end

	if ok then
		self.LastAppliedModel = modelPath
		SafeNotify("Outfit aplicado: " .. tostring(label or modelPath))
		return true
	end
	SafeNotify("No se pudo aplicar el modelo")
	return false
end

function OutfitManager:ApplyHumanConfig(configPath, withVoice)
	local plyId = ValidPlayer()
	if not plyId or type(configPath) ~= "string" or #configPath == 0 then
		SafeNotify("HumanConfig invalido")
		return false
	end
	local ok = false
	if withVoice and type(ChangePlayerGkModelFromHumanConfigAndVoiceActor) == "function" then
		ok = pcall(ChangePlayerGkModelFromHumanConfigAndVoiceActor, configPath)
	elseif type(ChangePlayerGkModelFromHumanConfig) == "function" then
		ok = pcall(ChangePlayerGkModelFromHumanConfig, configPath)
	end
	if ok then
		self.LastAppliedModel = configPath
		SafeNotify("HumanConfig aplicado OK")
		return true
	end
	SafeNotify("Error en HumanConfig")
	return false
end

function OutfitManager:ResetMarcus()
	local plyId = ValidPlayer()
	if not plyId then return false end
	if type(OverrideMarcusModel) == "function" then
		pcall(OverrideMarcusModel, self.DefaultMarcusModel)
	end
	return self:ApplyModel(self.DefaultMarcusModel, "Marcus DedSec")
end

function OutfitManager:SaveSlot(slot, customName)
	local idx = tonumber(slot)
	if not idx or idx < 1 or idx > self.MaxSlots then
		SafeNotify("Slot invalido (1-5)")
		return false
	end
	local model = self:GetCurrentModel()
	if not model or #model == 0 then
		SafeNotify("Aplica un pack antes de guardar")
		return false
	end
	local label = (type(customName) == "string" and #customName > 0) and customName or ("Outfit " .. idx)
	self.Slots[idx] = { name = label, model = model }
	if Storage then
		Storage.Data.OutfitSlots = self.Slots
		Storage:Save()
	end
	SafeNotify(string.format("Slot %d guardado: %s", idx, label))
	return true
end

function OutfitManager:LoadSlot(slot)
	local idx = tonumber(slot)
	if not idx or idx < 1 or idx > self.MaxSlots then return false end
	local entry = self.Slots[idx]
	if not entry or not entry.model then
		SafeNotify("Slot " .. idx .. " vacio")
		return false
	end
	return self:ApplyModel(entry.model, entry.name)
end

function OutfitManager:RenameSlot(slot, newName)
	local idx = tonumber(slot)
	if not idx or not self.Slots[idx] then
		SafeNotify("Guarda el slot primero")
		return false
	end
	if type(newName) == "string" and #newName > 0 then
		self.Slots[idx].name = newName
		if Storage then
			Storage.Data.OutfitSlots = self.Slots
			Storage:Save()
		end
		SafeNotify("Slot " .. idx .. " -> " .. newName)
		return true
	end
	return false
end

function OutfitManager:UnlockWardrobeAndRestrictions()
	local total = 0
	local tables = {
		ItemClothingBundles, ItemClothingULC, ItemClothingReward,
		ItemClothingKiosk, ItemClothingCollectibles
	}
	for _, tbl in ipairs(tables) do
		if type(tbl) == "table" then
			for _, id in pairs(tbl) do
				if type(id) == "string" then
					pcall(ScriptHook.AddInventoryItem, id, 1)
					total = total + 1
				end
			end
		end
	end
	if type(SetFaceMaskAllowed) == "function" then pcall(SetFaceMaskAllowed, 1) end
	if type(SetHandsInPocketsAllowed) == "function" then pcall(SetHandsInPocketsAllowed, 1) end
	SafeNotify(string.format("Ropa desbloqueada (%d items)", total))
	return total
end

function OutfitManager:OpenWardrobeSafe()
	if type(OpenMenuPage) == "function" then
		local ok = pcall(OpenMenuPage, "UIMenuPageDB.9223372046350598820")
		if ok then
			SafeNotify("Armario abierto")
			return true
		end
	end
	if type(OpenMenuPage2) == "function" then
		local ok = pcall(OpenMenuPage2, "UIMenuPageDB.9223372046350598820")
		if ok then
			SafeNotify("Armario abierto")
			return true
		end
	end
	SafeNotify("Armario no disponible aqui")
	return false
end
