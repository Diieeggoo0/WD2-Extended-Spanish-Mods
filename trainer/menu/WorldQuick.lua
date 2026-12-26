-- ============================================================================
-- [9] MUNDO Y CLIMA - DedSec Trainer Pro v5.1
-- ============================================================================
local WorldRef = nil

local function QuickTimeMenu()
	local menu = UI.SimpleMenu()
	AddBackButton(menu, WorldRef, "<< Atras (Mundo)")
	menu:OnUpdate(function()
		menu:SetTitle(string.format("HORA (%02d:%02d)", GetTimeOfDayHour(), GetTimeOfDayMinute()))
	end)
	menu:AddButton("Amanecer (06:30)", "Cambiar a las 06:30", function() SetTimeOfDayHourAndMinute(6, 30); ScriptHook.ShowNotification("Hora: 06:30") end)
	menu:AddButton("Mediodia (12:00)", "Cambiar a las 12:00", function() SetTimeOfDayHourAndMinute(12, 0); ScriptHook.ShowNotification("Hora: 12:00") end)
	menu:AddButton("Atardecer (19:00)", "Cambiar a las 19:00", function() SetTimeOfDayHourAndMinute(19, 0); ScriptHook.ShowNotification("Hora: 19:00") end)
	menu:AddButton("Medianoche (00:00)", "Cambiar a las 00:00", function() SetTimeOfDayHourAndMinute(0, 0); ScriptHook.ShowNotification("Hora: 00:00") end)
	menu:AddButton("+1 Hora", "Adelantar 1 hora", function() SetTimeOfDayHourAndMinute((GetTimeOfDayHour() + 1) % 24, GetTimeOfDayMinute()) end)
	menu:AddButton("-1 Hora", "Atrasar 1 hora", function() SetTimeOfDayHourAndMinute((GetTimeOfDayHour() + 23) % 24, GetTimeOfDayMinute()) end)
	menu:AddButton("Timelapse Dia/Noche: ACTIVAR", "Ciclo acelerado cinematografico", function()
		if type(StartTimeLapse) == "function" then pcall(StartTimeLapse); ScriptHook.ShowNotification("Timelapse: ON") end
	end)
	menu:AddButton("Timelapse Dia/Noche: DETENER", "Detiene el ciclo acelerado", function()
		if type(StopTimeLapse) == "function" then pcall(StopTimeLapse); ScriptHook.ShowNotification("Timelapse: OFF") end
	end)
	return menu
end

local function QuickSlowMoMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("CAMARA LENTA / VELOCIDAD")
	AddBackButton(menu, WorldRef, "<< Atras (Mundo)")
	menu:AddButton("0.25x (Ultra Lento)", "Camara lenta extrema", function() SetTimeScale(0.25); ScriptHook.ShowNotification("Velocidad: 0.25x") end)
	menu:AddButton("0.50x (Camara Lenta)", "Mitad de velocidad", function() SetTimeScale(0.5); ScriptHook.ShowNotification("Velocidad: 0.50x") end)
	menu:AddButton("1.00x (Normal)", "Velocidad normal", function() SetTimeScale(1.0); ScriptHook.ShowNotification("Velocidad: Normal") end)
	menu:AddButton("1.50x (Rapido)", "Juego acelerado 1.5x", function() SetTimeScale(1.5); ScriptHook.ShowNotification("Velocidad: 1.50x") end)
	menu:AddButton("2.00x (Turbo)", "Doble velocidad", function() SetTimeScale(2.0); ScriptHook.ShowNotification("Velocidad: 2.00x") end)
	return menu
end

local function QuickWeatherMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("CAMBIAR CLIMA")
	AddBackButton(menu, WorldRef, "<< Atras (Mundo)")
	menu:AddSearch("Buscar clima...", "Escribe rain, fog, clear...")
	menu:AddButton("Restaurar Clima Dinamico", "Vuelve al ciclo natural del juego", function()
		if type(PopEnvironmentWeatherOverride) == "function" then
			pcall(PopEnvironmentWeatherOverride)
			ScriptHook.ShowNotification("Clima dinamico restaurado")
		end
	end)
	menu:AddButton("Tormenta de Arena: 100%", "Activa tormenta de polvo intensa", function()
		if type(SetSandstormIntensity) == "function" then pcall(SetSandstormIntensity, 1.0); ScriptHook.ShowNotification("Tormenta de arena: 100%") end
	end)
	menu:AddButton("Tormenta de Arena: OFF", "Desactiva tormenta de arena", function()
		if type(SetSandstormIntensity) == "function" then pcall(SetSandstormIntensity, 0.0); ScriptHook.ShowNotification("Tormenta de arena: OFF") end
	end)
	for k, v in pairsByKeys(WeatherIDs) do
		menu:AddButton(k:sub(9), "Aplicar clima: " .. k, function()
			PushEnvironmentWeatherOverride(v, 1)
			ScriptHook.ShowNotification("Clima: " .. k:sub(9))
		end)
	end
	return menu
