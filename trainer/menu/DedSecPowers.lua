-- ============================================================================
-- [2] PODERES DEDSEC, CAOS, BROADCASTS Y RETOS - DedSec Trainer Pro v6.2.0
-- Fusiona Poderes DedSec + Reality Bender + AI Overlord + Pantallas + Retos
-- ============================================================================
if not SafeNotify then include("utils.lua") end

function DedSecExplodeTarget()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ok, ent = pcall(GetReticleHitEntity)
	if not ok or not ent or ent == GetInvalidEntityId() then
		SafeNotify("Apunta a un vehiculo primero")
		return
	end
	pcall(ExplodeVehicle, ent)
	SafeNotify("BOOM! Vehiculo objetivo detonado")
end

function DedSecEnterTargetVehicle()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ok, ent = pcall(GetReticleHitEntity)
	if not ok or not ent or ent == GetInvalidEntityId() then
		SafeNotify("Apunta a un vehiculo primero")
		return
	end
	pcall(SetVehicleLockState, ent, 1)
	pcall(ScriptHook.PutPlayerInVehicleDelayed, ent, 100)
	SafeNotify("Subiendo al vehiculo objetivo...")
end

local function DedSecRepairTarget()
	if type(GetReticleHitEntity) ~= "function" then return end
	local ok, ent = pcall(GetReticleHitEntity)
	if not ok or not ent or ent == GetInvalidEntityId() then
		SafeNotify("Apunta a un vehiculo primero")
		return
	end
	pcall(ScriptHook.RepairVehicle, ent)
	SafeNotify("Vehiculo objetivo reparado 100%")
end

local PowersRef = nil

local function BroadcastsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("PANTALLAS DE LA CIUDAD (BROADCAST)")
	AddBackButton(menu, PowersRef, "<< Atras (Poderes)")
	menu:AddSearch("Buscar video...", "Dedsec, Scary, Lenni, Nuudle...")
	menu:AddButton("Restaurar Pantallas (Normal)", "Vuelve a anuncios normales", function()
		if ScriptHook.ResetBroadcastToDefault then
			pcall(ScriptHook.ResetBroadcastToDefault)
			SafeNotify("Pantallas restauradas")
		end
	end)
	if Broadcasts then
		for name, id in pairsByKeys(Broadcasts) do
			menu:AddButton(name, "Emitir en carteles de la ciudad", function()
				if ScriptHook.PlayBroadcast then
					pcall(ScriptHook.PlayBroadcast, id)
					SafeNotify("Emitiendo: " .. name)
				end
			end)
		end
	end
	return menu
end

local function SandboxChallengesMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("RETOS SANDBOX (MODOS ESPECIALES)")
	AddBackButton(menu, PowersRef, "<< Atras (Poderes)")

	menu:AddButton("Reto: Supervivencia Oleada (Nivel 5)", "Policia 5 + Guerra Bandas + Sin God", function()
		local plyId = GetValidPlayer()
		if not plyId then return end
		local sw = Script().StateWatcher
		if sw then
			sw:SetState("god", false)
			sw:SetState("neverWanted", false)
			sw:ApplyPlayerGod(plyId, false)
		end
		local policeId = (Fractions and Fractions["Police"]) or 0
		pcall(ScriptHook.SetHeatLevel, policeId, 5)
		if Affiliation and RelationShips then
			local threatId = RelationShips["Threat"] or 4
			for _, affId in pairs(Affiliation) do
				pcall(SetSquadRelationship, affId, threatId, plyId)
			end
		end
		SafeNotify("RETO SUPERVIVENCIA: Sobrevive!")
	end)

	menu:AddButton("Reto: Sigilo Cinematografico", "Noche 23:30 + Lluvia + Apagon + Sin Mapa", function()
		pcall(SetTimeOfDayHourAndMinute, 23, 30)
		pcall(StartAfterRain)
		if RealityBender then RealityBender:BlackoutMax() end
		pcall(SetMinimapVisibility, 0)
		SafeNotify("MODO SIGILO CINEMATOGRAFICO ON")
	end)

	menu:AddButton("Terminar Reto (Restaurar Todo)", "Limpia busqueda, clima y HUD", function()
		ResetPlayerSafe()
	end)
	return menu
end

