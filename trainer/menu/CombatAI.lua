-- ============================================================================
-- [11] COMBATE, IA Y FACCIONES - DedSec Trainer Pro v7.7.0 by Syntex Labs
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local CombatAIRef = nil
local MarkedTarget = nil
local EscortList = {}

local function IsEntValid(id)
	if not id or id == GetInvalidEntityId() then return false end
	local ok, v = pcall(IsEntityValid, id)
	return ok and v == true
end

local function SetAllFactionsRel(relKey, label)
	local plyId = GetValidPlayer()
	if not plyId or not Affiliation or not RelationShips then return end
	local relId = RelationShips[relKey] or 1
	local n = 0
	for _, affId in pairs(Affiliation) do
		pcall(SetSquadRelationship, affId, relId, plyId)
		n = n + 1
	end
	if relKey == "Friend" or relKey == "NotThreat" then
		if Script().StateWatcher then Script().StateWatcher:ClearAllSearch(plyId) end
	end
	SafeNotify(string.format("%s (%d facciones)", label, n), "on")
end

local function GetCombatTarget()
	if MarkedTarget and IsEntValid(MarkedTarget) then return MarkedTarget end
	return EntityManager and EntityManager:GetTargetOrNearest() or nil
end

local function MarkAimedTarget()
	local ent = EntityManager and EntityManager:GetTargetOrNearest() or nil
	if not ent or not IsEntValid(ent) then
		SafeNotify("Apunta a un NPC primero", "danger")
		return
	end
	if MarkedTarget and IsEntValid(MarkedTarget) and type(StopEntityHighlight) == "function" then
		pcall(StopEntityHighlight, MarkedTarget)
	end
	MarkedTarget = ent
	if type(SetTargetTagEntity) == "function" then pcall(SetTargetTagEntity, ent) end
	local _, x = pcall(GetEntityPosition, ent, 0)
	local _, y = pcall(GetEntityPosition, ent, 1)
	local _, z = pcall(GetEntityPosition, ent, 2)
	if x and y and z and type(SetGPS3DTarget) == "function" then
		pcall(SetGPS3DTarget, x, y, z)
	end
	local isHostile = false
	if type(IsPawnEnemy) == "function" then
		local ok, r = pcall(IsPawnEnemy, ent)
		if ok and (r == 1 or r == true) then isHostile = true end
	end
	SafeNotify(isHostile and "Objetivo HOSTIL senalado (GPS 3D)" or "Objetivo CIVIL senalado (GPS 3D)", isHostile and "danger" or "info")
end

local function SurrenderTargetNonLethal()
	local ent = GetCombatTarget()
	if not ent or not IsEntValid(ent) then
		SafeNotify("Senala o apunta a un NPC primero", "danger")
		return
	end
	MarkedTarget = ent
	pcall(SetPawnImmuneToDeath, ent, 1)
	if type(SetCombatAllowedOverride) == "function" then pcall(SetCombatAllowedOverride, ent, 0) end
	if type(StopFleeBehavior) == "function" then pcall(StopFleeBehavior, ent) end
	if type(StopOnFootFleeBehavior) == "function" then pcall(StopOnFootFleeBehavior, ent) end
	if type(AbortAICmdStandAndShoot) == "function" then pcall(AbortAICmdStandAndShoot, ent) end
	pcall(SetPhysicsEnabled, ent, 0)
	local plyId = GetValidPlayer()
	if plyId and type(StartCivilianLookAt) == "function" then pcall(StartCivilianLookAt, ent, plyId) end
	SafeNotify("Objetivo rendido y desarmado (No letal)", "on")
end

local function OrderEscortsAttackTarget()
	local ent = GetCombatTarget()
	if not ent or not IsEntValid(ent) then
		SafeNotify("Senala un objetivo primero", "danger")
		return
	end
	pcall(SetPawnImmuneToDeath, ent, 0)
	pcall(SetPhysicsEnabled, ent, 1)
	local count = 0
	for i = #EscortList, 1, -1 do
		local esc = EscortList[i]
		if IsEntValid(esc) then
			if type(SendAICmdSetCombatTarget) == "function" then pcall(SendAICmdSetCombatTarget, esc, ent) end
			if type(SendAICommand_ShootAt) == "function" then pcall(SendAICommand_ShootAt, esc, ent) end
			count = count + 1
		else
			table.remove(EscortList, i)
		end
	end
	if count > 0 then
		SafeNotify(string.format("%d escoltas atacando objetivo senalado", count), "danger")
	else
		SafeNotify("Recluta al menos 1 escolta primero", "info")
	end
