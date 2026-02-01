local JoinArguments = function(...)
	local Arguments = {...}
	if #Arguments == 0 then return "NIL" end
	for i = 1, #Arguments do Arguments[i] = Arguments[i] == nil and "NIL" or tostring(Arguments[i]) end
	return table.concat(Arguments, ", ")
end

Logger = Logger or {}
Logger.Info = function(...)
	print("[GOLU] " .. JoinArguments(...))
end
Logger.Error = function(...)
	error("[GOLU] " .. JoinArguments(...))
end

if GOLU == nil then Logger.Info("GOLU ЗАГРУЖЕН В ТВОЮ СИСТЕМУ...") else Logger.Info("GOLU И ТАК УЖЕ В ТВОЕЙ СИСТЕМЕ xD") end

-- ОБЩИЙ МОДУЛЬ ЛИТУИЗМА
GOLU = GOLU or {}

GOLU.Constant = GOLU.Constant or {}
GOLU.Constant.OptionsLabel = "L1TU1SM"
GOLU.Constant.ConVarPrefix = "golu_"
GOLU.Constant.ConfigPrefix = "[SYS] "
GOLU.Constant.DefaultConfig = "!Обычный"
GOLU.Constant.JSONExtension = "json"


GOLU.Addons = GOLU.Addons or {}

GOLU.Other = GOLU.Other or {}
-- Создаёт новый массив, беря за основу другой и добавляет в него данные
GOLU.Other.Merge = function(Base, Override)
	local Result = {}
	
	for K, V in pairs(Base    ) do Result[K] = V end
	for K, V in pairs(Override) do Result[K] = V end
	
	return Result
end
-- Соединяет объекты в одну строку через ", "
GOLU.Other.JoinArguments = JoinArguments
-- Превращает строку в уникальный цвет
GOLU.Other.StringToColor = function(S)
	local Seed = 0
	for i = 1, #S do
		local C = string.byte(S, i)
		Seed = bit.bxor(bit.lshift(Seed, 5) % 0xFFFFFFFF, C * 2654435761)
	end

	return Color(bit.rshift(bit.band(Seed, 0xFF0000), 16), bit.rshift(bit.band(Seed, 0x00FF00), 8), bit.band(Seed, 0x0000FF), 255)
end
-- Создаёт функцию/формулу по строке, к примеру ("(V - 32) * 0.5", { "V" }), return [Скомпилировалась функция?, Функция, Ошибка]
GOLU.Other.StringFormula = function(Name, Expression, ErrorValue, AcceptValues, HasReturn)
	if HasReturn == nil then HasReturn = true end
	local CreateCode = function(Expression__) return "return function(" .. table.concat(AcceptValues, ", ") .. ") " .. (HasReturn and "return " or "") .. Expression__ .. " end" end
	local F = CompileString(CreateCode(Expression or ErrorValue), Name, false)
	if type(F) == "string" then return { false, ErrorValue ~= nil and CompileString(CreateCode(ErrorValue) or nil, Name .. "_ErrorReturn", false)(), F } end
	return { true, F() }
end
-- Выбирает лучший цвет для текста, учитывая цвет фона
GOLU.Other.BestTextColor = function(BackgroundColor)
	local R = BackgroundColor.r / 255
	local G = BackgroundColor.g / 255
	local B = BackgroundColor.b / 255

	R = (R <= 0.03928) and (R / 12.92) or ((R + 0.055) / 1.055) ^ 2.4
	G = (G <= 0.03928) and (G / 12.92) or ((G + 0.055) / 1.055) ^ 2.4
	B = (B <= 0.03928) and (B / 12.92) or ((B + 0.055) / 1.055) ^ 2.4

	local Luminance = 0.2126 * R + 0.7152 * G + 0.0722 * B

	if Luminance > 0.179 then
		return Color(0, 0, 0, 255)
	else
		return Color(255, 255, 255, 255)
	end
end

GOLU.Debug = GOLU.Debug or {}
GOLU.Debug.Log = GOLU.Debug.Log or {}
GOLU.Debug.Log.ConVarWarn = true


