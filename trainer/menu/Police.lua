-- ============================================================================
-- [12] POLICIA SFPD (LSPDFR / CALLOUTS / RANGOS) - DedSec Trainer Pro v7.3.0
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local PoliceMenuRef = nil

local function CalloutPickerMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("CENTRAL DE RADIO SFPD (5 AVISOS)")
	AddBackButton(menu, PoliceMenuRef, "<< Atras (Policia SFPD)")

	menu:AddButton("[10-80] Robo de Vehiculo / Persecucion", "Intercepta coche robado en fuga IA", function()
		SFPDMod:TriggerCallout("pursuit")
	end)
	menu:AddButton("[10-71] Asalto / Tiroteo de Bandas", "Acude a la zona y neutraliza bandas", function()
		SFPDMod:TriggerCallout("shooting")
	end)
	menu:AddButton("[10-32] Vehiculo Sospechoso / Contrabando", "Acercate y realiza Control 10-11", function()
		SFPDMod:TriggerCallout("suspect_veh")
	end)
	menu:AddButton("[10-54] Fuga a Alta Velocidad", "Deportivo fugado a maxima velocidad", function()
		SFPDMod:TriggerCallout("highspeed")
	end)
	menu:AddButton("[10-66] Apoyo a Unidad / Emboscada", "Emergencia Codigo 3 en curso", function()
		SFPDMod:TriggerCallout("ambush")
	end)
	return menu
end

local function PoliceFleetMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("FLOTA OFICIAL SFPD / FBI / SWAT")
	AddBackButton(menu, PoliceMenuRef, "<< Atras (Policia SFPD)")

	local curRank = SFPDMod:GetRankInfo()
	for _, unit in ipairs(SFPDMod.Fleet) do
		local unlocked = (curRank.level >= unit.minRank)
		local prefix = unlocked and "[OK] " or string.format("[Rango %d] ", unit.minRank)
		local hint = unlocked and ("Desplegar " .. unit.name) or ("Desbloqueado en Rango " .. unit.minRank)
		menu:AddButton(prefix .. unit.name, hint, function()
			SFPDMod:SpawnPoliceVehicle(unit.key, unit.name, unit.minRank)
		end)
	end
	return menu
end

local function PoliceRanksMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("ESCALAFON Y RANGOS SFPD (5)")
	AddBackButton(menu, PoliceMenuRef, "<< Atras (Policia SFPD)")

	local curRank, nextRank, xp = SFPDMod:GetRankInfo()
	local career = SFPDMod:GetCareer()

	AddSection(menu, "Tu Expediente Actual")
	menu:AddButton(string.format("Rango: %s (Nivel %d/5)", curRank.name, curRank.level),
		string.format("XP: %d | Avisos: %d | Arrestos: %d", xp, career.calls or 0, career.arrests or 0),
		function()
			local nxt = nextRank and string.format("Prox: %s (%d XP)", nextRank.name, nextRank.minXP) or "Rango Maximo!"
			SafeNotify(string.format("%s | %d XP | %s", curRank.name, xp, nxt), "info")
		end)

	AddSection(menu, "Desbloqueos por Rango")
	for _, r in ipairs(SFPDMod.Ranks) do
		local tag = (curRank.level >= r.level) and "[DESBLOQUEADO] " or string.format("[%d XP] ", r.minXP)
		menu:AddButton(tag .. r.name, "Veh: " .. r.vehicleName, function()
			if curRank.level >= r.level then
				SFPDMod:SpawnPoliceVehicle(r.vehicleKey, r.vehicleName, r.level)
			else
				SafeNotify(string.format("Necesitas %d XP SFPD (%d restantes)", r.minXP, r.minXP - xp), "danger")
			end
		end)
	end

	AddSection(menu, "Carrera Policial")
	menu:AddButton("Bono de Merito (+200 XP SFPD)", "Acelera tu ascenso de rango policial", function()
		SFPDMod:AddCareerXP(200, 0, 20, "Medalla al Merito SFPD")
	end)
	menu:AddDangerButton("Reiniciar Carrera Policial a 0 XP", "Vuelve a Cadete SFPD (0 XP)", function()
		career.xp, career.calls, career.arrests, career.stops = 0, 0, 0, 0
		SFPDMod:SaveCareer()
		SafeNotify("Carrera SFPD reiniciada a Cadete", "off")
	end)
	return menu
