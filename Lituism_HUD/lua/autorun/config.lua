if not CLIENT then return end

local DefaultConfig = {
    hud_custom_health = {1}
}

GOLU.Game.CreateClientConVars(DefaultConfig)

hook.Add("PopulateToolMenu", "GOLU_Options_HUD", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "HUD", "HUD", "", "",
	function(Panel)
		Panel:ClearControls()

		GOLU.UI.Config(Panel, "HUD", DefaultConfig)
	end)
end)