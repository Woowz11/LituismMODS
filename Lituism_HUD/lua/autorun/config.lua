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
		if F == nil then Logger.Error("Функция [" .. N .. "] пустая в GOLU.Addons.HUD.ProcessSingleUI!") end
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
						surface.DrawTexturedRectUV(X, Y, W, H, RunFunc("U0"), RunFunc("V0"), RunFunc("U1"), RunFunc("V1"))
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
	
	hud_health_render     = "[{\"TB\":\"2\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Name\":\"Text Shadow\",\"TS\":\"60\",\"T\":\"\\\"♥: \\\" .. Health\",\"TO\":\"1\",\"Y\":\"SH\",\"BC\":\"Color(255, 255, 255, 0)\"},{\"TC\":\"Color(255, 255, 255, 255)\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Name\":\"Text\",\"TS\":\"60\",\"T\":\"\\\"♥: \\\" .. Health\",\"Y\":\"SH\",\"BC\":\"Color(255, 255, 255, 0)\"}]",
	hud_armor_render      = "[{\"TB\":\"2\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Name\":\"Text Shadow\",\"TS\":\"60\",\"T\":\"\\\"⛨: \\\" .. Armor\",\"X\":\"200\",\"TO\":\"1\",\"Y\":\"SH\",\"BC\":\"Color(255, 255, 255, 0)\"},{\"TC\":\"Color(255, 255, 255, 255)\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Name\":\"Text\",\"TS\":\"60\",\"T\":\"\\\"⛨: \\\" .. Armor\",\"X\":\"200\",\"Y\":\"SH\",\"BC\":\"Color(255, 255, 255, 0)\"}]",
	hud_ammo_render       = "[{\"TB\":\"2\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Name\":\"Text Shadow\",\"TS\":\"60\",\"T\":\"(SingleAmmo and TotalAmmo or (Ammo .. \\\"/\\\" .. MaxAmmo)) .. \\\" :✪\\\" .. ((SingleAmmo or TotalAmmo <= 0) and \\\"\\\" or \\\" [+\\\" .. TotalAmmo .. \\\"]\\\")\",\"X\":\"SW\",\"TO\":\"1\",\"Y\":\"SH\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEX\":\"TEXT_ALIGN_RIGHT\"},{\"TC\":\"Color(255, 255, 255, 255)\",\"Type\":0,\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"Name\":\"Text\",\"TS\":\"60\",\"T\":\"(SingleAmmo and TotalAmmo or (Ammo .. \\\"/\\\" .. MaxAmmo)) .. \\\" :✪\\\" .. ((SingleAmmo or TotalAmmo <= 0) and \\\"\\\" or \\\" [+\\\" .. TotalAmmo .. \\\"]\\\")\",\"X\":\"SW\",\"Y\":\"SH\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\"}]",
	hud_secondammo_render = "[{\"TB\":\"2\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Name\":\"Text Shadow\",\"TS\":\"60\",\"T\":\"(SingleAltAmmo and TotalAltAmmo or (AltAmmo .. \\\"/\\\" .. MaxAltAmmo)) .. \\\" :★\\\" .. ((SingleAltAmmo or TotalAltAmmo <= 0) and \\\"\\\" or \\\" [+\\\" .. TotalAltAmmo .. \\\"]\\\")\",\"X\":\"SW\",\"TO\":\"1\",\"Y\":\"SH-60\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEX\":\"TEXT_ALIGN_RIGHT\"},{\"TC\":\"Color(255, 255, 255, 255)\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Name\":\"Text\",\"TS\":\"60\",\"T\":\"(SingleAltAmmo and TotalAltAmmo or (AltAmmo .. \\\"/\\\" .. MaxAltAmmo)) .. \\\" :★\\\" .. ((SingleAltAmmo or TotalAltAmmo <= 0) and \\\"\\\" or \\\" [+\\\" .. TotalAltAmmo .. \\\"]\\\")\",\"X\":\"SW\",\"Y\":\"SH-60\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEX\":\"TEXT_ALIGN_RIGHT\"}]",
	hud_crosshair_render  = "[{\"MAT\":\"\\\"golu/hud/Crosshair2\\\"\",\"W\":\"25\",\"Type\":0,\"H\":\"25\",\"Name\":\"Crosshair\",\"X\":\"SW/2-W/2\",\"BC\":\"Color(255, 255, 255, math.Clamp(RClickTimer/100, 0, 1)*255)\",\"Y\":\"SH/2-H/2\",\"ROT\":\"T*10\",\"A\":\"not SingleAmmo\"}]"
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
	hud_armor_order      = 0,
	hud_ammo_order       = 0,
	hud_secondammo_order = -1,
	hud_crosshair_order  = 0,
	
	hud_health_show     = 0,
	hud_armor_show      = 4,
	hud_ammo_show       = 2,
	hud_secondammo_show = 3,
	hud_crosshair_show  = 2,
	
	hud_health_render     = "[{\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"W\":\"500\",\"Type\":0,\"H\":\"500\",\"Name\":\"Shadow\",\"X\":\"-150\",\"Y\":\"SH-H+150\",\"BC\":\"Color(0, 0, 0, 255)\"},{\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"W\":\"400\",\"Type\":0,\"H\":\"400\",\"Name\":\"Shadow\",\"X\":\"-100\",\"Y\":\"SH-H+100\",\"BC\":\"Color(0, 0, 0, 255)\"},{\"MAT\":\"<Gear>\",\"W\":\"400\",\"Type\":0,\"H\":\"400\",\"Name\":\"BackgroundGear\",\"X\":\"-120\",\"Y\":\"SH-H+100\",\"ROT\":\"<Rotation>\",\"BC\":\"Color(0, 0, 0, 150)\"},{\"MAT\":\"<Gear>\",\"W\":\"400\",\"Type\":0,\"H\":\"400\",\"Name\":\"BackgroundGear\",\"X\":\"-100\",\"Y\":\"SH-H+100\",\"ROT\":\"<Rotation>\",\"BC\":\"<Color>\"},{\"TB\":\"5\",\"W\":\"1\",\"TC\":\"<HealthColor>\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextHealth\",\"TS\":\"120\",\"T\":\"Health\",\"X\":\"150+<ShakeX>\",\"TF\":\"<Font>\",\"TCEX\":\"TEXT_ALIGN_CENTER\",\"Y\":\"SH-100+<ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEY\":\"TEXT_ALIGN_CENTER\"},{\"TC\":\"<HealthColor>\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextHealth\",\"TS\":\"120\",\"T\":\"Health\",\"X\":\"150+<ShakeX>\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"TCEX\":\"TEXT_ALIGN_CENTER\",\"Y\":\"SH-100+<ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TF\":\"<Font>\"}]",
	hud_armor_render      = "[{\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"W\":\"400\",\"Type\":0,\"H\":\"400\",\"Name\":\"Shadow\",\"X\":\"200\",\"Y\":\"SH-H+170\",\"BC\":\"Color(0, 0, 0, 255)\"},{\"MAT\":\"<Gear>\",\"X\":\"255-10\",\"Y\":\"SH-H+140\",\"ROT\":\"<Rotation>*-1\",\"Type\":0,\"BC\":\"Color(0, 0, 0, 150)\",\"Name\":\"BackgroundGear\"},{\"MAT\":\"<Gear>\",\"X\":\"255\",\"Type\":0,\"BC\":\"<Color>\",\"Y\":\"SH-H+140\",\"ROT\":\"<Rotation>*-1\",\"Name\":\"BackgroundGear\"},{\"TB\":\"5 + math.random() * 5\",\"TC\":\"Color(255, 0, 0,  (Armor/100)*255)\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextArmor\",\"TS\":\"120\",\"T\":\"Armor\",\"X\":\"400+<ShakeX>\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"BC\":\"Color(255, 255, 255, 0)\",\"Y\":\"SH-60+<ShakeY>\",\"TF\":\"<Font>\",\"TCEX\":\"TEXT_ALIGN_CENTER\"},{\"TB\":\"5 + math.random() * 5\",\"W\":\"1\",\"TC\":\"Color(255, 250, 0,  (Armor/100)*255)\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextArmor\",\"TS\":\"120\",\"T\":\"Armor\",\"X\":\"400+<ShakeX>\",\"TF\":\"<Font>\",\"TCEX\":\"TEXT_ALIGN_CENTER\",\"Y\":\"SH-60+<ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEY\":\"TEXT_ALIGN_CENTER\"},{\"TC\":\"Color(255, 250, 0,  (Armor/100)*255)\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextArmor\",\"TS\":\"120\",\"T\":\"Armor\",\"X\":\"400+<ShakeX>\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"TCEX\":\"TEXT_ALIGN_CENTER\",\"Y\":\"SH-60+<ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TF\":\"<Font>\"}]",
	hud_ammo_render       = "[{\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"W\":\"500\",\"Type\":0,\"H\":\"500\",\"Name\":\"Shadow\",\"X\":\"SW-350\",\"Y\":\"SH-H+150\",\"BC\":\"Color(0, 0, 0, 255)\"},{\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"W\":\"400\",\"Type\":0,\"H\":\"400\",\"Name\":\"Shadow\",\"X\":\"SW-350\",\"Y\":\"SH-H+100\",\"BC\":\"Color(0, 0, 0, 255)\"},{\"MAT\":\"<Gear>\",\"W\":\"400\",\"Type\":0,\"H\":\"400\",\"Name\":\"BackgroundGear\",\"X\":\"SW-280\",\"Y\":\"SH-H+100\",\"ROT\":\"<Rotation>*-1\",\"BC\":\"Color(0, 0, 0, 150)\"},{\"MAT\":\"<Gear>\",\"W\":\"400\",\"Type\":0,\"H\":\"400\",\"Name\":\"BackgroundGear\",\"X\":\"SW-300\",\"Y\":\"SH-H+100\",\"ROT\":\"<Rotation>*-1\",\"BC\":\"<Color>\"},{\"TB\":\"5\",\"W\":\"1\",\"A\":\"TotalAmmo > 0 and not SingleAmmo\",\"TC\":\"Color(255, 255, 255, 255)\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextTotalAmmo\",\"TS\":\"60\",\"T\":\"\\\"+\\\" .. TotalAmmo\",\"X\":\"SW-10+<ShakeX>\",\"TF\":\"<Font>\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"Y\":\"SH-50+<ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEY\":\"TEXT_ALIGN_CENTER\"},{\"TC\":\"Color(255, 255, 255, 255)\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextTotalAmmo\",\"TS\":\"60\",\"T\":\"\\\"+\\\" .. TotalAmmo\",\"X\":\"SW-10+<ShakeX>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"Y\":\"SH-50+<ShakeY>\",\"TF\":\"<Font>\",\"A\":\"TotalAmmo > 0 and not SingleAmmo\"},{\"TB\":\"5\",\"W\":\"1\",\"TC\":\"<AmmoColor>\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextAmmo\",\"TS\":\"120\",\"T\":\"SingleAmmo and TotalAmmo or Ammo .. \\\"/\\\" .. MaxAmmo\",\"X\":\"SW-100+<ShakeX>\",\"TF\":\"<Font>\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"Y\":\"SH-120+<ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEX\":\"TEXT_ALIGN_RIGHT\"},{\"TC\":\"<AmmoColor>\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextAmmo\",\"TS\":\"120\",\"T\":\"SingleAmmo and TotalAmmo or Ammo .. \\\"/\\\" .. MaxAmmo\",\"X\":\"SW-100+<ShakeX>\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"Y\":\"SH-120+<ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TF\":\"<Font>\"}]",
	hud_secondammo_render = "[{\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"W\":\"400\",\"Type\":0,\"H\":\"400\",\"Name\":\"Shadow\",\"X\":\"SW-620\",\"Y\":\"SH-H+170\",\"BC\":\"Color(0, 0, 0, 255)\"},{\"MAT\":\"<Gear>\",\"X\":\"SW-555\",\"Type\":0,\"BC\":\"Color(0, 0, 0, 150)\",\"Y\":\"SH-H+140\",\"ROT\":\"<Rotation>\",\"Name\":\"BackgroundGear\"},{\"MAT\":\"<Gear>\",\"X\":\"SW-565\",\"Y\":\"SH-H+140\",\"ROT\":\"<Rotation>\",\"Type\":0,\"BC\":\"<Color>\",\"Name\":\"BackgroundGear\"},{\"TB\":\"5\",\"W\":\"1\",\"A\":\"TotalAltAmmo > 0 and not SingleAltAmmo\",\"TC\":\"Color(255, 250,255, 255)\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextTotalAltAmmo\",\"TS\":\"60\",\"T\":\"\\\"+\\\" .. TotalAltAmmo\",\"X\":\"SW-280+<ShakeX>\",\"TF\":\"<Font>\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"Y\":\"SH-40+<ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEY\":\"TEXT_ALIGN_CENTER\"},{\"TC\":\"Color(255, 250,255, 255)\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextTotalAltAmmo\",\"TS\":\"60\",\"T\":\"\\\"+\\\" .. TotalAltAmmo\",\"X\":\"SW-280+<ShakeX>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"Y\":\"SH-40+<ShakeY>\",\"TF\":\"<Font>\",\"A\":\"TotalAltAmmo > 0 and not SingleAltAmmo\"},{\"TB\":\"5\",\"W\":\"1\",\"TC\":\"<AltAmmoColor>\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextAltAmmo\",\"TS\":\"100\",\"T\":\"SingleAltAmmo and TotalAltAmmo or AltAmmo .. \\\"/\\\" .. MaxAltAmmo\",\"X\":\"SW-385+<ShakeX>\",\"TF\":\"<Font>\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"Y\":\"SH-60+<ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEY\":\"TEXT_ALIGN_CENTER\"},{\"TC\":\"<AltAmmoColor>\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"TextAltAmmo\",\"TS\":\"100\",\"T\":\"SingleAltAmmo and TotalAltAmmo or AltAmmo .. \\\"/\\\" .. MaxAltAmmo\",\"X\":\"SW-385+<ShakeX>\",\"TCEY\":\"TEXT_ALIGN_CENTER\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"Y\":\"SH-60+<ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TF\":\"<Font>\"}]",
	hud_crosshair_render  = "[{\"MAT\":\"\\\"golu/hud/Crosshair\\\"\",\"W\":\"<CrosshairSize>\",\"Type\":0,\"H\":\"<CrosshairSize>\",\"Name\":\"Crosshair\",\"X\":\"(SW/2-W/2)+<ShakeX>\",\"Y\":\"(SH/2-H/2)+<ShakeY>\",\"BC\":\"<CrosshairColor>\",\"A\":\"not SingleAmmo and RClickTimer ~= 0\"},{\"MAT\":\"\\\"golu/hud/CircleDot\\\"\",\"W\":\"<CrosshairSize>+50\",\"Type\":0,\"H\":\"<CrosshairSize>+50\",\"Name\":\"Circle\",\"X\":\"(SW/2-W/2)+<ShakeX>\",\"BC\":\"<CrosshairColor>\",\"Y\":\"(SH/2-H/2)+<ShakeY>\",\"ROT\":\"T*20\",\"A\":\"IsValid(Weapon) and (string.find(Weapon:GetClass(), \\\"shotgun\\\", 1, true) ~= nil or Weapon:GetPrimaryAmmoType() == game.GetAmmoID(\\\"Buckshot\\\")) and RClickTimer ~= 0\"}]"
})

