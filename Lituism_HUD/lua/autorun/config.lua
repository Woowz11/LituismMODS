if not CLIENT then return end

local Config_Default = {
    hud_health  = "2",
	hud_armor   = "2",
	hud_ammo    = "2",
	
	hud_health_render = "[]",
	hud_armor_render  = "[]",
	hud_ammo_render   = "[]"
}
GOLU.Game.CreateClientConVars(Config_Default)

local Config_Vanilla = GOLU.Other.Merge(Config_Default, {
	hud_health  = "0",
	hud_armor   = "0",
	hud_ammo    = "0",
	
	hud_health_render = "[]",
	hud_armor_render  = "[]",
	hud_ammo_render   = "[]"
})
GOLU.Game.PresetAdd("hud", "Ванилла", Config_Vanilla)

hook.Add("PopulateToolMenu", "GOLU_Options_HUD", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "HUD", "HUD", "", "",
	function(Panel)
		Panel:ClearControls()

		GOLU.UI.Config(Panel, "HUD", Config_Default)
		
		local EditorFrame
		
		local Edit = function(Element, i)
			if IsValid(EditorFrame) then EditorFrame:MakePopup() EditorFrame:Center() return end
			
			EditorFrame = vgui.Create("DFrame")
			EditorFrame:SetSize(300,200)
			EditorFrame:Center()
			EditorFrame:SetTitle("Редактирование: \"" .. Element.Name .. "\"")
			EditorFrame:MakePopup()
			
			EditorFrame.OnClose = function() EditorFrame = nil end
		end
		
		local Enum1 = {
			["1: Обычный"  ] = "0",
			["2: Кастомный"] = "2",
			["3: Нету"     ] = "1"
		}
		
		Panel:AddItem(GOLU.UI.Enum("Как рендерить \"Здоровье\"", Enum1, "hud_health"))

		Panel:AddItem(GOLU.UI.Hierarchy("Рендер \"Здоровье\"", "hud_health_render", Edit))
		
		Panel:AddItem(GOLU.UI.Enum("Как рендерить \"Броня\""   , Enum1, "hud_armor" ))
		
		Panel:AddItem(GOLU.UI.Hierarchy("Рендер \"Броня\"", "hud_armor_render", Edit))
		
		Panel:AddItem(GOLU.UI.Enum("Как рендерить \"Патроны\"" , Enum1, "hud_ammo"  ))
		
		Panel:AddItem(GOLU.UI.Hierarchy("Рендер \"Патроны\"", "hud_ammo_render", Edit))
	end)
end)