end

local function QuickTrafficMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("SEMAFOROS GLOBALES")
	AddBackButton(menu, WorldRef, "<< Atras (Mundo)")
	local bGreen = menu:AddButton("Todos en Verde", "Forzar verde", function() ScriptHook.SetGlobalTrafficLightState(0) end)
	local bYellow = menu:AddButton("Todos en Amarillo", "Forzar amarillo", function() ScriptHook.SetGlobalTrafficLightState(1) end)
	local bRed = menu:AddButton("Todos en Rojo", "Forzar rojo", function() ScriptHook.SetGlobalTrafficLightState(2) end)
	local bOff = menu:AddButton("Todos Apagados", "Apagar semaforos", function() ScriptHook.SetGlobalTrafficLightState(3) end)
	local bDef = menu:AddButton("Normal (Por defecto)", "Restaurar normal", function() ScriptHook.SetGlobalTrafficLightState(4) end)
	menu:OnUpdate(function()
		local s = ScriptHook.GetGlobalTrafficLightState()
		menu:SetEntryText(bGreen,  (s == 0 and "[ON] " or "") .. "Todos en Verde")
		menu:SetEntryText(bYellow, (s == 1 and "[ON] " or "") .. "Todos en Amarillo")
		menu:SetEntryText(bRed,    (s == 2 and "[ON] " or "") .. "Todos en Rojo")
		menu:SetEntryText(bOff,    (s == 3 and "[ON] " or "") .. "Todos Apagados")
		menu:SetEntryText(bDef,    (s == 4 and "[ON] " or "") .. "Normal (Por defecto)")
	end)
	return menu
end

local function WorldQuickMenu()
	local menu = UI.SimpleMenu()
	WorldRef = menu
	menu:SetTitle("[9] MUNDO Y CLIMA")
	AddBackButton(menu)
	AddSection(menu, "Tiempo y Velocidad")
	menu:AddButton("Hora del Dia y Timelapse >", "Amanecer, noche y ciclo acelerado", QuickTimeMenu)
	menu:AddButton("Camara Lenta / Velocidad >", "0.25x, 0.5x, Normal, 1.5x, 2x", Script():CacheMenu(QuickSlowMoMenu))

	AddSection(menu, "Clima y Atmosfera")
	menu:AddButton("Clima y Tormenta de Arena >", "Buscador + clima dinamico", Script():CacheMenu(QuickWeatherMenu))
	menu:AddButton("Calles Mojadas (Reflejos): ON", "Activa efecto asfalto mojado", function()
		if type(StartAfterRain) == "function" then pcall(StartAfterRain); SafeNotify("Calles mojadas: ON", "on") end
	end)
	menu:AddButton("Calles Mojadas (Reflejos): OFF", "Desactiva efecto asfalto mojado", function()
		if type(StopAfterRain) == "function" then pcall(StopAfterRain); SafeNotify("Calles mojadas: OFF", "off") end
	end)
	menu:AddButton("Motion Blur (Desenfoque): OFF", "Quita el desenfoque al mover camara", function()
		if type(EnableMotionBlur) == "function" then pcall(EnableMotionBlur, 0); SafeNotify("Motion Blur: OFF", "off") end
	end)
	menu:AddButton("Motion Blur (Desenfoque): ON", "Restaura desenfoque de movimiento", function()
		if type(EnableMotionBlur) == "function" then pcall(EnableMotionBlur, 1); SafeNotify("Motion Blur: ON", "on") end
	end)

	AddSection(menu, "Ciudad, Trafico y Policia")
	local spawnerIdx = menu:AddCheckbox("Trafico y Peatones (Spawner)", "Desactivalo para ciudad vacia (+FPS)", function()
		if ScriptHook.ToggleWorldSpawner then
			ScriptHook.ToggleWorldSpawner()
			local st = ScriptHook.IsWorldSpawnerEnabled and ScriptHook.IsWorldSpawnerEnabled()
			SafeNotify(st and "Trafico y Peatones: ON" or "Ciudad Vacia (Spawner OFF)")
		end
	end)
	menu:AddButton("Semaforos Globales >", "Hackea todos los semaforos", Script():CacheMenu(QuickTrafficMenu))
	menu:AddButton("Desactivar Policia (Sistema)", "La policia no te perseguira", function() FelonySystemEnable(false); SafeNotify("Policia DESACTIVADA", "off") end)
	menu:AddButton("Activar Policia (Sistema)", "Restaura el sistema de policia", function() FelonySystemEnable(true); SafeNotify("Policia ACTIVADA", "on") end)

	menu:OnUpdate(function()
		if ScriptHook.IsWorldSpawnerEnabled then
			menu:SetChecked(spawnerIdx, ScriptHook.IsWorldSpawnerEnabled())
		end
	end)
	return menu
end

table.insert(SimpleTrainerMenuItems, { "[9] Mundo y Clima", "Hora, timelapse, clima y ciudad vacia", Script():CacheMenu(WorldQuickMenu) })