end

local function CombatAIMenu()
	local menu = UI.SimpleMenu()
	CombatAIRef = menu
	menu:SetTitle("[11] COMBATE, IA Y FACCIONES")
	AddBackButton(menu)

	AddSection(menu, "Objetivo Senalado y Tactica")
	menu:AddButton("Senalar / Fijar Objetivo en Mira", "Marca NPC con etiqueta y GPS 3D", function()
		MarkAimedTarget()
	end)
	menu:AddButton("Hacer Rendirse (No Letal / Vivo)", "Desarma, frena huida e inmoviliza vivo", function()
		SurrenderTargetNonLethal()
	end)
	menu:AddButton("Ordenar Escoltas Atacar Objetivo", "Tus escoltas disparan al objetivo fijado", function()
		OrderEscortsAttackTarget()
	end)
	menu:AddButton("Desmarcar Objetivo Actual", "Quita etiqueta y GPS del objetivo", function()
		if MarkedTarget and IsEntValid(MarkedTarget) and type(StopEntityHighlight) == "function" then
			pcall(StopEntityHighlight, MarkedTarget)
		end
		MarkedTarget = nil
		if type(ClearGPS3DTarget) == "function" then pcall(ClearGPS3DTarget) end
		SafeNotify("Objetivo desmarcado", "info")
	end)

	AddSection(menu, "Control de Enemigos y Zona")
	menu:AddButton("Marcar Todos los Enemigos (TagAll)", "Detecta enemigos a traves de paredes", function()
		if AIOverlord then AIOverlord:TagAll() elseif type(TagAllEnemies) == "function" then pcall(TagAllEnemies) end
	end)
	menu:AddButton("Limpiar Enemigos de Zona", "Neutraliza enemigos y patrullas", function()
		if type(DedSecClearMissionEnemies) == "function" then DedSecClearMissionEnemies() end
	end)
	menu:AddButton("Desvanecer Escuadrones y Patrullas", "Vanish de policia, bandas y refuerzos", function()
		if AIOverlord then AIOverlord:VanishAllSquads() end
	end)
	menu:AddButton("Destruir Todos los Drones y RC", "Elimina drones y Jumpers hostiles", function()
		if RealityBender then RealityBender:KillAllDronesAndRC() end
	end)

	AddSection(menu, "Facciones y Guerra de Bandas")
	menu:AddButton("Todas las Facciones: ALIADAS", "Policia y bandas te ayudan (Friend)", function()
		SetAllFactionsRel("Friend", "Todas las facciones ALIADAS")
	end)
	menu:AddButton("Todas las Facciones: TREGUA", "Nadie te ataca (NotThreat)", function()
		SetAllFactionsRel("NotThreat", "Tregua Total activa")
	end)
	menu:AddButton("Guerra Total de Bandas (Hostil)", "Todas las facciones en modo Threat", function()
		SetAllFactionsRel("Threat", "GUERRA TOTAL ACTIVADA")
	end)

	AddSection(menu, "Escolta y Overlord IA")
	menu:AddButton("Convertir NPC en Mira en Escolta", "Guardaespaldas invencible que te sigue", function()
		local ent = EntityManager and EntityManager:GetTargetOrNearest() or nil
		if ent and IsEntValid(ent) then
			EntityManager:SetInvincible(ent, true)
			EntityManager:MakeFollowPlayer(ent)
			table.insert(EscortList, ent)
			SafeNotify(string.format("Escolta invencible #%d asignado", #EscortList), "on")
		else
			SafeNotify("Apunta a un NPC primero", "danger")
		end
	end)
	if AIOverlord and type(AIOverlord.BuildMenu) == "function" then
		menu:AddButton("AI Overlord Completo (Ordenes IA) >", "Follow, Flee, Shoot y control masivo", function()
			return AIOverlord:BuildMenu(CombatAIRef)
		end)
	end

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[11] Combate, IA y Facciones", "Objetivo, rendicion, escoltas y facciones", Script():CacheMenu(CombatAIMenu) })
