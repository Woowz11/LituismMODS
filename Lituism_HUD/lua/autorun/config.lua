if not CLIENT then return end

local Config_Default = {
    hud_health  = {2},
	hud_armor   = {2},
	hud_ammo    = {2}
}
GOLU.Game.CreateClientConVars(Config_Default)

local Config_Vanilla = GOLU.Other.Merge(Config_Default, {
	hud_health  = {0},
	hud_armor   = {0},
	hud_ammo    = {0}
})

hook.Add("PopulateToolMenu", "GOLU_Options_HUD", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "HUD", "HUD", "", "",
	function(Panel)
		Panel:ClearControls()

		GOLU.UI.Config(Panel, "HUD", {
			[""       ] = Config_Default,
			["Ванилла"] = Config_Vanilla
		})
		
		local Enum1 = {
			["1: Обычный"  ] = "0",
			["2: Кастомный"] = "2",
			["3: Нету"     ] = "1"
		}
		
		GOLU.UI.Enum(Panel, "Как рендерить \"Здоровье\"", Enum1, "hud_health")
		GOLU.UI.Enum(Panel, "Как рендерить \"Броню\""   , Enum1, "hud_armor" )
		GOLU.UI.Enum(Panel, "Как рендерить \"Патроны\"" , Enum1, "hud_ammo"  )
	end)
end)