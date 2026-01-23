local JoinArguments = function(...)
	local Arguments = {...}
	for i = 1, #Arguments do Arguments[i] = tostring(Arguments[i]) end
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
GOLU.Game.ProcessPreset = function(Preset)
	local Config__ = {}
		
	for K, V in pairs(Preset) do
		Config__[GOLU.Constant.ConVarPrefix .. K] = tostring(V)
	end
	
	return Config__
end
GOLU.Game.PresetAdd = function(Category, Name, Preset)
	presets.Add("golu_" .. Category, Name, GOLU.Game.ProcessPreset(Preset))
end

GOLU.String = GOLU.String or {}
-- Убирает ".00" в конце строки (для числовых строк)
GOLU.String.FixNumberString = function(S) if(S:match("^%-?%d+%.00$"))then return S:gsub("%.00$", "") end return S end
-- Конвертирует массив в JSON
GOLU.String.ToJSON = function(Obj) return util.TableToJSON(Obj, false) end
-- Конвертирует JSON в массив
GOLU.String.FromJSON = function(JSON) return util.JSONToTable(JSON:gsub("'", '"')) end

GOLU.File = GOLU.File or {}
-- Сохранение объекта
GOLU.File.Save = function(Name, Obj)
	file.Write("golu/" .. Name .. ".json", GOLU.String.ToJSON(Obj))
end
-- Загрузка объекта + что возвращать если не найдено
GOLU.File.Load = function(Name, Default)
	if file.Exists("golu/" .. Name .. ".json", "DATA") then
		return GOLU.String.FromJSON(file.Read("golu/" .. Name .. ".json", "DATA"))
	else
		return Default
	end
end


