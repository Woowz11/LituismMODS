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
GOLU.Addons.ARC9.CreateSticker("Символ солнца", "Никак не связано с фашизмом, боже что вы обо мне думаете?!!!", "Sun")
GOLU.Addons.ARC9.CreateSticker("Павел Pis. TV", "Боже что это за убожество(((( он стал призедентом мира", "Pavel")
GOLU.Addons.ARC9.CreateSticker("Это кто?", "...", "WhoIsThat")
GOLU.Addons.ARC9.CreateSticker("Сгнивший GOLU", "Это правда??? или это вне очередной брат GOLU, я склоняюсь ко второму, у него в руках ножницы", "RottenGOLU")
GOLU.Addons.ARC9.CreateSticker("BIOHAZARD", "ойой, кто напердел насрал полный унитаз говна биологически опасного зелёная жижа?", "Biohazard")
GOLU.Addons.ARC9.CreateSticker("RADIATION", "ойой, кто напердел насрал полный унитаз УРАНА, НЕПТУНИЯ, БЕРИЛИЯ, ПЛУТОНИЯ,  физически опасного слоновья нога?", "Radiation")
GOLU.Addons.ARC9.CreateSticker("Череп", "Реальный череп, я сфоткал у меня дома валялся", "Skull")

GOLU.Addons.ARC9.CreateCamouflage = function(Name, Description, Material__, Scale, MaterialFullPath)
	if MaterialFullPath == nil then MaterialFullPath = false end
	if Scale == nil then Scale = 1 end
	local ID = string.lower(Material__)
	if not MaterialFullPath then
		Material__ = "golu/arc9/camouflage/" .. Material__
	else
		ID = ID:gsub("/", "_")
	end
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
GOLU.Addons.ARC9.CreateCamouflage("Шум (Цветной)", "Random every RGB pixel shader OpenGL GLSL", "NoiseColor", 3)
GOLU.Addons.ARC9.CreateCamouflage("Шум (Цветной, Анимированный)", "Random every RGB pixel shader OpenGL GLSL VERY LAGGY BITCH", "NoiseColorRand", 3000)
GOLU.Addons.ARC9.CreateCamouflage("Шум (Красный)", "Random every R pixel shader OpenGL GLSL", "NoiseRed", 3)
GOLU.Addons.ARC9.CreateCamouflage("Шум (Красный, Анимированный)", "Random every R pixel shader OpenGL GLSL VERY LAGGY BITCH", "NoiseRedRand", 3000)
GOLU.Addons.ARC9.CreateCamouflage("Шум (Зелёный)", "Random every G pixel shader OpenGL GLSL", "NoiseGreen", 3)
GOLU.Addons.ARC9.CreateCamouflage("Шум (Зелёный, Анимированный)", "Random every G pixel shader OpenGL GLSL VERY LAGGY BITCH", "NoiseGreenRand", 3000)
GOLU.Addons.ARC9.CreateCamouflage("Шум (Синий)", "Random every B pixel shader OpenGL GLSL", "NoiseBlue", 3)
GOLU.Addons.ARC9.CreateCamouflage("Шум (Синий, Анимированный)", "Random every B pixel shader OpenGL GLSL VERY LAGGY BITCH", "NoiseBlueRand", 3000)
GOLU.Addons.ARC9.CreateCamouflage("Ошибка", "SurvivalTools не нашёл текстуру...", "Error", 3)
GOLU.Addons.ARC9.CreateCamouflage("Ржавчина", "ЯП RUST ДЛЯ ХУЕСОСОВ!!!", "Rust", 2)
GOLU.Addons.ARC9.CreateCamouflage("ASCII Небо", "Консоль в небе", "ASCIISky", 6)
GOLU.Addons.ARC9.CreateCamouflage("ГЛЮК", "12345678990", "BlackGlitch", 10)
GOLU.Addons.ARC9.CreateCamouflage("Личико", "Почему он лыбится", "PurpleFace", 10)
GOLU.Addons.ARC9.CreateCamouflage("Челы из WoowzCore", "Они танцуют", "WoowzCore", 10)
GOLU.Addons.ARC9.CreateCamouflage("1000 Объектов", "У меня лагало(((, хотя хз не помню", "WoowzEngine", 4)
GOLU.Addons.ARC9.CreateCamouflage("Блок изумруда", "Блок изумруда из BloodRaw", "BlockEmerald", 32)
GOLU.Addons.ARC9.CreateCamouflage("UV TEST", "Текстурка из WoowzCore кстати", "golu/UV", 4, true)
GOLU.Addons.ARC9.CreateCamouflage("Бинарный код", "11010000 10010001 11010000 10111000 11010000 10111101 11010000 10110000 11010001 10000000 11010000 10111101 11010001 10001011 11010000 10111001 00100000 11010000 10111010 11010000 10111110 11010000 10110100 00100000 11010000 10111011 11010000 10111110 11010000 10111011", "BinaryCode", 8)
GOLU.Addons.ARC9.CreateCamouflage("Линии", "Смешные иллюзии", "Lines", 4)
GOLU.Addons.ARC9.CreateCamouflage("Кожа GOLU", "Съешь её", "GOLUSkin", 8)
GOLU.Addons.ARC9.CreateCamouflage("Кожа GOLU (Его брата)", "Ну съешь, прошу же", "GOLUSkinInvert", 8)
GOLU.Addons.ARC9.CreateCamouflage("Схема", "Иди учи уроки, КАК ДЕЛАТЬ СОБСТВЕННЫЙ ПРОЦЕССОР С ПОДДЕРЖКОЙ АССЕМБЛЕРНЫХ КОМАНД, НЕ НАКОСЯЧ В МАТЕМАТИЧЕСКОМ МОДУЛЕ", "Scheme", 4)
GOLU.Addons.ARC9.CreateCamouflage("Микросхема", "Почему она красная, а чё я спрашиваю, кто я, кто ты, ты это я??? не иди нахуй", "Chip", 4)