local Config_Skull = GOLU.Other.Merge(Config_Default, {
	hud_global_replacements = "[{\"Name\":\"Model\",\"Value\":\"\\\"models/golu/skull_hud.mdl\\\"\"},{\"Name\":\"Size\",\"Value\":\"(Health <= 0 and 1 or (1 + ((0.5 + math.sin(T * (200/Health)) / 2)) * (4/Health)))\"},{\"Name\":\"Rotation\",\"Value\":\"(Health <= 0 and math.tan(T/2) * 10 or (math.random() * (1-(100/math.min(Health, 100)))))\"},{\"Name\":\"Alpha\",\"Value\":\"math.min(1-(Health/100) + 0.1, 1) * 255\"},{\"Name\":\"Color\",\"Value\":\"Color(Health > 0 and 255 or 0, 0, 0, <Alpha>)\"},{\"Name\":\"ArmorAlpha\",\"Value\":\"(Armor/100)*255\"},{\"Name\":\"Font\",\"Value\":\"\\\"Sylfaen\\\"\"},{\"Name\":\"ShakeX\",\"Value\":\"(ShakeX*10)\"},{\"Name\":\"ShakeY\",\"Value\":\"(ShakeY*10)\"},{\"Name\":\"Cartridge\",\"Value\":\"((AmmoType == 1 and \\\"golu/hud/CartridgeShotgun\\\") or (AmmoType == 2 and \\\"golu/hud/Cartridge\\\") or (AmmoType == 3 and \\\"golu/hud/Rocket\\\") or (AmmoType == 4 and \\\"golu/hud/CartridgeAR2\\\") or (AmmoType == 5 and \\\"golu/hud/CartridgeMagnum\\\") or (AmmoType == 6 and \\\"golu/hud/CartridgeRifle\\\")  or \\\"golu/hud/CartridgeUnknown\\\")\"},{\"Name\":\"CartridgeCount\",\"Value\":\"(SingleAmmo and TotalAmmo or Ammo)\"},{\"Name\":\"CartridgeMargin\",\"Value\":\"((AmmoType == 1 and 0.3) or (AmmoType == 2 and 0.3) or (AmmoType == 3 and 0.3) or (AmmoType == 4 and 0.15) or (AmmoType == 5 and 0.2) or (AmmoType == 6 and 0.15)  or 0.3)\"},{\"Name\":\"CrosshairSize\",\"Value\":\"(1 + (2 - 1) * math.exp(-LClickTimer / 5))\"},{\"Name\":\"CrosshairVisible\",\"Value\":\"(RClickTimer > 20 and not SingleAmmo)\"}]",
	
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
	
	hud_health_show     = 0,
	hud_armor_show      = 4,
	hud_ammo_show       = 2,
	hud_secondammo_show = 3,
	hud_crosshair_show  = 2,
	
	hud_health_render     = "[{\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"W\":\"500\",\"Type\":0,\"H\":\"500\",\"Name\":\"Glore Corner\",\"X\":\"-W/2\",\"Y\":\"SH-H/2\",\"ROT\":\"T\",\"BC\":\"<Color>\"},{\"MAT\":\"\\\"golu/hud/Glore\\\"\",\"W\":\"2000\",\"Type\":0,\"H\":\"2000\",\"Name\":\"Glore\",\"X\":\"-W/2+175\",\"Y\":\"SH-H/2-175\",\"ROT\":\"T * 100\",\"BC\":\"<Color>\"},{\"MAT\":\"\\\"golu/hud/Glore\\\"\",\"W\":\"2000\",\"Type\":0,\"H\":\"2000\",\"Name\":\"Glore\",\"X\":\"-W/2+175\",\"Y\":\"SH-H/2-175\",\"ROT\":\"T * -200\",\"BC\":\"<Color>\"},{\"MAT\":\"\\\"golu/hud/Glore\\\"\",\"W\":\"2000\",\"Type\":0,\"H\":\"2000\",\"Name\":\"Glore\",\"X\":\"-W/2+175\",\"Y\":\"SH-H/2-175\",\"ROT\":\"T * -50\",\"BC\":\"<Color>\"},{\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"W\":\"500 + ((<Size>) * 100)\",\"Type\":0,\"H\":\"500 + ((<Size>) * 100)\",\"Name\":\"Glore Circle\",\"X\":\"-W/2+175\",\"Y\":\"SH-H/2-175\",\"ROT\":\"T * 50\",\"BC\":\"Color(255, 0, 0, 255)\"},{\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"W\":\"2000\",\"Type\":0,\"H\":\"2000\",\"Name\":\"Glore Circle Big\",\"X\":\"-W/2+175\",\"Y\":\"SH-H/2-175\",\"ROT\":\"T * 50\",\"BC\":\"Color(255, 0, 0, math.max(<Alpha>-15, 0))\"},{\"MAT\":\"\\\"golu/hud/Glore\\\"\",\"W\":\"2000\",\"Type\":0,\"H\":\"2000\",\"Name\":\"Shadow Glore\",\"X\":\"-W/2+175\",\"Y\":\"SH-H/2-175\",\"ROT\":\"T * (<Alpha>)\",\"BC\":\"Color(0, 0, 0, math.min(<Alpha>, 128))\"},{\"MAT\":\"\\\"golu/hud/GradientCircle\\\"\",\"W\":\"200 + ((<Size>) * 100)\",\"Type\":0,\"H\":\"200 + ((<Size>) * 100)\",\"Name\":\"Shadow\",\"X\":\"-W/2+175\",\"Y\":\"SH-H/2-175\",\"ROT\":\"T * 50\",\"BC\":\"Color(0, 0, 0, 255)\"},{\"MAT\":\"\\\"golu/hud/MoreStar\\\"\",\"W\":\"200 + ((<Size>) * 200)\",\"Type\":0,\"H\":\"200 + ((<Size>) * 200)\",\"Name\":\"Star\",\"X\":\"-W/2+175\",\"Y\":\"SH-H/2-175\",\"ROT\":\"T * (<Alpha>)\",\"BC\":\"Color(0, 0, 0, 50)\"},{\"MSY\":\"<Size>\",\"MOD\":\"<Model>\",\"MSZ\":\"<Size>\",\"D\":\"35\",\"L\":\"Vector(0, 0, Armor > 0 and 1 or 0)\",\"MRY\":\"CameraRotationSmooth.y + 180 + 40 + (<Rotation>)\",\"MSX\":\"<Size>\",\"LA\":\"Vector(0, <ArmorAlpha>*10, <ArmorAlpha>*1000)\",\"W\":\"SW\",\"Type\":1,\"H\":\"SH\",\"Name\":\"Skull\",\"MPY\":\"-16\",\"MRZ\":\"CameraRotationSmooth.r + (<Rotation>)\",\"MRX\":\"CameraRotation.p + (<Rotation>)\",\"MPX\":\"-28\"},{\"TB\":\"5\",\"W\":\"1\",\"TF\":\"<Font>\",\"TC\":\"Color(255, 0, 0, 255)\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text Shadow\",\"TS\":\"100\",\"T\":\"Health\",\"X\":\"250+<Size>*100 + <ShakeX>\",\"TO\":\"5\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Y\":\"SH-130 + <ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"A\":\"Health > 0\"},{\"TC\":\"Color(100, 0, 0, 255)\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text\",\"TS\":\"100\",\"T\":\"Health\",\"X\":\"250+<Size>*100 + <ShakeX>\",\"A\":\"Health > 0\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Y\":\"SH-130 + <ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TF\":\"<Font>\"}]",
	hud_armor_render      = "[{\"MAT\":\"\\\"sprites/strider_blackball\\\"\",\"W\":\"700 + math.sin(T * Armor / 10) * 100\",\"Type\":0,\"H\":\"700 + math.sin(T * Armor / 10) * 100\",\"Name\":\"Energy\",\"X\":\"(-W/2)+200\",\"Y\":\"(SH-H/2)-200\",\"ROT\":\"T * Armor * 3\",\"BC\":\"Color(<ArmorAlpha>, <ArmorAlpha>, <ArmorAlpha>, 1)\"},{\"MAT\":\"\\\"sprites/strider_blackball\\\"\",\"W\":\"700 + math.sin(T * Armor / 5)\",\"Type\":0,\"H\":\"700 + math.sin(T * Armor / 5)\",\"Name\":\"Energy 2\",\"X\":\"(-W/2)+200\",\"Y\":\"(SH-H/2)-200\",\"ROT\":\"T * Armor\",\"BC\":\"Color(<ArmorAlpha>, <ArmorAlpha>, <ArmorAlpha>, 1)\"},{\"TB\":\"5\",\"W\":\"1\",\"TF\":\"<Font>\",\"TC\":\"Color(0, 255, 255, 255)\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text Shadow\",\"TS\":\"100\",\"T\":\"Armor\",\"X\":\"250+<Size>*100 + <ShakeX>\",\"TO\":\"5\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Y\":\"SH-60 + <ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"A\":\"Armor > 0\"},{\"TC\":\"Color(0, 127 + math.random() * 100, 255, 255)\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text\",\"TS\":\"100\",\"T\":\"Armor\",\"X\":\"250+<Size>*100 + <ShakeX>\",\"A\":\"Armor > 0\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Y\":\"SH-60 +<ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TF\":\"<Font>\"}]",
	hud_ammo_render       = "[{\"TB\":\"5\",\"W\":\"1\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"TC\":\"Color(255, 255, 255, 255)\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text Max Shadow\",\"TS\":\"70\",\"T\":\"\\\"/\\\" .. MaxAmmo\",\"X\":\"SW-125 - 100 - 20 + <ShakeX>\",\"TO\":\"5\",\"TF\":\"<Font>\",\"Y\":\"SH + <ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"A\":\"not SingleAmmo\"},{\"TC\":\"Color(100, 100, 100, 255)\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text Max\",\"TS\":\"70\",\"T\":\"\\\"/\\\" .. MaxAmmo\",\"X\":\"SW-125 - 100 - 20 + <ShakeX>\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"TF\":\"<Font>\",\"Y\":\"SH + <ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"A\":\"not SingleAmmo\"},{\"TB\":\"5\",\"TC\":\"Color(255, 255, 255, 255)\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text Shadow\",\"TS\":\"100\",\"T\":\"SingleAmmo and TotalAmmo or Ammo\",\"X\":\"SW-125 - (not SingleAmmo and 90 or 0)  - 40 + <ShakeX>\",\"TO\":\"5\",\"BC\":\"Color(255, 255, 255, 0)\",\"Y\":\"SH + <ShakeY>\",\"TF\":\"<Font>\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\"},{\"TC\":\"Color(100, 100, 100, 255)\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text\",\"TS\":\"100\",\"T\":\"SingleAmmo and TotalAmmo or Ammo\",\"X\":\"SW-125 - (not SingleAmmo and 90 or 0) - 40 + <ShakeX>\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Y\":\"SH + <ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TF\":\"<Font>\"},{\"TB\":\"5\",\"TC\":\"Color(255, 255, 255, 255)\",\"T\":\"TotalAmmo\",\"BC\":\"Color(255, 255, 255, 0)\",\"W\":\"1\",\"Type\":0,\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"A\":\"not SingleAmmo\",\"TS\":\"50\",\"H\":\"1\",\"X\":\"SW-125 + 20 + <ShakeX>\",\"TO\":\"5\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"Y\":\"SH + <ShakeY>\",\"TF\":\"<Font>\",\"Name\":\"Text Total Shadow\"},{\"W\":\"1\",\"A\":\"not SingleAmmo\",\"TC\":\"Color(100, 100, 100, 255)\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text Total\",\"TS\":\"50\",\"T\":\"TotalAmmo\",\"X\":\"SW-125 + 20 + <ShakeX>\",\"TF\":\"<Font>\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Y\":\"SH + <ShakeY>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEX\":\"TEXT_ALIGN_RIGHT\"},{\"MAT\":\"<Cartridge>\",\"W\":\"150/3\",\"Type\":0,\"H\":\"300/3\",\"Name\":\"Cartridge 1\",\"X\":\"SW-W*1.5\",\"A\":\"<CartridgeCount> >= 1\",\"U0\":\"1\",\"U1\":\"0\",\"ROT\":\"270\",\"Y\":\"SH-H+30\"},{\"MAT\":\"<Cartridge>\",\"W\":\"150/3\",\"Type\":0,\"H\":\"300/3\",\"Name\":\"Cartridge 2\",\"U0\":\"1\",\"X\":\"SW-W*1.5\",\"A\":\"<CartridgeCount> >= 2\",\"ROT\":\"270\",\"U1\":\"0\",\"BC\":\"Color(255, 255, 255, 0.9*255)\",\"Y\":\"SH-H*(1+<CartridgeMargin>)+30\"},{\"MAT\":\"<Cartridge>\",\"W\":\"150/3\",\"Type\":0,\"H\":\"300/3\",\"U0\":\"1\",\"A\":\"<CartridgeCount> >= 3\",\"X\":\"SW-W*1.5\",\"Y\":\"SH-H*(1+<CartridgeMargin>*2)+30\",\"BC\":\"Color(255, 255, 255, 0.8*255)\",\"U1\":\"0\",\"ROT\":\"270\",\"Name\":\"Cartridge 3\"},{\"MAT\":\"<Cartridge>\",\"W\":\"150/3\",\"Type\":0,\"H\":\"300/3\",\"Name\":\"Cartridge 4\",\"U0\":\"1\",\"X\":\"SW-W*1.5\",\"A\":\"<CartridgeCount> >= 4\",\"ROT\":\"270\",\"Y\":\"SH-H*(1+<CartridgeMargin>*3)+30\",\"BC\":\"Color(255, 255, 255, 0.7*255)\",\"U1\":\"0\"},{\"MAT\":\"<Cartridge>\",\"W\":\"150/3\",\"Type\":0,\"H\":\"300/3\",\"U0\":\"1\",\"A\":\"<CartridgeCount> >= 5\",\"X\":\"SW-W*1.5\",\"U1\":\"0\",\"BC\":\"Color(255, 255, 255, 0.6*255)\",\"Y\":\"SH-H*(1+<CartridgeMargin>*4)+30\",\"ROT\":\"270\",\"Name\":\"Cartridge 5\"},{\"MAT\":\"<Cartridge>\",\"W\":\"150/3\",\"Type\":0,\"H\":\"300/3\",\"Name\":\"Cartridge 6\",\"U0\":\"1\",\"X\":\"SW-W*1.5\",\"A\":\"<CartridgeCount> >= 6\",\"ROT\":\"270\",\"U1\":\"0\",\"BC\":\"Color(255, 255, 255, 0.5*255)\",\"Y\":\"SH-H*(1+<CartridgeMargin>*5)+30\"},{\"MAT\":\"<Cartridge>\",\"W\":\"150/3\",\"Type\":0,\"H\":\"300/3\",\"U0\":\"1\",\"A\":\"<CartridgeCount> >= 7\",\"X\":\"SW-W*1.5\",\"Y\":\"SH-H*(1+<CartridgeMargin>*6)+30\",\"BC\":\"Color(255, 255, 255, 0.4*255)\",\"U1\":\"0\",\"ROT\":\"270\",\"Name\":\"Cartridge 7\"},{\"MAT\":\"<Cartridge>\",\"W\":\"150/3\",\"Type\":0,\"H\":\"300/3\",\"Name\":\"Cartridge 8\",\"U0\":\"1\",\"X\":\"SW-W*1.5\",\"A\":\"<CartridgeCount> >= 8\",\"ROT\":\"270\",\"Y\":\"SH-H*(1+<CartridgeMargin>*7)+30\",\"BC\":\"Color(255, 255, 255, 0.3*255)\",\"U1\":\"0\"},{\"MAT\":\"<Cartridge>\",\"W\":\"150/3\",\"Type\":0,\"H\":\"300/3\",\"A\":\"<CartridgeCount> >= 9\",\"Name\":\"Cartridge 9\",\"X\":\"SW-W*1.5\",\"Y\":\"SH-H*(1+<CartridgeMargin>*8)+30\",\"BC\":\"Color(255, 255, 255, 0.2*255)\",\"U1\":\"0\",\"ROT\":\"270\",\"U0\":\"1\"},{\"MAT\":\"<Cartridge>\",\"W\":\"150/3\",\"Type\":0,\"H\":\"300/3\",\"U0\":\"1\",\"A\":\"<CartridgeCount> >= 10\",\"X\":\"SW-W*1.5\",\"Name\":\"Cartridge 10\",\"ROT\":\"270\",\"Y\":\"SH-H*(1+<CartridgeMargin>*9)+30\",\"BC\":\"Color(255, 255, 255, 0.1*255)\",\"U1\":\"0\"}]",
	hud_secondammo_render = "[{\"TB\":\"5\",\"TC\":\"Color(255, 255, 255, 255)\",\"A\":\"not SingleAltAmmo\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text Max Shadow\",\"TS\":\"70\",\"T\":\"\\\"/\\\" .. MaxAltAmmo\",\"X\":\"SW-125 - 100 - 20 + <ShakeX>\",\"TO\":\"5\",\"BC\":\"Color(255, 255, 255, 0)\",\"Y\":\"SH + <ShakeY> - 80\",\"TF\":\"<Font>\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\"},{\"TC\":\"Color(100, 100, 100, 255)\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text Max\",\"TS\":\"70\",\"T\":\"\\\"/\\\" .. MaxAltAmmo\",\"X\":\"SW-125 - 100 - 20 + <ShakeX>\",\"A\":\"not SingleAltAmmo\",\"BC\":\"Color(255, 255, 255, 0)\",\"Y\":\"SH + <ShakeY> - 80\",\"TF\":\"<Font>\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\"},{\"TB\":\"5\",\"W\":\"1\",\"TF\":\"<Font>\",\"TC\":\"Color(255, 255, 255, 255)\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text Shadow\",\"TS\":\"100\",\"T\":\"SingleAltAmmo and TotalAltAmmo or AltAmmo\",\"X\":\"SW-125 - (not SingleAltAmmo and 90 or 0)  - 40 + <ShakeX>\",\"TO\":\"5\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"Y\":\"SH + <ShakeY> - 80\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\"},{\"TC\":\"Color(100, 100, 100, 255)\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text\",\"TS\":\"100\",\"T\":\"SingleAltAmmo and TotalAltAmmo or AltAmmo\",\"X\":\"SW-125 - (not SingleAltAmmo and 90 or 0) - 40 + <ShakeX>\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"Y\":\"SH + <ShakeY> - 80\",\"BC\":\"Color(255, 255, 255, 0)\",\"TF\":\"<Font>\"},{\"TB\":\"5\",\"TC\":\"Color(255, 255, 255, 255)\",\"T\":\"TotalAltAmmo\",\"TF\":\"<Font>\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text Total Shadow\",\"TS\":\"50\",\"A\":\"not SingleAltAmmo\",\"X\":\"SW-125 + 20 + <ShakeX>\",\"TO\":\"5\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Y\":\"SH + <ShakeY> - 80\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEX\":\"TEXT_ALIGN_RIGHT\"},{\"TC\":\"Color(100, 100, 100, 255)\",\"TCEX\":\"TEXT_ALIGN_RIGHT\",\"W\":\"1\",\"Type\":0,\"H\":\"1\",\"Name\":\"Text Total\",\"TS\":\"50\",\"T\":\"TotalAltAmmo\",\"X\":\"SW-125 + 20 + <ShakeX>\",\"BC\":\"Color(255, 255, 255, 0)\",\"TCEY\":\"TEXT_ALIGN_BOTTOM\",\"Y\":\"SH + <ShakeY> - 80\",\"TF\":\"<Font>\",\"A\":\"not SingleAltAmmo\"}]",
	hud_crosshair_render  = "[{\"MAT\":\"\\\"golu/hud/CircleDot\\\"\",\"W\":\"200\",\"Type\":0,\"H\":\"200\",\"Name\":\"Circle 2\",\"X\":\"SW/2-W/2 + <ShakeX>\",\"BC\":\"Color(255, 0, 0, (<CrosshairSize>-1) * 127)\",\"Y\":\"SH/2-H/2 + <ShakeY>\",\"ROT\":\"T * <Alpha>\",\"A\":\"<CrosshairVisible>\"},{\"MAT\":\"\\\"golu/hud/Crosshair3\\\"\",\"W\":\"30 * <CrosshairSize>\",\"Type\":0,\"H\":\"25 * <CrosshairSize>\",\"Name\":\"Crosshair\",\"X\":\"SW/2-W/2 + <ShakeX>\",\"BC\":\"Color(255, 0, 0, 255)\",\"Y\":\"SH/2-H/2 + <ShakeY>\",\"ROT\":\"T * 50\",\"A\":\"<CrosshairVisible>\"},{\"MAT\":\"\\\"golu/hud/Crosshair3\\\"\",\"W\":\"30 * <CrosshairSize>\",\"Type\":0,\"H\":\"25 * <CrosshairSize>\",\"Name\":\"Crosshair\",\"X\":\"SW/2-W/2 + <ShakeX>\",\"BC\":\"Color(255, 0, 0, 255)\",\"Y\":\"SH/2-H/2 + <ShakeY>\",\"ROT\":\"T * -50\",\"A\":\"<CrosshairVisible>\"},{\"MAT\":\"\\\"golu/hud/CircleFat\\\"\",\"W\":\"15 * <CrosshairSize>\",\"Type\":0,\"H\":\"15 * <CrosshairSize>\",\"Name\":\"Circle\",\"X\":\"SW/2-W/2 + <ShakeX>\",\"Y\":\"SH/2-H/2 + <ShakeY>\",\"BC\":\"Color(255, 0, 0, 255)\",\"A\":\"(Hit.Entity:IsPlayer() or Hit.Entity:IsNPC() or Hit.Entity:IsNextBot()) and <CrosshairVisible>\"}]"
})