local function WD2ExtendedLiveMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("WD2 EXTENDED EN VIVO (SIN REINICIAR)")
	AddBackButton(menu, PowersRef, "<< Atras (Poderes)")

	if not (Globals and Globals.FREEROAM) then
		menu:AddButton("(WD2 Extended no detectado)", "Inicia con opcion [2] del Launcher", function() end)
		return menu
	end
	local fr = Globals.FREEROAM

	local chaosIdx = menu:AddCheckbox("ctOS Chaos (Bolardos/Pinchos Locos)", "Activa ctOSChaos_Toggle en vivo", function(_, _, _, _, en)
		fr.ctOSChaos_Toggle = en and 1 or 0
		SafeNotify(en and "ctOS Chaos: ON" or "ctOS Chaos: OFF")
	end)
	menu:AddButton("Lanzar Emboscada Ahora Mismo", "Activa TriggerAmbushNow de WD2E", function()
		fr.TriggerAmbushNow = 1
		SafeNotify("Emboscada activada!")
	end)
	local paintIdx = menu:AddCheckbox("Talleres de Pintura en Mapa (PaintShops)", "Habilita PaintShops_Enabled en vivo", function(_, _, _, _, en)
		fr.PaintShops_Enabled = en and 1 or 0
		SafeNotify(en and "PaintShops: ON" or "PaintShops: OFF")
	end)
	local helmetIdx = menu:AddCheckbox("Casco Automatico en Moto", "Activa BikeHelmet_Enabled", function(_, _, _, _, en)
		fr.BikeHelmet_Enabled = en and 1 or 0
		SafeNotify(en and "Casco Moto: ON" or "Casco Moto: OFF")
	end)
	local fpIdx = menu:AddCheckbox("Primera Persona (WD2E)", "First_Person_Enabled en vivo", function(_, _, _, _, en)
		fr.First_Person_Enabled = en and 1 or 0
		SafeNotify(en and "Primera Persona: ON" or "Primera Persona: OFF")
	end)
	local focusIdx = menu:AddCheckbox("Modo Focus (WD1)", "Focus_Enabled en vivo", function(_, _, _, _, en)
		fr.Focus_Enabled = en and 1 or 0
		SafeNotify(en and "Modo Focus: ON" or "Modo Focus: OFF")
	end)
	local taserIdx = menu:AddCheckbox("Taser en Jumper RC (Sin Cooldown)", "RC_Taser_Enabled + Cooldown 1s", function(_, _, _, _, en)
		fr.RC_Taser_Enabled = en and 2 or 0
		fr.RC_Taser_Cooldown = en and 1 or 30
		SafeNotify(en and "Taser Jumper RC: ON (1s)" or "Taser Jumper RC: OFF")
	end)
	local repIdx = menu:AddCheckbox("Sistema de Reputacion (WD1)", "Reputation_Enabled en vivo", function(_, _, _, _, en)
		fr.Reputation_Enabled = en and 1 or 0
		SafeNotify(en and "Reputacion: ON" or "Reputacion: OFF")
	end)
	local devIdx = menu:AddCheckbox("Modo Developer WD2E", "Activa LocalPlayerIsADev", function(_, _, _, _, en)
		fr.LocalPlayerIsADev = en and 1 or 0
		SafeNotify(en and "WD2E Dev Mode: ON" or "WD2E Dev Mode: OFF")
	end)

	menu:OnUpdate(function()
		menu:SetChecked(chaosIdx, fr.ctOSChaos_Toggle == 1)
		menu:SetChecked(paintIdx, fr.PaintShops_Enabled == 1)
		menu:SetChecked(helmetIdx, fr.BikeHelmet_Enabled == 1)
		menu:SetChecked(fpIdx, fr.First_Person_Enabled == 1)
		menu:SetChecked(focusIdx, fr.Focus_Enabled == 1)
		menu:SetChecked(taserIdx, (fr.RC_Taser_Enabled or 0) > 0)
		menu:SetChecked(repIdx, fr.Reputation_Enabled == 1)
		menu:SetChecked(devIdx, fr.LocalPlayerIsADev == 1)
	end)
	return menu
end

local function DedSecPowersMenu()
	local menu = UI.SimpleMenu()
	PowersRef = menu
	menu:SetTitle("[2] PODERES DEDSEC Y CAOS")
	AddBackButton(menu)

	AddSection(menu, "WD2 Extended En Vivo")
	menu:AddButton("WD2 Extended En Vivo (Sin Reiniciar) >", "ctOS Chaos, PaintShops, Taser RC, Focus", Script():CacheMenu(WD2ExtendedLiveMenu))

	AddSection(menu, "Poderes de Mira (Vehiculos)")
	menu:AddButton("Explotar Vehiculo al que Apuntas", "Detona el coche en tu mira", DedSecExplodeTarget)
	menu:AddButton("Subirse al Vehiculo que Apuntas", "Te teletransporta dentro del coche", DedSecEnterTargetVehicle)
	menu:AddButton("Reparar Vehiculo al que Apuntas", "Repara al 100% el coche en mira", DedSecRepairTarget)

	AddSection(menu, "Ciudad, Caos y Retos")
	menu:AddButton("Pantallas de la Ciudad (32 Videos) >", "Hackea carteles con Broadcasts", Script():CacheMenu(BroadcastsMenu))
	menu:AddButton("Retos Sandbox (Supervivencia/Sigilo) >", "Modos especiales en 1 clic", Script():CacheMenu(SandboxChallengesMenu))
	if type(RealityBenderMenu) == "function" then
		menu:AddButton("Reality Bender (Blackout/SlowMo) >", "Apagon Max, tormenta y guerra", Script():CacheMenu(RealityBenderMenu))
	end
	if AIOverlord and type(AIOverlord.BuildMenu) == "function" then
		menu:AddButton("AI Overlord (Control Masivo NPCs) >", "Tag, vanish, follow, flee, shoot", function()
			return AIOverlord:BuildMenu(PowersRef)
		end)
	end
	menu:AddButton("Recargar Municion y Granadas", "Rellena equipo al 100%", function()
		pcall(LooterAddAmmo); pcall(LooterAddGrenades); pcall(ReloadWeaponPlayer)
		SafeNotify("Municion y granadas recargadas", "on")
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[2] Poderes DedSec y Caos", "Mira, Broadcasts, Reality, AI y Retos", Script():CacheMenu(DedSecPowersMenu) })
