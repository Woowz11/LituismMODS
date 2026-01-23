if GOLU == nil then print("GOLU ЗАГРУЖЕН В ТВОЮ СИСТЕМУ...") else print("GOLU И ТАК УЖЕ В ТВОЕЙ СИСТЕМЕ xD") end

-- ОБЩИЙ МОДУЛЬ ЛИТУИЗМА
GOLU = GOLU or {}

Logger = Logger or {}
Logger.Info = function(Message)
	print(Message)
end

GOLU.Constant = GOLU.Constant or {}
GOLU.Constant.OptionsLabel = "L1TU1SM"
GOLU.Constant.ConVarPrefix = "golu_"


GOLU.Game = GOLU.Game or {}
-- Создаёт клиентские ConVars (вызывать в CLIENT)
GOLU.Game.CreateClientConVars = function(ConVars)
	for K, V in pairs(ConVars) do
		CreateClientConVar(GOLU.Constant.ConVarPrefix .. K, V[1], true, false)
	end
end
-- Получает значение клиенского ConVar (string) (вызывать в CLIENT)
GOLU.Game.CCV_S = function(Name) return GetConVarString(GOLU.Constant.ConVarPrefix .. Name) end
-- Получает значение клиенского ConVar (number) (вызывать в CLIENT)
GOLU.Game.CCV_N = function(Name) return GetConVarNumber(GOLU.Constant.ConVarPrefix .. Name) end
-- Получает значение клиенского ConVar (boolean) (вызывать в CLIENT)
GOLU.Game.CCV_B = function(Name) return GOLU.Game.CCV_N(Name) == 1 end


GOLU.Config = GOLU.Config or {}
-- Сохранение объекта
GOLU.Config.Save = function(Name, Obj)
	file.Write("golu/" .. Name .. ".json", util.TableToJSON(Obj, true))
end
-- Загрузка объекта + что возвращать если не найдено
GOLU.Config.Load = function(Name, Default)
	if file.Exists("golu/" .. Name .. ".json", "DATA") then
		return util.JSONToTable(file.Read("golu/" .. Name .. ".json", "DATA"))
	else
		return Default
	end
end


GOLU.UI = GOLU.UI or {}
-- Создание выбора настроек
GOLU.UI.Config = function(Panel, Name, ConVars)
	local ConfigSelector = {Options = {}, CVars = {}, Label = "#Presets", MenuButton = "1", Folder = "golu/" .. Name}
	
	local ConVarsT = {}
	for K, V in pairs(ConVars) do
		table.insert(ConfigSelector.CVars, K)
		ConVarsT[GOLU.Constant.ConVarPrefix .. K] = V[1]
	end
	ConfigSelector.Options["#Default"] = ConVarsT
	
	Panel:AddControl("ComboBox", ConfigSelector)
end

if not CLIENT then return end

hook.Add("PopulateToolMenu", "GOLU_Options_Heart", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "!MAIN!", "!MAIN!", "", "",function(Panel)
		Panel:ClearControls()

		Panel:Help("HI " .. LocalPlayer():Nick() .. ", WELCOME THERE!")
	end)
end)