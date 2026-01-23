-- ОБЩИЙ МОДУЛЬ ЛИТУИЗМА
GOLU = {}

print("GOLU ЗАГРУЖЕН В ТВОЮ СИСТЕМУ...")

Logger = {}
Logger.Info = function(Message)
	print(Message)
end

GOLU.Constant = {}
GOLU.Constant.OptionsLabel = "L1TU1SM"


GOLU.Game = {}
-- Создаёт клиентские ConVars (вызывать в CLIENT)
GOLU.Game.CreateClientConVars = function(ConVars)
	for K, V in pairs(ConVars) do
		CreateClientConVar(K, V[1], true, false)
	end
end


GOLU.Config = {}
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


GOLU.UI = {}
-- Создание выбора настроек
GOLU.UI.Config = function(Panel, Name, ConVars)
	local ConfigSelector = {Options = {}, CVars = {}, Label = "#Presets", MenuButton = "1", Folder = "golu/" .. Name}
	
	local ConVarsT = {}
	for K, V in pairs(ConVars) do
		table.insert(ConfigSelector.CVars, K)
		ConVarsT[K] = V[1]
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