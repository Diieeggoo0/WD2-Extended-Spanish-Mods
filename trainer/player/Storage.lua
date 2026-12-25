-- player/Storage.lua - Persistent settings, Outfit Slots & QuickSave Slots (v6.2.0)
Storage = {
	Data = {
		PreviewMode3D = true,
		WarpIntoSpawnedVehicles = true,
		OutfitSlots = {},
		QuickSaveSlots = {}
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
	f:write(string.format("\tPreviewMode3D = %s,\n", tostring(self.Data.PreviewMode3D == true)))
	f:write(string.format("\tWarpIntoSpawnedVehicles = %s,\n", tostring(self.Data.WarpIntoSpawnedVehicles == true)))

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

	if tbl.PreviewMode3D ~= nil then self.Data.PreviewMode3D = (tbl.PreviewMode3D == true) end
	if tbl.WarpIntoSpawnedVehicles ~= nil then self.Data.WarpIntoSpawnedVehicles = (tbl.WarpIntoSpawnedVehicles == true) end
	if type(tbl.OutfitSlots) == "table" then self.Data.OutfitSlots = tbl.OutfitSlots end
	if type(tbl.QuickSaveSlots) == "table" then self.Data.QuickSaveSlots = tbl.QuickSaveSlots end
	return true
end

Storage:Load()
