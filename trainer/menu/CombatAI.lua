-- ============================================================================
-- [11] COMBATE, IA Y FACCIONES - DedSec Trainer Pro v7.4.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local CombatAIRef = nil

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

local function CombatAIMenu()
	local menu = UI.SimpleMenu()
	CombatAIRef = menu
	menu:SetTitle("[11] COMBATE, IA Y FACCIONES")
	AddBackButton(menu)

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
		if ent then
			EntityManager:SetInvincible(ent, true)
			EntityManager:MakeFollowPlayer(ent)
			SafeNotify("Escolta invencible asignado", "on")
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

table.insert(SimpleTrainerMenuItems, { "[11] Combate, IA y Facciones", "TagAll, escoltas, facciones y AI Overlord", Script():CacheMenu(CombatAIMenu) })
