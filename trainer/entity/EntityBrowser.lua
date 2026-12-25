-- entity/EntityBrowser.lua - [11] Entity Master Menu (v5.5.0 EXP)
local EntityMasterRef = nil

local function EntityActionsSubmenu(entryIdx, entry, parentMenu)
	local sub = UI.SimpleMenu()
	sub:SetTitle("ENTIDAD: " .. tostring(entry.label))
	AddBackButton(sub, parentMenu, "<< Atras (Lista)")

	sub:AddButton("Teletransportar a Entidad", "Ir a la posicion de esta entidad", function()
		EntityManager:TeleportToEntity(entry.id)
	end)
	sub:AddButton("Hacer que me Siga (AI)", "Envia SendAICommand_FollowTarget", function()
		EntityManager:MakeFollowPlayer(entry.id)
	end)
	sub:AddButton("Invencible: ON", "ActivateInvincibility en entidad", function()
		EntityManager:SetInvincible(entry.id, true)
	end)
	sub:AddButton("Invencible: OFF", "RemoveInvincibility en entidad", function()
		EntityManager:SetInvincible(entry.id, false)
	end)
	sub:AddButton("Congelar Fisicas: ON", "Desactiva fisicas de la entidad", function()
		EntityManager:SetFrozen(entry.id, true)
	end)
	sub:AddButton("Congelar Fisicas: OFF", "Restaura fisicas de la entidad", function()
		EntityManager:SetFrozen(entry.id, false)
	end)
	sub:AddButton("Autonomo (Solo Vehiculo)", "Activa conduccion autonoma IA", function()
		pcall(SetIsVehicleAutonomous, entry.id, 1)
		SafeNotify("Vehiculo autonomo: ON")
	end)
	sub:AddButton("Explotar (Solo Vehiculo)", "Detona esta entidad", function()
		pcall(ExplodeVehicle, entry.id)
		SafeNotify("Entidad detonada")
	end)
	sub:AddButton("Eliminar Entidad", "Borra esta entidad del mundo", function()
		EntityManager:RemoveByIndex(entryIdx)
		if parentMenu then parentMenu:Activate() end
	end)
	return sub
end

local function SpawnedListMenu()
	EntityManager:PruneDead()
	local menu = UI.SimpleMenu()
	menu:SetTitle(string.format("ENTIDADES (%d/%d)", #EntityManager.List, EntityManager.MaxEntities))
	AddBackButton(menu, EntityMasterRef, "<< Atras (Entity Master)")

	if #EntityManager.List == 0 then
		menu:AddButton("(Sin entidades spawneadas)", "Usa Spawn por Hash o Vehiculos", function() end)
	else
		for idx, entry in ipairs(EntityManager.List) do
			menu:AddButton(string.format("[%d] %s", idx, entry.label), "Gestionar entidad #" .. idx, function()
				return EntityActionsSubmenu(idx, entry, menu)
			end)
		end
	end
	return menu
end

local function PromptSpawnHash(mode, title)
	UI.SimpleTextInput(title, function(ok, text)
		if ok and text and #text > 0 then
			EntityManager:SpawnByHash(text, mode, text)
		end
	end, "Hash o Archetype", 64)
end

function EntityMasterMenu()
	local menu = UI.SimpleMenu()
	EntityMasterRef = menu
	menu:SetTitle("[11] ENTITY MASTER (EXP)")
	AddBackButton(menu)

	menu:AddButton("Spawn por Hash (Delante)", "Spawnea hash 5m delante de ti", function()
		PromptSpawnHash("front", "Hash / Archetype (Delante)")
	end)
	menu:AddButton("Spawn por Hash (En Mira)", "Spawnea donde apuntas con mira", function()
		PromptSpawnHash("reticle", "Hash / Archetype (Mira)")
	end)
	menu:AddButton("Spawn por Hash (En Jugador)", "Spawnea en tu posicion exacta", function()
		PromptSpawnHash("player", "Hash / Archetype (Jugador)")
	end)
	menu:AddButton("Lista de Entidades Spawneadas", "TP, seguir, congelar o borrar", SpawnedListMenu)
	menu:AddButton("Inspeccionar Entidad en Mira", "Imprime ID, Clase y Hash en F1", function()
		EntityManager:InspectReticleTarget()
	end)
	menu:AddButton("Mira: Hacer que NPC me Siga (Escolta)", "Convierte NPC apuntado en escolta", function()
		local ent = EntityManager:GetTargetOrNearest()
		if ent then
			EntityManager:SetInvincible(ent, true)
			EntityManager:MakeFollowPlayer(ent)
			SafeNotify("Escolta invencible asignado")
		end
	end)
	menu:AddButton("Mira: Vehiculo Autonomo ON", "Convierte coche apuntado en IA", function()
		local ent = EntityManager:GetTargetOrNearest()
		if ent then
			pcall(SetIsVehicleAutonomous, ent, 1)
			SafeNotify("Vehiculo autonomo activado")
		end
	end)
	menu:AddButton("Mira: Congelar Entidad", "Desactiva fisicas del objetivo", function()
		local ent = EntityManager:GetTargetOrNearest()
		if ent then EntityManager:SetFrozen(ent, true) end
	end)
	menu:AddButton("Mira: Eliminar Entidad", "Borra la entidad de tu mira", function()
		local ent = EntityManager:GetTargetOrNearest()
		if ent then
			pcall(RemoveEntity, ent)
			SafeNotify("Objetivo eliminado")
		end
	end)
	menu:AddButton("Clear All Entities (GC Total)", "Elimina todas las spawneadas", function()
		EntityManager:ClearAll()
	end)

	return menu
end