end

local function PoliceMenu()
	local menu = UI.SimpleMenu()
	PoliceMenuRef = menu
	menu:SetTitle("[12] POLICIA SFPD (LSPDFR)")
	AddBackButton(menu)

	AddSection(menu, "Servicio Policial")
	local dutyIdx = menu:AddCheckbox("ENTRAR DE SERVICIO SFPD (ON/OFF)", "Uniforme, patrulla, armas e inmunidad", function()
		SFPDMod:ToggleDuty()
	end)
	local autoIdx = menu:AddCheckbox("Radio Automatica (Avisos en Patrulla)", "Recibe avisos reales mientras patrullas", function(_, _, _, _, en)
		local c = SFPDMod:GetCareer()
		c.autoDispatch = en
		SFPDMod:SaveCareer()
		SafeNotify(en and "Radio SFPD Automatica: ON" or "Radio SFPD Automatica: OFF")
	end)

	AddSection(menu, "Central de Radio y Avisos")
	menu:AddButton("Pedir Aviso / Callout Ahora (Radio)", "Lanza un aviso policial inmediato", function()
		SFPDMod:TriggerCallout(nil)
	end)
	menu:AddButton("Elegir Tipo de Aviso (5 Callouts) >", "10-80, 10-71, 10-32, 10-54 y 10-66", Script():CacheMenu(CalloutPickerMenu))
	menu:AddButton("Ir al Aviso Activo (TP Cercano)", "Desplazate rapido a la escena", function()
		SFPDMod:TeleportToActiveCall()
	end)
	menu:AddButton("Cerrar Aviso como Resuelto (Codigo 4)", "Cobra XP, dinero y reputacion", function()
		if SFPDMod.ActiveCall then
			SFPDMod:CompleteActiveCall("Codigo 4 confirmado por oficial")
		else
			SafeNotify("No hay aviso activo", "info")
		end
	end)
	menu:AddButton("Cancelar Aviso Actual (10-22)", "Descarta el aviso en curso", function()
		SFPDMod:ClearActiveCall(false)
	end)

	AddSection(menu, "Acciones Tacticas en Servicio")
	menu:AddButton("Dar el Alto / Control Trafico (10-11)", "Frena el coche al que apuntas (+XP)", function()
		SFPDMod:TrafficStopTarget()
	end)
	menu:AddButton("Arrestar / Reducir Sospechoso (Mira)", "Neutraliza sospechoso (+40 XP +Rep)", function()
		SFPDMod:ArrestTarget()
	end)
	menu:AddButton("Codigo 3: Sirena + Balizas + Foco", "Alterna sirena y luces en tu patrulla", function()
		SFPDMod:ToggleCode3()
	end)
	menu:AddButton("Pedir Refuerzos SFPD (Patrulla IA)", "Despliega patrulla de apoyo invencible", function()
		SFPDMod:CallBackup()
	end)
	menu:AddButton("Equipar Uniforme y Armas de Mi Rango", "Aplica uniforme y arsenal actual", function()
		SFPDMod:EquipRankLoadout(false)
	end)

	AddSection(menu, "Flota y Carrera Policial")
	menu:AddButton("Flota Oficial SFPD / FBI / SWAT >", "11 vehiculos segun tu rango policial", PoliceFleetMenu)
	menu:AddButton("Mi Rango y Escalafon SFPD (5 Rangos) >", "Ver XP, arrestos, avisos y ascensos", PoliceRanksMenu)

	menu:OnUpdate(function()
		local r, _, xp = SFPDMod:GetRankInfo()
		menu:SetTitle(string.format("[12] SFPD: %s (%d XP)", r.name, xp))
		menu:SetChecked(dutyIdx, SFPDMod.OnDuty == true)
		menu:SetChecked(autoIdx, SFPDMod:GetCareer().autoDispatch ~= false)
	end)

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[12] Policia SFPD (LSPDFR)", "Servicio, 5 avisos, 5 rangos y flota", Script():CacheMenu(PoliceMenu) })
