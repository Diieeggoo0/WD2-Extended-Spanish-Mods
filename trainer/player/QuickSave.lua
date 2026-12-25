-- player/QuickSave.lua - 3-slot position Quick Save / Quick Load (v5.3.0)
local QuickSaveSlots = (Storage and Storage.Data and Storage.Data.QuickSaveSlots) or {}
Script().QuickSaveSlots = QuickSaveSlots

local function ValidateSlot(slot)
	local n = tonumber(slot)
	if not n or n < 1 or n > 3 then
		return nil
	end
	return math.floor(n)
end

function QuickSave(slot)
	local idx = ValidateSlot(slot)
	if not idx then
		SafeNotify("Slot invalido: usa 1, 2 o 3")
		return false
	end

	local okPly, plyId = pcall(GetLocalPlayerEntityId)
	if not okPly or not plyId or plyId == GetInvalidEntityId() then
		SafeNotify("Jugador no disponible")
		return false
	end

	local okX, x = pcall(GetEntityPosition, plyId, 0)
	local okY, y = pcall(GetEntityPosition, plyId, 1)
	local okZ, z = pcall(GetEntityPosition, plyId, 2)
	if not (okX and okY and okZ) then
		SafeNotify("Error leyendo coordenadas")
		return false
	end

	QuickSaveSlots[idx] = { x, y, z }
	if Storage then
		Storage.Data.QuickSaveSlots = QuickSaveSlots
		Storage:Save()
	end
	SafeNotify(string.format("QuickSave %d guardado en disco", idx))
	return true
end

function QuickLoad(slot)
	local idx = ValidateSlot(slot)
	if not idx then
		SafeNotify("Slot invalido: usa 1, 2 o 3")
		return false
	end

	local pos = QuickSaveSlots[idx]
	if not pos then
		SafeNotify("QuickSave " .. tostring(idx) .. " vacio")
		return false
	end

	local okPly, plyId = pcall(GetLocalPlayerEntityId)
	if not okPly or not plyId or plyId == GetInvalidEntityId() then
		SafeNotify("Jugador no disponible")
		return false
	end

	pcall(ScriptHook.Teleport, pos[1], pos[2], pos[3])
	SafeNotify("QuickLoad Slot " .. tostring(idx) .. " OK")
	return true
end
