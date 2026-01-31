Logger.Info("НАЧАЛО РАЗРУШЕНИЯ ARC9...")

if GOLU == nil then error("GOLU НЕТУ В СИСТЕМЕ((((((((") end

GOLU.Addons.ARC9 = GOLU.Addons.ARC9 or {}

GOLU.Addons.ARC9.CreateIcon = function(MaterialPath)
	if not CLIENT then return Material("hud/killicons/default") end
	
	return CreateMaterial("golu_arc9_icon_" .. string.Replace(MaterialPath, "/", "_"), "UnlitGeneric", {
		["$basetexture"] = MaterialPath,
		["$translucent"] = "1",
		["$vertexalpha"] = "1",
		["$vertexcolor"] = "1",
		["$ignorez"    ] = "1"
	})
end

GOLU.Addons.ARC9.CreateSticker = function(Name, Description, Material__)
	local ID = string.lower(Material__)
	Material__ = "golu/arc9/sticker/" .. Material__
	local ATT = {
		PrintName = Name,
		CompactName = Name,
		Description = Description,
		Icon = GOLU.Addons.ARC9.CreateIcon(Material__),
		Free = true,
		Category = "stickers",
		Folder = "GOLU",
		StickerMaterial = Material__
	}
	ARC9.LoadAttachment(ATT, "golu_sticker_" .. ID)
	return ATT
end

GOLU.Addons.ARC9.CreateSticker("GOLU", "Ребята))) да это же тот самый, как это называется...", "GOLU")
GOLU.Addons.ARC9.CreateSticker("Лицо Дея", "Кто скрывается под маской..., да я про тебя дей", "DayFace")
GOLU.Addons.ARC9.CreateSticker("Горшок Бригадира", "Это черепаха растение горшок на аватарке Бригадира стояло", "Pot")
GOLU.Addons.ARC9.CreateSticker("Писечник", "Литуимский гуманоид, пизда гнилая", "Pisechnik")
GOLU.Addons.ARC9.CreateSticker("Гравировка [1]", "Кто насилует во время выполнения кода?", "Engraving1")
GOLU.Addons.ARC9.CreateSticker("Гравировка [2]", "execute///", "Engraving2")
GOLU.Addons.ARC9.CreateSticker("Windows 7", "Фруты аэробика----", "Windows")
GOLU.Addons.ARC9.CreateSticker("Ошибка", "Ну дайте поиграть в вормс((((", "Error")
GOLU.Addons.ARC9.CreateSticker("Гравировка [3]", "V0 ID", "Engraving3")

GOLU.Addons.ARC9.CreateCamouflage = function(Name, Description, Material__, Scale)
	if Scale == nil then Scale = 1 end
	local ID = string.lower(Material__)
	Material__ = "golu/arc9/camouflage/" .. Material__
	local ATT = {
		PrintName = Name,
		CompactName = Name,
		Description = Description,
		Icon = GOLU.Addons.ARC9.CreateIcon(Material__),
		Free = true,
		Category = "universal_camo",
		Folder = "GOLU",
		CustomCamoTexture = Material__,
		CustomCamoScale = Scale
	}
	ARC9.LoadAttachment(ATT, "golu_camouflage_" .. ID)
	return ATT
end

GOLU.Addons.ARC9.CreateCamouflage("Шум", "Random every pixel shader OpenGL GLSL", "Noise", 3)
GOLU.Addons.ARC9.CreateCamouflage("Шум (Анимированный)", "Random every pixel shader OpenGL GLSL VERY LAGGY BITCH", "NoiseRand", 3000)
GOLU.Addons.ARC9.CreateCamouflage("Шум (Красный)", "Random every R pixel shader OpenGL GLSL", "NoiseRed", 3)
GOLU.Addons.ARC9.CreateCamouflage("Шум (Красный, Анимированный)", "Random every R pixel shader OpenGL GLSL VERY LAGGY BITCH", "NoiseRedRand", 3000)
GOLU.Addons.ARC9.CreateCamouflage("Ошибка", "SurvivalTools не нашёл текстуру...", "Error", 3)
GOLU.Addons.ARC9.CreateCamouflage("Ржавчина", "ЯП RUST ДЛЯ ХУЕСОСОВ!!!", "Rust", 2)
GOLU.Addons.ARC9.CreateCamouflage("ASCII Небо", "Консоль в небе", "ASCIISky", 6)
GOLU.Addons.ARC9.CreateCamouflage("ГЛЮК", "12345678990", "BlackGlitch", 1000)
GOLU.Addons.ARC9.CreateCamouflage("Личико", "Почему он лыбится", "PurpleFace", 10)
GOLU.Addons.ARC9.CreateCamouflage("Челы из WoowzCore", "Они танцуют", "WoowzCore", 10)
GOLU.Addons.ARC9.CreateCamouflage("1000 Объектов", "У меня лагало(((, хотя хз не помню", "WoowzEngine", 4)
GOLU.Addons.ARC9.CreateCamouflage("Блок изумруда", "Блок изумруда из BloodRaw", "BlockEmerald", 32)