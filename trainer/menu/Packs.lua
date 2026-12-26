-- ============================================================================
-- [8] PACKS DE ROPA Y MODELOS PRO - DedSec Trainer Pro v5.6.0
-- 61 packs reales verificados + Outfit Saver (5 slots) + Model Tools + Armario
-- ============================================================================
if not SafeNotify then include("utils.lua") end

local CategorizedPacks = {
	["DedSec"] = {
		{ "DedSec Oficial (Marcus)",  "_W2CH_MOD_AVATARPRESETS_DONOTUSE.avatar_Dedsec",          "Conjunto oficial DedSec" },
		{ "DedSec Events",            "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_DedsecEvents",    "Recompensa eventos DedSec" },
		{ "DedSec Rewards",           "_W2CH_MOD_AVATARPRESETS_DONOTUSE.avatar_rewards",         "Traje recompensas DedSec" },
		{ "Wrench (Original)",        "W2CH_MOD_nar_poi.pers01-thewrench",                       "Modelo real de Wrench" },
		{ "Wrench (Combate)",         "W2CH_MOD_nar_poi.pers01-thewrench-combat",                "Wrench modo combate" },
		{ "Wrench (Sin Mascara)",     "W2CH_MOD_nar_poi.pers01-thewrench_nomask",                "Wrench sin mascara" },
		{ "Sitara",                   "W2CH_MOD_nar_poi.pers03-sitara",                          "Modelo real de Sitara" },
		{ "Josh",                     "W2CH_MOD_nar_poi.pers02-josh",                            "Modelo real de Josh" },
		{ "Horatio (DedSec)",         "W2CH_MOD_nar_poi.pers05-horatio_dedsec",                  "Horatio uniforme DedSec" },
		{ "T-Bone (Modelo Real)",     "W2CH_MOD_nar_poi.pers06-tbone",                           "Raymond Kenney (T-Bone)" },
		{ "Glitch DedSec",            "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Glitch",             "Estilo Glitch DedSec" },
		{ "WhiteHat",                 "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_WhiteHat",           "Estilo hacker WhiteHat" },
		{ "BlackHat",                 "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_BlackHat",          "Estilo hacker oscuro" }
	},
	["Policia / Emergencias"] = {
		{ "Policia SFPD",             "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Police",             "Uniforme oficial SFPD" },
		{ "Bombero",                  "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Firefighter",        "Uniforme completo bombero" },
		{ "Paramedico",               "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Ambulance",          "Uniforme paramedico" },
		{ "BlackOps (Militar)",       "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_BlackOps",          "Equipo tactico militar" },
		{ "Private Eye (Detective)",  "_W2CH_MOD_AVATARPRESETS_DONOTUSE.BRONZE_PrivateEye",      "Gabardina detective" },
		{ "Ingeniero",                "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Engineer",           "Uniforme de ingeniero" }
	},
	["Criminales"] = {
		{ "Al Capone (Mafioso)",      "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_AlCapone",        "Traje clasico Al Capone" },
		{ "Bratva",                   "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_Bratva",          "Conjunto banda Bratva" },
		{ "Tezcas",                   "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_Tezcas",          "Conjunto banda Tezcas" },
		{ "Auntie Shu Boys",          "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_AuntieShuBoys",   "Conjunto Auntie Shu Boys" },
		{ "580s",                     "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_580s",            "Conjunto banda 580s" },
		{ "Ragnarok",                 "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_Ragnarok",        "Conjunto Sons of Ragnarok" },
		{ "Prisionero",               "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Prisoner",           "Mono de prisionero" },
		{ "Cult Member",              "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_CultMember",        "Tunica y mascara oscura" },
		{ "Jordi Chin (WD1)",         "W2CH_MOD_nar_poi.pers20_Jordi",                           "Modelo real Jordi Chin" },
		{ "Lenni (Prime_Eight)",      "W2CH_MOD_nar_poi.pers04-lenni",                           "Modelo real de Lenni" }
	},
	["Celebrities"] = {
		{ "Dusan Nemec (Blume)",      "W2CH_MOD_nar_poi.pers07-dusan",                           "CEO de Blume" },
		{ "Dusan (Jogging)",          "W2CH_MOD_nar_poi.pers07-dusan-jogging",                   "Dusan ropa deportiva" },
		{ "Jimmy Siska (Trailer)",    "W2CH_MOD_nar_poi.pers12-JimmySiska_movietrailer",         "Actor Jimmy Siska" },
		{ "Jimmy Siska (New Dawn)",   "W2CH_MOD_nar_poi.pers12-JimmySiska_newdawn",              "Jimmy Siska New Dawn" },
		{ "Miranda Comay",            "W2CH_MOD_nar_poi.pers08-Miranda",                         "Concejala Miranda" },
		{ "Empleado Ubisoft",         "_W2CH_MOD_AVATARPRESETS_DONOTUSE.SILVER_Ubisoft",         "Conjunto oficial Ubisoft" }
	},
	["Especiales"] = {
		{ "Shuffler (Secreto)",       "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_Shuffler",        "Traje secreto Shuffler" },
		{ "Cientifico Loco",          "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_MadScientist",      "Cosplay Mad Scientist" },
		{ "Neon Rave",                "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_NeonRave",          "Colores neon brillantes" },
		{ "Psychedelic (Arcoiris)",   "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_Psychedelic",       "Estilo psicodelico" },
		{ "16-Bits (Gamer)",          "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_16bits",            "Estilo retro 16-bits" },
		{ "Pop Art",                  "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_PopArt",            "Estilo Pop Art" },
		{ "Glam",                     "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_Glam",              "Estilo Glam brillante" },
		{ "Street Art",               "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_StreetArt",         "Estilo graffiti colorido" },
		{ "Punk (Rebelde)",           "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_Punk",              "Estilo punk / cuero" },
		{ "Fresh (Streetwear)",       "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_Fresh",             "Urbano streetwear" },
		{ "Englishman",               "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_Englishman",        "Traje elegante britanico" },
		{ "Anos 70 (Seventies)",      "_W2CH_MOD_AVATARPRESETS_DONOTUSE.SILVER_Seventies",       "Estilo retro anos 70" },
		{ "Bay Area Thrash",          "_W2CH_MOD_AVATARPRESETS_DONOTUSE.BRONZE_BayAreaThrash",   "Estilo thrash metal" },
		{ "Hometown",                 "_W2CH_MOD_AVATARPRESETS_DONOTUSE.BRONZE_Hometown",        "Casual Hometown" },
		{ "Patriotic",                "_W2CH_MOD_AVATARPRESETS_DONOTUSE.BRONZE_Patriotic",       "Estilo clasico americano" },
		{ "Homeless",                 "_W2CH_MOD_AVATARPRESETS_DONOTUSE.SILVER_Homeless",        "Abrigos y capas" }
	},
	["DLC"] = {
		{ "Aiden Pearce (WD1)",       "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Aiden",              "Gabardina Watch Dogs 1" },
		{ "T-Bone (DLC Pack)",        "_W2CH_MOD_AVATARPRESETS_DONOTUSE.DLC_TBone",              "Traje DLC T-Bone" },
		{ "Defalt (Mascara Rata)",    "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Defalt",             "Conjunto hacker Defalt" },
		{ "Clara (WD1)",              "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Clara",              "Estilo Clara Lille" },
		{ "Ghost Recon",              "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_UPLAY_GhostRecon",   "Traje Ghost Recon" },
		{ "For Honor",                "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_UPLAY_ForHonor",     "Conjunto For Honor" }
	},
	["Custom"] = {
		{ "Avatar GC 01",             "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GC_avatar01",            "Preset Avatar GC 01" },
		{ "Avatar GC 02",             "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GC_avatar02",            "Preset Avatar GC 02" },
		{ "Avatar GC 03",             "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GC_avatar03",            "Preset Avatar GC 03" },
		{ "Avatar GC 04",             "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GC_avatar04",            "Preset Avatar GC 04" }
	}
}

