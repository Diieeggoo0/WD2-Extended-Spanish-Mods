-- ============================================================================
-- Developer Dumper Commands (F1) - DedSec Trainer Pro v5.3.1
-- Comandos: dumpfuncs, dumpall, inspect <tabla>
-- ============================================================================

local function OpenDumpFile(filename)
	local candidates = {
		"ScriptHook/data/" .. filename,
		"bin/ScriptHook/data/" .. filename,
		"D:/[Juegos]/WATCH_DOGS2/bin/ScriptHook/data/" .. filename
	}
	for _, path in ipairs(candidates) do
		local f = io.open(path, "w")
		if f then
			return f, path
		end
	end
	return nil, nil
end

local function SortedKeys(tbl)
	local keys = {}
	if type(tbl) ~= "table" then return keys end
	for k, _ in pairs(tbl) do
		table.insert(keys, tostring(k))
	end
	table.sort(keys)
	return keys
end

local function DumpTableToFile(f, title, tbl)
	if type(tbl) ~= "table" then return 0 end
	local keys = SortedKeys(tbl)
	f:write(string.format("=== %s (%d) ===\n", title, #keys))
	for _, k in ipairs(keys) do
		local v = tbl[k]
		if v == nil then
			local nk = tonumber(k)
			if nk then v = tbl[nk] end
		end
		f:write(string.format("%s = %s\n", k, tostring(v)))
	end
	f:write("\n")
	return #keys
end

local function RunDumpFunctions()
	local f, path = OpenDumpFile("wd2_functions_dump.txt")
	if not f then
		print("[DevDumper] ERROR: No se pudo crear wd2_functions_dump.txt")
		SafeNotify("Error creando dump de funciones")
		return 0
	end

	local total = 0
	local namespaces = {
		{ "_G", _G },
		{ "ScriptHook", ScriptHook },
		{ "UI", UI },
		{ "d3d", d3d }
	}

	for _, ns in ipairs(namespaces) do
		local name, tbl = ns[1], ns[2]
		if type(tbl) == "table" then
			local funcs = {}
			for k, v in pairs(tbl) do
				if type(v) == "function" then
					table.insert(funcs, tostring(k))
				end
			end
			table.sort(funcs)
			f:write(string.format("=== %s (%d) ===\n", name, #funcs))
			for _, fn in ipairs(funcs) do
				f:write(fn .. "\n")
			end
			f:write("\n")
			total = total + #funcs
		end
	end

	f:close()
	print(string.format("[DevDumper] Guardadas %d funciones en %s", total, path))
	SafeNotify(string.format("Dump funciones: %d guardadas", total))
	return total
end

local function RunDumpAll()
	local fnCount = RunDumpFunctions()

	-- 1. Variables globales, tablas y Globals (WD2E)
	local fVars, pathVars = OpenDumpFile("wd2_globals_vars_dump.txt")
	if fVars then
		local varKeys = {}
		local tblKeys = {}
		for k, v in pairs(_G) do
			local ks = tostring(k)
			if type(v) == "table" and v ~= _G then
				local cnt = 0
				for _ in pairs(v) do cnt = cnt + 1 end
				table.insert(tblKeys, string.format("%s (table, %d keys)", ks, cnt))
			elseif type(v) ~= "function" then
				table.insert(varKeys, string.format("%s (%s) = %s", ks, type(v), tostring(v)))
			end
		end
		table.sort(tblKeys)
		table.sort(varKeys)

		fVars:write(string.format("=== TABLAS GLOBALES (%d) ===\n", #tblKeys))
		for _, line in ipairs(tblKeys) do fVars:write(line .. "\n") end
		fVars:write(string.format("\n=== VARIABLES GLOBALES (%d) ===\n", #varKeys))
		for _, line in ipairs(varKeys) do fVars:write(line .. "\n") end
		fVars:write("\n")

		if type(Globals) == "table" then
			DumpTableToFile(fVars, "Globals", Globals)
			if type(Globals.FREEROAM) == "table" then
				DumpTableToFile(fVars, "Globals.FREEROAM (WD2E)", Globals.FREEROAM)
			end
		end
		fVars:close()
		print("[DevDumper] Guardado: " .. pathVars)
	end

	-- 2. Armas y Vehiculos
	local fGear, pathGear = OpenDumpFile("wd2_weapons_vehicles_dump.txt")
	if fGear then
		DumpTableToFile(fGear, "WeaponIDs", WeaponIDs)
		DumpTableToFile(fGear, "VehicleArchetype", VehicleArchetype)
		DumpTableToFile(fGear, "ItemCarHackingRewards", ItemCarHackingRewards)
		DumpTableToFile(fGear, "ItemYacht", ItemYacht)
		fGear:close()
		print("[DevDumper] Guardado: " .. pathGear)
	end

	-- 3. Todos los Items, Ropa, Skills, Skins y Objetos
	local fItems, pathItems = OpenDumpFile("wd2_items_objects_dump.txt")
	if fItems then
		local itemTables = {}
		for k, v in pairs(_G) do
			local ks = tostring(k)
			if type(v) == "table" and (string.sub(ks, 1, 4) == "Item" or ks == "GraphicKits" or ks == "Broadcasts") then
				table.insert(itemTables, ks)
			end
		end
		table.sort(itemTables)
		for _, tName in ipairs(itemTables) do
			DumpTableToFile(fItems, tName, _G[tName])
		end
		fItems:close()
		print("[DevDumper] Guardado: " .. pathItems)
	end

	-- 4. Mundo: Clima, Facciones, Relaciones, TeleportSpots
	local fWorld, pathWorld = OpenDumpFile("wd2_world_dump.txt")
	if fWorld then
		DumpTableToFile(fWorld, "WeatherIDs", WeatherIDs)
		DumpTableToFile(fWorld, "Fractions", Fractions)
		DumpTableToFile(fWorld, "Affiliation", Affiliation)
		DumpTableToFile(fWorld, "RelationShips", RelationShips)
		if type(TeleportSpots) == "table" then
			fWorld:write(string.format("=== TeleportSpots (%d) ===\n", #TeleportSpots))
			for _, spot in ipairs(TeleportSpots) do
				local name, pos = spot[1], spot[2]
				if pos then
					fWorld:write(string.format("%s = { %.2f, %.2f, %.2f }\n", tostring(name), pos[1] or 0, pos[2] or 0, pos[3] or 0))
				end
			end
			fWorld:write("\n")
		end
		fWorld:close()
		print("[DevDumper] Guardado: " .. pathWorld)
	end

	SafeNotify("Dump COMPLETO guardado (5 archivos)")
	print(string.format("[DevDumper] Dump completo finalizado (%d funciones + vars/armas/coches/items/mundo).", fnCount))
end

ScriptHook.RegisterCommand("dumpfuncs", function()
	RunDumpFunctions()
end, {}, "Guarda todas las funciones Lua en ScriptHook/data/wd2_functions_dump.txt")

ScriptHook.RegisterCommand("dumpall", function()
	RunDumpAll()
end, {}, "Volcado DEV completo: funciones, variables, armas, vehiculos, items y mundo")

ScriptHook.RegisterCommand("inspect", function(targetName)
	local name = tostring(targetName or "")
	local val = _G[name]
	if val == nil and string.find(name, "%.") then
		local cur = _G
		for part in string.gmatch(name, "[^%.]+") do
			if type(cur) == "table" then
				cur = cur[part]
			else
				cur = nil
				break
			end
		end
		val = cur
	end
	if val == nil then
		print("[Inspect] No existe: " .. name)
		return
	end
	if type(val) ~= "table" then
		print(string.format("[Inspect] %s (%s) = %s", name, type(val), tostring(val)))
		return
	end
	local keys = SortedKeys(val)
	print(string.format("=== [Inspect] %s (%d keys, mostrando max 40) ===", name, #keys))
	local limit = math.min(#keys, 40)
	for i = 1, limit do
		local k = keys[i]
		local v = val[k]
		if v == nil and tonumber(k) then v = val[tonumber(k)] end
		print(string.format("  %s (%s) = %s", k, type(v), tostring(v)))
	end
	if #keys > 40 then
		print(string.format("  ... y %d mas (usa dumpall para ver todo en archivo)", #keys - 40))
	end
end, { { name = "nombre", type = CommandArgumentType.String } }, "Inspecciona cualquier tabla o variable global en consola (ej: inspect Globals.FREEROAM)")

ScriptHook.RegisterCommand("scanmarker", function()
	local f, path = OpenDumpFile("wd2_marker_scan.txt")
	if not f then
		print("[ScanMarker] No se pudo abrir archivo")
		return
	end
	local ok, ents = pcall(ScriptHook.GetAllEntities)
	if not ok or type(ents) ~= "table" then
		f:write("GetAllEntities no devolvio tabla\n")
		f:close()
		print("[ScanMarker] GetAllEntities fallo")
		return
	end
	local hits = 0
	local classes = {}
	for _, id in ipairs(ents) do
		local _, cls = pcall(ScriptHook.GetEntityClassName, id)
		local _, ename = pcall(GetEntityName, id)
		local cs = tostring(cls or "")
		local ns = tostring(ename or "")
		classes[cs] = (classes[cs] or 0) + 1
		local low = string.lower(cs .. " " .. ns)
		if string.find(low, "marker") or string.find(low, "gps") or string.find(low, "waypoint") or string.find(low, "map") or string.find(low, "beacon") or string.find(low, "objective") or string.find(low, "pin") then
			local _, x = pcall(GetEntityPosition, id, 0)
			local _, y = pcall(GetEntityPosition, id, 1)
			local _, z = pcall(GetEntityPosition, id, 2)
			f:write(string.format("HIT id=%s | class=%s | name=%s | pos=(%.1f, %.1f, %.1f)\n",
				tostring(id), cs, ns, x or 0, y or 0, z or 0))
			hits = hits + 1
		end
	end
	f:write(string.format("\n=== TOTAL ENTITIES: %d | HITS: %d ===\n", #ents, hits))
	for c, cnt in pairsByKeys(classes) do
		f:write(string.format("CLASS %s = %d\n", c, cnt))
	end
	f:close()
	print(string.format("[ScanMarker] %d entidades escaneadas, %d coincidencias -> %s", #ents, hits, path))
	SafeNotify(string.format("ScanMarker: %d hits", hits))
end, {}, "Escanea todas las entidades para localizar el marcador del mapa (M)")

ScriptHook.RegisterCommand("scanmissions", function()
	local f, path = OpenDumpFile("wd2_missions_scan.txt")
	if not f then
		print("[ScanMissions] No se pudo crear wd2_missions_scan.txt")
		return
	end

	DumpTableToFile(f, "Mission", Mission)
	DumpTableToFile(f, "Game", Game)
	DumpTableToFile(f, "CDominoManager", CDominoManager)
	DumpTableToFile(f, "CScriptCallbackSystem", CScriptCallbackSystem)
	DumpTableToFile(f, "LuaLibCore", LuaLibCore)
	DumpTableToFile(f, "LuaLibEvents", LuaLibEvents)

	if type(Boxes) == "table" then
		local bkeys = SortedKeys(Boxes)
		f:write(string.format("=== Boxes (%d) ===\n", #bkeys))
		for _, k in ipairs(bkeys) do
			local v = Boxes[k]
			f:write(string.format("%s = %s\n", k, tostring(v)))
			local low = string.lower(k)
			if type(v) == "table" and (string.find(low, "mission") or string.find(low, "race") or string.find(low, "objective") or string.find(low, "reward") or string.find(low, "progression") or string.find(low, "activity")) then
				for subk, subv in pairsByKeys(v) do
					f:write(string.format("    .%s (%s) = %s\n", tostring(subk), type(subv), tostring(subv)))
				end
			end
		end
		f:write("\n")
	end

	f:close()
	print("[ScanMissions] Guardado en " .. tostring(path))
	SafeNotify("ScanMissions guardado")
end, {}, "Inspecciona API real de Mission, Game, CDominoManager y Boxes")

ScriptHook.RegisterCommand("testprog", function()
	local okC, cash = pcall(GetCash)
	local okF, fol = pcall(GetFollowers)
	local okR, rep = pcall(GetCurrentReputationState)
	print("========== [Syntex Labs] DIAGNOSTICO PROGRESION ==========")
	print("GetCash()                  = " .. tostring(okC and cash or "N/A"))
	print("GetFollowers()             = " .. tostring(okF and fol or "N/A"))
	print("GetCurrentReputationState  = " .. tostring(okR and rep or "N/A"))
	print("BotnetComponent ID         = " .. tostring(ItemComponents and ItemComponents["GenericComponents.BotnetComponent"]))
	print("FollowersComponent ID      = " .. tostring(ItemComponents and ItemComponents["GenericComponents.FollowersComponent"]))
	print("Reputation_Enabled         = " .. tostring(Globals and Globals.FREEROAM and Globals.FREEROAM.Reputation_Enabled))
	print("==========================================================")
	SafeNotify("Diagnostico impreso en consola F1", "info")
end, {}, "Imprime valores reales de Cash, Followers, Reputacion e IDs en F1")
