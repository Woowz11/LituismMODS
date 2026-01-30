hook.Add("InitPostEntity", "GOLU_Retexture_Effects_Init", function()
	local P = LocalPlayer()
	P:ConCommand("mat_reloadtexture effects/flashlight001" )
	P:ConCommand("mat_reloadmaterial effects/flashlight001")
end)

list.Set("LampTextures", "golu/light/GOLU"      , { Name = "GOLU"    })
list.Set("LampTextures", "golu/light/Flashlight", { Name = "Фонарик" })
list.Set("LampTextures", "golu/light/NG"        , { Name = "NG"      })