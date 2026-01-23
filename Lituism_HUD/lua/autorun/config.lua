if not CLIENT then return end

local DefaultConfig = {
    health_color_r = {255},
    health_color_g = {0},
    health_color_b = {0},
    armor_color_r  = {0},
    armor_color_g  = {0},
    armor_color_b  = {255},
    show_ammo      = {1},
    show_armor     = {1}
}

GOLU.Game.CreateClientConVars(DefaultConfig)

hook.Add("PopulateToolMenu", "GOLU_Options_HUD", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "HUD", "HUD", "", "",
	function(Panel)
		Panel:ClearControls()

		GOLU.UI.Config(Panel, "HUD", DefaultConfig)
	end)
end)