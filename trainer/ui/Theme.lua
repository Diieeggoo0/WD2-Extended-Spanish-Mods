-- ============================================================================
-- DedSec Trainer Pro v7.6 by Syntex Labs - Theme & Rounded RedEngine Layout
-- Default Palette: Syntex Labs Carbon Obsidian (#0B0E10) + Emerald (#00D98E)
-- ============================================================================

DedSecThemePresets = {
	-- Predeterminado Oficial: Syntex Labs (Obsidiana Carbon + Esmeralda Neon)
	syntex = {
		name = "Syntex Labs",
		bg          = { 11,  14,  16, 252 }, -- #0B0E10 carbon Syntex
		header      = { 13,  17,  20, 254 },
		side        = { 12,  16,  19, 254 },
		panel       = { 15,  20,  23, 250 },
		card        = { 18,  24,  28, 242 },
		cardBorder  = { 28,  42,  40, 255 },
		sel         = { 10,  42,  32, 255 }, -- Pill esmeralda oscura
		selBorder   = {  0, 217, 142, 230 }, -- #00D98E esmeralda Syntex
		text        = { 243, 245, 244, 255 }, -- #F3F5F4 blanco nitido
		dim         = { 154, 168, 164, 255 },
		muted       = { 92,  112, 106, 255 },
		accent      = {  0, 217, 142, 255 }, -- #00D98E acento oficial
		accentDark  = {  9,  34,  26, 255 },
		on          = {  0, 217, 142, 255 },
		onGreen     = {  0, 217, 142, 255 },
		onBg        = { 10,  38,  29, 255 },
		off         = { 36,  46,  44, 255 },
		danger      = { 239,  68,  68, 255 },
		dangerBg    = { 54,  18,  24, 255 },
		line        = { 25,  36,  34, 255 },
		border      = { 34,  60,  52, 255 },
		keyBg       = { 19,  28,  26, 255 },
	},

	-- Estilo DedSec Electric Cyan
	dedsec = {
		name = "DedSec Cyan",
		bg          = { 11,  13,  18, 250 }, -- #0B0D12 obsidiana profunda
		header      = { 14,  17,  24, 252 }, -- Barra superior sutil
		side        = { 13,  15,  21, 252 }, -- Sidebar integrada
		panel       = { 16,  19,  27, 248 }, -- Contenedor interior redondeado
		card        = { 18,  22,  31, 240 }, -- Filas limpias
		cardBorder  = { 32,  38,  52, 255 }, -- Borde fino 1px
		sel         = { 14,  34,  48, 255 }, -- Pill seleccionada cian oscuro
		selBorder   = {  0, 229, 255, 220 }, -- Borde luminoso redondeado
		text        = { 244, 246, 250, 255 }, -- Texto principal nitido
		dim         = { 154, 162, 178, 255 }, -- Texto secundario
		muted       = { 96,  106, 124, 255 }, -- Cabeceras de seccion
		accent      = {  0, 229, 255, 255 }, -- #00E5FF acento cian
		accentDark  = { 10,  28,  40, 255 }, -- Relleno pills/badges
		on          = {  0, 229, 255, 255 }, -- Switch activo (acento)
		onGreen     = { 34, 197,  94, 255 }, -- #22C55E verde estado
		onBg        = { 14,  38,  30, 255 }, -- Fondo badge activo
		off         = { 38,  44,  58, 255 }, -- Switch apagado
		danger      = { 239,  68,  68, 255 }, -- #EF4444 peligro
		dangerBg    = { 52,  16,  22, 255 }, -- Fondo peligro
		line        = { 28,  33,  46, 255 }, -- Divisores sutiles
		border      = { 42,  52,  70, 255 }, -- Borde exterior redondeado
		keyBg       = { 22,  27,  38, 255 }, -- Capsula tecla pie
	},

	-- Estilo RedEngine Oficial (Obsidiana Pura + Carmesi Neon)
	redengine = {
		name = "Red Engine",
		bg          = { 12,  12,  15, 252 }, -- #0C0C0F obsidiana pura
		header      = { 15,  15,  19, 254 },
		side        = { 14,  14,  18, 254 },
		panel       = { 18,  18,  23, 250 },
		card        = { 21,  22,  28, 242 },
		cardBorder  = { 36,  38,  48, 255 },
		sel         = { 44,  17,  26, 255 },
		selBorder   = { 236,  48,  86, 230 }, -- #EC3056
		text        = { 245, 245, 248, 255 },
		dim         = { 156, 160, 172, 255 },
		muted       = { 104, 108, 122, 255 },
		accent      = { 236,  48,  86, 255 }, -- #EC3056 carmesi RedEngine
		accentDark  = { 40,  14,  22, 255 },
		on          = { 236,  48,  86, 255 },
		onGreen     = { 34, 197,  94, 255 },
		onBg        = { 42,  16,  25, 255 },
		off         = { 42,  44,  54, 255 },
		danger      = { 239,  68,  68, 255 },
		dangerBg    = { 56,  18,  24, 255 },
		line        = { 32,  34,  44, 255 },
		border      = { 50,  52,  66, 255 },
		keyBg       = { 24,  25,  33, 255 },
	},

	-- Estilo DedSec Neon Violeta
	violet = {
		name = "DedSec Violet",
		bg          = { 11,  10,  18, 252 },
		header      = { 14,  13,  22, 254 },
		side        = { 13,  12,  21, 254 },
		panel       = { 17,  15,  27, 250 },
		card        = { 20,  18,  32, 242 },
		cardBorder  = { 38,  34,  58, 255 },
		sel         = { 38,  22,  60, 255 },
		selBorder   = { 168,  85, 247, 225 },
		text        = { 244, 244, 250, 255 },
		dim         = { 158, 156, 178, 255 },
		muted       = { 104,  98, 130, 255 },
		accent      = { 168,  85, 247, 255 },
		accentDark  = { 34,  18,  52, 255 },
		on          = { 168,  85, 247, 255 },
		onGreen     = { 34, 197,  94, 255 },
		onBg        = { 34,  18,  52, 255 },
		off         = { 44,  40,  62, 255 },
		danger      = { 239,  68,  68, 255 },
		dangerBg    = { 54,  18,  24, 255 },
		line        = { 34,  30,  52, 255 },
		border      = { 52,  46,  78, 255 },
		keyBg       = { 24,  22,  38, 255 },
	},

	-- Estilo Terminal Matrix Verde
	matrix = {
		name = "Terminal Green",
		bg          = {  8,  13,  11, 252 },
		header      = { 10,  16,  14, 254 },
		side        = {  9,  15,  13, 254 },
		panel       = { 12,  20,  17, 250 },
		card        = { 15,  24,  20, 242 },
		cardBorder  = { 24,  44,  36, 255 },
		sel         = { 14,  44,  32, 255 },
		selBorder   = { 34, 197,  94, 225 },
		text        = { 242, 248, 244, 255 },
		dim         = { 148, 168, 158, 255 },
		muted       = { 86,  112,  98, 255 },
		accent      = { 34, 197,  94, 255 },
		accentDark  = { 12,  36,  24, 255 },
		on          = { 34, 197,  94, 255 },
		onGreen     = { 34, 197,  94, 255 },
		onBg        = { 12,  36,  24, 255 },
		off         = { 36,  52,  46, 255 },
		danger      = { 239,  68,  68, 255 },
		dangerBg    = { 54,  18,  24, 255 },
		line        = { 22,  38,  32, 255 },
		border      = { 34,  58,  48, 255 },
		keyBg       = { 16,  28,  23, 255 },
	}
}

-- Medidas base 1080p (escalan a 1440p/4K + UIScale)
DedSecTheme = {
	classic  = (Storage and Storage.Data and Storage.Data.UIClassicMode == true) or false,
	preset   = (Storage and Storage.Data and type(Storage.Data.UITheme) == "string" and Storage.Data.UITheme) or "syntex",
	scale    = (Storage and Storage.Data and tonumber(Storage.Data.UIScale)) or 1.0,
	boldFont = not (Storage and Storage.Data and Storage.Data.UIBoldFont == false),
	version  = "v7.6",

	x       = 42,
	y       = 42,
	sideW   = 254,
	mainW   = 596,
	headerH = 56,
	subH    = 40,
	rowH    = 36,
	footerH = 66,
	rows    = 10,

	rWin    = 12, -- Radio esquinas ventana principal
	rPanel  = 8,  -- Radio contenedor interior
	rBtn    = 6,  -- Radio botones / pills

	toastW        = 334,
	toastH        = 36,
	toastGap      = 8,
	toastDuration = 2.6,
	toastMax      = 3,
}

function DedSecApplyTheme(name, persist)
	local key = string.lower(tostring(name or "syntex"))
	if key == "default" or key == "emerald" or key == "syntexlabs" then key = "syntex"
	elseif key == "cyan" then key = "dedsec"
	elseif key == "red" or key == "crimson" then key = "redengine"
	elseif key == "purple" or key == "neon" then key = "violet"
	elseif key == "green" then key = "matrix" end

	local p = DedSecThemePresets[key]
	if not p then return false end
	DedSecTheme.preset = key
	for k, v in pairs(p) do
		if k ~= "name" then
			DedSecTheme[k] = v
		end
	end
	if persist and Storage and Storage.Data then
		Storage.Data.UITheme = key
		Storage:Save()
	end
	return true, p.name
end

if not DedSecApplyTheme(DedSecTheme.preset, false) then
	DedSecApplyTheme("syntex", false)
end