GOLU.UI = GOLU.UI or {}
-- Создание выбора настроек
GOLU.UI.Config = function(Panel, Name, DefaultConfig)
	local DefaultConfig__ = GOLU.Game.ProcessPreset(DefaultConfig)
	
	Panel:AddControl("ComboBox", { MenuButton = 1, Folder = "golu_" .. Name, Options = { [ "#preset.default" ] = DefaultConfig__ }, CVars = table.GetKeys( DefaultConfig__ ) })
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
-- Создаёт элемент с поддержкой иерархии элементов
GOLU.UI.Hierarchy = function(Name, ConVar, EditFunction)
	local Hierarchy = vgui.Create("DPanel")
	
	local ConVarName = GOLU.Constant.ConVarPrefix .. ConVar
	
	Hierarchy.EditFunction = EditFunction
	
	Hierarchy.Elements = {}
	
	Hierarchy:SetSize(200, 400)
	Hierarchy.Paint = function(Self, W, H)
		draw.RoundedBox(4, 0, 0, W, H, Color(50, 50, 50, 220))
        draw.SimpleText(Name, "DermaDefaultBold", 5, 5, Color(255,255,255), 0, 0)
		
		if(next(Hierarchy.Elements) == nil)then
			draw.SimpleText("Иерархия пустая!", "DermaDefaultBold", 5, 25, Color(255,255,255), 0, 0)
		end
	end
	
	local Scroll = vgui.Create("DScrollPanel", Hierarchy)
	Scroll:SetPos(5, 25)
	Scroll:SetTall(Hierarchy:GetTall() - 30)
	
	Scroll.PerformLayout = function(Self)
		Self:SetWide(Self:GetParent():GetWide() - 5)
	end
	
	local ButtonPanel = vgui.Create("DPanel", Hierarchy)
	ButtonPanel:SetTall(25)
	ButtonPanel:Dock(BOTTOM)
	ButtonPanel:DockPadding(2, 2, 2, 2)
	ButtonPanel.Paint = function() end
	ButtonPanel.PerformLayout = function(Self)
		Self:SetWide(Self:GetParent():GetWide())
	end

	local ButtonPaint__ = function(Self, W, H, Color__)
		draw.RoundedBox(4, 0, 0, W, H, Self:IsHovered() and Color(Color__.r + 50, Color__.g + 50, Color__.b + 50, Color__.a) or Color__) 

		draw.SimpleText(Self:GetText(), "DermaDefault", W / 2, H / 2, Self:IsHovered() and Color(0, 0, 0) or Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local AddButton = vgui.Create("DButton", ButtonPanel)
	AddButton:SetText("+")
	AddButton:Dock(LEFT)
	AddButton:SetTall(50)
	AddButton.PerformLayout = function(Self)
		Self:SetWide(Self:GetParent():GetWide() - 50)
	end
	AddButton.Paint = function(Self, W, H) ButtonPaint__(Self, W, H, Color(50, 200, 50, 255)) end
	AddButton.DoClick = function() Hierarchy:AddElement({}) end
	AddButton:SetTooltip("Создаёт новый элемент в иерархии")

	local RemoveAllButton = vgui.Create("DButton", ButtonPanel)
	RemoveAllButton:SetText("All -")
	RemoveAllButton:Dock(LEFT)
	RemoveAllButton:SetWide(50)
	RemoveAllButton.Paint = function(Self, W, H) ButtonPaint__(Self, W, H, Color(200, 50, 50, 255)) end
	RemoveAllButton.DoClick = function() if(next(Hierarchy.Elements) == nil)then return end Derma_Query("Вы действительно хотите всё очистить?","Предупреждение","Да",function() Hierarchy:Clear() end, "Нет", function() end)end
	RemoveAllButton:SetTooltip("Удаляет все элементы из иерархии")
	
	function Hierarchy:Refresh()
		Scroll:Clear()
		for i, Element in ipairs(Hierarchy.Elements) do
			local Line = vgui.Create("DPanel", Scroll)
			Line:SetSize(Scroll:GetWide(), 30)
			Line:Dock(TOP)
			Line:DockMargin(0, 0, 5, 5)
			Line.Paint = function(Self, W, H)
				local UniqueColor = GOLU.Other.StringToColor(Element.Name)
				UniqueColor.a = 180
				draw.RoundedBox(4, 0, 0, W, H, UniqueColor)
                draw.SimpleText(i .. ": ", "DermaDefault", 5, 5, Color(255,255,255))
			end
			
			local NameEntry = vgui.Create("DTextEntry", Line)
			NameEntry:SetText(Element.Name)
			NameEntry:Dock(FILL)
			NameEntry:DockMargin(20, 2, 5, 2)
			NameEntry:SetFont("DermaDefaultBold")
			NameEntry:SetUpdateOnType(true)
			NameEntry.OnEnter = function(Self)
				Element.Name = Self:GetText()
				Hierarchy:UpdateConVar()
			end
			
			local X = 0
			function CreateButton__(Text, Tooltip, Color__, OnClick)
				local B = vgui.Create("DButton", Line)
				B:SetText(Text)
				B:SetSize(25, 25)
				B:Dock(RIGHT)
				B:DockMargin(2, 2, 2, 2)
				B:SetPos(X, 2)
				X = X + B:GetWide() + 5
				B.DoClick = OnClick
				B:SetTooltip(Tooltip)
				
				B.Paint = function(Self, W, H) ButtonPaint__(Self, W, H, Color__) end
			end
			
			CreateButton__("-", "Удаляет элемент", Color(200, 50, 50, 255), function()
				Hierarchy:RemoveElement(i)
			end)
			CreateButton__("C", "Клонирует элемент", Color(50, 200, 50, 255), function()
				Hierarchy:AddElement(table.Copy(Hierarchy.Elements[i]))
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
		GOLU.Game.CCV(ConVar):SetString(GOLU.String.ToJSON(Hierarchy.Elements))
	end
	
	local TotalElements = 0
	function Hierarchy:AddElement(Element)
		if(Element.Name == nil)then Element.Name = "Элемент #" .. TotalElements end
		TotalElements = TotalElements + 1
		table.insert(Hierarchy.Elements, Element)
		Hierarchy:Refresh()
	end
	
	function Hierarchy:RemoveElement(Index)
		table.remove(Hierarchy.Elements, Index)
		Hierarchy:Refresh()
	end
	
	function Hierarchy:Clear()
		Hierarchy.Elements = {}
		Hierarchy:Refresh()
	end
	
	function Hierarchy:OpenEditor(i)
		local Element = Hierarchy.Elements[i]
		Hierarchy.EditFunction(Element, i)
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