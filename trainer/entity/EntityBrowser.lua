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
	end)
end

local function QuickSpawnEntitiesMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("SPAWN RAPIDO DE ENTIDADES")
	AddBackButton(menu, EntityMasterRef, "<< Atras (Entity Master)")

	menu:AddButton("Patrulla SFPD (Police.01)", "Spawnea patrulla delante de ti", function()
		EntityManager:SpawnByHash("Police.01", "front", "Patrulla SFPD")
	end)
	menu:AddButton("Blindado Tactico SWAT", "Spawnea furgon SWAT delante de ti", function()
		EntityManager:SpawnByHash("Police.SWAT", "front", "Blindado SWAT")
	end)
	menu:AddButton("Coche Deportivo IA Autonomo", "Spawnea coche IA conduciendo solo", function()
		local ent = EntityManager:SpawnByHash("Muscle.02.02_Bratva", "front", "Coche_IA")
		if ent then
			pcall(ActivateInvincibility, ent)
			pcall(SetIsVehicleAutonomous, ent, 1)
		end
	end)
	menu:AddButton("Helicoptero Civil", "Spawnea helicoptero donde apuntas", function()
		EntityManager:SpawnByHash("Air.Helicopter_01_Civilian", "reticle", "Helicoptero")
	end)
	menu:AddButton("Ambulancia (Emergencias)", "Spawnea ambulancia delante de ti", function()
		EntityManager:SpawnByHash("Heavy.Ambulance_01", "front", "Ambulancia")
	end)
	menu:AddButton("Camion de Bomberos", "Spawnea camion de bomberos", function()
		EntityManager:SpawnByHash("Heavy.Firetruck", "front", "Bomberos")
	end)
	return menu
end

function EntityMasterMenu()
	local menu = UI.SimpleMenu()
	EntityMasterRef = menu
	menu:SetTitle("[12] ENTITY MASTER")
	AddBackButton(menu)

	AddSection(menu, "Spawn Rapido y por Hash")
	menu:AddButton("Spawn Rapido (Policia/SWAT/Heli) >", "Spawnea entidades listas en 1 clic", Script():CacheMenu(QuickSpawnEntitiesMenu))
	menu:AddButton("Spawn por Hash o Nombre (Delante)", "Acepta Hash o nombre (ej: Police.02)", function()
		PromptSpawnHash("front", "Hash o Nombre (Delante)")
	end)
	menu:AddButton("Spawn por Hash o Nombre (En Mira)", "Spawnea exactamente donde apuntas", function()
		PromptSpawnHash("reticle", "Hash o Nombre (Mira)")
	end)
	menu:AddButton("Spawn por Hash o Nombre (En Ti)", "Spawnea en tu posicion exacta", function()
		PromptSpawnHash("player", "Hash o Nombre (Jugador)")
	end)

	AddSection(menu, "Acciones en la Mira")
	menu:AddButton("Inspeccionar Entidad en Mira", "Imprime ID, Clase y Hash en F1", function()
		EntityManager:InspectReticleTarget()
	end)
	menu:AddButton("Mira: Escolta Invencible (Seguir)", "Convierte NPC en escolta aliado", function()
		local ent = EntityManager:GetTargetOrNearest()
		if ent then
			EntityManager:SetInvincible(ent, true)
			EntityManager:MakeFollowPlayer(ent)
			SafeNotify("Escolta invencible asignado", "on")
		else
			SafeNotify("Apunta a un NPC cercano primero", "danger")
		end
	end)
	menu:AddButton("Mira: Vehiculo Autonomo ON", "Activa conduccion IA en objetivo", function()
		local ent = EntityManager:GetTargetOrNearest()
		if ent then
			pcall(SetIsVehicleAutonomous, ent, 1)
			SafeNotify("Vehiculo autonomo: ON", "on")
		else
			SafeNotify("Apunta a un vehiculo primero", "danger")
		end
	end)
	menu:AddButton("Mira: Congelar Fisicas", "Inmoviliza la entidad apuntada", function()
		local ent = EntityManager:GetTargetOrNearest()
		if ent then EntityManager:SetFrozen(ent, true) else SafeNotify("Apunta a una entidad", "danger") end
	end)
	menu:AddButton("Mira: Descongelar Fisicas", "Restaura fisicas del objetivo", function()
		local ent = EntityManager:GetTargetOrNearest()
		if ent then EntityManager:SetFrozen(ent, false) else SafeNotify("Apunta a una entidad", "danger") end
	end)
	menu:AddDangerButton("Mira: Eliminar Entidad", "Borra la entidad de tu mira", function()
		local ent = EntityManager:GetTargetOrNearest()
		if ent then
			pcall(RemoveEntity, ent)
			SafeNotify("Objetivo eliminado", "on")
		else
			SafeNotify("Apunta a una entidad primero", "danger")
		end
	end)

	AddSection(menu, "Gestion y Limpieza (GC)")
	menu:AddButton("Lista de Entidades Spawneadas >", "TP, seguir, congelar o borrar", SpawnedListMenu)
	menu:AddButton("Clear All Entities (GC Total)", "Elimina todas las spawneadas (+FPS)", function()
		EntityManager:ClearAll()
	end)

	return menu
end
