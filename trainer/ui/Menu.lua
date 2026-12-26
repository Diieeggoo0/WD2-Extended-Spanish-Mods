-- ============================================================================
-- DedSec Trainer Pro v7.0 - Red Engine x DedSec Pro UI Engine (Nomad r185 d3d)
-- Arquitectura single-table M para 1 solo upvalue por funcion (Disrupt Lua 5.1)
-- ============================================================================
include("Theme.lua")
include("Font.lua")

if DedSecTheme.classic then return end

local M = {
	T = DedSecTheme,
	nativeUI = DedSecNativeUI or UI,
	script = Script(),
	current = nil,
	path = {},
	last = nil,
	lastPath = {},
	k = 1,
	vpW = 1920,
	vpH = 1080,
	inputOpen = false,
	inputClosed = 0,
	confirm = nil,
	toasts = {},
	widthCache = {},
	widthCacheCount = 0,
	hudT = 0,
	hudX = 0,
	hudY = 0,
	hudZ = 0,
	hudKmh = 0,
	hudInVeh = false,
	hudHour = 12,
	hudMin = 0,
	hudReady = false,
	CHAR = "[%z\1-\127\194-\244][\128-\191]*",
	DANGER = { "resetear", "game over", "abortar", "fallar", "explotar", "borrar", "eliminar" },
	WORDS = {
		Rapidas = "R\195\161pidas", Rapido = "R\195\161pido", Atras = "Atr\195\161s",
		Municion = "Munici\195\179n", Vehiculo = "Veh\195\173culo", Vehiculos = "Veh\195\173culos",
		Armeria = "Armer\195\173a", Busqueda = "B\195\186squeda", Camara = "C\195\161mara",
		Camaras = "C\195\161maras", Policia = "Polic\195\173a", Bateria = "Bater\195\173a",
		Reparacion = "Reparaci\195\179n", Mision = "Misi\195\179n", Misiones = "Misiones",
		Clasicos = "Cl\195\161sicos", Dia = "D\195\173a", Matricula = "Matr\195\173cula",
		Menu = "Men\195\186", Trafico = "Tr\195\161fico", Automatico = "Autom\195\161tico",
		Instantaneo = "Instant\195\161neo", Maxima = "M\195\161xima", Accion = "Acci\195\179n",
		Acciones = "Acciones", Boton = "Bot\195\179n", Telefono = "Tel\195\169fono",
		Fisicas = "F\195\173sicas", Autonomo = "Aut\195\179nomo", Faccion = "Facci\195\179n",
		RAPIDAS = "R\195\129PIDAS", ARMERIA = "ARMER\195\141A", CAMARA = "C\195\129MARA",
		CAMARAS = "C\195\129MARAS", CLASICOS = "CL\195\129SICOS", POLICIA = "POLIC\195\141A",
		MATRICULA = "MATR\195\141CULA", ACCION = "ACCI\195\147N", MUNICION = "MUNICI\195\147N",
		BUSQUEDA = "B\195\154SQUEDA", VEHICULO = "VEH\195\141CULO",
	},
}

DedSecNativeUI = M.nativeUI
DedSecSubmenus = setmetatable({}, { __mode = "k" })

function M.pretty(s)
	s = tostring(s or ""):gsub("^%s*%[%d+%]%s*", ""):gsub("^[<>]+%s*", "")
	return (s:gsub("%a+", M.WORDS))
end

function M.trim(s)
	return tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

----------------------------------------------------------------------
-- Toasts estilo Red Engine (esquina superior derecha)
----------------------------------------------------------------------
function DedSecNotify(msg, kind)
	local txt = M.trim(msg)
	if txt == "" then return end
	if not kind then
		local low = txt:lower()
		if low:find(": on", 1, true) or low:find("activad", 1, true) or low:find("guardad", 1, true)
			or low:find("reparad", 1, true) or low:find("confirmad", 1, true) then
			kind = "on"
		elseif low:find(": off", 1, true) or low:find("desactivad", 1, true) or low:find("cancelad", 1, true) then
			kind = "off"
		elseif low:find("error", 1, true) or low:find("no se pudo", 1, true)
			or low:find("requiere", 1, true) or low:find("primero", 1, true) then
			kind = "danger"
		else
			kind = "info"
		end
	end
	table.insert(M.toasts, 1, {
		text = M.pretty(txt),
		kind = kind,
		t0 = os.clock(),
		ttl = M.T.toastDuration or 2.6,
	})
	while #M.toasts > (M.T.toastMax or 3) do
		table.remove(M.toasts)
	end
end

----------------------------------------------------------------------
-- Objeto Menu (API 100% compatible con UI.SimpleMenu + extensiones)
----------------------------------------------------------------------
local Menu = {}
Menu.__index = Menu
M.Menu = Menu

function M.newMenu()
	return setmetatable({
		title = "DedSec",
		items = {},
		sel = 1,
		top = 1,
		filter = "",
	}, M.Menu)
end

