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

if GOLU == nil then print("GOLU ЗАГРУЖЕН В ТВОЮ СИСТЕМУ...") else print("GOLU И ТАК УЖЕ В ТВОЕЙ СИСТЕМЕ xD") end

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
GOLU.Other.JoinArguments = JoinArguments


GOLU.Debug = GOLU.Debug or {}
GOLU.Debug.Log = GOLU.Debug.Log or {}
GOLU.Debug.Log.ConVarWarn = true


GOLU.Game = GOLU.Game or {}
-- Создаёт клиентские ConVars (вызывать в CLIENT)
GOLU.Game.CreateClientConVars = function(ConVars)
	for K, V in pairs(ConVars) do
		CreateClientConVar(GOLU.Constant.ConVarPrefix .. K, V[1], true, false)
	end
end
-- Получает значение клиенского ConVar (string) (вызывать в CLIENT)
GOLU.Game.CCV_S = function(Name) local FullName = GOLU.Constant.ConVarPrefix .. Name if(GOLU.Debug.Log.ConVarWarn and not GetConVar(FullName))then Logger.Error("Не найден ConVar (string) [\"" .. Name .. "\"]") end return GetConVarString(FullName) end
-- Получает значение клиенского ConVar (number) (вызывать в CLIENT)
GOLU.Game.CCV_N = function(Name) local FullName = GOLU.Constant.ConVarPrefix .. Name if(GOLU.Debug.Log.ConVarWarn and not GetConVar(FullName))then Logger.Error("Не найден ConVar (number) [\"" .. Name .. "\"]") end return GetConVarNumber(FullName) end
-- Получает значение клиенского ConVar (boolean) (вызывать в CLIENT)
GOLU.Game.CCV_B = function(Name) return GOLU.Game.CCV_N(Name) == 1 end


GOLU.String = GOLU.String or {}
-- Убирает ".00" в конце строки (для числовых строк)
GOLU.String.FixNumberString = function(S) if(S:match("^%-?%d+%.00$"))then return S:gsub("%.00$", "") end return S end


GOLU.File = GOLU.File or {}
-- Сохранение объекта
GOLU.File.Save = function(Name, Obj)
	file.Write("golu/" .. Name .. ".json", util.TableToJSON(Obj, true))
end
-- Загрузка объекта + что возвращать если не найдено
GOLU.File.Load = function(Name, Default)
	if file.Exists("golu/" .. Name .. ".json", "DATA") then
		return util.JSONToTable(file.Read("golu/" .. Name .. ".json", "DATA"))
	else
		return Default
	end
end


GOLU.UI = GOLU.UI or {}
-- Создание выбора настроек
GOLU.UI.Config = function(Panel, Name, ConVarsConfigs)
	local ConfigSelector = {Options = {}, CVars = {}, Label = "#Presets", MenuButton = "1", Folder = "golu/" .. Name}
	
	for K, V in pairs(ConVarsConfigs) do
		local ConVarsT = {}
		for K__, V__ in pairs(ConVarsConfigs[K]) do
			if K == "" then table.insert(ConfigSelector.CVars, K__) end
			ConVarsT[GOLU.Constant.ConVarPrefix .. K__] = V__[1]
		end
		ConfigSelector.Options["[SYS] " .. (K == "" and "Обычный" or K)] = ConVarsT
	end
	
	Panel:AddControl("ComboBox", ConfigSelector)
end
-- Создаёт Enum для ConVar
GOLU.UI.Enum = function(Panel, Info, Datas, Name)
	local ConVarName = GOLU.Constant.ConVarPrefix .. Name

	local Label = vgui.Create("DLabel", Panel)
	Label:SetText(Info)
	Label:SetFont("DermaDefault")
	Label:SetColor(Color(0, 0, 0, 255))
	Label:SizeToContents()
	Panel:AddItem(Label)

	local C = vgui.Create("DComboBox", Panel)
	for K, V in pairs(Datas) do C:AddChoice(K, V) end
	
	local Update__ = false
	C.OnSelect = function(Self, Index, Text, Data)
		if Update__ then return end
		RunConsoleCommand(ConVarName, Data)
	end
	
	Panel:AddItem(C)
	C:SetValue(C:GetOptionTextByData(GOLU.String.FixNumberString(GOLU.Game.CCV_S(Name))))
	
	cvars.AddChangeCallback(ConVarName, function(Self, Old, New) 
		Update__ = true
		C:SetValue(C:GetOptionTextByData(GOLU.String.FixNumberString(New)))
		Update__ = false
	end, "GOLU_ConVar_" .. Name)
end

if not CLIENT then return end

hook.Add("PopulateToolMenu", "GOLU_Options_Heart", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "!MAIN!", "!MAIN!", "", "",function(Panel)
		Panel:ClearControls()

		Panel:Help("HI " .. LocalPlayer():Nick() .. ", WELCOME THERE!")
	end)
end)