-- ============================================================================
-- DedSec Trainer Pro v6.7 - Theme & Layout Configuration (1080p / 1440p / 4K)
-- Style: Red Engine x DedSec Pro (Dark Obsidian + Electric Cyan / Presets)
-- ============================================================================

DedSecThemePresets = {
	-- Predeterminado: Paleta DedSec Hacker (#0B0F17 + #00E5FF)
	dedsec = {
		name = "DedSec Cyan",
		bg          = { 11,  15,  23, 242 }, -- #0B0F17 ~95%
		header      = {  9,  13,  20, 250 }, -- Cabecera profunda
		side        = { 14,  20,  31, 248 }, -- Sidebar contrastada
		card        = { 17,  24,  39, 246 }, -- #111827 filas
		cardBorder  = { 30,  41,  59, 255 }, -- Borde sutil 1px
		sel         = { 16,  38,  56, 255 }, -- Fondo seleccion cian oscuro
		selBorder   = {  0, 229, 255, 130 }, -- Borde luminoso seleccion
		text        = { 243, 244, 246, 255 }, -- #F3F4F6 texto principal
		dim         = { 156, 163, 175, 255 }, -- #9CA3AF texto secundario
		muted       = { 94,  104, 122, 255 }, -- Separadores / deshabilitado
		accent      = {  0, 229, 255, 255 }, -- #00E5FF acento cian
		accentDark  = {  9,  32,  44, 255 }, -- Relleno badges/pills
		on          = { 34, 197,  94, 255 }, -- #22C55E activado
		onBg        = { 15,  46,  31, 255 }, -- Pill estado activo
		off         = { 55,  65,  81, 255 }, -- Interruptor apagado
		danger      = { 239,  68,  68, 255 }, -- #EF4444 peligro
		dangerBg    = { 54,  18,  24, 255 }, -- Fondo peligro
		line        = { 31,  41,  55, 255 }, -- Divisores internos
		border      = { 44,  58,  80, 255 }, -- Borde exterior ventana
		shadow      = {  0,   0,   0, 110 }, -- Sombra ventana
		keyBg       = { 24,  33,  49, 255 }, -- Capsula tecla pie
	},

	-- Estilo Red Engine clasico (Obsidiana + Carmesi)
	redengine = {
		name = "Red Engine",
		bg          = { 10,  11,  16, 238 },
		header      = {  8,   9,  13, 248 },
		side        = { 14,  16,  23, 246 },
		card        = { 19,  22,  32, 244 },
		cardBorder  = { 34,  39,  54, 255 },
		sel         = { 46,  20,  31, 255 },
		selBorder   = { 232,  41,  82, 150 },
		text        = { 243, 244, 246, 255 },
		dim         = { 156, 163, 175, 255 },
		muted       = { 98,  104, 120, 255 },
		accent      = { 232,  41,  82, 255 }, -- #E82952
		accentDark  = { 44,  16,  26, 255 },
		on          = { 34, 197,  94, 255 },
		onBg        = { 15,  46,  31, 255 },
		off         = { 58,  62,  76, 255 },
		danger      = { 239,  68,  68, 255 },
		dangerBg    = { 58,  18,  24, 255 },
		line        = { 36,  40,  54, 255 },
		border      = { 54,  58,  76, 255 },
		shadow      = {  0,   0,   0, 120 },
		keyBg       = { 26,  29,  42, 255 },
	},

	-- Estilo DedSec Neon Violeta
	violet = {
		name = "DedSec Violet",
		bg          = { 11,  10,  20, 236 },
		header      = {  9,   8,  17, 248 },
		side        = { 16,  14,  28, 246 },
		card        = { 21,  19,  36, 242 },
		cardBorder  = { 38,  34,  62, 255 },
		sel         = { 38,  24,  62, 255 },
		selBorder   = { 168,  85, 247, 145 },
		text        = { 243, 244, 246, 255 },
		dim         = { 156, 163, 175, 255 },
		muted       = { 100,  96, 126, 255 },
		accent      = { 168,  85, 247, 255 }, -- #A855F7
		accentDark  = { 36,  20,  56, 255 },
		on          = { 34, 197,  94, 255 },
		onBg        = { 15,  46,  31, 255 },
		off         = { 58,  56,  78, 255 },
		danger      = { 239,  68,  68, 255 },
		dangerBg    = { 54,  18,  24, 255 },
		line        = { 38,  34,  58, 255 },
		border      = { 56,  50,  84, 255 },
		shadow      = {  0,   0,   0, 115 },
		keyBg       = { 28,  25,  46, 255 },
	},

	-- Estilo Terminal Matrix Verde
	matrix = {
		name = "Terminal Green",
		bg          = {  8,  14,  12, 238 },
		header      = {  6,  11,  10, 248 },
		side        = { 11,  19,  16, 246 },
		card        = { 14,  24,  20, 242 },
		cardBorder  = { 24,  44,  36, 255 },
		sel         = { 16,  46,  34, 255 },
		selBorder   = { 34, 197,  94, 145 },
		text        = { 243, 244, 246, 255 },
		dim         = { 156, 163, 175, 255 },
		muted       = { 86,  110,  98, 255 },
		accent      = { 34, 197,  94, 255 }, -- #22C55E
		accentDark  = { 14,  40,  28, 255 },
		on          = { 34, 197,  94, 255 },
		onBg        = { 15,  46,  31, 255 },
		off         = { 48,  64,  58, 255 },
		danger      = { 239,  68,  68, 255 },
		dangerBg    = { 54,  18,  24, 255 },
		line        = { 24,  42,  35, 255 },
		border      = { 36,  62,  52, 255 },
		shadow      = {  0,   0,   0, 115 },
		keyBg       = { 20,  34,  28, 255 },
	}
}

-- Medidas base en unidades virtuales de 1080p (escalan automaticamente a 1440p y 4K)
-- Posicionado arriba-izquierda dejando margen limpio sobre el minimapa
DedSecTheme = {
	classic = (Storage and Storage.Data and Storage.Data.UIClassicMode == true) or false,
	preset  = (Storage and Storage.Data and type(Storage.Data.UITheme) == "string" and Storage.Data.UITheme) or "dedsec",
	scale   = (Storage and Storage.Data and tonumber(Storage.Data.UIScale)) or 1.0,
	boldFont = not (Storage and Storage.Data and Storage.Data.UIBoldFont == false),
	version = "v7.4",

	-- Geometria base 1080p
	x       = 42,
	y       = 44,
	sideW   = 248,
	mainW   = 582,
	headerH = 60,
	subH    = 38,
	rowH    = 36,
	footerH = 70,
	rows    = 10, -- 10 filas visibles fijas sin cortes (margen libre sobre minimapa)

	-- Toasts (esquina superior derecha)
	toastW        = 330,
	toastH        = 36,
	toastGap      = 8,
	toastDuration = 2.6,
	toastMax      = 3,
}

function DedSecApplyTheme(name, persist)
	local key = string.lower(tostring(name or "dedsec"))
	if key == "cyan" or key == "default" then key = "dedsec"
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

-- Aplicar tema guardado o predeterminado al cargar
if not DedSecApplyTheme(DedSecTheme.preset, false) then
	DedSecApplyTheme("dedsec", false)
end