local __Components = {
	--[[ Тип          ]] ["Type"] = {0},
	--[[ Позиция X    ]] ["X"   ] = {"0"},
	--[[ Позиция Y    ]] ["Y"   ] = {"0"},
	--[[ Ширина       ]] ["W"   ] = {"300"},
	--[[ Высота       ]] ["H"   ] = {"300"},
	--[[ Рендерить?   ]] ["A"   ] = {"true"},
	--[[              ]] ["RAD" ] = {"6"},
	--[[              ]] ["BC"  ] = {"Color(255, 255, 255, 255)"},
	--[[              ]] ["TC"  ] = {"Color(0, 0, 0, 255)"},
	--[[              ]] ["TS"  ] = {"12"},
	--[[              ]] ["TF"  ] = {"\"Arial\""},
	--[[              ]] ["TB"  ] = {"0"},
	--[[              ]] ["TCEX"] = {"TEXT_ALIGN_LEFT"},
	--[[              ]] ["TCEY"] = {"TEXT_ALIGN_TOP"},
	--[[              ]] ["TO"  ] = {"0"},
	--[[              ]] ["T"   ] = {"\"\"", "\"Error\""},
	--[[              ]] ["ROT" ] = {"0"},
	--[[              ]] ["CROX"] = {"CX"},
	--[[              ]] ["CROY"] = {"CY"},
	--[[              ]] ["MAT" ] = {"nil"},
	--[[              ]] ["MOD" ] = {"\"models/Gibs/HGIBS.mdl\"", "\"models/error.mdl\""},
	--[[              ]] ["D"   ] = {"50"},
	--[[              ]] ["FOV" ] = {"90"},
	--[[              ]] ["MPX" ] = {"0"},
	--[[              ]] ["MPY" ] = {"0"},
	--[[              ]] ["MPZ" ] = {"0"},
	--[[              ]] ["MSX" ] = {"1"},
	--[[              ]] ["MSY" ] = {"1"},
	--[[              ]] ["MSZ" ] = {"1"},
	--[[              ]] ["MRX" ] = {"CameraRotation.p", "0"},
	--[[              ]] ["MRY" ] = {"CameraRotation.y + 180", "0"},
	--[[              ]] ["MRZ" ] = {"CameraRotation.r", "0"},
	--[[              ]] ["MCEX"] = {"0"},
	--[[              ]] ["MCEY"] = {"0"},
	--[[              ]] ["MCEZ"] = {"0"},
	--[[              ]] ["MMAT"] = {"nil"},
	--[[              ]] ["MC"  ] = {"Color(255, 255, 255, 255)"},
	--[[              ]] ["L"   ] = {"Vector(0, 0, 0)"},
	--[[              ]] ["LA"  ] = {"Vector(0, 0, 0)"},
	--[[              ]] ["LD"  ] = {"CameraRotation:Forward()"},
	--[[ Развёртка U0 ]] ["U0"  ] = {"0"},
	--[[ Развёртка V0 ]] ["V0"  ] = {"0"},
	--[[ Развёртка U1 ]] ["U1"  ] = {"1"},
	--[[ Развёртка V1 ]] ["V1"  ] = {"1"}
}