DedSecOutfitPresets = {}
local CategoryOrder = { "DedSec", "Policia / Emergencias", "Criminales", "Celebrities", "Especiales", "DLC", "Custom" }
for _, cat in ipairs(CategoryOrder) do
	for _, entry in ipairs(CategorizedPacks[cat]) do
		table.insert(DedSecOutfitPresets, entry)
	end
end

local PacksMenuRef = nil

local function CategoryPacksSubmenu(catName)
	local menu = UI.SimpleMenu()
	menu:SetTitle("PACKS: " .. string.upper(catName))
	AddBackButton(menu, PacksMenuRef, "<< Atras (Packs)")
	menu:AddSearch("Buscar en " .. catName .. "...", "Escribe para filtrar")
	for _, entry in ipairs(CategorizedPacks[catName]) do
		local name, modelPath, hint = entry[1], entry[2], entry[3]
		menu:AddButton(name, hint, function()
			OutfitManager:ApplyModel(modelPath, name)
		end)
	end
	return menu
end

local function AllPacksSearchMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("TODOS LOS PACKS (" .. #DedSecOutfitPresets .. ")")
	AddBackButton(menu, PacksMenuRef, "<< Atras (Packs)")
	menu:AddSearch("Buscar pack...", "Wrench, Policia, Aiden, Dusan...")
	for _, entry in ipairs(DedSecOutfitPresets) do
		local name, modelPath, hint = entry[1], entry[2], entry[3]
		menu:AddButton(name, hint, function()
			OutfitManager:ApplyModel(modelPath, name)
		end)
	end
	return menu
end

local function OutfitSaverMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("OUTFIT SAVER (5 SLOTS)")
	AddBackButton(menu, PacksMenuRef, "<< Atras (Packs)")

	for s = 1, OutfitManager.MaxSlots do
		local slotData = OutfitManager.Slots[s]
		local label = slotData and slotData.name or ("Slot " .. s .. " (Vacio)")
		menu:AddButton(string.format("[%d] Cargar: %s", s, label), "Aplica el outfit guardado", function()
			OutfitManager:LoadSlot(s)
		end)
		menu:AddButton(string.format("[%d] Guardar / Nombrar Slot %d", s, s), "Guarda el modelo actual aqui", function()
			UI.SimpleTextInput("Nombre del Slot " .. s, function(ok, text)
				if ok then OutfitManager:SaveSlot(s, text) end
			end, "Ej: Tactico, Wrench...", 24)
		end)
	end
	return menu
end

local function ModelToolsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("MODEL TOOLS AVANZADOS")
	AddBackButton(menu, PacksMenuRef, "<< Atras (Packs)")

	menu:AddButton("Resetear a Marcus (Por Defecto)", "Vuelve al modelo DedSec base", function()
		OutfitManager:ResetMarcus()
	end)
	menu:AddButton("Aplicar Modelo por String", "Escribe GraphicKitModel directo", function()
		UI.SimpleTextInput("GraphicKitModel", function(ok, text)
			if ok and text and #text > 0 then
				OutfitManager:ApplyModel(text, text)
			end
		end, "Ej: W2CH_MOD_nar_poi.pers01-thewrench", 64)
	end)
	menu:AddButton("Forzar HumanConfig (Sin Voz)", "ChangePlayerGkModelFromHumanConfig", function()
		UI.SimpleTextInput("HumanConfig", function(ok, text)
			if ok and text and #text > 0 then
				OutfitManager:ApplyHumanConfig(text, false)
			end
		end, "Nombre del HumanConfig", 64)
	end)
	menu:AddButton("Forzar HumanConfig + Voz", "Cambia modelo y actor de voz", function()
		UI.SimpleTextInput("HumanConfig + Voz", function(ok, text)
			if ok and text and #text > 0 then
				OutfitManager:ApplyHumanConfig(text, true)
			end
		end, "Nombre del HumanConfig", 64)
	end)
	menu:AddButton("Ver Modelo Actual en Consola", "Imprime tu GraphicKitModel en F1", function()
		local m = OutfitManager:GetCurrentModel()
		print("[OutfitManager] Modelo actual: " .. tostring(m))
		SafeNotify("Modelo impreso en consola F1")
	end)
	return menu
end

local function WardrobeToolsMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("ARMARIO Y TIENDAS")
	AddBackButton(menu, PacksMenuRef, "<< Atras (Packs)")

	menu:AddButton("Abrir Armario Aqui", "Abre el guardarropa donde estes", function()
		OutfitManager:OpenWardrobeSafe()
	end)
	menu:AddButton("Desbloquear Toda la Ropa + Sin Restric.", "Anade bundles, ULC, Kiosk y mascara", function()
		OutfitManager:UnlockWardrobeAndRestrictions()
	end)
	menu:AddButton("Permitir Mascara Siempre", "Activa SetFaceMaskAllowed(1)", function()
		pcall(SetFaceMaskAllowed, 1)
		SafeNotify("Mascara permitida: ON")
	end)
	menu:AddButton("Permitir Manos en Bolsillos", "Activa SetHandsInPocketsAllowed(1)", function()
		pcall(SetHandsInPocketsAllowed, 1)
		SafeNotify("Manos en bolsillos: ON")
	end)
	return menu
end

local function PacksMenu()
	local menu = UI.SimpleMenu()
	PacksMenuRef = menu
	menu:SetTitle("[8] PACKS DE ROPA Y MODELOS")
	AddBackButton(menu)

	AddSection(menu, "Buscador, Saver y Herramientas")
	menu:AddButton("Buscar en Todos (" .. #DedSecOutfitPresets .. " Packs) >", "Buscador global instantaneo", Script():CacheMenu(AllPacksSearchMenu))
	menu:AddButton("Outfit Saver (5 Slots) >", "Guarda, nombra y carga outfits", OutfitSaverMenu)
	menu:AddButton("Armario y Quitar Restricciones >", "Abrir armario y desbloquear ropa", Script():CacheMenu(WardrobeToolsMenu))
	menu:AddButton("Model Tools Avanzados >", "String directo, HumanConfig, reset", Script():CacheMenu(ModelToolsMenu))

	AddSection(menu, "Packs por Categoria")

	for _, cat in ipairs(CategoryOrder) do
		local count = #CategorizedPacks[cat]
		menu:AddButton(string.format("%s (%d)", cat, count), "Packs de categoria " .. cat, Script():CacheMenu(function()
			return CategoryPacksSubmenu(cat)
		end))
	end

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[8] Packs de Ropa (61)", "Categorias, NPCs, Saver y Armario", Script():CacheMenu(PacksMenu) })
