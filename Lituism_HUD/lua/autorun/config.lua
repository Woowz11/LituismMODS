if not CLIENT then return end

hook.Add("PopulateToolMenu", "GOLU_Options_HUD", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "HUD", "HUD", "", "",
	function(Panel)
		Panel:ClearControls()

		local OptionsSelector = {Options = {}, CVars = {}, Label = "#Presets", MenuButton = "1", Folder = "woowzmelee_config"}
		
		local OptionsDefault = {}
		--[[for convar_id, convar_info in pairs(Convars) do
			
		end]]
		OptionsSelector.Options["#Default"] = OptionsDefault
		
		Panel:AddControl("ComboBox", OptionsSelector)
	end)
end)