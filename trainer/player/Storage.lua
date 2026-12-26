-- player/Storage.lua - Persistent settings, Session Auto-Save, UI, Vehicles & TPs (v7.2.0)
Storage = {
	Data = {
		UITheme = "syntex",
		UIClassicMode = false,
		UIScale = 1.0,
		UIBoldFont = true,
		ShowTelemetryHUD = false,
		AutoRestoreLastSession = true,
		AutoLoadProfile = 0,
		LastSessionStates = {},
		PreviewMode3D = true,
		WarpIntoSpawnedVehicles = true,
		OutfitSlots = {},
		QuickSaveSlots = {},
		Profiles = {},
		PinnedFavorites = {
			"save", "clear_search", "tp_reticle", "repair_veh",
			"clean_enemies", "easy_race", "photo_mode", "reset_player"
		},
		FavoriteVehicles = {},
		CustomTeleports = {},
		RecentTeleports = {},
		PoliceCareer = {
			xp = 0,
			calls = 0,
			arrests = 0,
			stops = 0,
			autoDispatch = true
		}
	}
}

local function GetStoragePath(forWrite)
	local candidates = {
		"ScriptHook/data/dedsec_settings.lua",
		"bin/ScriptHook/data/dedsec_settings.lua",
		"D:/[Juegos]/WATCH_DOGS2/bin/ScriptHook/data/dedsec_settings.lua"
	}
	for _, p in ipairs(candidates) do
		local f = io.open(p, forWrite and "w" or "r")
		if f then
			f:close()
			return p
		end
	end
	return nil
end

local function EscapeStr(s)
	return string.format("%q", tostring(s or ""))
end

function Storage:Save()
	local path = GetStoragePath(true)
	if not path then return false end
	local f = io.open(path, "w")
	if not f then return false end

	f:write("return {\n")
	f:write(string.format("\tUITheme = %s,\n", EscapeStr(self.Data.UITheme or "dedsec")))
	f:write(string.format("\tUIClassicMode = %s,\n", tostring(self.Data.UIClassicMode == true)))
	f:write(string.format("\tUIScale = %.2f,\n", tonumber(self.Data.UIScale) or 1.0))
	f:write(string.format("\tUIBoldFont = %s,\n", tostring(self.Data.UIBoldFont ~= false)))
	f:write(string.format("\tShowTelemetryHUD = %s,\n", tostring(self.Data.ShowTelemetryHUD == true)))
	f:write(string.format("\tAutoRestoreLastSession = %s,\n", tostring(self.Data.AutoRestoreLastSession ~= false)))
	f:write(string.format("\tAutoLoadProfile = %d,\n", math.floor(tonumber(self.Data.AutoLoadProfile) or 0)))
	f:write(string.format("\tPreviewMode3D = %s,\n", tostring(self.Data.PreviewMode3D == true)))
	f:write(string.format("\tWarpIntoSpawnedVehicles = %s,\n", tostring(self.Data.WarpIntoSpawnedVehicles == true)))

	f:write("\tLastSessionStates = {\n")
	if type(self.Data.LastSessionStates) == "table" then
		for k, v in pairs(self.Data.LastSessionStates) do
			if type(k) == "string" then
				if type(v) == "boolean" then
					f:write(string.format("\t\t[%s] = %s,\n", EscapeStr(k), tostring(v)))
				elseif type(v) == "number" then
					f:write(string.format("\t\t[%s] = %d,\n", EscapeStr(k), math.floor(v)))
				end
			end
		end
	end
	f:write("\t},\n")

	f:write("\tOutfitSlots = {\n")
	for i = 1, 5 do
		local s = self.Data.OutfitSlots[i]
		if type(s) == "table" and s.model then
			f:write(string.format("\t\t[%d] = { name = %s, model = %s },\n", i, EscapeStr(s.name), EscapeStr(s.model)))
		end
	end
	f:write("\t},\n")

	f:write("\tQuickSaveSlots = {\n")
	for i = 1, 3 do
		local q = self.Data.QuickSaveSlots[i]
		if type(q) == "table" and q[1] and q[2] and q[3] then
			f:write(string.format("\t\t[%d] = { %.4f, %.4f, %.4f },\n", i, q[1], q[2], q[3]))
		end
	end
	f:write("\t},\n")

	f:write("\tProfiles = {\n")
	for i = 1, 3 do
		local pr = self.Data.Profiles[i]
		if type(pr) == "table" and type(pr.states) == "table" then
			f:write(string.format("\t\t[%d] = {\n", i))
			f:write(string.format("\t\t\tname = %s,\n", EscapeStr(pr.name or ("Perfil " .. i))))
			if type(pr.outfit) == "string" and pr.outfit ~= "" then
				f:write(string.format("\t\t\toutfit = %s,\n", EscapeStr(pr.outfit)))
			end
			f:write("\t\t\tstates = {\n")
			for sk, sv in pairs(pr.states) do
				if type(sk) == "string" and type(sv) == "boolean" then
					f:write(string.format("\t\t\t\t[%s] = %s,\n", EscapeStr(sk), tostring(sv)))
				end
			end
			f:write("\t\t\t}\n")
			f:write("\t\t},\n")
		end
	end
	f:write("\t},\n")

	f:write("\tPinnedFavorites = {\n")
	if type(self.Data.PinnedFavorites) == "table" then
		for _, id in ipairs(self.Data.PinnedFavorites) do
			if type(id) == "string" then
				f:write(string.format("\t\t%s,\n", EscapeStr(id)))
			end
		end
	end
	f:write("\t},\n")

	f:write("\tFavoriteVehicles = {\n")
	if type(self.Data.FavoriteVehicles) == "table" then
		for _, fv in ipairs(self.Data.FavoriteVehicles) do
			if type(fv) == "table" and fv.name then
				if type(fv.archetype) == "string" and fv.archetype ~= "" then
					f:write(string.format("\t\t{ name = %s, archetype = %s },\n", EscapeStr(fv.name), EscapeStr(fv.archetype)))
				elseif fv.hash ~= nil then
					f:write(string.format("\t\t{ name = %s, hash = %s },\n", EscapeStr(fv.name), tostring(fv.hash)))
				end
			end
		end
	end
	f:write("\t},\n")

	f:write("\tCustomTeleports = {\n")
	if type(self.Data.CustomTeleports) == "table" then
		for _, ct in ipairs(self.Data.CustomTeleports) do
			if type(ct) == "table" and ct.name and ct.x and ct.y and ct.z then
				f:write(string.format("\t\t{ name = %s, x = %.4f, y = %.4f, z = %.4f },\n", EscapeStr(ct.name), ct.x, ct.y, ct.z))
			end
		end
	end
	f:write("\t},\n")

	f:write("\tRecentTeleports = {\n")
	if type(self.Data.RecentTeleports) == "table" then
		for _, rt in ipairs(self.Data.RecentTeleports) do
			if type(rt) == "table" and rt.name and rt.x and rt.y and rt.z then
				f:write(string.format("\t\t{ name = %s, x = %.4f, y = %.4f, z = %.4f },\n", EscapeStr(rt.name), rt.x, rt.y, rt.z))
			end
		end
	end
	f:write("\t},\n")

	local pc = type(self.Data.PoliceCareer) == "table" and self.Data.PoliceCareer or {}
	f:write("\tPoliceCareer = {\n")
	f:write(string.format("\t\txp = %d,\n", math.floor(tonumber(pc.xp) or 0)))
	f:write(string.format("\t\tcalls = %d,\n", math.floor(tonumber(pc.calls) or 0)))
	f:write(string.format("\t\tarrests = %d,\n", math.floor(tonumber(pc.arrests) or 0)))
	f:write(string.format("\t\tstops = %d,\n", math.floor(tonumber(pc.stops) or 0)))
	f:write(string.format("\t\tautoDispatch = %s\n", tostring(pc.autoDispatch ~= false)))
	f:write("\t}\n")

	f:write("}\n")
	f:close()
	return true
