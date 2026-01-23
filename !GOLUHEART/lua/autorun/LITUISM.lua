-- ОБЩИЙ МОДУЛЬ ЛИТУИЗМА
GOLU = {}

print("GOLU ЗАГРУЖЕН В ТВОЮ СИСТЕМУ...")

Logger = {}
Logger.Info = function(Message)
	print(Message)
end

GOLU.Constant = {}
GOLU.Constant.OptionsLabel = "L1TU1SM"

GOLU.Config = {}
-- Сохранение объекта
GOLU.Config.Save = function(Name, Obj)
	file.Write("GOLU/" .. Name .. ".json", util.TableToJSON(Obj, true))
end
-- Загрузка объекта + что возвращать если не найдено
GOLU.Config.Load = function(Name, Default)
	if file.Exists("GOLU/" .. Name .. ".json", "DATA") then
		return util.JSONToTable(file.Read("GOLU/" .. Name .. ".json", "DATA"))
	else
		return Default
	end
end

if not CLIENT then return end

hook.Add("PopulateToolMenu", "GOLU_Options_Heart", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "!MAIN!", "!MAIN!", "", "",function(Panel)
		Panel:ClearControls()

		Panel:Help("HI " .. LocalPlayer():Nick() .. ", WELCOME THERE!")
	end)
end)