-- powers/AIOverlord.lua - AI Overlord Engine Commands (v5.5.0 EXP)
AIOverlord = {}

function AIOverlord:TagAll()
	pcall(TagAllEnemies)
	SafeNotify("Todos los enemigos marcados")
end

function AIOverlord:VanishAllSquads()
	pcall(SquadForceVanishAll)
	pcall(FelonyForceVanishAll)
	SafeNotify("Escuadrones y policia borrados")
end

function AIOverlord:ClearHeatTotal()
	local plyId = GetValidPlayer()
	if not plyId then return end
	local policeId = (Fractions and Fractions["Police"]) or 0
	pcall(FelonyEndChaseOrSearch, plyId, policeId, 1)
	pcall(ScriptHook.ClearHeatLevel, policeId)
	pcall(FelonyForceVanishAll)
	SafeNotify("Heat policial borrado al 100%")
end

function AIOverlord:CommandNearbyEnemies(mode)
	local plyId = GetValidPlayer()
	if not plyId then return end
	local ok, enemies = pcall(GetAllEnemies)
	if not ok or type(enemies) ~= "table" then
		SafeNotify("No se encontraron enemigos")
		return
	end
	local count = 0
	for _, npc in ipairs(enemies) do
		if npc and npc ~= GetInvalidEntityId() then
			if mode == "follow" then
				pcall(SendAICommand_FollowTarget, npc, plyId)
			elseif mode == "shoot" then
				pcall(SendAICommand_ShootAt, npc, plyId)
			elseif mode == "flee" then
				pcall(StartFleeBehavior, npc, plyId)
			elseif mode == "goto" then
				pcall(SendAICommand_Goto, npc, plyId)
			end
			count = count + 1
		end
	end
	SafeNotify(string.format("AI %s enviado a %d NPCs", mode, count))
end

function AIOverlord:BuildMenu(parentMenu)
	local menu = UI.SimpleMenu()
	menu:SetTitle("AI OVERLORD (CONTROL NPC)")
	AddBackButton(menu, parentMenu, "<< Atras (Reality Bender)")

	menu:AddButton("Tag All Enemies (Radar)", "Marca todos los enemigos", function()
		self:TagAll()
	end)
	menu:AddButton("Force Vanish All Squads", "Desvanece patrullas y policia", function()
		self:VanishAllSquads()
	end)
	menu:AddButton("Clear Heat Total", "Elimina busqueda y perseguidores", function()
		self:ClearHeatTotal()
	end)
	menu:AddButton("Enemigos Cercanos: Seguirme", "SendAICommand_FollowTarget", function()
		self:CommandNearbyEnemies("follow")
	end)
	menu:AddButton("Enemigos Cercanos: Venir Aqui", "SendAICommand_Goto al jugador", function()
		self:CommandNearbyEnemies("goto")
	end)
	menu:AddButton("Enemigos Cercanos: Atacarme", "SendAICommand_ShootAt jugador", function()
		self:CommandNearbyEnemies("shoot")
	end)
	menu:AddButton("Enemigos Cercanos: Huir (Panico)", "StartFleeBehavior en enemigos", function()
		self:CommandNearbyEnemies("flee")
	end)
	return menu
end