GOLU.Game = GOLU.Game or {}
-- Создаёт клиентские ConVars (вызывать в CLIENT)
GOLU.Game.CreateClientConVars = function(ConVars)
	for K, V in pairs(ConVars) do
		CreateClientConVar(GOLU.Constant.ConVarPrefix .. K, V, true, false)
	end
end
-- Получает клиентский ConVar (вызывать в CLIENT)
GOLU.Game.CCV = function(Name) FullName = GOLU.Constant.ConVarPrefix .. Name local Result = GetConVar(FullName) if(GOLU.Debug.Log.ConVarWarn and not Result)then Logger.Error("Не найден ConVar (string) [\"" .. Name .. "\"]") end return Result end
-- Получает значение клиенского ConVar (string) (вызывать в CLIENT)
GOLU.Game.CCV_S = function(Name) local FullName = GOLU.Constant.ConVarPrefix .. Name if(GOLU.Debug.Log.ConVarWarn and not GetConVar(FullName))then Logger.Error("Не найден ConVar (string) [\"" .. Name .. "\"]") end return GetConVarString(FullName) end
-- Получает значение клиенского ConVar (number) (вызывать в CLIENT)
GOLU.Game.CCV_N = function(Name) local FullName = GOLU.Constant.ConVarPrefix .. Name if(GOLU.Debug.Log.ConVarWarn and not GetConVar(FullName))then Logger.Error("Не найден ConVar (number) [\"" .. Name .. "\"]") end return GetConVarNumber(FullName) end
-- Получает значение клиенского ConVar (boolean) (вызывать в CLIENT)
GOLU.Game.CCV_B = function(Name) return GOLU.Game.CCV_N(Name) == 1 end

GOLU.String = GOLU.String or {}
-- Убирает ".00" в конце строки (для числовых строк)
GOLU.String.FixNumberString = function(S) if(S:match("^%-?%d+%.00$"))then return S:gsub("%.00$", "") end return S end
-- Конвертирует массив в JSON
GOLU.String.ToJSON = function(Obj, Fancy, ChangeQuotes) if ChangeQuotes == nil then ChangeQuotes = true end local R = util.TableToJSON(Obj, Fancy or false) return ChangeQuotes and R:gsub("   ", "⇥"):gsub("\"", "”"):gsub("\\", "⧵") or R end
-- Конвертирует JSON в массив
GOLU.String.FromJSON = function(JSON, ChangeQuotes) if ChangeQuotes == nil then ChangeQuotes = true end return util.JSONToTable(ChangeQuotes and JSON:gsub("⇥", "   "):gsub("”", "\""):gsub("⧵", "\\") or JSON) end
-- Превращает в Base64
GOLU.String.ToBase64 = function(S) return util.Base64Encode(S) end
-- Получает из Base64
GOLU.String.FromBase64 = function(S) return util.Base64Decode(S) end
-- Переводит русский текст в русский английскими буквами
GOLU.String.Transliterate_Map = {["а"]="a",["б"]="b",["в"]="v",["г"]="g",["д"]="d",["е"]="e",["ё"]="yo",["ж"]="zh",["з"]="z",["и"]="i",["й"]="y",["к"]="k",["л"]="l",["м"]="m",["н"]="n",["о"]="o",["п"]="p",["р"]="r",["с"]="s",["т"]="t",["у"]="u",["ф"]="f",["х"]="h",["ц"]="ts",["ч"]="ch",["ш"]="sh",["щ"]="sch",["ъ"]="",["ы"]="y",["ь"]="",["э"]="e",["ю"]="yu",["я"]="ya"}
GOLU.String.Transliterate = function(S)
	S = GOLU.String.Lower(S):gsub("[%z\1-\127\194-\244][\128-\191]*", function(C)
		return GOLU.String.Transliterate_Map[C] or C
	end)
	return S:gsub("[^a-z0-9_%-]", "_")