local __G = {}
local ApplyGlobalReplacements = function(Code)
	return GOLU.String.Replacements(Code, __G)
end

GOLU.Addons.HUD.LuaTextEntry = function(Multiline)
	if Multiline == nil then Multiline = false end

	local P = vgui.Create("DPanel")
	P.Paint = nil

	local TE = vgui.Create("DTextEntry", P)
	TE:SetUpdateOnType(true)
	
	if Multiline then
		TE:SetMultiline(true)
		TE:SetEnterAllowed(true)
		TE:SetVerticalScrollbarEnabled(true)
	end
	
	local BW = 20 local BH = 23
	local B = vgui.Create("DButton", P)
	B:SetSize(BW, BH)
	B:SetText("F")
	B:SetTooltip("Показывает, как будет выглядить полный код с заменами")
	B:SetZPos(TE:GetZPos() + 1)
	
	P.PerformLayout = function(Self, W, H)
		TE:SetSize(W, H)
		B:SetPos(W - BW - (Multiline and 24 or 0), H - BH)
	end
	
	B.DoClick = function()
		local Frame = vgui.Create("DFrame")
		Frame:SetSize(500, 500)
		Frame:SetTitle("Полный код")
		Frame:SetSizable(true)
		Frame:Center()
		Frame:MakePopup()
		
		local Text = ApplyGlobalReplacements(TE:GetText())
		
		local TE__ = vgui.Create("DTextEntry", Frame)
		TE__:Dock(FILL)
		TE__:SetMultiline(true)
		TE__:SetText(Text)
		TE__:SetVerticalScrollbarEnabled(true)
		TE__:SetTooltip("Просмотр полного кода с учётом замен, можно только копировать!")
		
		TE__.OnTextChanged = function(Self) if Self:GetText() ~= Text then Self:SetText(Text) end end
		TE__.AllowInput = function(Self, char) return false end
	end
	
	P.TextEntry = TE
	P.Button = B
	
	return P