end

function Storage:Load()
	local path = GetStoragePath(false)
	if not path then return false end
	local fn = loadfile(path)
	if not fn then return false end
	local ok, tbl = pcall(fn)
	if not ok or type(tbl) ~= "table" then return false end

	if type(tbl.UITheme) == "string" and tbl.UITheme ~= "" then self.Data.UITheme = tbl.UITheme end
	if tbl.UIClassicMode ~= nil then self.Data.UIClassicMode = (tbl.UIClassicMode == true) end
	if tonumber(tbl.UIScale) ~= nil then
		local sc = tonumber(tbl.UIScale)
		if sc >= 0.75 and sc <= 1.35 then self.Data.UIScale = sc end
	end
	if tbl.UIBoldFont ~= nil then self.Data.UIBoldFont = (tbl.UIBoldFont == true) end
	if tbl.ShowTelemetryHUD ~= nil then self.Data.ShowTelemetryHUD = (tbl.ShowTelemetryHUD == true) end
	if tbl.AutoRestoreLastSession ~= nil then self.Data.AutoRestoreLastSession = (tbl.AutoRestoreLastSession == true) end
	if tonumber(tbl.AutoLoadProfile) ~= nil then self.Data.AutoLoadProfile = math.floor(tonumber(tbl.AutoLoadProfile)) end
	if type(tbl.LastSessionStates) == "table" then self.Data.LastSessionStates = tbl.LastSessionStates end
	if tbl.PreviewMode3D ~= nil then self.Data.PreviewMode3D = (tbl.PreviewMode3D == true) end
	if tbl.WarpIntoSpawnedVehicles ~= nil then self.Data.WarpIntoSpawnedVehicles = (tbl.WarpIntoSpawnedVehicles == true) end
	if type(tbl.OutfitSlots) == "table" then self.Data.OutfitSlots = tbl.OutfitSlots end
	if type(tbl.QuickSaveSlots) == "table" then self.Data.QuickSaveSlots = tbl.QuickSaveSlots end
	if type(tbl.Profiles) == "table" then self.Data.Profiles = tbl.Profiles end
	if type(tbl.PinnedFavorites) == "table" and #tbl.PinnedFavorites > 0 then
		self.Data.PinnedFavorites = tbl.PinnedFavorites
	end
	if type(tbl.FavoriteVehicles) == "table" then self.Data.FavoriteVehicles = tbl.FavoriteVehicles end
	if type(tbl.CustomTeleports) == "table" then self.Data.CustomTeleports = tbl.CustomTeleports end
	if type(tbl.RecentTeleports) == "table" then self.Data.RecentTeleports = tbl.RecentTeleports end
	if type(tbl.PoliceCareer) == "table" then
		self.Data.PoliceCareer = {
			xp = math.floor(tonumber(tbl.PoliceCareer.xp) or 0),
			calls = math.floor(tonumber(tbl.PoliceCareer.calls) or 0),
			arrests = math.floor(tonumber(tbl.PoliceCareer.arrests) or 0),
			stops = math.floor(tonumber(tbl.PoliceCareer.stops) or 0),
			autoDispatch = (tbl.PoliceCareer.autoDispatch ~= false)
		}
	end
	return true
end

Storage:Load()