local function addItem(self, item)
	self.items[#self.items + 1] = item
	return #self.items
end

function Menu:SetTitle(t) self.title = tostring(t or "") end
function Menu:GetTitle() return self.title end

function Menu:AddButton(text, hint, fn)
	if type(hint) ~= "string" then fn, hint = fn or hint, "" end
	return addItem(self, { text = text, hint = hint, fn = fn })
end

function Menu:AddDangerButton(text, hint, fn)
	if type(hint) ~= "string" then fn, hint = fn or hint, "" end
	return addItem(self, { text = text, hint = hint, fn = fn, danger = true })
end

function Menu:AddCheckbox(text, hint, fn)
	if type(hint) ~= "string" then fn, hint = fn or hint, "" end
	return addItem(self, { text = text, hint = hint, fn = fn, check = true, checked = false })
end

function Menu:AddSearch(text, hint)
	return addItem(self, { text = text, hint = hint or "", search = true })
end

function Menu:AddSeparator(title)
	return addItem(self, { text = tostring(title or ""), sep = true })
end

function Menu:SetChecked(i, v)
	if self.items[i] then self.items[i].checked = v and true or false end
end
function Menu:IsChecked(i)
	return self.items[i] ~= nil and self.items[i].checked == true
end
function Menu:SetEntryEnabled(i, v)
	if self.items[i] then self.items[i].disabled = not v end
end
function Menu:IsEntryEnabled(i)
	return self.items[i] ~= nil and not self.items[i].disabled
end
function Menu:SetEntryText(i, t)
	if self.items[i] then self.items[i].text = t end
end
function Menu:OnUpdate(fn) self.update = fn end
function Menu:IsActive() return M.current == self end

function Menu:Activate()
	if type(self) ~= "table" or getmetatable(self) ~= M.Menu then return end
	M.confirm = nil
	for i = 1, #M.path do
		if M.path[i] == self then
			while #M.path >= i do table.remove(M.path) end
			break
		end
	end
	if M.current and M.current ~= self then
		if self == SimpleTrainerMenu then
			M.path = {}
		else
			M.path[#M.path + 1] = M.current
		end
	end
	M.current = self
end

function Menu:Deactivate()
	if M.current then M.current, M.path, M.confirm = nil, {}, nil end
end

function Menu:Toggle()
	if type(self) ~= "table" or getmetatable(self) ~= M.Menu then return end
	if M.last and (type(M.last) ~= "table" or getmetatable(M.last) ~= M.Menu) then
		M.last, M.lastPath = nil, {}
	end
	M.inputOpen = false
	if M.current then
		M.last, M.lastPath = M.current, M.path
		self:Deactivate()
	else
		M.current, M.path = M.last or self, M.lastPath
	end
end

----------------------------------------------------------------------
-- Entrada de texto nativa
----------------------------------------------------------------------
function M.closedInput()
	M.inputOpen = false
	M.inputClosed = os.clock()
end

function M.textInput(title, arg)
	M.inputOpen = true
	if type(arg) == "function" then
		return M.nativeUI.SimpleTextInput(title, function(...) M.closedInput(); arg(...) end)
	end
	local inp = M.nativeUI.SimpleTextInput(title, tostring(arg or ""))
	return {
		OnSubmit = function(_, fn) inp:OnSubmit(function(...) M.closedInput(); fn(...) end) end,
		Activate = function() if inp and inp.Activate then inp:Activate() end end,
	}
end

UI = setmetatable({ SimpleMenu = M.newMenu, SimpleTextInput = M.textInput }, { __index = M.nativeUI })

----------------------------------------------------------------------
-- Navegacion, filtros y separadores
----------------------------------------------------------------------
function M.isRedundantRootBack(it, depth1)
	if not depth1 or not it or it.check or it.search or it.sep then return false end
	local low = tostring(it.text or ""):lower()
	if (low:find("<<", 1, true) or low:find("atras", 1, true) or low:find("volver", 1, true))
		and low:find("principal", 1, true) then
		return true
	end
	return false
end

function M.hasSearchItem(menu)
	for _, it in ipairs(menu.items) do
		if it.search then return true end
	end
	return false
end

function M.visible(menu, hideRootBack)
	local list, after = {}, false
	local f = (menu.filter or ""):lower()
	local hasExplicitSearch = M.hasSearchItem(menu)
	for i, it in ipairs(menu.items) do
		if not M.isRedundantRootBack(it, hideRootBack) then
			if it.sep then
				if f == "" then list[#list + 1] = i end
			elseif f == "" then
				list[#list + 1] = i
			elseif hasExplicitSearch then
				if not after or tostring(it.text):lower():find(f, 1, true) then
					list[#list + 1] = i
				end
			else
				local low = tostring(it.text or ""):lower()
				if low:find(f, 1, true) or tostring(it.hint or ""):lower():find(f, 1, true) then
					list[#list + 1] = i
				end
			end
		end
		if it.search then after = true end
	end
	return list
end

function M.isSelectable(menu, list, pos)
	local idx = list[pos]
	if not idx then return false end
	local it = menu.items[idx]
	return it ~= nil and not it.sep
end

function M.findNearestSelectable(menu, list, startPos, dir)
	local n = #list
	if n == 0 then return 1 end
	local p = math.max(1, math.min(n, startPos))
	if M.isSelectable(menu, list, p) then return p end
	local step = (dir and dir < 0) and -1 or 1
	for offset = 1, n do
		local c = ((p - 1 + offset * step) % n) + 1
		if M.isSelectable(menu, list, c) then return c end
	end
	return p
end

function M.clamp(menu, list, dir)
	local n = #list
	if n == 0 then
		menu.sel, menu.top = 1, 1
		return
	end
	if menu.sel > n then menu.sel = n end
	if menu.sel < 1 then menu.sel = 1 end
	menu.sel = M.findNearestSelectable(menu, list, menu.sel, dir)
	if menu.sel < menu.top then menu.top = menu.sel end
	if menu.sel >= menu.top + M.T.rows then menu.top = menu.sel - M.T.rows + 1 end
	if menu.sel > 1 and menu.top == menu.sel then
		local prevIdx = list[menu.sel - 1]
		if prevIdx and menu.items[prevIdx] and menu.items[prevIdx].sep then
			menu.top = menu.sel - 1
		end
	end
	local maxTop = math.max(1, n - M.T.rows + 1)
	if menu.top > maxTop then menu.top = maxTop end
	if menu.top < 1 then menu.top = 1 end
end

function M.selectableStats(menu, list)
	local total, rank = 0, 0
	for pos = 1, #list do
		local it = menu.items[list[pos]]
		if it and not it.sep then
			total = total + 1
			if pos == menu.sel then rank = total end
		end
	end
	if rank == 0 and total > 0 then rank = 1 end
	return rank, total
end

function M.busy()
	return not M.current or M.inputOpen or (os.clock() - M.inputClosed < 0.25)
end

function M.isDepthOne(menu)
	return menu ~= SimpleTrainerMenu and #M.path == 1 and M.path[1] == SimpleTrainerMenu
end

function M.isDanger(it)
	if not it or it.check or it.sep or it.search or DedSecSubmenus[it.fn] then return false end
	if it.danger then return true end
	local s = tostring(it.text or ""):lower()
	for _, w in ipairs(M.DANGER) do
		if s:find(w, 1, true) then return true end
	end
	return false
end

function M.move(d, wrap)
	if M.busy() or M.confirm then return end
	local menu = M.current
	local list = M.visible(menu, M.isDepthOne(menu))
	local n = #list
	if n == 0 then return end
	local step = (d < 0) and -1 or 1
	local s = menu.sel
	for _ = 1, n do
		s = s + d
		if wrap then
			s = ((s - 1) % n) + 1
		else
			if s < 1 then s = 1; break end
			if s > n then s = n; break end
		end
		if M.isSelectable(menu, list, s) then break end
		d = step
	end
	menu.sel = s
	M.clamp(menu, list, step)
end

function M.run(menu, it, index)
	local fn = function()
		if it.check then
			it.checked = not it.checked
			if it.fn then it.fn(menu, it.text, it.hint, index, it.checked) end
		elseif getmetatable(it.fn) == M.Menu then
			it.fn:Activate()
		elseif it.fn then
			local result = it.fn(menu, it.text, it.hint, index)
			if getmetatable(result) == M.Menu then result:Activate() end
		end
	end
	local ok, err = xpcall(fn, function(e)
		if debug and type(debug.traceback) == "function" then
			return debug.traceback(tostring(e), 2)
		end
		return tostring(e)
	end)
	if not ok then
		print(string.format("[DedSec UI] %s -> %s: %s", tostring(menu and menu.title), tostring(it and it.text), tostring(err)))
		DedSecNotify("Error: revisa consola F1", "danger")
	end
end

function M.triggerSearch(menu)
	local prompt = "Buscar en " .. M.pretty(menu.title)
	for _, it in ipairs(menu.items) do
		if it.search then
			prompt = M.pretty(it.text)
			break
		end
	end
	M.textInput(prompt, function(ok, txt)
		if ok then
			menu.filter = M.trim(tostring(txt or ""))
			menu.top, menu.sel = 1, 1
		end
	end)
	return true
end

function M.selectItem()
	if M.busy() then return end
	if M.confirm then
		local c = M.confirm
		M.confirm = nil
		if c.yes then M.run(c.menu, c.item, c.index) end
		return
	end
	local menu = M.current
	local list = M.visible(menu, M.isDepthOne(menu))
	local index = list[menu.sel]
	local it = menu.items[index or 0]
	if not it or it.disabled or it.sep then return end
	if it.search then
		M.textInput(M.pretty(it.text), function(ok, txt)
			if ok then menu.filter, menu.top, menu.sel = tostring(txt or ""), 1, 1 end
		end)
	elseif M.isDanger(it) then
		M.confirm = { menu = menu, item = it, index = index, yes = false }
	else
		M.run(menu, it, index)
	end
end

function M.back()
	if M.busy() then return end
	if M.confirm then
		M.confirm = nil
	elseif M.current.filter and M.current.filter ~= "" then
		M.current.filter, M.current.top, M.current.sel = "", 1, 1
	elseif #M.path > 0 then
		M.current = table.remove(M.path)
	else
		SimpleTrainerMenu:Toggle()
	end
end

function M.side(d)
	if M.busy() then return end
	if M.confirm then
		M.confirm.yes = not M.confirm.yes
	elseif d == 1 then
		if M.current == SimpleTrainerMenu then
			M.selectItem()
		else
			local list = M.visible(M.current, M.isDepthOne(M.current))
			local it = M.current.items[list[M.current.sel] or 0]
			if it and (DedSecSubmenus[it.fn] or getmetatable(it.fn) == M.Menu or it.check) then
				M.selectItem()
			else
				M.move(M.T.rows, false)
			end
		end
	elseif d == -1 then
		if M.current ~= SimpleTrainerMenu then
			M.back()
		end
	end
end

function M.openGlobalSearch()
	M.textInput("Busqueda global (todas las categorias)", function(ok, txt)
		if not ok then return end
		local q = M.trim(tostring(txt or ""))
		if q == "" then return end
		local lowQ = q:lower()
		local res = M.newMenu()
		res:SetTitle("GLOBAL: " .. q)
		res:AddButton("<< Volver al Menu Principal", "Volver a las categorias", function()
			if SimpleTrainerMenu then SimpleTrainerMenu:Activate() end
		end)

		local seen, count = {}, 0
		local function scanMenu(sub, catTag, depth)
			if not sub or type(sub.items) ~= "table" or count >= 40 then return end
			for idx, it in ipairs(sub.items) do
				if count >= 40 then break end
				if it and not it.sep and not it.search and not M.isRedundantRootBack(it, true) then
					local rawText = tostring(it.text or "")
					local lowText = rawText:lower()
					local lowHint = tostring(it.hint or ""):lower()
					local isBack = (lowText:find("<<", 1, true) ~= nil)
					if not isBack then
						if lowText:find(lowQ, 1, true) or lowHint:find(lowQ, 1, true) then
							local key = catTag .. "|" .. rawText
							if not seen[key] then
								seen[key] = true
								count = count + 1
								local label = "[" .. catTag .. "] " .. M.pretty(rawText)
								local capturedSub, capturedIt, capturedIdx = sub, it, idx
								res:AddButton(label, it.hint or "", function()
									M.run(capturedSub, capturedIt, capturedIdx)
								end)
							end
						end
						if depth < 1 and DedSecSubmenus[it.fn] then
							local okS, child = pcall(it.fn)
							if okS and getmetatable(child) == M.Menu then
								scanMenu(child, catTag, depth + 1)
							end
						end
					end
				end
			end
		end

		if SimpleTrainerMenu and type(SimpleTrainerMenu.items) == "table" then
			for _, cat in ipairs(SimpleTrainerMenu.items) do
				if count >= 40 then break end
				if type(cat.fn) == "function" then
					local okC, sub = pcall(cat.fn)
					if okC and getmetatable(sub) == M.Menu then
						local tag = M.pretty(cat.text):gsub("%s*%b()", "")
						if #tag > 12 then tag = tag:sub(1, 12) end
						scanMenu(sub, tag, 0)
					end
				end
			end
		end

		if count == 0 then
			res:AddButton("Sin resultados para: " .. q, "Prueba otra palabra (god, tp, foto...)", function() end)
		end
		res:Activate()
	end)
end

function M.quickSearch()
	if M.busy() or M.confirm then return end
	if M.current == SimpleTrainerMenu then
		M.openGlobalSearch()
	else
		M.triggerSearch(M.current)
	end
end

local navKeys = {
	up = function() M.move(-1, true) end,
	down = function() M.move(1, true) end,
	left = function() M.side(-1) end,
	right = function() M.side(1) end,
	select = function() M.selectItem() end,
	back = function() M.back() end,
	delete = function() M.back() end,
}
for name, fn in pairs(navKeys) do
	ScriptHook.RegisterKeyHandler(name, fn)
end
pcall(function()
	ScriptHook.RegisterKeyHandler("search", function() M.quickSearch() end)
end)

----------------------------------------------------------------------
-- Primitivas de dibujo escaladas + esquinas redondeadas reales (1080p/1440p/4K)
----------------------------------------------------------------------
function M.px(v) return math.floor(v * M.k + 0.5) end

function M.rect(x, y, w, h, c)
	if w <= 0 or h <= 0 then return end
	d3d.SetColor(c[1], c[2], c[3], c[4])
	local x1, y1 = M.px(x), M.px(y)
	d3d.DrawRect(x1, y1, math.max(1, M.px(x + w) - x1), math.max(1, M.px(y + h) - y1))
end

function M.borderRect(x, y, w, h, fillCol, borderCol)
	if fillCol then M.rect(x, y, w, h, fillCol) end
	if borderCol then
		M.rect(x, y, w, 1, borderCol)
		M.rect(x, y + h - 1, w, 1, borderCol)
		M.rect(x, y, 1, h, borderCol)
		M.rect(x + w - 1, y, 1, h, borderCol)
	end
end

-- Rectangulo con esquinas redondeadas reales por scanlines + borde curvo 1px
function M.roundRect(x, y, w, h, r, fillCol, borderCol)
	if w <= 0 or h <= 0 then return end
	local rad = math.floor(math.min(r or 6, w / 2, h / 2))
	if rad <= 1 then
		M.borderRect(x, y, w, h, fillCol, borderCol)
		return
	end

	-- Relleno principal redondeado
	if fillCol then
		M.rect(x, y + rad, w, h - rad * 2, fillCol)
		for dy = 0, rad - 1 do
			local d = rad - dy - 0.5
			local inset = math.floor(rad - math.sqrt(math.max(0, rad * rad - d * d)) + 0.5)
			local sw = w - inset * 2
			if sw > 0 then
				M.rect(x + inset, y + dy, sw, 1, fillCol)
				M.rect(x + inset, y + h - 1 - dy, sw, 1, fillCol)
			end
		end
	end

	-- Borde curvo 1px
	if borderCol then
		M.rect(x, y + rad, 1, h - rad * 2, borderCol)
		M.rect(x + w - 1, y + rad, 1, h - rad * 2, borderCol)
		local prevInset = rad
		for dy = 0, rad - 1 do
			local d = rad - dy - 0.5
			local inset = math.floor(rad - math.sqrt(math.max(0, rad * rad - d * d)) + 0.5)
			if dy == 0 then
				M.rect(x + inset, y, w - inset * 2, 1, borderCol)
				M.rect(x + inset, y + h - 1, w - inset * 2, 1, borderCol)
			else
				local span = math.max(1, prevInset - inset)
				M.rect(x + inset, y + dy, span, 1, borderCol)
				M.rect(x + w - inset - span, y + dy, span, 1, borderCol)
				M.rect(x + inset, y + h - 1 - dy, span, 1, borderCol)
				M.rect(x + w - inset - span, y + h - 1 - dy, span, 1, borderCol)
			end
			prevInset = inset
		end
	end
end

function M.width(s, font)
	font = font or DedSecFont.body
	local cacheKey = (font == DedSecFont.title and "T:" or "B:") .. s
	local cached = M.widthCache[cacheKey]
	if cached then return cached end
	local w = 0
	for c in s:gmatch(M.CHAR) do
		w = w + (font.g[c] or font.g["?"])[1]
	end
	if M.widthCacheCount > 600 then
		M.widthCache, M.widthCacheCount = {}, 0
	end
	M.widthCache[cacheKey] = w
	M.widthCacheCount = M.widthCacheCount + 1
	return w
end

function M.fit(s, maxW, font)
	font = font or DedSecFont.body
	if maxW <= 12 then return "" end
	if M.width(s, font) <= maxW then return s end
	local out, w = {}, M.width("...", font)
	for c in s:gmatch(M.CHAR) do
		w = w + (font.g[c] or font.g["?"])[1]
		if w > maxW then break end
		out[#out + 1] = c
	end
	return table.concat(out) .. "..."
end

function M.wrapTwoLines(s, maxW, font)
	font = font or DedSecFont.body
	s = M.trim(s)
	if s == "" then return "", nil end
	if M.width(s, font) <= maxW then return s, nil end
	local line1, line2 = "", ""
	for word in s:gmatch("%S+") do
		local cand = (line1 == "") and word or (line1 .. " " .. word)
		if line2 == "" and M.width(cand, font) <= maxW then
			line1 = cand
		else
			line2 = (line2 == "") and word or (line2 .. " " .. word)
		end
	end
	if line1 == "" then return M.fit(s, maxW, font), nil end
	return line1, M.fit(line2, maxW, font)
end

function M.text(x, cy, s, c, font)
	if not s or s == "" then return end
	font = font or DedSecFont.body
	local y = cy - font.capTop - font.capH / 2
	local bold = (M.T and M.T.boldFont ~= false)
	local boost = bold and 0.65 or 0
	local minW = bold and 2 or 1

	if bold and c[4] and c[4] > 180 then
		d3d.SetColor(0, 0, 0, 115)
		local spen = x + 1
		for ch in s:gmatch(M.CHAR) do
			local g = font.g[ch] or font.g["?"]
			for i = 2, #g, 4 do
				local x1, y1 = M.px(spen + g[i]), M.px(y + g[i + 1] + 1)
				local rw = math.max(minW, M.px(spen + g[i] + g[i + 2] + boost) - x1)
				local rh = math.max(1, M.px(y + g[i + 1] + 1 + g[i + 3]) - y1)
				d3d.DrawRect(x1, y1, rw, rh)
			end
			spen = spen + g[1]
		end
	end

	d3d.SetColor(c[1], c[2], c[3], c[4])
	local pen = x
	for ch in s:gmatch(M.CHAR) do
		local g = font.g[ch] or font.g["?"]
		for i = 2, #g, 4 do
			local x1, y1 = M.px(pen + g[i]), M.px(y + g[i + 1])
			local rw = math.max(minW, M.px(pen + g[i] + g[i + 2] + boost) - x1)
			local rh = math.max(1, M.px(y + g[i + 1] + g[i + 3]) - y1)
			d3d.DrawRect(x1, y1, rw, rh)
		end
		pen = pen + g[1]
	end
end

function M.drawSwitch(x, cy, on)
	local T = M.T
	local w, h = 40, 20
	M.roundRect(x, cy - h / 2, w, h, 9, on and T.on or T.off, on and T.on or T.cardBorder)
	local knobX = on and (x + w - 16) or (x + 4)
	M.roundRect(knobX, cy - 6, 12, 12, 5, T.text, nil)
end

function M.chips()
	local list, sw = {}, M.script.StateWatcher
	if sw and sw:GetState("god") == true then list[#list + 1] = "DIOS" end
	if sw and sw:GetState("unlimitedAmmo") == true then list[#list + 1] = "MUNICI\195\147N" end
	if Globals and Globals.FREEROAM and Globals.FREEROAM.Trainer_InfiniteBattery == true then list[#list + 1] = "BOTNET" end
	if Globals and Globals.FREEROAM and Globals.FREEROAM.Trainer_NoRecoil == true then list[#list + 1] = "NO RECOIL" end
	if sw and sw:GetState("neverWanted") == true then list[#list + 1] = "SIN POLI" end
	if ScriptHook.HasLocalPlayerNoclip and ScriptHook.HasLocalPlayerNoclip() then list[#list + 1] = "VOLAR" end
	if M.script.VehicleGod == true then list[#list + 1] = "VEH GOD" end
	if type(DedSecIsPhotoModeActive) == "function" and DedSecIsPhotoModeActive() then list[#list + 1] = "FOTO" end
	return list
end

function M.categoryHasActive(label)
	local low = tostring(label or ""):lower()
	local sw = M.script.StateWatcher
	local fr = Globals and Globals.FREEROAM
	if low:find("acciones", 1, true) then
		return (sw and (sw:GetState("god") == true or sw:GetState("unlimitedAmmo") == true or sw:GetState("neverWanted") == true))
			or (fr and (fr.Trainer_InfiniteBattery == true or fr.Trainer_NoRecoil == true or fr.Trainer_DroneCooldown == true))
			or (ScriptHook.HasLocalPlayerNoclip and ScriptHook.HasLocalPlayerNoclip())
	elseif low:find("poderes", 1, true) then
		return fr ~= nil and (fr.ctOSChaos_Toggle == 1 or fr.First_Person_Enabled == 1 or fr.Focus_Enabled == 1)
	elseif low:find("garaje", 1, true) then
		return M.script.VehicleGod == true or (sw and sw:GetState("autoRepair") == true)
	elseif low:find("mundo", 1, true) then
		return ScriptHook.IsWorldSpawnerEnabled ~= nil and ScriptHook.IsWorldSpawnerEnabled() == false
	elseif low:find("personaje", 1, true) then
		return (type(DedSecIsPhotoModeActive) == "function" and DedSecIsPhotoModeActive())
			or (ScriptHook.HasLocalPlayerFreeCamera ~= nil and ScriptHook.HasLocalPlayerFreeCamera())
	end
	return false
end

function M.preview(root)
	local list = M.visible(root, false)
	local it = root.items[list[root.sel] or 0]
	if not it or type(it.fn) ~= "function" then return nil end
	if DedSecSubmenus[it.fn] then
		local ok, m = pcall(it.fn)
		if ok and getmetatable(m) == M.Menu then return m end
	else
		if M.previewSel ~= root.sel or not M.previewMenu then
			local ok, m = pcall(it.fn)
			if ok and getmetatable(m) == M.Menu then
				M.previewSel = root.sel
				M.previewMenu = m
			end
		end
		return M.previewMenu
	end
end

function M.drawRows(menu, list, x, y, w, focus)
	local T = M.T
	local body = DedSecFont.body
	local rBtn = T.rBtn or 6
	local count = math.min(T.rows, #list)
	for row = 0, count - 1 do
		local pos = (focus and menu.top or 1) + row
		local idx = list[pos]
		local it = idx and menu.items[idx]
		if not it then break end

		local ry = y + row * T.rowH
		local cy = ry + T.rowH / 2

		if it.sep then
			local secLabel = string.upper(M.pretty(it.text))
			local lw = M.width(secLabel, body)
			M.roundRect(x + 2, cy - 1, 6, 6, 2, T.accent, nil)
			M.text(x + 14, cy + 2, secLabel, T.accent, body)
			local lineX = x + lw + 24
			if lineX < x + w - 6 then
				M.rect(lineX, cy + 2, (x + w - 6) - lineX, 1, T.line)
			end
		else
			local sel = focus and (pos == menu.sel)
			local danger = M.isDanger(it)
			if sel then
				local cardBg = danger and T.dangerBg or T.sel
				local cardBdr = danger and T.danger or T.selBorder
				M.roundRect(x, ry + 2, w, T.rowH - 4, rBtn, cardBg, cardBdr)
			elseif row < count - 1 then
				M.rect(x + 10, ry + T.rowH - 1, w - 20, 1, T.line)
			end

			local right = x + w - 12
			local label = tostring(it.text or "")
			local tagged = label:match("^%[ON%]%s*")
			if tagged then label = label:sub(#tagged + 1) end

			if it.check or tagged then
				M.drawSwitch(right - 40, cy, (tagged ~= nil) or (it.checked == true))
				right = right - 52
			elseif it.search then
				local pillTxt = (menu.filter and menu.filter ~= "") and ("Filtro: " .. menu.filter) or "Tab / Enter: Buscar"
				pillTxt = M.fit(pillTxt, 170, body)
				local pw = M.width(pillTxt, body) + 18
				M.roundRect(right - pw, cy - 11, pw, 22, 6, T.accentDark, T.accent)
				M.text(right - pw + 9, cy, pillTxt, T.accent, body)
				right = right - pw - 10
			elseif DedSecSubmenus[it.fn] or getmetatable(it.fn) == M.Menu then
				M.text(right - M.width(">", body), cy, ">", sel and T.accent or T.dim, body)
				right = right - 22
			elseif danger then
				local bw = M.width("!", body) + 12
				M.roundRect(right - bw, cy - 10, bw, 20, 5, T.dangerBg, T.danger)
				M.text(right - bw + 6, cy, "!", T.danger, body)
				right = right - bw - 10
			end

			local txtCol = it.disabled and T.muted or (danger and (sel and T.text or T.danger) or (sel and T.text or (focus and T.text or T.dim)))
			M.text(x + 14, cy, M.fit(M.pretty(label), right - (x + 14), body), txtCol, body)
		end
	end
end

-- Logo vectorial oficial de Syntex Labs (Hexagono Carbon + Borde Esmeralda + S Origami)
function M.drawSyntexLogo(x, y, s)
	local T = M.T
	local em = T.accent
	local dark = { 13, 17, 19, 255 }
	local white = { 242, 244, 240, 255 }
	local silver = { 188, 194, 192, 255 }
	local half = math.floor(s / 2)
	local tip = math.floor(s * 0.24)

	-- Hexagono exterior (borde esmeralda) + interior carbon
	for dy = 0, s - 1 do
		local inset = 0
		if dy < tip then
			inset = math.floor((tip - dy) * (half / tip))
		elseif dy >= s - tip then
			inset = math.floor((dy - (s - tip - 1)) * (half / tip))
		end
		local w = s - inset * 2
		if w > 0 then
			M.rect(x + inset, y + dy, w, 1, em)
			if dy >= 2 and dy <= s - 3 and w > 4 then
				M.rect(x + inset + 2, y + dy, w - 4, 1, dark)
			end
		end
	end

	-- S origami geometrica centrada (blanco + pliegues plata + acentos esmeralda)
	local sx = x + math.floor(s * 0.28)
	local sy = y + math.floor(s * 0.24)
	local sw = math.floor(s * 0.44)
	local bar = math.max(3, math.floor(s * 0.14))
	-- Barra superior blanca
	M.rect(sx, sy, sw, bar, white)
	-- Tramo vertical izquierdo plata
	M.rect(sx, sy + bar, bar, bar, silver)
	-- Barra central blanca + acentos esmeralda
	M.rect(sx, sy + bar * 2, sw, bar, white)
	M.rect(sx, sy + bar * 2, bar - 1, bar, em)
	M.rect(sx + sw - bar + 1, sy + bar * 2, bar - 1, bar, em)
	-- Tramo vertical derecho plata
	M.rect(sx + sw - bar, sy + bar * 3, bar, bar, silver)
	-- Barra inferior blanca
	M.rect(sx, sy + bar * 4, sw, bar, white)
end

----------------------------------------------------------------------
-- Dibujado principal RedEngine Rounded UI (Branding oficial Syntex Labs)
----------------------------------------------------------------------
function M.drawMenu()
	local T = M.T
	local root = SimpleTrainerMenu
	local menu = M.current
	if type(root) ~= "table" or type(menu) ~= "table" then
		M.current = (type(root) == "table") and root or nil
		return
	end

	if type(root.update) == "function" then pcall(root.update) end
	if menu ~= root and type(menu.update) == "function" then pcall(menu.update) end

	local rootList = M.visible(root, false)
	local depth1 = M.isDepthOne(menu)
	local list = M.visible(menu, depth1)
	M.clamp(menu, list)

	local x, y = T.x, T.y
	local body, big = DedSecFont.body, DedSecFont.title
	local w = T.sideW + T.mainW
	local bodyH = T.subH + T.rows * T.rowH + 18
	local h = T.headerH + bodyH + T.footerH
	local rWin, rPanel, rBtn = T.rWin or 12, T.rPanel or 8, T.rBtn or 6

	-- Ventana principal redondeada limpia (SIN fondo gris que sobresalga)
	M.roundRect(x, y, w, h, rWin, T.bg, T.border)

	-- CABECERA OFICIAL SYNTEX LABS
	local hc = y + T.headerH / 2
	M.drawSyntexLogo(x + 15, hc - 18, 36)

	M.text(x + 60, hc - 7, "SYNTEX LABS", T.text, big)
	local verTxt = T.version or "v7.6"
	local verW = M.width(verTxt, body) + 12
	local titleEnd = x + 60 + M.width("SYNTEX LABS", big) + 8
	M.roundRect(titleEnd, hc - 15, verW, 18, 5, T.accentDark, T.accent)
	M.text(titleEnd + 6, hc - 6, verTxt, T.accent, body)
	M.text(x + 60, hc + 12, "DEDSEC TRAINER PRO", T.accent, body)

	-- Chips redondeados de estados activos en cabecera
	local right = x + w - 16
	local onG = T.onGreen or T.on
	for _, tag in ipairs(M.chips()) do
		local tw = M.width(tag, body) + 22
		if right - tw < titleEnd + verW + 16 then break end
		M.roundRect(right - tw, hc - 11, tw, 22, 6, T.onBg, onG)
		M.roundRect(right - tw + 6, hc - 2, 5, 5, 2, onG, nil)
		M.text(right - tw + 15, hc, tag, T.text, body)
		right = right - tw - 6
	end

	y = y + T.headerH
	M.rect(x + 12, y, w - 24, 1, T.line)

	-- SIDEBAR IZQUIERDA (estilo RedEngine con pill de busqueda + pills redondeadas)
	local sideFocus = (menu == root)
	-- Pill "Tab: Buscar global..." estilo RedEngine "Find a page"
	M.roundRect(x + 12, y + 8, T.sideW - 22, 26, 7, T.panel, T.cardBorder)
	M.roundRect(x + 20, y + 17, 7, 7, 3, T.accent, nil)
	M.text(x + 33, y + 21, "Tab: Buscar global...", T.dim, body)

	for row = 0, math.min(T.rows, #rootList) - 1 do
		local pos = root.top + row
		local it = root.items[rootList[pos]]
		if not it then break end
		local ry = y + T.subH + row * T.rowH
		local sel = (pos == root.sel)
		local hasAct = M.categoryHasActive(it.text)

		if sel then
			M.roundRect(x + 12, ry + 2, T.sideW - 22, T.rowH - 4, rBtn, sideFocus and T.sel or T.panel, sideFocus and T.selBorder or T.cardBorder)
		end

		-- Indicador geometrico de categoria a la izquierda
		M.roundRect(x + 20, ry + T.rowH / 2 - 3, 6, 6, 2, sel and T.accent or T.muted, nil)
		local maxLbl = T.sideW - (hasAct and 54 or 42)
		M.text(x + 32, ry + T.rowH / 2, M.fit(M.pretty(it.text), maxLbl, body), sel and T.text or T.dim, body)
		if hasAct then
			M.roundRect(x + T.sideW - 24, ry + T.rowH / 2 - 3, 6, 6, 3, onG, nil)
		end
	end

	if #rootList > T.rows then
		local sListH = T.rows * T.rowH
		local sth = math.max(24, sListH * T.rows / #rootList)
		local sty = y + T.subH + (sListH - sth) * (root.top - 1) / math.max(1, #rootList - T.rows)
		M.roundRect(x + T.sideW - 6, y + T.subH + 2, 3, sListH - 4, 1, T.line, nil)
		M.roundRect(x + T.sideW - 6, sty, 3, sth, 1, sideFocus and T.accent or T.muted, nil)
	end

	M.rect(x + T.sideW, y + 10, 1, bodyH - 20, T.line)

	-- PANEL DERECHO (Contenedor redondeado RedEngine)
	local mx, mw = x + T.sideW + 14, T.mainW - 28
	local shown, shownList, focus = menu, list, not sideFocus
	if not focus then
		shown = M.preview(root)
		if shown then
			if type(shown.update) == "function" then pcall(shown.update) end
			shownList = M.visible(shown, true)
		end
	end

	if shown then
		local names = { "Inicio" }
		for i = 2, #M.path do
			names[#names + 1] = M.pretty(M.path[i].title)
		end
		names[#names + 1] = M.pretty(shown.title)
		local route = table.concat(names, "  /  ")

		local selRank, totalSel = M.selectableStats(shown, shownList)
		local countStr = focus
			and string.format("%d / %d", math.floor(selRank), math.floor(totalSel))
			or string.format("%d", math.floor(totalSel))
		local cw = M.width(countStr, body) + 16

		local rightEdge = mx + mw - cw
		M.roundRect(rightEdge, y + 10, cw, 22, 6, T.accentDark, T.selBorder)
		M.text(rightEdge + 8, y + 21, countStr, T.accent, body)

		if shown.filter and shown.filter ~= "" then
			local fTxt = M.fit("Filtro: " .. shown.filter, 180, body)
			local fw = M.width(fTxt, body) + 16
			rightEdge = rightEdge - fw - 8
			M.roundRect(rightEdge, y + 10, fw, 22, 6, T.sel, T.accent)
			M.text(rightEdge + 8, y + 21, fTxt, T.text, body)
		end

		M.text(mx + 4, y + 21, M.fit(route, rightEdge - mx - 14, body), T.text, body)

		-- Tarjeta contenedora redondeada para la lista de opciones
		local cardY = y + T.subH
		local cardH = T.rows * T.rowH + 8
		M.roundRect(mx, cardY, mw, cardH, rPanel, T.panel, T.cardBorder)

		local innerX, innerY = mx + 8, cardY + 4
		local listW = (#shownList > T.rows) and (mw - 24) or (mw - 16)
		if #shownList == 0 and shown.filter and shown.filter ~= "" then
			M.text(innerX + 12, innerY + 24, M.fit("Sin resultados para: " .. shown.filter, listW - 24, body), T.dim, body)
			M.text(innerX + 12, innerY + 44, "Pulsa Back para limpiar el filtro", T.accent, body)
		else
			M.drawRows(shown, shownList, innerX, innerY, listW, focus)
		end

		if #shownList > T.rows then
			local listH = T.rows * T.rowH - 6
			local th = math.max(24, listH * T.rows / #shownList)
			local topIdx = focus and shown.top or 1
			local ty = innerY + 3 + (listH - th) * (topIdx - 1) / math.max(1, #shownList - T.rows)
			M.roundRect(mx + mw - 10, innerY + 3, 4, listH, 2, T.line, nil)
			M.roundRect(mx + mw - 10, ty, 4, th, 2, focus and T.accent or T.muted, nil)
		end
	else
		M.text(mx + 4, y + 21, "Pulsa Enter para abrir", T.dim, body)
	end

	y = y + bodyH

	-- PIE INTEGRADO (sin bordes que sobresalgan)
	M.rect(x + 12, y, w - 24, 1, T.line)

	local src = menu.items[list[menu.sel] or 0]
	local hintStr = M.pretty(src and src.hint or "")
	local l1, l2 = M.wrapTwoLines(hintStr, w - 36, body)
	if l2 then
		M.text(x + 18, y + 14, l1, T.text, body)
		M.text(x + 18, y + 30, l2, T.dim, body)
	else
		M.text(x + 18, y + 18, l1 ~= "" and l1 or "Selecciona una opci\195\179n para ver detalles", T.text, body)
	end

	local keysY = y + T.footerH - 16
	local hints = {
		{ "Flechas", "Mover" },
		{ "Enter", "Activar" },
		{ "Back", "Volver" },
		{ "Tab", (menu == root) and "Global" or "Buscar" },
		{ "F4", "Cerrar" },
	}
	local kx = x + 18
	for _, pair in ipairs(hints) do
		local kw = M.width(pair[1], body) + 12
		M.roundRect(kx, keysY - 9, kw, 18, 5, T.keyBg, T.cardBorder)
		M.text(kx + 6, keysY, pair[1], T.accent, body)
		kx = kx + kw + 6
		M.text(kx, keysY, pair[2], T.dim, body)
		kx = kx + M.width(pair[2], body) + 14
	end

	-- Firma oficial Syntex Labs en esquina inferior derecha
	local brandTxt = "by Syntex Labs"
	local brandW = M.width(brandTxt, body)
	if x + w - 18 - brandW > kx + 10 then
		M.text(x + w - 18 - brandW, keysY, brandTxt, T.accent, body)
	end

	-- MODAL DE CONFIRMACION REDONDEADO
	if M.confirm then
		local c = M.confirm
		local mwBox, mhBox = 440, 166
		local bx = x + (w - mwBox) / 2
		local by = T.y + (h - mhBox) / 2
		M.roundRect(x + 2, T.y + 2, w - 4, h - 4, rWin, { 0, 0, 0, 170 }, nil)
		M.roundRect(bx, by, mwBox, mhBox, 10, T.panel, T.danger)

		M.text(bx + 22, by + 30, "CONFIRMAR ACCI\195\147N", T.danger, big)
		M.text(bx + 22, by + 64, M.fit(M.pretty(c.item.text), mwBox - 44, body), T.text, body)
		M.text(bx + 22, by + 84, M.fit(M.pretty(c.item.hint or "Esta acci\195\179n no se puede deshacer."), mwBox - 44, body), T.dim, body)

		local btnW = 186
		M.roundRect(bx + 22, by + 112, btnW, 34, 7, c.yes and T.off or T.sel, c.yes and T.cardBorder or T.accent)
		M.text(bx + 22 + btnW / 2 - M.width("Cancelar", body) / 2, by + 129, "Cancelar", T.text, body)

		M.roundRect(bx + mwBox - 22 - btnW, by + 112, btnW, 34, 7, c.yes and T.danger or T.off, c.yes and T.danger or T.cardBorder)
		M.text(bx + mwBox - 22 - btnW / 2 - M.width("Confirmar", body) / 2, by + 129, "Confirmar", T.text, body)
	end
end

function M.drawToasts()
	if #M.toasts == 0 then return end
	local now = os.clock()
	for i = #M.toasts, 1, -1 do
		if now - M.toasts[i].t0 >= M.toasts[i].ttl then
			table.remove(M.toasts, i)
		end
	end
	if #M.toasts == 0 then return end

	local T = M.T
	local body = DedSecFont.body
	local tw = T.toastW or 334
	local th = T.toastH or 36
	local gap = T.toastGap or 8
	local tx = (M.vpW / M.k) - tw - 24
	local ty = 24
	local onG = T.onGreen or T.on

	for i, toast in ipairs(M.toasts) do
		local y = ty + (i - 1) * (th + gap)
		local barCol = T.accent
		if toast.kind == "on" then barCol = onG
		elseif toast.kind == "off" then barCol = T.dim
		elseif toast.kind == "danger" then barCol = T.danger end

		M.roundRect(tx, y, tw, th, 8, T.bg, barCol)
		M.roundRect(tx + 8, y + th / 2 - 4, 8, 8, 4, barCol, nil)
		M.text(tx + 22, y + th / 2, M.fit(toast.text, tw - 32, body), T.text, body)
	end
end

function M.updateTelemetry()
	local now = os.clock()
	if M.hudReady and (now - M.hudT) < 0.12 then return end
	local okPly, plyId = pcall(GetLocalPlayerEntityId)
	if not okPly or not plyId or plyId == GetInvalidEntityId() then return end

	local okX, x = pcall(GetEntityPosition, plyId, 0)
	local okY, y = pcall(GetEntityPosition, plyId, 1)
	local okZ, z = pcall(GetEntityPosition, plyId, 2)
	if not (okX and okY and okZ and x and y and z) then return end

	local dt = now - M.hudT
	if M.hudReady and dt > 0.05 and dt < 2.0 then
		local dx, dy, dz = x - M.hudX, y - M.hudY, z - M.hudZ
		local spd = (math.sqrt(dx * dx + dy * dy + dz * dz) / dt) * 3.6
		if spd < 450 then
			M.hudKmh = math.floor(spd + 0.5)
		end
	else
		M.hudKmh = 0
	end

	M.hudT, M.hudX, M.hudY, M.hudZ, M.hudReady = now, x, y, z, true
	local okVeh, v = pcall(GetCurrentVehicleEntityId, plyId)
	M.hudInVeh = (okVeh and v ~= nil and v ~= GetInvalidEntityId())
	local okH, hh = pcall(GetTimeOfDayHour)
	local okM, mm = pcall(GetTimeOfDayMinute)
	if okH and type(hh) == "number" then M.hudHour = hh end
	if okM and type(mm) == "number" then M.hudMin = mm end
end

function M.drawTelemetryHUD()
	if type(DedSecIsPhotoModeActive) == "function" and DedSecIsPhotoModeActive() then return end
	if ScriptHook and type(ScriptHook.IsIngameUIEnabled) == "function" then
		local okUi, uiOn = pcall(ScriptHook.IsIngameUIEnabled)
		if okUi and not uiOn then return end
	end

	M.updateTelemetry()
	if not M.hudReady then return end

	local T = M.T
	local body = DedSecFont.body
	local txt
	if M.hudInVeh then
		txt = string.format("%02d:%02d  |  %d km/h  |  %.0f, %.0f, %.0f",
			M.hudHour, M.hudMin, M.hudKmh, M.hudX, M.hudY, M.hudZ)
	else
		txt = string.format("%02d:%02d  |  %.0f, %.0f, %.0f",
			M.hudHour, M.hudMin, M.hudX, M.hudY, M.hudZ)
	end

	local x, y, h = 24, 22, 30
	local tw = M.width(txt, body) + 28
	local onG = T.onGreen or T.on
	M.roundRect(x, y, tw, h, 8, T.bg, T.border)
	M.roundRect(x + 8, y + h / 2 - 3, 6, 6, 3, T.accent, nil)
	M.text(x + 20, y + h / 2, txt, T.text, body)

	local cx = x + tw + 8
	for _, tag in ipairs(M.chips()) do
		local cw = M.width(tag, body) + 16
		M.roundRect(cx, y + 4, cw, 22, 6, T.onBg, onG)
		M.text(cx + 8, y + 15, tag, T.text, body)
		cx = cx + cw + 6
	end
end

----------------------------------------------------------------------
-- Loop OnRender (0 impacto en FPS cuando cerrado y sin toasts/HUD)
----------------------------------------------------------------------
function M.script:OnRender()
	local showHud = (not M.current) and (Storage and Storage.Data and Storage.Data.ShowTelemetryHUD == true)
	if not M.current and #M.toasts == 0 and not showHud then return end
	local w, h = d3d.GetViewportSize()
	M.vpW = tonumber(w) or 1920
	M.vpH = tonumber(h) or 1080
	local userScale = (M.T and tonumber(M.T.scale)) or 1.0
	M.k = math.max(0.55, (M.vpH / 1080) * userScale)

	if M.current then
		local ok, err = pcall(M.drawMenu)
		if not ok then
			print("[DedSec UI] " .. tostring(err))
			M.current = nil
		end
	elseif showHud then
		pcall(M.drawTelemetryHUD)
	end
	if #M.toasts > 0 then
		pcall(M.drawToasts)
	end
end

function DedSecSetUIScale(val, persist)
	local sc = tonumber(val)
	if not sc or sc < 0.75 or sc > 1.35 then return false end
	if DedSecTheme then DedSecTheme.scale = sc end
	if persist and Storage and Storage.Data then
		Storage.Data.UIScale = sc
		Storage:Save()
	end
	return true
end

----------------------------------------------------------------------
-- Comando F1 para cambiar tema en vivo
----------------------------------------------------------------------
if ScriptHook and ScriptHook.RegisterCommand then
	ScriptHook.RegisterCommand("theme", function(name)
		local ok, label = DedSecApplyTheme(name, true)
		if ok then
			DedSecNotify("Tema guardado: " .. tostring(label), "info")
			print("[DedSec UI] Tema cambiado y guardado: " .. tostring(label))
		else
			print("[Syntex Labs UI] Temas: syntex (oficial), dedsec (cyan), redengine (red), violet (purple), matrix (green)")
			DedSecNotify("Temas: syntex, dedsec, redengine, violet, matrix", "danger")
		end
	end, { { name = "tema", type = CommandArgumentType.String } }, "Cambia y guarda el tema visual del menu")
end