end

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
	
	local Process = function(Array)
		local Error = ""
	
		for K, V in pairs(Array) do
			V["Ignore"] = V["Ignore"] or {}
			
			if type(V["Name"]) ~= "string" then V["Name"] = "ERROR" end
			
			local Name = "\"" .. V["Name"] .. "\": "
			
			local F
			
			local Formula = function(Data, DataValue)
				local ErrorValue = DataValue[2] or DataValue[1]
				local Value = V[Data] or DataValue[1]
				F = GOLU.Other.StringFormula(Name .. Data, ApplyGlobalReplacements(Value), ErrorValue, AcceptValues)
				if(not F[1])then Error = F[3] end
				V["Ignore"][Data] = F[2]
			end
			
			for K__, V__ in pairs(__Components) do
				if K__ ~= "Type" then
					Formula(K__, V__)
				end
			end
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
	
	for K, V in pairs(GOLU.Addons.HUD.GlobalReplacements) do __G[V.Name] = V.Value end
	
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
			["Шестерёнки"] = Config_Gears,
			["Череп"     ] = Config_Skull
		}))
		
		local GlobalCode = GOLU.Addons.HUD.LuaTextEntry(true)
		GlobalCode:SetTall(100)
		GlobalCode.TextEntry:SetText("--[[Тут будет скрипт глобальный lua...]]")
		
		Panel:AddItem(GlobalCode)
		
		local ElementCode = GOLU.Addons.HUD.LuaTextEntry(true)
		ElementCode:SetTall(100)
		ElementCode.TextEntry:SetText("return function(Element) end")
		
		Panel:AddItem(ElementCode)
		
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
					Element["Value"] = "(--[[ Простой текст который будет заменяться, без разницы какой, хоть код Lua, хоть просто текст я же сказал!!!!, будет писаться так <" .. Element["Name"] .. ">, тут тоже можно использовать глобальные замены, но рекурсия 10 ]])"
				end
				
				Upd()
				
				local EditorFrame = vgui.Create("DFrame")
				EditorFrames[ConVar][i] = EditorFrame
				EditorFrame:SetSizable(true)
				EditorFrame:SetSize(1000, 500)
				EditorFrame:Center()
				EditorFrame:SetTitle("Редактирование: \"" .. Element.Name .. "\"")
				EditorFrame:MakePopup()
				
				local Value__ = GOLU.Addons.HUD.LuaTextEntry()
				Value__:Dock(FILL)
				Value__.TextEntry:SetMultiline(true)
				Value__.TextEntry:SetEnterAllowed(true)
				Value__.TextEntry:SetVerticalScrollbarEnabled(true)
				Value__.TextEntry:SetText(Element["Value"])
				Value__:SetTooltip("Назначение замены")
				
				Value__.TextEntry.OnValueChange = function(Self, New)
					Element["Value"] = New

					Upd()
				end
				
				EditorFrame:Add(Value__)
				
				EditorFrame.OnClose = function() EditorFrames[ConVar][i] = nil end
			end, function() return next(EditorFrames[ConVar]) ~= nil end)
			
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
					local NewElement = {}
				
					for K, V in pairs(Element) do
						local Do = K == "Type"
						
						if not Do then
							if __Components[K] == nil then Do = true else
								if V ~= __Components[K][1] then Do = true end
							end
						end
						
						if Do then NewElement[K] = V end
					end
				
					Self.Elements[i] = NewElement
					
					Self:UpdateConVar()
				end
				
				local TryFind = function(N, D) if Element[N] == nil then Element[N] = D end end
				
				for K, V in pairs(__Components) do
					TryFind(K, V[1])
				end
				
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
					
					local Info = vgui.Create("DCollapsibleCategory", P)
					Info:SetLabel("Значения")
					Info:Dock(TOP)
					Info:DockMargin(0, 0, 0, 5)
					Info:SetExpanded(false)
					
					local InfoContent = vgui.Create("DPanel", Info)
					InfoContent:Dock(FILL)
					InfoContent.Paint = function(Self, W, H) end
					
					local InfoText = vgui.Create("DLabel", InfoContent)
					InfoText:Dock(TOP)
					InfoText:SetText(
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
					InfoText:SetFont("DermaDefault")
					InfoText:SizeToContents()
					
					InfoText = vgui.Create("DLabel", InfoContent)
					InfoText:Dock(TOP)
					InfoText:SetText(
[[
FOV - Текущий FOV
AutoSize - Авто-расчёт размера модели (~ math.max(RenderBounds.x, RenderBounds.y, RenderBounds.z) / math.tan(math.rad(FOV/2)))
CameraPosition - Позиция камеры, CameraRotation - Поворот камеры,
CameraRotationSlowSmooth - Медленный плавный поворот камеры, CameraRotationSmooth - Плавный поворот камеры, CameraRotationFastSmooth - Быстрый плавный поворот камеры
AmmoName - Название патронов, AltAmmoName - Название альтернативных патронов
AmmoType - Тип патронов, AltAmmoType - Тип альтернативных патронов (0: неизвестные, 1: дробь, 2: пистолет, 3: рокета, 4: винтовка, 5: магнум, 6: AR2)]]
)
					InfoText:SetFont("DermaDefault")
					InfoText:SizeToContents()
					
					Info:SetContents(InfoContent)
					
					local Errors = vgui.Create("DLabel", P)
					Errors:Dock(TOP)
					Errors:SetTextColor(Color(255, 0, 0))
					Errors:SetFont("DermaDefault")
					Errors.Think = function(Self) Self:SetText(__CurrentError[ConVar]) end
					
					local TE1 = function(Data, Tooltip)
						local T = GOLU.Addons.HUD.LuaTextEntry()
						T:Dock(TOP)
						T.TextEntry:SetText(Element[Data])
						T:SetTooltip(Tooltip)
						
						T.TextEntry.OnValueChange = function(Self, New)
							Element[Data] = New

							Upd()
						end
						
						P:Add(T)
					end
					
					local TE2 = function(Data1, Tooltip1, Data2, Tooltip2)
						local Container = vgui.Create("DPanel", P)
						Container:Dock(TOP)
						
						local T1 = GOLU.Addons.HUD.LuaTextEntry()
						T1:Dock(LEFT)
						T1:SetWide(GW / 2)
						T1.TextEntry:SetText(Element[Data1])
						T1:SetTooltip(Tooltip1)
						
						T1.TextEntry.OnValueChange = function(Self, New)
							Element[Data1] = New
							
							Upd()
						end
						
						Container:Add(T1)
						
						local T2 = GOLU.Addons.HUD.LuaTextEntry()
						T2:Dock(FILL)
						T2.TextEntry:SetText(Element[Data2])
						T2:SetTooltip(Tooltip2)
						
						T2.TextEntry.OnValueChange = function(Self, New)
							Element[Data2] = New

							Upd()
						end
						
						Container:Add(T2)
						
						Container.PerformLayout = function(Self, W, H)
							T1:SetWide(math.floor(W / 2))
						end
					end
					
					local TE3 = function(Data1, Tooltip1, Data2, Tooltip2, Data3, Tooltip3)
						local Container = vgui.Create("DPanel", P)
						Container:Dock(TOP)
						
						local T1 = GOLU.Addons.HUD.LuaTextEntry()
						T1:Dock(LEFT)
						T1:SetWide(GW / 3)
						T1.TextEntry:SetText(Element[Data1])
						T1:SetTooltip(Tooltip1)
						
						T1.TextEntry.OnValueChange = function(Self, New)
							Element[Data1] = New
							
							Upd()
						end
						
						Container:Add(T1)
						
						local T2 = GOLU.Addons.HUD.LuaTextEntry()
						T2:Dock(LEFT)
						T2:SetWide(GW / 3)
						T2.TextEntry:SetText(Element[Data2])
						T2:SetTooltip(Tooltip2)
						
						T2.TextEntry.OnValueChange = function(Self, New)
							Element[Data2] = New

							Upd()
						end
						
						Container:Add(T2)
						
						local T3 = GOLU.Addons.HUD.LuaTextEntry()
						T3:Dock(FILL)
						T3.TextEntry:SetText(Element[Data3])
						T3:SetTooltip(Tooltip3)
						
						T3.TextEntry.OnValueChange = function(Self, New)
							Element[Data3] = New

							Upd()
						end
						
						Container:Add(T3)
						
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
						TE2("U0"  , "Развёртка по U0", "V0", "Развёртка по V0")
						TE2("U1"  , "Развёртка по U1", "V1", "Развёртка по V1")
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
			end, function() return next(EditorFrames[ConVar]) ~= nil end)
			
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
			["1: Всегда"                             ] = "0",
			["2: Никогда"                            ] = "1",
			["3: Есть патроны в руках (+ 5,6)"               ] = "2",
			["4: Есть альтернативные патроны в руках (+ 4,5,6)"] = "3",
			["5: Здоровье > 0 (+ 6)"                       ] = "4",
			["6: Не в транспорте"                    ] = "5"
		}
		
		local RenderPack = function(Name, ConVar)
			local Category = vgui.Create("DCollapsibleCategory")
			Category:SetLabel("Рендер \"" .. Name .. "\"")
			Category:SetExpanded(false)
			Category:Dock(TOP)
			Category:DockMargin(0, 0, 0, 5)
			
			local CategoryContent = vgui.Create("DListLayout", Category)
			CategoryContent:Dock(FILL)
		
			CategoryContent:Add(GOLU.UI.Enum("Как рендерить \"" .. Name .. "\"", Enum1, "hud_" .. ConVar))
		
			CategoryContent:Add(GOLU.UI.Enum("Условие \"" .. Name .. "\"", Enum2, "hud_" .. ConVar .. "_show"))
			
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
			
			CategoryContent:Add(SL)

			CategoryContent:Add(Hierarchy("Рендер \"" .. Name .. "\"", "hud_" .. ConVar .. "_render"))
			
			Category:SetContents(CategoryContent)
			
			Panel:AddItem(Category)
		end
		
		RenderPack("Здоровье"              , "health"    )
		RenderPack("Броня"                 , "armor"     )
		RenderPack("Патроны"               , "ammo"      )
		RenderPack("Альтернативные патроны", "secondammo")
		RenderPack("Прицел"                , "crosshair" )
	end)
end)