end
-- Делает буквы lowercase (в том числе киррилицу)
GOLU.String.Lower_Map = { ["А"]="а", ["Б"]="б", ["В"]="в", ["Г"]="г", ["Д"]="д", ["Е"]="е", ["Ё"]="ё", ["Ж"]="ж", ["З"]="з", ["И"]="и", ["Й"]="й", ["К"]="к", ["Л"]="л", ["М"]="м", ["Н"]="н", ["О"]="о", ["П"]="п", ["Р"]="р", ["С"]="с", ["Т"]="т", ["У"]="у", ["Ф"]="ф", ["Х"]="х", ["Ц"]="ц", ["Ч"]="ч", ["Ш"]="ш", ["Щ"]="щ", ["Ъ"]="ъ", ["Ы"]="ы", ["Ь"]="ь", ["Э"]="э", ["Ю"]="ю", ["Я"]="я" }
GOLU.String.Lower = function(S)
	S = string.lower(S):gsub("[%z\1-\127\194-\244][\128-\191]*", function(C)
		return GOLU.String.Lower_Map[C] or C
	end)

	return S
end
-- Делает буквы uppercase (в том числе киррилицу)
GOLU.String.Upper_Map = { ["а"]="А", ["б"]="Б", ["в"]="В", ["г"]="Г", ["д"]="Д", ["е"]="Е", ["ё"]="Ё", ["ж"]="Ж", ["з"]="З", ["и"]="И", ["й"]="Й", ["к"]="К", ["л"]="Л", ["м"]="М", ["н"]="Н", ["о"]="О", ["п"]="П", ["р"]="Р", ["с"]="С", ["т"]="Т", ["у"]="У", ["ф"]="Ф", ["х"]="Х", ["ц"]="Ц", ["ч"]="Ч", ["ш"]="Ш", ["щ"]="Щ", ["ъ"]="Ъ", ["ы"]="Ы", ["ь"]="Ь", ["э"]="Э", ["ю"]="Ю", ["я"]="Я" }
GOLU.String.Upper = function(S)
	S = string.upper(S):gsub("[%z\1-\127\194-\244][\128-\191]*", function(C)
		return GOLU.String.Upper_Map[C] or C
	end)

	return S
end
-- Заменяет в строке все Values на указанные значения ("String <Test>!!!", {["Test"] = "ABC"}) => "String ABC!!!"
GOLU.String.Replacements = function(S, Values)
	if S == nil then return nil end
	
	local MaxDepth = 10
	local R = S
	
	for _ = 1, MaxDepth do
		local Changed = false
		
		R = string.gsub(R, "<([%w_]+)>", function(K)
			local V = Values[K]
			if V ~= nil then
				Changed = true
				return tostring(V)
			end
			return "<" .. K .. ">"
		end)
		
		if not Changed then break end
	end
	
	return R
end


GOLU.File = GOLU.File or {}
-- Сохранение объекта
GOLU.File.Save = function(Name, Obj)
	file.Write("golu/" .. Name .. "." .. GOLU.Constant.JSONExtension, GOLU.String.ToJSON(Obj, true, false))
end
-- Загрузка объекта + что возвращать если не найдено
GOLU.File.Load = function(Name, Default)
	if Default == nil then Default = {} end

	if file.Exists("golu/" .. Name .. "." .. GOLU.Constant.JSONExtension, "DATA") then
		return GOLU.String.FromJSON(file.Read("golu/" .. Name .. "." .. GOLU.Constant.JSONExtension, "DATA"), false) or Default
	else
		return Default
	end
end


GOLU.Render = GOLU.Render or {}
-- Рисует кнопку, с поддержкой цвета
GOLU.Render.ColorButton = function(Self, W, H, Color)
	if(!Self.m_bBackground) then return end

	if(Self.Depressed || Self:IsSelected() || Self:GetToggle()) then
		return SKIN.tex.Button_Down(0, 0, W, H, Color)
	end

	if(!Self:IsEnabled()) then
		return SKIN.tex.Button_Dead(0, 0, W, Color)
	end

	if(Self.Hovered) then
		return SKIN.tex.Button_Hovered(0, 0, W, H, Color)
	end

	SKIN.tex.Button(0, 0, W, H, Color)
	
	return false
