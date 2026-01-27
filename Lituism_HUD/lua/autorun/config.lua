if not CLIENT then return end

GOLU.Addons.HUD = GOLU.Addons.HUD or {}
GOLU.Addons.HUD.GlobalReplacements = GOLU.Addons.HUD.GlobalReplacements or {}
GOLU.Addons.HUD.Health             = GOLU.Addons.HUD.Health             or {}
GOLU.Addons.HUD.Armor              = GOLU.Addons.HUD.Armor              or {}
GOLU.Addons.HUD.Ammo               = GOLU.Addons.HUD.Ammo               or {}
GOLU.Addons.HUD.SecondAmmo         = GOLU.Addons.HUD.SecondAmmo         or {}
GOLU.Addons.HUD.Crosshair          = GOLU.Addons.HUD.Crosshair          or {}

local __Cached = {
	Font     = {},
	Material = {},
	Model    = {}
}
GOLU.Addons.HUD.ProcessSingleUI = function(K, V, P, SW, SH, Hit, Health,
Armor, Ammo, AltAmmo, TotalAmmo, TotalAltAmmo, MaxAmmo, MaxAltAmmo,
SingleAmmo, SingleAltAmmo, Weapon, LClickTimer, RClickTimer, ShakeX, ShakeY,
CameraPosition, CameraRotation, CameraRotationSlowSmooth, CameraRotationSmooth,
CameraRotationFastSmooth, AmmoName, AltAmmoName, AmmoType, AltAmmoType)
	local Type = V["Type"] or 0
	V["Ignore"] = V["Ignore"] or {}
	
	local Name = V["Name"]
	
	local X = 0
	local Y = 0
	local W = 300
	local H = 300
	local TS = 12
	local CX = 0
	local CY = 0
	local M = nil
	local RenderBounds = nil
	local FOV = 0
	local AutoSize = 0
	
	local RunFunc = function(N)
		local F = V["Ignore"][N]
		if F == nil then Logger.Error("Функция пустая в GOLU.Addons.HUD.ProcessSingleUI!") end
		return F(CurTime(), SW, SH, X, Y, W, H, P,
		TS, CX, CY, Hit, Health, Armor, Ammo, AltAmmo,
		TotalAmmo, TotalAltAmmo, MaxAmmo, MaxAltAmmo,
		SingleAmmo, SingleAltAmmo, Weapon, LClickTimer,
		RClickTimer, ShakeX, ShakeY, M, RenderBounds, FOV,
		AutoSize, CameraPosition, CameraRotation, CameraRotationSlowSmooth,
		CameraRotationSmooth, CameraRotationFastSmooth, AmmoName, AltAmmoName,
		AmmoType, AltAmmoType)
	end
	
	local A = RunFunc("A")
	
	TS = RunFunc("TS")
	
	W = RunFunc("W")
	H = RunFunc("H")

	X = RunFunc("X")
	Y = RunFunc("Y")
	
	CX = X + W * 0.5
	CY = Y + H * 0.5
	
	local CreateFont = function(Font, Size, Blur)
		Size = (math.floor(Size * 10) / 10)
		Blur = (math.floor(Blur * 10) / 10)
		local ID = "GOLU_" .. Font .. "_" .. Size .. "_" .. Blur
		local R = __Cached.Font[ID]
		if R ~= nil then return R end
		
		R = {}
		
		surface.CreateFont(ID, {
			font = Font,
			size = math.Clamp(Size, 0, 250),
			weight = 500,
			antialias = true,
			blursize = math.Clamp(Blur, 0, 80)
		});
		
		__Cached.Font[ID] = R
		R["Name"] = ID
		return R
	end
	
	local CreateMaterial = function(Material__)
		local R = __Cached.Material[Material__]
		if R ~= nil then return R end
		
		R = Material(Material__)
		
		__Cached.Material[Material__] = R
		return R
	end
	
	local CreateModel = function(Model__)
		local ID = Name .. "_" .. Model__
		local R = __Cached.Model[ID]
		if R ~= nil then return R end
		
		R = ClientsideModel(Model__, RENDERGROUP_OPAQUE)
		if R == nil then R = ClientsideModel("models/error.mdl", RENDERGROUP_OPAQUE) end
		R:SetNoDraw(true)
		
		__Cached.Model[ID] = R
		return R
	end
	
	local Switch = {
		[0] = function()
			local MA = Matrix()
			local CenterRotation = {RunFunc("CROX"), RunFunc("CROY")}
			MA:Translate(Vector(CenterRotation[1], CenterRotation[2], 0))
			MA:Rotate(Angle(0, RunFunc("ROT"), 0))
			MA:Translate(Vector(-CenterRotation[1], -CenterRotation[2], 0))
			
			cam.PushModelMatrix(MA)
				local BackgroundColor = RunFunc("BC")
				if BackgroundColor.a > 0 then
					local Material = RunFunc("MAT")
					if Material == nil then
						draw.RoundedBox(RunFunc("RAD"), X, Y, W, H, BackgroundColor)
					else
						surface.SetMaterial(CreateMaterial(Material))
						surface.SetDrawColor(BackgroundColor)
						surface.DrawTexturedRect(X, Y, W, H)
					end
				end
				local Text = RunFunc("T")
				if Text ~= "" then
					local TextColor = RunFunc("TC")
					if TextColor.a > 0 then
						local Outline = RunFunc("TO")
						local DrawText = function(X__, Y__)
							draw.SimpleText(Text, CreateFont(RunFunc("TF"), TS, RunFunc("TB"))["Name"], X + X__, Y + Y__, TextColor, RunFunc("TCEX"), RunFunc("TCEY"))
						end
						if Outline > 0 then
							if Outline > 2 then
								DrawText( Outline,  Outline)
								DrawText( Outline, -Outline)
								DrawText(-Outline,  Outline)
								DrawText(-Outline, -Outline)
								
								DrawText( Outline,  0      )
								DrawText(-Outline,  0      )
								DrawText( 0      ,  Outline)
								DrawText( 0      , -Outline)
							else
								DrawText( Outline,  Outline)
								DrawText( Outline, -Outline)
								DrawText(-Outline,  Outline)
								DrawText(-Outline, -Outline)
							end
						else
							DrawText(0, 0)
						end
					end
				end
			cam.PopModelMatrix()
		end,
		[1] = function()
			local Model = RunFunc("MOD")
			if Model ~= nil then
				FOV = RunFunc("FOV")
				cam.Start3D(CameraPosition, nil, FOV, X, Y, W, H, 1, 1000)
					M = (IsValid(Model) and Model.GetModel) and CreateModel(Model:GetModel()) or (type(Model) == "string" and CreateModel(Model) or nil)
					
					local ModelColor = RunFunc("MC")
					if IsValid(M) and ModelColor.a > 0 then
						local RB_Min, RB_Max = M:GetRenderBounds()
						RenderBounds = RB_Max - RB_Min
						AutoSize = math.max(RenderBounds.x, RenderBounds.y, RenderBounds.z) / math.tan(math.rad(FOV/2))
						
						local Material = RunFunc("MMAT")
						if Material ~= nil then
							M:SetMaterial(Material)
						else
							M:SetMaterial("")
						end
						
						local Offset = CameraRotation:Forward() * RunFunc("MPZ") +
						               CameraRotation:Right  () * RunFunc("MPX") +
									   CameraRotation:Up     () * RunFunc("MPY")
						
						M:SetPos(CameraPosition + CameraRotation:Forward() * RunFunc("D") + Offset)
						
						local ModelRotation = Angle(0, 0, 0)

						ModelRotation:RotateAroundAxis(Vector(0, 0, 1)         ,  RunFunc("MRY"))
						ModelRotation:RotateAroundAxis(CameraRotation:Right()  , -RunFunc("MRX"))
						ModelRotation:RotateAroundAxis(CameraRotation:Forward(),  RunFunc("MRZ"))
						
						local ModelCenter = Vector(RunFunc("MCEZ"), RunFunc("MCEX"), RunFunc("MCEY"))
						
						local MA = Matrix()
						MA:Translate(ModelCenter)
						MA:Rotate(ModelRotation)
						MA:Scale(Vector(RunFunc("MSZ"), RunFunc("MSX"), RunFunc("MSY")))
						MA:Translate(-ModelCenter)
						M:EnableMatrix("RenderMultiply", MA)
						
							local LightColor = RunFunc("L")
							local CustomLight = LightColor.r > 0 or LightColor.y > 0 or LightColor.b > 0
						
							if CustomLight then
						
								render.SuppressEngineLighting(true)
							
								local AmbientLightColor = RunFunc("LA")
								render.ResetModelLighting(AmbientLightColor.r / 255, AmbientLightColor.g / 255, AmbientLightColor.b / 255)
							
								render.SetLocalModelLights({{
									type  = MATERIAL_LIGHT_DIRECTIONAL,
									color = Vector(LightColor.r / 255, LightColor.g / 255, LightColor.b / 255),
									dir   = RunFunc("LD"),
								}})
							end
							
							render.SetColorModulation(ModelColor.r / 255, ModelColor.g / 255, ModelColor.b / 255)
							render.SetBlend(ModelColor.a / 255)
						
							M:DrawModel()
							
							render.SetColorModulation(1, 1, 1)
							render.SetBlend(1)
							
							if CustomLight then
								render.SuppressEngineLighting(false)
							end
							
						M:DisableMatrix("RenderMultiply")
					end
				cam.End3D()
			end
		end,
		[2] = function()
		
		end,
		[3] = function()
		
		end
	}
	
	if A then Switch[Type]() end
