-- ============================================================================
-- [8] PACKS DE ROPA (1 CLIC INSTANTANEO) - DedSec Trainer Pro v5.0
-- Usa los 42 Avatar Presets oficiales de Marcus con SetLocalPlayerGraphicKitModel
-- ============================================================================

local function ApplyPreset(modelPath, label)
	ScriptHook.SetLocalPlayerGraphicKitModel(modelPath)
	ScriptHook.ShowNotification("Traje aplicado: " .. label)
end

DedSecOutfitPresets = {
	-- Uniformes / Cosplay / ULC
	{ "Policia SFPD",             "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Police",             "Uniforme completo de policia" },
	{ "Bombero",                  "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Firefighter",        "Uniforme completo de bombero" },
	{ "Paramedico",               "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Ambulance",          "Uniforme completo de paramedico" },
	{ "BlackOps (Militar)",       "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_BlackOps",          "Equipo tactico militar" },
	{ "Aiden Pearce (WD1)",       "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Aiden",              "Gabardina y gorra de Watch Dogs 1" },
	{ "T-Bone (DLC)",             "_W2CH_MOD_AVATARPRESETS_DONOTUSE.DLC_TBone",              "Estilo T-Bone Grady" },
	{ "Defalt (Mascara Rata)",    "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Defalt",             "Conjunto hacker Defalt" },
	{ "Clara (WD1)",              "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Clara",              "Estilo Clara Lille" },
	{ "Ghost Recon",              "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_UPLAY_GhostRecon",   "Traje tactico Ghost Recon" },
	{ "For Honor",                "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_UPLAY_ForHonor",     "Conjunto especial For Honor" },
	{ "Prisionero",               "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Prisoner",           "Mono de prisionero" },
	{ "Ingeniero",                "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Engineer",           "Conjunto de ingeniero" },
	{ "Glitch",                   "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_Glitch",             "Conjunto Glitch DedSec" },
	{ "WhiteHat",                 "_W2CH_MOD_AVATARPRESETS_DONOTUSE.ULC_WhiteHat",           "Estilo hacker WhiteHat" },
	{ "Cientifico Loco",          "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_MadScientist",      "Cosplay Mad Scientist" },
	{ "Empleado Ubisoft",         "_W2CH_MOD_AVATARPRESETS_DONOTUSE.SILVER_Ubisoft",         "Conjunto oficial Ubisoft" },

	-- DedSec / Neon / Urbanos
	{ "DedSec Oficial",           "_W2CH_MOD_AVATARPRESETS_DONOTUSE.avatar_Dedsec",          "Conjunto oficial DedSec" },
	{ "DedSec Events (Especial)", "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_DedsecEvents",    "Traje recompensa eventos DedSec" },
	{ "Shuffler (Secreto)",       "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_Shuffler",        "Traje secreto del Shuffler" },
	{ "BlackHat (Oscuro)",        "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_BlackHat",          "Estilo hacker oscuro" },
	{ "Neon Rave",                "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_NeonRave",          "Colores neon brillantes" },
	{ "Punk (Rebelde)",           "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_Punk",              "Estilo punk / cuero" },
	{ "Street Art (Graffiti)",    "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_StreetArt",         "Estilo graffiti colorido" },
	{ "16-Bits (Gamer)",          "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_16bits",            "Estilo retro 16-bits" },
	{ "Fresh (Streetwear)",       "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_Fresh",             "Urbano streetwear" },
	{ "Pop Art",                  "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_PopArt",            "Estilo Pop Art" },
	{ "Psychedelic (Arcoiris)",   "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_Psychedelic",       "Estilo psicodelico colorido" },
	{ "Glam",                     "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_Glam",              "Estilo Glam brillante" },
	{ "Cult Member",              "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_CultMember",        "Tunica y mascara oscura" },

	-- Elegantes / Bandas / Clasicos
	{ "Private Eye (Detective)",  "_W2CH_MOD_AVATARPRESETS_DONOTUSE.BRONZE_PrivateEye",      "Gabardina y sombrero detective" },
	{ "Englishman (Britanico)",   "_W2CH_MOD_AVATARPRESETS_DONOTUSE.GOLD_Englishman",        "Traje elegante britanico" },
	{ "Al Capone (Mafioso)",      "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_AlCapone",        "Traje clasico Al Capone" },
	{ "Bratva",                   "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_Bratva",          "Conjunto banda Bratva" },
	{ "Tezcas",                   "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_Tezcas",          "Conjunto banda Tezcas" },
	{ "Auntie Shu Boys",          "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_AuntieShuBoys",   "Conjunto Auntie Shu Boys" },
	{ "580s",                     "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_580s",            "Conjunto 580s" },
	{ "Ragnarok",                 "_W2CH_MOD_AVATARPRESETS_DONOTUSE.REWARD_Ragnarok",        "Conjunto Ragnarok" },
	{ "Anos 70 (Seventies)",      "_W2CH_MOD_AVATARPRESETS_DONOTUSE.SILVER_Seventies",       "Estilo retro anos 70" },
	{ "Bay Area Thrash",          "_W2CH_MOD_AVATARPRESETS_DONOTUSE.BRONZE_BayAreaThrash",   "Estilo thrash metal" },
	{ "Hometown",                 "_W2CH_MOD_AVATARPRESETS_DONOTUSE.BRONZE_Hometown",        "Estilo casual Hometown" },
	{ "Patriotic",                "_W2CH_MOD_AVATARPRESETS_DONOTUSE.BRONZE_Patriotic",       "Estilo clasico americano" },
	{ "Homeless",                 "_W2CH_MOD_AVATARPRESETS_DONOTUSE.SILVER_Homeless",        "Abrigos y capas" }
}

local function PacksMenu()
	local menu = UI.SimpleMenu()
	menu:SetTitle("[8] PACKS DE ROPA (1 CLIC)")
	AddBackButton(menu)
	menu:AddSearch("Buscar pack...", "Policia, Aiden, Shuffler, Neon...")

	menu:AddButton("Abrir Armario Aqui", "Abre el guardarropa en cualquier lugar", function()
		if type(OpenMenuPage) == "function" then
			pcall(OpenMenuPage, "UIMenuPageDB.9223372046350598820")
		end
	end)

	for _, entry in ipairs(DedSecOutfitPresets) do
		local name, modelPath, hint = unpack(entry)
		menu:AddButton(name, hint, function()
			ApplyPreset(modelPath, name)
		end)
	end

	return menu
end

table.insert(SimpleTrainerMenuItems, { "[8] Packs de Ropa (1 Clic)", "42 conjuntos completos al instante", Script():CacheMenu(PacksMenu) })