end
-- Рисует скруглённую панель, с поддержкой Outline
GOLU.Render.RoundedBoxOutline = function(Round, X, Y, W, H, Color__, Thickness, OutlineColor)
	if Thickness == nil then Thickness = 1 end
	if OutlineColor == nil then OutlineColor = Color(0, 0, 0, 220) end
	draw.RoundedBox(Round, X, Y, W, H, OutlineColor)
	draw.RoundedBox(Round, X + Thickness, Y + Thickness, W - Thickness * 2, H - Thickness * 2, Color__)
end
-- Добавляет обводку объекту (вызывается в рендере)
local __Halos = {}
GOLU.Render.AddHalo = function(Entity, Color__, BlurX, BlurY, Passes, Additive, IgnoreZ)
	if Color__ == nil then Color__ = Color(255, 255, 255) end
	if BlurX == nil then BlurX = 2 end
	if BlurY == nil then BlurY = 2 end
	if Passes == nil then Passes = 1 end
	if Additive == nil then Additive = true end
	if IgnoreZ == nil then IgnoreZ = false end
	
	if not IsValid(Entity) then return end
	__Halos[Entity] = {Color__, BlurX, BlurY, Passes, Additive, IgnoreZ}
end


GOLU.UI = GOLU.UI or {}
-- Создание выбора настроек
GOLU.UI.Config = function(Category, Configs)
	local Panel = vgui.Create("DPanel")
	Panel:SetTall(30)
	
	local Folder = "config/" .. Category
	local FullFolder = "golu/" .. Folder
	file.CreateDir(FullFolder)
	
	local DefaultConfig = Configs[""]
	if not DefaultConfig then Logger.Error("Не найден дефолтный конфиг для [" .. Category .. "]!") end
	
	local Combo = vgui.Create("DComboBox", Panel)
	Combo:SetTooltip("Создаёт конфиги по пути \"garrysmod/data/golu/" ..  Folder .. "\"")
	Combo:Dock(FILL)

	local LoadedConfigs = {} 

	local RemoveButton = vgui.Create("DButton", Panel)
	RemoveButton:Dock(RIGHT)
	RemoveButton:SetWide(25)
	RemoveButton:SetText("-")
	RemoveButton:SetTooltip("Удалить выбранный конфиг")
	RemoveButton.DoClick = function()
		local Name = Combo:GetSelected()
		if not Name or Name == "" then return end
		if Name:sub(1, #GOLU.Constant.ConfigPrefix) == GOLU.Constant.ConfigPrefix then return end
		Derma_Query("Вы действительно хотите удалить конфиг \"" .. Combo:GetSelected() .. "\"?","Предупреждение","Да",function()
			local Path = FullFolder .. "/" .. LoadedConfigs[Name]["FileName"] .. "." .. GOLU.Constant.JSONExtension
			if file.Exists(Path, "DATA") then
				file.Delete(Path, "DATA")
				LoadedConfigs[Name] = nil
				Combo:SetValue("")
				Panel:Reload()
			end
		end, "Нет", function() end)
	end
	
	local AddButton = vgui.Create("DButton", Panel)
	AddButton:Dock(RIGHT)
	AddButton:SetWide(25)
	AddButton:SetText("+")
	AddButton:SetTooltip("Создать новый конфиг")
	AddButton.DoClick = function()
		Derma_StringRequest("Новый конфиг", "Придумайте название конфигу (если совпадает, то перезапишет)", Combo:GetSelected(), function(S)
			if S == "" or S:sub(1, #GOLU.Constant.ConfigPrefix) == GOLU.Constant.ConfigPrefix then return end
			
			local Do = function()
				local Config = {
					["Name"    ] = S,
					["FileName"] = GOLU.String.Transliterate(S)
				}
				for K, V in pairs(DefaultConfig) do
					Config[K] = GOLU.Game.CCV_S(K)
				end
				GOLU.File.Save(Folder .. "/" .. Config.FileName, Config)
				
				Config["Name"] = nil
				LoadedConfigs[S] = Config
				Panel:Reload()
				
				Combo:SetValue(S)
			end
			
			if(LoadedConfigs[S] ~= nil)then
				Derma_Query("Вы действительно хотите заменить конфиг \"" .. S .. "\"?","Предупреждение","Да",Do,"Нет",function() end)
			else
				Do()
			end
		end)
	end
	
	LoadedConfigs[GOLU.Constant.ConfigPrefix .. GOLU.Constant.DefaultConfig] = DefaultConfig
	
	for K, V in pairs(Configs) do
		if(K ~= "")then LoadedConfigs[GOLU.Constant.ConfigPrefix .. K] = V end
	end
	
	for K, V in ipairs(file.Find(FullFolder .. "/*." .. GOLU.Constant.JSONExtension, "DATA")) do
		local FileName = string.StripExtension(V)
		local Config = GOLU.File.Load(Folder .. "/" .. string.StripExtension(V))
		local Name = Config["Name"]
		Config["Name"] = nil
		Config["FileName"] = FileName
		LoadedConfigs[Name or ("ERROR " .. math.random())] = Config
	end
	
	function Panel:Reload()
		Combo:Clear()
		for K, V in pairs(LoadedConfigs) do
			Combo:AddChoice(K)
		end
	end
	Panel:Reload()
	
	Combo.OnSelect = function(Self, Index, Text, Data)
		if Text == "" then return end
		
		local Config = LoadedConfigs[Text]
		for K, V in pairs(Config) do
			if(K ~= "FileName")then GOLU.Game.CCV(K):SetString(V) end
		end
	end
	
	return Panel
end
-- Создаёт Enum для ConVar
GOLU.UI.Enum = function(Info, Datas, Name)
	local ConVarName = GOLU.Constant.ConVarPrefix .. Name

	local Container = vgui.Create("DPanel")
	Container:SetSize(250, 40)
	Container.Paint = function() end

	local Label = vgui.Create("DLabel", Container)
	Label:SetText(Info)
	Label:SetFont("DermaDefault")
	Label:SetColor(Color(0, 0, 0, 255))
	Label:SizeToContents()

	local C = vgui.Create("DComboBox", Container)
	C:SetPos(0, 20)
	C:SetSize(200, 20)
	for K, V in pairs(Datas) do C:AddChoice(K, V) end
	
	local Update__ = false
	C.OnSelect = function(Self, Index, Text, Data)
		if Update__ then return end
		GOLU.Game.CCV(Name):SetString(Data)
	end
	
	C:SetValue(C:GetOptionTextByData(GOLU.String.FixNumberString(GOLU.Game.CCV_S(Name))))
	
	cvars.AddChangeCallback(ConVarName, function(Self, Old, New) 
		Update__ = true
		C:SetValue(C:GetOptionTextByData(GOLU.String.FixNumberString(New)))
		Update__ = false
	end, "GOLU_Enum_ConVar_" .. Name)
	
	return Container
end
-- Создаёт элемент с поддержкой иерархии элементов (Не сохраняет "Ignore")
GOLU.UI.Hierarchy = function(Name, ConVar, EditFunction, DestroyRejectFunction)
	local Hierarchy = vgui.Create("DPanel")
	
	local ConVarName = GOLU.Constant.ConVarPrefix .. ConVar
	
	Hierarchy.EditFunction = EditFunction or function() end
	
	Hierarchy.DestroyRejectFunction = DestroyRejectFunction or function() return false end
	
	Hierarchy.Elements = {}
	
	local MainColor = Color(100, 100, 100, 255)
	
	Hierarchy:SetSize(200, 400)
	Hierarchy.Paint = function(Self, W, H)
		GOLU.Render.RoundedBoxOutline(4, 0, 0, W, H, MainColor)
        draw.SimpleText(Name, "DermaDefaultBold", 5, 5, Color(255,255,255), 0, 0)
		
		if(next(Hierarchy.Elements) == nil)then
			draw.SimpleText("Иерархия пустая!", "DermaDefaultBold", 5, 25, Color(255,255,255), 0, 0)
		end
	end
	
	local Scroll = vgui.Create("DScrollPanel", Hierarchy)
	Scroll:Dock(FILL)
	Scroll:DockMargin(5, 25, 5, 5)
	Scroll.OnMouseWheeled = function(Self, Delta)
		if not Scroll.VBar.Enabled then return false end
		Scroll.VBar:AddScroll(-Delta)
		return true
	end
	local ScrollPaint = Scroll.Paint
	Scroll.Paint = function(Self, W, H)
		GOLU.Render.RoundedBoxOutline(4, 0, 0, W, H, MainColor)
		ScrollPaint(Self, W, H)
	end
	
	local ButtonPanel = vgui.Create("DPanel", Hierarchy)
	ButtonPanel:SetTall(25)
	ButtonPanel:Dock(BOTTOM)
	ButtonPanel:DockPadding(2, 2, 2, 2)
	ButtonPanel.Paint = function() end
	ButtonPanel.PerformLayout = function(Self)
		Self:SetWide(Self:GetParent():GetWide())
	end

	local RemoveAllButton = vgui.Create("DButton", ButtonPanel)
	RemoveAllButton:SetText("All -")
	RemoveAllButton:Dock(RIGHT)
	RemoveAllButton:SetWide(50)
	RemoveAllButton.Paint = function(Self, W, H) GOLU.Render.ColorButton(Self, W, H, Color(200, 50, 50, 255)) end
	RemoveAllButton:SetTextColor(GOLU.Other.BestTextColor(Color(200, 50, 50, 255)))
	RemoveAllButton.DoClick = function() if(next(Hierarchy.Elements) == nil or Hierarchy.DestroyRejectFunction())then return end Derma_Query("Вы действительно хотите всё очистить?","Предупреждение","Да",function() Hierarchy:Clear() end, "Нет", function() end)end
	RemoveAllButton:SetTooltip("Удаляет все элементы из иерархии")
	
	local AddButton = vgui.Create("DButton", ButtonPanel)
	AddButton:SetText("+")
	AddButton:Dock(FILL)
	AddButton:SetTall(50)
	AddButton.Paint = function(Self, W, H) GOLU.Render.ColorButton(Self, W, H, Color(50, 200, 50, 255)) end
	AddButton:SetTextColor(GOLU.Other.BestTextColor(Color(50, 200, 50, 255)))
	AddButton.DoClick = function() Hierarchy:AddElement({}) end
	AddButton:SetTooltip("Создаёт новый элемент в иерархии")
	
	function Hierarchy:Refresh()
		Scroll:Clear()
		for i, Element in ipairs(Hierarchy.Elements) do
			if type(Element["Name"]) ~= "string" then Element["Name"] = "ERROR" end
		
			local Line = vgui.Create("DPanel", Scroll)
			Line:SetSize(Scroll:GetWide(), 30)
			Line:Dock(TOP)
			Line:DockMargin(1, 1, 1, 1)
			Line:DockPadding(2, 2, 5, 2)
			Line.Paint = function(Self, W, H)
				local UniqueColor = GOLU.Other.StringToColor(Element.Name)
				GOLU.Render.RoundedBoxOutline(0, 0, 0, W, H, UniqueColor)
                draw.SimpleText(i .. ": ", "DermaDefault", 5, 5, Color(255,255,255))
			end
			Line.PerformLayout = function(Self)
				Self:SetWide(Self:GetParent():GetWide())
			end
			
			local NameEntry = vgui.Create("DTextEntry", Line)
			NameEntry:SetText(Element.Name)
			NameEntry:Dock(FILL)
			NameEntry:DockMargin(25, 0, 5, 0)
			NameEntry:SetFont("DermaDefaultBold")
			NameEntry.OnEnter = function(Self)
				Element.Name = Self:GetText()
				Hierarchy:UpdateConVar()
			end
			
			local X = 0
			function CreateButton__(Text, Tooltip, Color__, OnClick)
				local B = vgui.Create("DButton", Line)
				B:SetText(Text)
				B:SetSize(25, 25)
				B:DockMargin(2, 0, 2, 0)
				B:Dock(RIGHT)
				B:SetPos(X, 2)
				X = X + B:GetWide() + 5
				B.DoClick = OnClick
				B:SetTooltip(Tooltip)
				B:SetTextColor(GOLU.Other.BestTextColor(Color__))
				
				B.Paint = function(Self, W, H) GOLU.Render.ColorButton(Self, W, H, Color__) end
			end
			
			CreateButton__("-", "Удаляет элемент", Color(200, 50, 50, 255), function()
				Hierarchy:RemoveElement(i)
			end)
			CreateButton__("C", "Клонирует элемент", Color(50, 200, 50, 255), function()
				local Element = table.Copy(Hierarchy.Elements[i])
				Element["Name"] = Element["Name"] .. " (Clone)"
				Hierarchy:AddElementI(Element, i)
			end)
			CreateButton__("E", "Редактирует элемент", Color(230, 230, 50, 255), function()
				Hierarchy:OpenEditor(i)
			end)
			CreateButton__("↓", "Опускает вниз элемент", Color(150, 50, 200, 255), function()
				local Count = #Hierarchy.Elements
				if Count < 2 then return end
				local New_i = i + 1
				if New_i > Count then
					local Element = table.remove(Hierarchy.Elements, i)
					table.insert(Hierarchy.Elements, 1, Element)
				else
					Hierarchy.Elements[i], Hierarchy.Elements[New_i] = Hierarchy.Elements[New_i], Hierarchy.Elements[i]
				end
				Hierarchy:Refresh()
			end)
			CreateButton__("↑", "Поднимает вверх элемент", Color(50, 150, 230, 255), function()
				local Count = #Hierarchy.Elements
				if Count < 2 then return end
				local New_i = i - 1
				if New_i < 1 then
					local Element = table.remove(Hierarchy.Elements, i)
					table.insert(Hierarchy.Elements, Element)
				else
					Hierarchy.Elements[i], Hierarchy.Elements[New_i] = Hierarchy.Elements[New_i], Hierarchy.Elements[i]
				end
				Hierarchy:Refresh()
			end)
		end
		Hierarchy:UpdateConVar()
	end
	
	local Update__ = false
	function Hierarchy:UpdateConVar()
		if Update__ then return end
		local R = Hierarchy.Elements
		for K, V in ipairs(R) do V["Ignore"] = nil end
		
		GOLU.Game.CCV(ConVar):SetString(GOLU.String.ToJSON(R))
	end
	
	local TotalElements = 0
	function Hierarchy:AddElementI(Element, i)
		if(Element.Name == nil)then Element.Name = "Элемент #" .. TotalElements end
		TotalElements = TotalElements + 1
		table.insert(Hierarchy.Elements, i + 1, Element)
		Hierarchy:Refresh()
	end
	
	function Hierarchy:AddElement(Element)
		Hierarchy:AddElementI(Element, #Hierarchy.Elements)
		
		Scroll:GetVBar():SetScroll(Scroll:GetVBar().CanvasSize)
	end
	
	function Hierarchy:RemoveElement(Index)
		if Hierarchy.DestroyRejectFunction() then return end
	
		table.remove(Hierarchy.Elements, Index)
		Hierarchy:Refresh()
	end
	
	function Hierarchy:Clear()
		if Hierarchy.DestroyRejectFunction() then return end
	
		Hierarchy.Elements = {}
		Hierarchy:Refresh()
	end
	
	function Hierarchy:OpenEditor(i)
		Hierarchy.EditFunction(self, i)
	end
	
	function Hierarchy:SetNewData(JSON)
		JSON = JSON or "[]"
		Update__ = true
		Hierarchy.Elements = GOLU.String.FromJSON(JSON) or {}
		Hierarchy:Refresh()
		Update__ = false
	end
	
	Hierarchy:SetNewData(GOLU.Game.CCV_S(ConVar))
	
	cvars.AddChangeCallback(ConVarName, function(Self, Old, New)
		Hierarchy:SetNewData(New)
	end, "GOLU_Hierarchy_ConVar_" .. ConVar)
	
	return Hierarchy
end

if not CLIENT then return end

hook.Add("PopulateToolMenu", "GOLU_Options_Heart", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "!MAIN!", "!MAIN!", "", "",function(Panel)
		Panel:ClearControls()

		Panel:Help("HI " .. LocalPlayer():Nick() .. ", WELCOME THERE!")
	end)
end)

hook.Add("PreDrawHalos", "GOLU_Halos", function()
	for K, V in pairs(__Halos) do
		halo.Add({K}, V[1], V[2], V[3], V[4], V[5], V[6])
		__Halos[K] = nil
	end
end)