end

GOLU.Addons.HUD.ProcessUI = function(Array, P, W, H, Hit, Health, Armor,
Ammo, AltAmmo, TotalAmmo, TotalAltAmmo, MaxAmmo, MaxAltAmmo, SingleAmmo,
SingleAltAmmo, Weapon, LClickTimer, RClickTimer, ShakeX, ShakeY,
CameraPosition, CameraRotation, CameraRotationSlowSmooth,
CameraRotationSmooth, CameraRotationFastSmooth, AmmoName, AltAmmoName,
AmmoType, AltAmmoType)
	local DC = DisableClipping(true)
	for K, V in pairs(Array) do
		GOLU.Addons.HUD.ProcessSingleUI(K, V, P, W, H, Hit, Health, Armor,
		Ammo, AltAmmo, TotalAmmo, TotalAltAmmo, MaxAmmo, MaxAltAmmo, SingleAmmo,
		SingleAltAmmo, Weapon, LClickTimer, RClickTimer, ShakeX, ShakeY,
		CameraPosition, CameraRotation, CameraRotationSlowSmooth,
		CameraRotationSmooth, CameraRotationFastSmooth, AmmoName,
		AltAmmoName, AmmoType, AltAmmoType)
	end
	DisableClipping(DC)
end

local Config_Default = {
    hud_global_replacements = "[]",
	
	hud_health     = 2,
	hud_armor      = 2,
	hud_ammo       = 2,
	hud_secondammo = 2,
	hud_crosshair  = 2,
	
	hud_health_order     = 0,
	hud_armor_order      = 0,
	hud_ammo_order       = 0,
	hud_secondammo_order = 0,
	hud_crosshair_order  = 0,
	
	hud_health_show     = 4,
	hud_armor_show      = 4,
	hud_ammo_show       = 2,
	hud_secondammo_show = 3,
	hud_crosshair_show  = 2,
	
	hud_health_render     = "[{\"TB\":\"2\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"♥: \\\" .. Health\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"MAT\":\"nil\",\"Name\":\"Text Shadow\",\"H\":\"300\",\"W\":\"300\",\"Type\":0,\"TCEX\":\"TEXT_ALIGN_LEFT\",\"A\":\"true\",\"RAD\":\"6\",\"TC\":\"Color(0, 0, 0, 255)\",\"X\":\"0\",\"TO\":\"1\",\"TF\":\"\\\"Arial\\\"\",\"Y\":\"SH\",\"ROT\":\"0\",\"TS\":\"60\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(255, 255, 255, 255)\",\"T\":\"\\\"♥: \\\" .. Health\",\"TF\":\"\\\"Arial\\\"\",\"CROY\":\"CY\",\"MAT\":\"nil\",\"Name\":\"Text\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"W\":\"300\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"A\":\"true\",\"TS\":\"60\",\"H\":\"300\",\"X\":\"0\",\"TO\":\"0\",\"BC\":\"Color(255, 255, 255, 0)\",\"Y\":\"SH\",\"ROT\":\"0\",\"RAD\":\"6\"}]",
	hud_armor_render      = "[{\"TB\":\"2\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"⛨: \\\" .. Armor\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"MAT\":\"nil\",\"Name\":\"Text Shadow\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"W\":\"300\",\"Type\":0,\"H\":\"300\",\"A\":\"true\",\"RAD\":\"6\",\"TC\":\"Color(0, 0, 0, 255)\",\"X\":\"200\",\"TO\":\"1\",\"TF\":\"\\\"Arial\\\"\",\"Y\":\"SH\",\"ROT\":\"0\",\"TS\":\"60\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"⛨: \\\" .. Armor\",\"TF\":\"\\\"Arial\\\"\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"MAT\":\"nil\",\"TS\":\"60\",\"H\":\"300\",\"W\":\"300\",\"Type\":0,\"TCEX\":\"TEXT_ALIGN_LEFT\",\"Name\":\"Text\",\"RAD\":\"6\",\"TC\":\"Color(255, 255, 255, 255)\",\"X\":\"200\",\"TO\":\"0\",\"BC\":\"Color(255, 255, 255, 0)\",\"Y\":\"SH\",\"ROT\":\"0\",\"A\":\"true\"}]",
	hud_ammo_render       = "[{\"TB\":\"2\",\"CROX\":\"CX\",\"TC\":\"Color(0, 0, 0, 255)\",\"T\":\"(SingleAmmo and TotalAmmo or (Ammo .. \\\"/\\\" .. MaxAmmo)) .. \\\" :✪\\\" .. ((SingleAmmo or TotalAmmo <= 0) and \\\"\\\" or \\\" [+\\\" .. TotalAmmo .. \\\"]\\\")\",\"BC\":\"Color(255, 255, 255, 0)\",\"CROY\":\"CY\",\"MAT\":\"nil\",\"TS\":\"60\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"W\":\"300\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Name\":\"Text Shadow\",\"RAD\":\"6\",\"H\":\"300\",\"X\":\"SW\",\"TO\":\"1\",\"TF\":\"\\\"Arial\\\"\",\"Y\":\"SH\",\"ROT\":\"0\",\"A\":\"true\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(255, 255, 255, 255)\",\"T\":\"(SingleAmmo and TotalAmmo or (Ammo .. \\\"/\\\" .. MaxAmmo)) .. \\\" :✪\\\" .. ((SingleAmmo or TotalAmmo <= 0) and \\\"\\\" or \\\" [+\\\" .. TotalAmmo .. \\\"]\\\")\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"nil\",\"CROY\":\"CY\",\"TS\":\"60\",\"W\":\"300\",\"Type\":0,\"H\":\"300\",\"A\":\"true\",\"RAD\":\"6\",\"Name\":\"Text\",\"X\":\"SW\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"BC\":\"Color(255, 255, 255, 0)\",\"Y\":\"SH\",\"ROT\":\"0\",\"TCEX\":\"TEXT_ALIGN_RIGHT\"}]",
	hud_secondammo_render = "[{\"TB\":\"2\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"(SingleAltAmmo and TotalAltAmmo or (AltAmmo .. \\\"/\\\" .. MaxAltAmmo)) .. \\\" :★\\\" .. ((SingleAltAmmo or TotalAltAmmo <= 0) and \\\"\\\" or \\\" [+\\\" .. TotalAltAmmo .. \\\"]\\\")\",\"BC\":\"Color(255, 255, 255, 0)\",\"A\":\"true\",\"MAT\":\"nil\",\"RAD\":\"6\",\"TF\":\"\\\"Arial\\\"\",\"W\":\"300\",\"Type\":0,\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"Name\":\"Text Shadow\",\"TS\":\"60\",\"H\":\"300\",\"X\":\"SW\",\"TO\":\"1\",\"TC\":\"Color(0, 0, 0, 255)\",\"Y\":\"SH-60\",\"ROT\":\"0\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(255, 255, 255, 255)\",\"T\":\"(SingleAltAmmo and TotalAltAmmo or (AltAmmo .. \\\"/\\\" .. MaxAltAmmo)) .. \\\" :★\\\" .. ((SingleAltAmmo or TotalAltAmmo <= 0) and \\\"\\\" or \\\" [+\\\" .. TotalAltAmmo .. \\\"]\\\")\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"nil\",\"H\":\"300\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"W\":\"300\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"A\":\"true\",\"TS\":\"60\",\"RAD\":\"6\",\"X\":\"SW\",\"CROY\":\"CY\",\"BC\":\"Color(255, 255, 255, 0)\",\"Y\":\"SH-60\",\"ROT\":\"0\",\"Name\":\"Text\"}]",
	hud_crosshair_render  = "[{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(0, 0, 0, 255)\",\"T\":\"\\\"\\\"\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"\\\"golu/hud/Crosshair2\\\"\",\"TCEY\":\"TEXT_ALIGN_TOP\",\"A\":\"not SingleAmmo\",\"W\":\"25\",\"Type\":0,\"H\":\"25\",\"Name\":\"Crosshair\",\"RAD\":\"6\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"X\":\"SW/2-W/2\",\"CROY\":\"CY\",\"BC\":\"Color(255, 255, 255, math.Clamp(RClickTimer/100, 0, 1)*255)\",\"Y\":\"SH/2-H/2\",\"ROT\":\"T*10\",\"TS\":\"12\"}]"
}
GOLU.Game.CreateClientConVars(Config_Default)

local Config_Vanilla = GOLU.Other.Merge(Config_Default, {
	hud_global_replacements = "[]",
	
	hud_health     = 0,
	hud_armor      = 0,
	hud_ammo       = 0,
	hud_secondammo = 0,
	hud_crosshair  = 0,
	
	hud_health_order     = 0,
	hud_armor_order      = 0,
	hud_ammo_order       = 0,
	hud_secondammo_order = 0,
	hud_crosshair_order  = 0,
	
	hud_health_show     = 4,
	hud_armor_show      = 4,
	hud_ammo_show       = 2,
	hud_secondammo_show = 3,
	hud_crosshair_show  = 5,
	
	hud_health_render     = "[]",
	hud_armor_render      = "[]",
	hud_ammo_render       = "[]",
	hud_secondammo_render = "[]",
	hud_crosshair_render  = "[]"
})

local Config_Gears = GOLU.Other.Merge(Config_Default, {
	hud_global_replacements = "[{\"Name\":\"Font\",\"Value\":\"\\\"Georgia\\\"\"},{\"Name\":\"Gear\",\"Value\":\"\\\"golu/hud/Gear\\\"\"},{\"Name\":\"AmmoColor\",\"Value\":\"SingleAmmo and Color(255, 255, 255, 255) or Color(math.min(255, 510*(1 - Ammo/MaxAmmo)), math.min(255, 510*Ammo/MaxAmmo), 0, 255)\"},{\"Name\":\"AltAmmoColor\",\"Value\":\"SingleAltAmmo and Color(255, 255, 255, 255) or Color(math.min(255, 510*(1 - AltAmmo/MaxAltAmmo)), math.min(255, 510*AltAmmo/MaxAltAmmo), 0, 255)\"},{\"Name\":\"Color\",\"Value\":\"Color(255, math.random()*Armor, math.random()*Armor, 255)\"},{\"Name\":\"HealthColor\",\"Value\":\"Health <= 100 and Color(255, math.floor(Health * 255 / 100), math.floor(Health * 255 / 100), 255)     or Color(math.floor(255 - (Health - 100) * 255 / 100), 255, math.floor(255 - (Health - 100) * 255 / 100), 255)\"},{\"Name\":\"Rotation\",\"Value\":\"T*math.max(100/P:Health(),0)*10\"},{\"Name\":\"CrosshairSize\",\"Value\":\"(1 + (2 - 1) * math.exp(-LClickTimer / 5)) * 25\"},{\"Name\":\"CrosshairColor\",\"Value\":\"IsValid(Hit.Entity) and Hit.Entity:IsNPC() and Color(255, 0, 0, 255) or Color(128, 128, 128, 255)\"},{\"Name\":\"ShakeX\",\"Value\":\"ShakeX*10\"},{\"Name\":\"ShakeY\",\"Value\":\"ShakeY*10\"}]",
	
	hud_health     = 2,
	hud_armor      = 2,
	hud_ammo       = 2,
	hud_secondammo = 2,
	hud_crosshair  = 2,
	
	hud_health_order     = 0,
	hud_armor_order      = -1,
	hud_ammo_order       = 0,
	hud_secondammo_order = -1,
	hud_crosshair_order  = 0,
	
	hud_health_show     = 0,
	hud_armor_show      = 4,
	hud_ammo_show       = 2,
	hud_secondammo_show = 3,
	hud_crosshair_show  = 2,
	
	hud_health_render     = "[{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(0, 0, 0, 255)\",\"T\":\"\\\"\\\"\",\"BC\":\"Color(0, 0, 0, 255)\",\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"TCEY\":\"TEXT_ALIGN_TOP\",\"A\":\"true\",\"W\":\"500\",\"Type\":0,\"TCEX\":\"TEXT_ALIGN_LEFT\",\"Name\":\"Shadow\",\"RAD\":\"6\",\"H\":\"500\",\"X\":\"-150\",\"TF\":\"\\\"Arial\\\"\",\"CROY\":\"CY\",\"Y\":\"SH-H+150\",\"ROT\":\"0\",\"TS\":\"12\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"\\\"\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"A\":\"true\",\"TS\":\"12\",\"W\":\"400\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_TOP\",\"Name\":\"Shadow\",\"RAD\":\"6\",\"BC\":\"Color(0, 0, 0, 255)\",\"X\":\"-100\",\"H\":\"400\",\"TC\":\"Color(0, 0, 0, 255)\",\"Y\":\"SH-H+100\",\"ROT\":\"0\",\"TCEX\":\"TEXT_ALIGN_LEFT\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(0, 0, 0, 255)\",\"T\":\"\\\"\\\"\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"<Gear>\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"RAD\":\"6\",\"W\":\"400\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_TOP\",\"Name\":\"BackgroundGear\",\"TS\":\"12\",\"A\":\"true\",\"X\":\"-120\",\"CROY\":\"CY\",\"BC\":\"Color(0, 0, 0, 150)\",\"Y\":\"SH-H+100\",\"ROT\":\"<Rotation>\",\"H\":\"400\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"\\\"\",\"BC\":\"<Color>\",\"MAT\":\"<Gear>\",\"TC\":\"Color(0, 0, 0, 255)\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"W\":\"400\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_TOP\",\"A\":\"true\",\"TS\":\"12\",\"RAD\":\"6\",\"X\":\"-100\",\"H\":\"400\",\"TF\":\"\\\"Arial\\\"\",\"Y\":\"SH-H+100\",\"ROT\":\"<Rotation>\",\"Name\":\"BackgroundGear\"},{\"TB\":\"5\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"Health\",\"TF\":\"<Font>\",\"MAT\":\"nil\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"A\":\"true\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextHealth\",\"TS\":\"120\",\"TCEX\":\"TEXT_ALIGN_CENTER\",\"X\":\"150+<ShakeX>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TC\":\"<HealthColor>\",\"Y\":\"SH-100+<ShakeY>\",\"ROT\":\"0\",\"RAD\":\"6\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"<HealthColor>\",\"T\":\"Health\",\"TF\":\"<Font>\",\"MAT\":\"nil\",\"Name\":\"TextHealth\",\"RAD\":\"6\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"A\":\"true\",\"TS\":\"120\",\"BC\":\"Color(255, 255, 255, 0)\",\"X\":\"150+<ShakeX>\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"CROY\":\"CY\",\"Y\":\"SH-100+<ShakeY>\",\"ROT\":\"0\",\"TCEX\":\"TEXT_ALIGN_CENTER\"}]",
	hud_armor_render      = "[{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(0, 0, 0, 255)\",\"T\":\"\\\"\\\"\",\"BC\":\"Color(0, 0, 0, 255)\",\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"H\":\"400\",\"TS\":\"12\",\"W\":\"400\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_TOP\",\"A\":\"true\",\"RAD\":\"6\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"X\":\"200\",\"TF\":\"\\\"Arial\\\"\",\"CROY\":\"CY\",\"Y\":\"SH-H+170\",\"ROT\":\"0\",\"Name\":\"Shadow\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"\\\"\",\"BC\":\"Color(0, 0, 0, 150)\",\"MAT\":\"<Gear>\",\"TCEY\":\"TEXT_ALIGN_TOP\",\"A\":\"true\",\"W\":\"300\",\"Type\":0,\"H\":\"300\",\"Name\":\"BackgroundGear\",\"RAD\":\"6\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"X\":\"255-10\",\"TF\":\"\\\"Arial\\\"\",\"TC\":\"Color(0, 0, 0, 255)\",\"Y\":\"SH-H+140\",\"ROT\":\"<Rotation>*-1\",\"TS\":\"12\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(0, 0, 0, 255)\",\"T\":\"\\\"\\\"\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"<Gear>\",\"A\":\"true\",\"TS\":\"12\",\"W\":\"300\",\"Type\":0,\"H\":\"300\",\"Name\":\"BackgroundGear\",\"RAD\":\"6\",\"BC\":\"<Color>\",\"X\":\"255\",\"TCEY\":\"TEXT_ALIGN_TOP\",\"CROY\":\"CY\",\"Y\":\"SH-H+140\",\"ROT\":\"<Rotation>*-1\",\"TCEX\":\"TEXT_ALIGN_LEFT\"},{\"TB\":\"5 + math.random() * 5\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"Armor\",\"BC\":\"Color(255, 255, 255, 0)\",\"MAT\":\"nil\",\"H\":\"1\",\"Name\":\"TextArmor\",\"W\":\"1\",\"Type\":0,\"TCEX\":\"TEXT_ALIGN_CENTER\",\"A\":\"true\",\"RAD\":\"6\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"X\":\"400+<ShakeX>\",\"TF\":\"<Font>\",\"TC\":\"Color(255, 0, 0,  (Armor/100)*255)\",\"Y\":\"SH-60+<ShakeY>\",\"ROT\":\"0\",\"TS\":\"120\"},{\"TB\":\"5 + math.random() * 5\",\"CROX\":\"CX\",\"TC\":\"Color(255, 250, 0,  (Armor/100)*255)\",\"T\":\"Armor\",\"BC\":\"Color(255, 255, 255, 0)\",\"MAT\":\"nil\",\"Name\":\"TextArmor\",\"RAD\":\"6\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"A\":\"true\",\"TS\":\"120\",\"TF\":\"<Font>\",\"X\":\"400+<ShakeX>\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"CROY\":\"CY\",\"Y\":\"SH-60+<ShakeY>\",\"ROT\":\"0\",\"TCEX\":\"TEXT_ALIGN_CENTER\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(255, 250, 0,  (Armor/100)*255)\",\"T\":\"Armor\",\"TF\":\"<Font>\",\"MAT\":\"nil\",\"A\":\"true\",\"RAD\":\"6\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextArmor\",\"TS\":\"120\",\"BC\":\"Color(255, 255, 255, 0)\",\"X\":\"400+<ShakeX>\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"CROY\":\"CY\",\"Y\":\"SH-60+<ShakeY>\",\"ROT\":\"0\",\"TCEX\":\"TEXT_ALIGN_CENTER\"}]",
	hud_ammo_render       = "[{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(0, 0, 0, 255)\",\"T\":\"\\\"\\\"\",\"BC\":\"Color(0, 0, 0, 255)\",\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"A\":\"true\",\"W\":\"500\",\"Type\":0,\"H\":\"500\",\"Name\":\"Shadow\",\"RAD\":\"6\",\"TCEY\":\"TEXT_ALIGN_TOP\",\"X\":\"SW-350\",\"TF\":\"\\\"Arial\\\"\",\"CROY\":\"CY\",\"Y\":\"SH-H+150\",\"ROT\":\"0\",\"TS\":\"12\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"\\\"\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"A\":\"true\",\"TS\":\"12\",\"W\":\"400\",\"Type\":0,\"TCEX\":\"TEXT_ALIGN_LEFT\",\"Name\":\"Shadow\",\"RAD\":\"6\",\"BC\":\"Color(0, 0, 0, 255)\",\"X\":\"SW-350\",\"TCEY\":\"TEXT_ALIGN_TOP\",\"TC\":\"Color(0, 0, 0, 255)\",\"Y\":\"SH-H+100\",\"ROT\":\"0\",\"H\":\"400\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"\\\"\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"<Gear>\",\"H\":\"400\",\"A\":\"true\",\"W\":\"400\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_TOP\",\"Name\":\"BackgroundGear\",\"RAD\":\"6\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"X\":\"SW-280\",\"TC\":\"Color(0, 0, 0, 255)\",\"BC\":\"Color(0, 0, 0, 150)\",\"Y\":\"SH-H+100\",\"ROT\":\"<Rotation>*-1\",\"TS\":\"12\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"\\\"\",\"BC\":\"<Color>\",\"MAT\":\"<Gear>\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"Name\":\"BackgroundGear\",\"W\":\"400\",\"Type\":0,\"H\":\"400\",\"A\":\"true\",\"TS\":\"12\",\"TCEY\":\"TEXT_ALIGN_TOP\",\"X\":\"SW-300\",\"TC\":\"Color(0, 0, 0, 255)\",\"TF\":\"\\\"Arial\\\"\",\"Y\":\"SH-H+100\",\"ROT\":\"<Rotation>*-1\",\"RAD\":\"6\"},{\"TB\":\"5\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"+\\\" .. TotalAmmo\",\"TF\":\"<Font>\",\"MAT\":\"nil\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"A\":\"TotalAmmo > 0 and not SingleAmmo\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextTotalAmmo\",\"RAD\":\"6\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"X\":\"SW-10+<ShakeX>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TC\":\"Color(255, 255, 255, 255)\",\"Y\":\"SH-50+<ShakeY>\",\"ROT\":\"0\",\"TS\":\"60\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(255, 255, 255, 255)\",\"T\":\"\\\"+\\\" .. TotalAmmo\",\"BC\":\"Color(255, 255, 255, 0)\",\"MAT\":\"nil\",\"Name\":\"TextTotalAmmo\",\"RAD\":\"6\",\"W\":\"1\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_CENTER\",\"A\":\"TotalAmmo > 0 and not SingleAmmo\",\"TS\":\"60\",\"TF\":\"<Font>\",\"X\":\"SW-10+<ShakeX>\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"CROY\":\"CY\",\"Y\":\"SH-50+<ShakeY>\",\"ROT\":\"0\",\"H\":\"1\"},{\"TB\":\"5\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"SingleAmmo and TotalAmmo or Ammo .. \\\"/\\\" .. MaxAmmo\",\"BC\":\"Color(255, 255, 255, 0)\",\"MAT\":\"nil\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"TS\":\"120\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextAmmo\",\"RAD\":\"6\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"X\":\"SW-100+<ShakeX>\",\"TF\":\"<Font>\",\"TC\":\"<AmmoColor>\",\"Y\":\"SH-120+<ShakeY>\",\"ROT\":\"0\",\"A\":\"true\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"<AmmoColor>\",\"T\":\"SingleAmmo and TotalAmmo or Ammo .. \\\"/\\\" .. MaxAmmo\",\"TF\":\"<Font>\",\"MAT\":\"nil\",\"A\":\"true\",\"TS\":\"120\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextAmmo\",\"RAD\":\"6\",\"BC\":\"Color(255, 255, 255, 0)\",\"X\":\"SW-100+<ShakeX>\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"CROY\":\"CY\",\"Y\":\"SH-120+<ShakeY>\",\"ROT\":\"0\",\"TCEX\":\"TEXT_ALIGN_RIGHT\"}]",
	hud_secondammo_render = "[{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(0, 0, 0, 255)\",\"T\":\"\\\"\\\"\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"A\":\"true\",\"W\":\"400\",\"Type\":0,\"H\":\"400\",\"Name\":\"Shadow\",\"RAD\":\"6\",\"TCEY\":\"TEXT_ALIGN_TOP\",\"X\":\"SW-620\",\"BC\":\"Color(0, 0, 0, 255)\",\"CROY\":\"CY\",\"Y\":\"SH-H+170\",\"ROT\":\"0\",\"TS\":\"12\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"\\\"\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"<Gear>\",\"H\":\"300\",\"RAD\":\"6\",\"W\":\"300\",\"Type\":0,\"TCEX\":\"TEXT_ALIGN_LEFT\",\"Name\":\"BackgroundGear\",\"TS\":\"12\",\"TCEY\":\"TEXT_ALIGN_TOP\",\"X\":\"SW-555\",\"BC\":\"Color(0, 0, 0, 150)\",\"TC\":\"Color(0, 0, 0, 255)\",\"Y\":\"SH-H+140\",\"ROT\":\"<Rotation>\",\"A\":\"true\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"Color(0, 0, 0, 255)\",\"T\":\"\\\"\\\"\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"<Gear>\",\"Name\":\"BackgroundGear\",\"RAD\":\"6\",\"W\":\"300\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_TOP\",\"A\":\"true\",\"TS\":\"12\",\"BC\":\"<Color>\",\"X\":\"SW-565\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"CROY\":\"CY\",\"Y\":\"SH-H+140\",\"ROT\":\"<Rotation>\",\"H\":\"300\"},{\"TB\":\"5\",\"CROX\":\"CX\",\"TC\":\"Color(255, 250,255, 255)\",\"T\":\"\\\"+\\\" .. TotalAltAmmo\",\"BC\":\"Color(255, 255, 255, 0)\",\"MAT\":\"nil\",\"A\":\"TotalAltAmmo > 0 and not SingleAltAmmo\",\"RAD\":\"6\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextTotalAltAmmo\",\"TS\":\"60\",\"TF\":\"<Font>\",\"X\":\"SW-280+<ShakeX>\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"CROY\":\"CY\",\"Y\":\"SH-40+<ShakeY>\",\"ROT\":\"0\",\"TCEX\":\"TEXT_ALIGN_RIGHT\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"+\\\" .. TotalAltAmmo\",\"BC\":\"Color(255, 255, 255, 0)\",\"MAT\":\"nil\",\"H\":\"1\",\"A\":\"TotalAltAmmo > 0 and not SingleAltAmmo\",\"W\":\"1\",\"Type\":0,\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"Name\":\"TextTotalAltAmmo\",\"RAD\":\"6\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"X\":\"SW-280+<ShakeX>\",\"TF\":\"<Font>\",\"TC\":\"Color(255, 250,255, 255)\",\"Y\":\"SH-40+<ShakeY>\",\"ROT\":\"0\",\"TS\":\"60\"},{\"TB\":\"5\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"SingleAltAmmo and TotalAltAmmo or AltAmmo .. \\\"/\\\" .. MaxAltAmmo\",\"BC\":\"Color(255, 255, 255, 0)\",\"MAT\":\"nil\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"Name\":\"TextAltAmmo\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"A\":\"true\",\"TS\":\"100\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"X\":\"SW-385+<ShakeX>\",\"TF\":\"<Font>\",\"TC\":\"<AltAmmoColor>\",\"Y\":\"SH-60+<ShakeY>\",\"ROT\":\"0\",\"RAD\":\"6\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"TC\":\"<AltAmmoColor>\",\"T\":\"SingleAltAmmo and TotalAltAmmo or AltAmmo .. \\\"/\\\" .. MaxAltAmmo\",\"BC\":\"Color(255, 255, 255, 0)\",\"MAT\":\"nil\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextAltAmmo\",\"TS\":\"100\",\"A\":\"true\",\"X\":\"SW-385+<ShakeX>\",\"TF\":\"<Font>\",\"CROY\":\"CY\",\"Y\":\"SH-60+<ShakeY>\",\"ROT\":\"0\",\"RAD\":\"6\"}]",
	hud_crosshair_render  = "[{\"TB\":\"0\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"\\\"\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"\\\"golu/hud/Crosshair\\\"\",\"TC\":\"Color(0, 0, 0, 255)\",\"Name\":\"Crosshair\",\"W\":\"<CrosshairSize>\",\"Type\":0,\"TCEX\":\"TEXT_ALIGN_LEFT\",\"A\":\"not SingleAmmo and RClickTimer ~= 0\",\"TS\":\"12\",\"TCEY\":\"TEXT_ALIGN_TOP\",\"X\":\"(SW/2-W/2)+<ShakeX>\",\"H\":\"<CrosshairSize>\",\"BC\":\"<CrosshairColor>\",\"Y\":\"(SH/2-H/2)+<ShakeY>\",\"ROT\":\"0\",\"RAD\":\"6\"},{\"TB\":\"0\",\"CROX\":\"CX\",\"CROY\":\"CY\",\"T\":\"\\\"\\\"\",\"TF\":\"\\\"Arial\\\"\",\"MAT\":\"\\\"golu/hud/CircleDot\\\"\",\"TCEY\":\"TEXT_ALIGN_TOP\",\"Name\":\"Circle\",\"W\":\"<CrosshairSize>+50\",\"Type\":0,\"H\":\"<CrosshairSize>+50\",\"A\":\"IsValid(Weapon) and (string.find(Weapon:GetClass(), \\\"shotgun\\\", 1, true) ~= nil or Weapon:GetPrimaryAmmoType() == game.GetAmmoID(\\\"Buckshot\\\")) and RClickTimer ~= 0\",\"RAD\":\"6\",\"TCEX\":\"TEXT_ALIGN_LEFT\",\"X\":\"(SW/2-W/2)+<ShakeX>\",\"BC\":\"<CrosshairColor>\",\"TC\":\"Color(0, 0, 0, 255)\",\"Y\":\"(SH/2-H/2)+<ShakeY>\",\"ROT\":\"T*20\",\"TS\":\"12\"}]"
})

local __CurrentError = {
	hud_health_render     = "",
	hud_armor_render      = "",
	hud_ammo_render       = "",
	hud_secondammo_render = "",
	hud_crosshair_render  = ""
}
local UpdateHUDHierarchy = function(ConVar, New)
	if New == nil then New = GOLU.Game.CCV_S(ConVar) end
	
	local T = GOLU.String.FromJSON(New) or {}
	
	local AcceptValues = {
		"T", "SW", "SH", "X", "Y", "W", "H",
		"P", "TS", "CX", "CY", "Hit", "Health",
		"Armor", "Ammo", "AltAmmo", "TotalAmmo",
		"TotalAltAmmo", "MaxAmmo", "MaxAltAmmo",
		"SingleAmmo", "SingleAltAmmo", "Weapon",
		"LClickTimer", "RClickTimer", "ShakeX",
		"ShakeY", "M", "RenderBounds", "FOV",
		"AutoSize", "CameraPosition", "CameraRotation",
		"CameraRotationSlowSmooth", "CameraRotationSmooth",
		"CameraRotationFastSmooth", "AmmoName", "AltAmmoName",
		"AmmoType", "AltAmmoType"
	}
	
	local G = {}
	for K, V in pairs(GOLU.Addons.HUD.GlobalReplacements) do G[V.Name] = V.Value end
	
	local Process = function(Array)
		local Error = ""
	
		for K, V in pairs(Array) do
			V["Ignore"] = V["Ignore"] or {}
			
			local Name = "\"" .. V["Name"] .. "\": "
			
			local F
			
			local Formula = function(Data, Default)
				F = GOLU.Other.StringFormula(Name .. Data, GOLU.String.Replacements(V[Data], G), Default, AcceptValues)
				if(not F[1])then Error = F[3] end
				V["Ignore"][Data] = F[2]
			end
			
			Formula("A"   , "true")
			Formula("X"   , "0")
			Formula("Y"   , "0")
			Formula("W"   , "300")
			Formula("H"   , "300")
			Formula("RAD" , "6")
			Formula("BC"  , "Color(255, 255, 255, 255)")
			Formula("TC"  , "Color(0, 0, 0, 255)")
			Formula("TS"  , "12")
			Formula("TF"  , "\"Arial\"")
			Formula("TB"  , "0")
			Formula("TCEX", "TEXT_ALIGN_LEFT")
			Formula("TCEY", "TEXT_ALIGN_TOP")
			Formula("TO"  , "0")
			Formula("T"   , "\"Error\"")
			Formula("ROT" , "0")
			Formula("CROX", "CX")
			Formula("CROY", "CY")
			Formula("MAT" , "nil")
			Formula("MOD" , "\"models/error.mdl\"")
			Formula("D"   , "50")
			Formula("FOV" , "90")
			Formula("MPX" , "0") Formula("MPY" , "0") Formula("MPZ" , "0")
			Formula("MSX" , "1") Formula("MSY" , "1") Formula("MSZ" , "1")
			Formula("MRX" , "0") Formula("MRY" , "0") Formula("MRZ" , "0")
			Formula("MCEX", "0") Formula("MCEY", "0") Formula("MCEZ", "0")
			Formula("MMAT", "nil")
			Formula("MC"  , "Color(255, 255, 255, 255)")
			Formula("L"   , "Vector(0, 0, 0)")
			Formula("LA"  , "Vector(0, 0, 0)")
			Formula("LD"  , "CameraRotation:Forward()")
		end
		
		return {Array, Error}
	end
	
	local Switch = {
		["hud_health_render"    ] = function(V) local R = Process(V) GOLU.Addons.HUD.Health     = R[1] __CurrentError.hud_health_render     = R[2] end,
		["hud_armor_render"     ] = function(V) local R = Process(V) GOLU.Addons.HUD.Armor      = R[1] __CurrentError.hud_armor_render      = R[2] end,
		["hud_ammo_render"      ] = function(V) local R = Process(V) GOLU.Addons.HUD.Ammo       = R[1] __CurrentError.hud_ammo_render       = R[2] end,
		["hud_secondammo_render"] = function(V) local R = Process(V) GOLU.Addons.HUD.SecondAmmo = R[1] __CurrentError.hud_secondammo_render = R[2] end,
		["hud_crosshair_render" ] = function(V) local R = Process(V) GOLU.Addons.HUD.Crosshair  = R[1] __CurrentError.hud_crosshair_render  = R[2] end
	}
	
	Switch[ConVar](T)
end
local UpdateGlobalReplacements = function(New)
	if New == nil then New = GOLU.Game.CCV_S("hud_global_replacements") end
	
	local T = GOLU.String.FromJSON(New) or {}
	
	GOLU.Addons.HUD.GlobalReplacements = T
	
	UpdateHUDHierarchy("hud_health_render"    , nil)
	UpdateHUDHierarchy("hud_armor_render"     , nil)
	UpdateHUDHierarchy("hud_ammo_render"      , nil)
	UpdateHUDHierarchy("hud_secondammo_render", nil)
	UpdateHUDHierarchy("hud_crosshair_render" , nil)
end
UpdateGlobalReplacements(nil)

hook.Add("PopulateToolMenu", "GOLU_Options_HUD", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "HUD", "HUD", "", "",
	function(Panel)
		Panel:ClearControls()

		Panel:AddItem(GOLU.UI.Config("hud", {
			[""          ] = Config_Default,
			["Ванилла"   ] = Config_Vanilla,
			["Шестерёнки"] = Config_Gears
		}))
		
		local EditorFrames = {}
		
		local GlobalReplacements = function(Name, ConVar)
			EditorFrames[ConVar] = {}
		
			local H = GOLU.UI.Hierarchy(Name, ConVar, function(Self, i)
				if IsValid(EditorFrames[ConVar][i]) then
					EditorFrames[ConVar][i]:MakePopup()
					EditorFrames[ConVar][i]:Center()
					return
				end
				
				local Element = Self.Elements[i]
				
				local Upd = function()
					Self.Elements[i] = Element
					
					Self:UpdateConVar()
				end
				
				if Element["Value"] == nil then
					Element["Value"] = 1
				end
				
				Upd()
				
				local EditorFrame = vgui.Create("DFrame")
				EditorFrames[ConVar][i] = EditorFrame
				EditorFrame:SetSizable(true)
				EditorFrame:SetSize(1000, 60)
				EditorFrame:Center()
				EditorFrame:SetTitle("Редактирование: \"" .. Element.Name .. "\"")
				EditorFrame:MakePopup()
				
				local Value__ = vgui.Create("DTextEntry", EditorFrame)
				Value__:Dock(FILL)
				Value__:SetUpdateOnType(true)
				Value__:SetText(Element["Value"])
				Value__:SetTooltip("Назначение замены (Пример: значение \"Test\", то в редакторе будет заменять \"<Test>\" на указанное)")
				
				Value__.OnValueChange = function(Self, New)
					Element["Value"] = New

					Upd()
				end
				
				EditorFrame.OnClose = function() EditorFrames[ConVar][i] = nil end
			end)
			
			cvars.AddChangeCallback(GOLU.Constant.ConVarPrefix .. ConVar, function(Self, Old, New) 
				UpdateGlobalReplacements(New)
			end, "GOLU_HUDHierarchy_ConVar_" .. Name)
			
			H:SetTall(200)
			
			return H
		end
		
		Panel:AddItem(GlobalReplacements("Глобальная замена", "hud_global_replacements"))
		
		local Hierarchy = function(Name, ConVar)
			EditorFrames[ConVar] = {}
			local H = GOLU.UI.Hierarchy(Name, ConVar, function(Self, i)
				if IsValid(EditorFrames[ConVar][i]) then
					EditorFrames[ConVar][i]:MakePopup()
					EditorFrames[ConVar][i]:Center()
					return
				end
			
				local Element = Self.Elements[i]
				
				local Upd = function()
					Self.Elements[i] = Element
					
					Self:UpdateConVar()
				end
				
				local TryFind = function(N, D) if Element[N] == nil then Element[N] = D end end
				
				TryFind("Type", 0)
				TryFind("A"   , "true")
				TryFind("X"   , "0")
				TryFind("Y"   , "0")
				TryFind("W"   , "300")
				TryFind("H"   , "300")
				TryFind("RAD" , "6")
				TryFind("BC"  , "Color(255, 255, 255, 255)")
				TryFind("TC"  , "Color(0, 0, 0, 255)")
				TryFind("TS"  , "12")
				TryFind("TF"  , "\"Arial\"")
				TryFind("TB"  , "0")
				TryFind("TCEX", "TEXT_ALIGN_LEFT")
				TryFind("TCEY", "TEXT_ALIGN_TOP")
				TryFind("TO"  , "0")
				TryFind("T"   , "\"\"")
				TryFind("ROT" , "0")
				TryFind("CROX", "CX")
				TryFind("CROY", "CY")
				TryFind("MAT" , "nil")
				TryFind("MOD" , "\"models/Gibs/HGIBS.mdl\"")
				TryFind("D"   , "50")
				TryFind("FOV" , "90")
				TryFind("MPX" , "0")
				TryFind("MPY" , "0")
				TryFind("MPZ" , "0")
				TryFind("MSX" , "1")
				TryFind("MSY" , "1")
				TryFind("MSZ" , "1")
				TryFind("MRX" , "CameraRotation.p")
				TryFind("MRY" , "CameraRotation.y + 180")
				TryFind("MRZ" , "CameraRotation.r")
				TryFind("MCEX", "0")
				TryFind("MCEY", "0")
				TryFind("MCEZ", "0")
				TryFind("MMAT", "nil")
				TryFind("MC"  , "Color(255, 255, 255, 255)")
				TryFind("L"   , "Vector(0, 0, 0)")
				TryFind("LA"  , "Vector(0, 0, 0)")
				TryFind("LD"  , "CameraRotation:Forward()")
				
				Upd()
				
				local EditorFrame = vgui.Create("DFrame")
				EditorFrames[ConVar][i] = EditorFrame
				EditorFrame:SetSizable(true)
				local GW = 700
				EditorFrame:SetSize(GW, 800)
				EditorFrame:Center()
				EditorFrame:SetTitle("Редактирование: \"" .. Element.Name .. "\"")
				EditorFrame:MakePopup()
				
				local TypeSelect = vgui.Create("DComboBox", EditorFrame)
				TypeSelect:Dock(TOP)
				
				TypeSelect:AddChoice("1: Панель"   , 0)
				TypeSelect:AddChoice("2: Модель"   , 1)
				TypeSelect:AddChoice("3: Кастомное", 2)
				TypeSelect:AddChoice("4: Остальное", 3)
				
				TypeSelect:SetValue(TypeSelect:GetOptionTextByData(Element["Type"]))
				
				local P = vgui.Create("DPanel", EditorFrame)
				P:Dock(FILL)
				P.Paint = nil
				local UpdUI = function()
					P:Clear()
					
					local Type = Element["Type"]
					
					local Info = vgui.Create("DLabel", P)
					Info:Dock(TOP)
					Info:SetText(
[[T - Время
P - Игрок
SW - Ширина экрана, SH - Высота экрана
X - Позиция элемента по X, Y - Позиция элемента по Y
W - Ширина элемента, H - Высота элемента
TS - Размер текста
CX - Центр элемента по X, CY - Центр элемента по Y
Hit - Результат Trace из глаз игрока
Health - Здоровье (~ math.max(P:Health(), 0))
Armor - Броня (~ P:Armor())
Ammo - Патронов, AltAmmo - Алтернативных патронов
TotalAmmo - Всего патронов, TotalAltAmmo - Всего альтернативных патронов
MaxAmmo - Максимум патронов, MaxAltAmmo - Максимум альтернативных патронов
SingleAmmo - Используются одиночные патроны?, SingleAltAmmo - Используются одиночные альтернативные патроны?
Weapon - Оружие в руках (что-бы проверить есть ли оно IsValid(Weapon))
LClickTimer - Сколько кадров прошло с последнего клика левой кнопки мыши
RClickTimer - Сколько кадров прошло с последнего клика правой кнопки мыши
ShakeX - Иллюзия тряски при движении по X, ShakeY - Иллюзия тряски при движении по Y
M - Текущая модель в рендере
RenderBounds - Визуальный размер модели (Vector)]]
)
					Info:SetFont("DermaDefault")
					Info:SizeToContents()
					
					Info = vgui.Create("DLabel", P)
					Info:Dock(TOP)
					Info:SetText(
[[
FOV - Текущий FOV
AutoSize - Авто-расчёт размера модели (~ math.max(RenderBounds.x, RenderBounds.y, RenderBounds.z) / math.tan(math.rad(FOV/2)))
CameraPosition - Позиция камеры, CameraRotation - Поворот камеры,
CameraRotationSlowSmooth - Медленный плавный поворот камеры, CameraRotationSmooth - Плавный поворот камеры, CameraRotationFastSmooth - Быстрый плавный поворот камеры
AmmoName - Название патронов, AltAmmoName - Название альтернативных патронов
AmmoType - Тип патронов, AltAmmoType - Тип альтернативных патронов (0: неизвестные, 1: дробь, 2: пистолет, 3: рокета, 4: винтовка, 5: магнум, 6: AR2)]]
)
					Info:SetFont("DermaDefault")
					Info:SizeToContents()
					
					local Errors = vgui.Create("DLabel", P)
					Errors:Dock(TOP)
					Errors:SetTextColor(Color(255, 0, 0))
					Errors:SetFont("DermaDefault")
					Errors.Think = function(Self) Self:SetText(__CurrentError[ConVar]) end
					
					local TE1 = function(Data, Tooltip)
						local T = vgui.Create("DTextEntry", P)
						T:Dock(TOP)
						T:SetUpdateOnType(true)
						T:SetText(Element[Data])
						T:SetTooltip(Tooltip)
						
						T.OnValueChange = function(Self, New)
							Element[Data] = New

							Upd()
						end
					end
					
					local TE2 = function(Data1, Tooltip1, Data2, Tooltip2)
						local Container = vgui.Create("DPanel", P)
						Container:Dock(TOP)
						
						local T1 = vgui.Create("DTextEntry", Container)
						T1:Dock(LEFT)
						T1:SetWide(GW / 2)
						T1:SetUpdateOnType(true)
						T1:SetText(Element[Data1])
						T1:SetTooltip(Tooltip1)
						
						T1.OnValueChange = function(Self, New)
							Element[Data1] = New
							
							Upd()
						end
						
						local T2 = vgui.Create("DTextEntry", Container)
						T2:Dock(FILL)
						T2:SetUpdateOnType(true)
						T2:SetText(Element[Data2])
						T2:SetTooltip(Tooltip2)
						
						T2.OnValueChange = function(Self, New)
							Element[Data2] = New

							Upd()
						end
						
						Container.PerformLayout = function(Self, W, H)
							T1:SetWide(math.floor(W / 2))
						end
					end
					
					local TE3 = function(Data1, Tooltip1, Data2, Tooltip2, Data3, Tooltip3)
						local Container = vgui.Create("DPanel", P)
						Container:Dock(TOP)
						
						local T1 = vgui.Create("DTextEntry", Container)
						T1:Dock(LEFT)
						T1:SetWide(GW / 3)
						T1:SetUpdateOnType(true)
						T1:SetText(Element[Data1])
						T1:SetTooltip(Tooltip1)
						
						T1.OnValueChange = function(Self, New)
							Element[Data1] = New
							
							Upd()
						end
						
						local T2 = vgui.Create("DTextEntry", Container)
						T2:Dock(LEFT)
						T2:SetWide(GW / 3)
						T2:SetUpdateOnType(true)
						T2:SetText(Element[Data2])
						T2:SetTooltip(Tooltip2)
						
						T2.OnValueChange = function(Self, New)
							Element[Data2] = New

							Upd()
						end
						
						local T3 = vgui.Create("DTextEntry", Container)
						T3:Dock(FILL)
						T3:SetUpdateOnType(true)
						T3:SetText(Element[Data3])
						T3:SetTooltip(Tooltip3)
						
						T3.OnValueChange = function(Self, New)
							Element[Data3] = New

							Upd()
						end
						
						Container.PerformLayout = function(Self, W, H)
							T1:SetWide(math.floor(W / 3))
							T2:SetWide(math.floor(W / 3))
						end
					end
					
					TE1("A", "Видимый?")
					TE2("X", "Позиция по X", "Y", "Позиция по Y")
					TE2("W", "Ширина", "H", "Высота")
					
					if Type == 0 then
						TE1("RAD" , "Радиус скругления краёв")
						TE1("BC"  , "Цвет заднего фона")
						TE1("TC"  , "Цвет текста")
						TE1("TF"  , "Шрифт текста (Использует шрифты на компьютере)")
						TE1("TB"  , "Блюр текста (0-80)")
						TE1("TS"  , "Размер текста (максимум 250)")
						TE2("TCEX", "Расположение текста по горизонтали", "TCEY", "Расположение текста по вертикали")
						TE1("TO"  , "Разбухание текста (в пикселях)")
						TE1("T"   , "Текст")
						TE2("CROX", "Центр вращения по X", "CROY", "Центр вращения по Y")
						TE1("ROT" , "Вращение")
						TE1("MAT" , "Материал (путь до материала в кавычках)")
					elseif Type == 1 then
						TE1("MOD" , "Модель (путь до модели в кавычках)")
						TE1("MC"  , "Цвет модели")
						TE1("MMAT", "Материал (путь до материала в кавычках)")
						TE1("D"   , "Дистанция от камеры")
						TE1("FOV" , "FOV")
						TE3("MPX" , "Позиция модели по X", "MPY", "Позиция модели по Y", "MPZ", "Позиция модели по Z")
						TE3("MSX" , "Ширина модели", "MSY", "Высота модели", "MSZ", "Глубина модели")
						TE3("MCEX", "Центр вращения модели по X", "MCEY", "Центр вращения модели по Y", "MCEZ", "Центр вращения модели по Z")
						TE3("MRX" , "Поворот по X", "MRY", "Поворот по Y", "MRZ", "Поворот по Z")
						TE1("L"   , "Цвет освещения модели (если R,G,B равны 0, то дефолтное освещение)")
						TE1("LA"  , "Ambient освещение модели")
						TE1("LD"  , "Направление освещения модели")
					else
						
					end
				end
				
				TypeSelect.OnSelect = function(Self, Index, Text, Data) Element["Type"] = Data Upd() UpdUI() end
				
				UpdUI()
				
				EditorFrame.OnClose = function() EditorFrames[ConVar][i] = nil end
			end)
			
			cvars.AddChangeCallback(GOLU.Constant.ConVarPrefix .. ConVar, function(Self, Old, New) 
				UpdateHUDHierarchy(ConVar, New)
			end, "GOLU_HUDHierarchy_ConVar_" .. Name)
			
			return H
		end
		
		local Enum1 = {
			["1: Обычный"  ] = "0",
			["2: Кастомный"] = "2",
			["3: Нету"     ] = "1"
		}
		
		local Enum2 = {
			["1: Всегда" ] = "0",
			["2: Никогда"] = "1",
			["3: Есть Clip1 в руках"] = "2",
			["4: Есть Clip2 в руках"] = "3",
			["5: Здоровье > 0"] = "4",
			["6: Не в транспорте"] = "5"
		}
		
		local RenderPack = function(Name, ConVar)
			Panel:AddItem(GOLU.UI.Enum("Как рендерить \"" .. Name .. "\"", Enum1, "hud_" .. ConVar))
		
			Panel:AddItem(GOLU.UI.Enum("Условие \"" .. Name .. "\"", Enum2, "hud_" .. ConVar .. "_show"))
			
			local SL = vgui.Create("DNumSlider")
			SL:SetText("Очередь рендера \"" .. Name .. "\"")
			SL:SetMin(-100)
			SL:SetMax( 100)
			SL:SetDecimals(0)
			SL:SetValue(GOLU.Game.CCV_N("hud_" .. ConVar .. "_order"))
			SL.Label:SetTextColor(Color(0, 0, 0, 255))
			SL.OnValueChanged = function(Self, New)
				GOLU.Game.CCV("hud_" .. ConVar .. "_order"):SetInt(New)
			end
			
			Panel:AddItem(SL)

			Panel:AddItem(Hierarchy("Рендер \"" .. Name .. "\"", "hud_" .. ConVar .. "_render"))
		end
		
		RenderPack("Здоровье"              , "health"    )
		RenderPack("Броня"                 , "armor"     )
		RenderPack("Патроны"               , "ammo"      )
		RenderPack("Альтернативные патроны", "secondammo")
		RenderPack("Прицел"                , "crosshair" )
	end)
end)