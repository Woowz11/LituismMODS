if not CLIENT then return end

GOLU.Addons.HUD = GOLU.Addons.HUD or {}
GOLU.Addons.HUD.GlobalReplacements = GOLU.Addons.HUD.GlobalReplacements or {}
GOLU.Addons.HUD.GlobalCode         = GOLU.Addons.HUD.GlobalCode         or nil
GOLU.Addons.HUD.ElementCode        = GOLU.Addons.HUD.ElementCode        or nil
GOLU.Addons.HUD.Health             = GOLU.Addons.HUD.Health             or {}
GOLU.Addons.HUD.Armor              = GOLU.Addons.HUD.Armor              or {}
GOLU.Addons.HUD.Ammo               = GOLU.Addons.HUD.Ammo               or {}
GOLU.Addons.HUD.SecondAmmo         = GOLU.Addons.HUD.SecondAmmo         or {}
GOLU.Addons.HUD.Crosshair          = GOLU.Addons.HUD.Crosshair          or {}
GOLU.Addons.HUD.Other              = GOLU.Addons.HUD.Other              or {}
GOLU.Addons.HUD.Started = false

local __Cached = {
	Font     = {},
	Material = {},
	Model    = {}
}
GOLU.Addons.HUD.ProcessSingleUI = function(K, Element, D)
	local ElementCode = GOLU.Addons.HUD.ElementCode
	
	if(not ElementCode[1] or ElementCode[2] == nil)then return end

	local ED = ElementCode[2](__Data)
	
	if ED == nil then return end
	
	if type(ED) ~= "table"then ElementCode[3] = "Возвращается не таблица!" return end
	
	local Type = Element["Type"] or 0
	Element["Ignore"] = Element["Ignore"] or {}
	
	local Name = Element["Name"]
	
	D.T = CurTime()
	
	D.X = 0
	D.Y = 0
	D.W = 300
	D.H = 300
	D.TS = 12
	D.CX = 0
	D.CY = 0
	D.M = nil
	D.RenderBounds = nil
	D.FOV = 0
	D.AutoSize = 0
	
	local RunFunc = function(N)
		local F = Element["Ignore"][N]
		if F == nil then Logger.Error("Функция [" .. N .. "] пустая в GOLU.Addons.HUD.ProcessSingleUI!") end
		return F(D)
	end
	
	D.A = RunFunc("A")
	
	D.TS = RunFunc("TS")
	
	D.W = RunFunc("W")
	D.H = RunFunc("H")

	D.X = RunFunc("X")
	D.Y = RunFunc("Y")
	
	D.CX = D.X + D.W * 0.5
	D.CY = D.Y + D.H * 0.5
	
	D = GOLU.Other.Merge(D, ED)
	
	local CreateFont = function(Font, Size, Blur)
		Size = math.Clamp((math.floor(Size * 10) / 10), 0, 250)
		Blur = math.Clamp((math.floor(Blur * 10) / 10), 0, 80)
		local ID = "GOLU_HUD_" .. Font .. "_" .. Size .. "_" .. Blur
		local R = __Cached.Font[ID]
		if R ~= nil then return R end
		
		R = {}
		
		surface.CreateFont(ID, {
			font = Font,
			size = Size,
			weight = 500,
			antialias = true,
			blursize = Blur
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
						draw.RoundedBox(RunFunc("RAD"), D.X, D.Y, D.W, D.H, BackgroundColor)
					else
						surface.SetMaterial(CreateMaterial(Material))
						surface.SetDrawColor(BackgroundColor)
						surface.DrawTexturedRectUV(D.X, D.Y, D.W, D.H, RunFunc("U0"), RunFunc("V0"), RunFunc("U1"), RunFunc("V1"))
					end
				end
				local Text = RunFunc("T")
				if Text ~= "" then
					local TextColor = RunFunc("TC")
					if TextColor.a > 0 then
						local Outline = RunFunc("TO")
						local DrawText = function(X__, Y__)
							draw.SimpleText(Text, CreateFont(RunFunc("TF"), D.TS, RunFunc("TB"))["Name"], D.X + X__, D.Y + Y__, TextColor, RunFunc("TCEX"), RunFunc("TCEY"))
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
				D.FOV = RunFunc("FOV")
				cam.Start3D(D.CameraPosition, nil, D.FOV, D.X, D.Y, D.W, D.H, 1, 1000)
					D.M = (IsValid(Model) and Model.GetModel) and CreateModel(Model:GetModel()) or (type(Model) == "string" and CreateModel(Model) or nil)
					
					local ModelColor = RunFunc("MC")
					if IsValid(D.M) and ModelColor.a > 0 then
						local RB_Min, RB_Max = D.M:GetRenderBounds()
						D.RenderBounds = RB_Max - RB_Min
						D.AutoSize = math.max(D.RenderBounds.x, D.RenderBounds.y, D.RenderBounds.z) / math.tan(math.rad(D.FOV/2))
						
						local Material = RunFunc("MMAT")
						if Material ~= nil then
							D.M:SetMaterial(Material)
						else
							D.M:SetMaterial("")
						end
						
						local Offset = D.CameraRotation:Forward() * RunFunc("MPZ") +
						               D.CameraRotation:Right  () * RunFunc("MPX") +
									   D.CameraRotation:Up     () * RunFunc("MPY")
						
						D.M:SetPos(D.CameraPosition + D.CameraRotation:Forward() * RunFunc("D") + Offset)
						
						local ModelRotation = Angle(0, 0, 0)

						ModelRotation:RotateAroundAxis(Vector(0, 0, 1)         ,  RunFunc("MRY"))
						ModelRotation:RotateAroundAxis(D.CameraRotation:Right()  , -RunFunc("MRX"))
						ModelRotation:RotateAroundAxis(D.CameraRotation:Forward(),  RunFunc("MRZ"))
						
						local ModelCenter = Vector(RunFunc("MCEZ"), RunFunc("MCEX"), RunFunc("MCEY"))
						
						local MA = Matrix()
						MA:Translate(ModelCenter)
						MA:Rotate(ModelRotation)
						MA:Scale(Vector(RunFunc("MSZ"), RunFunc("MSX"), RunFunc("MSY")))
						MA:Translate(-ModelCenter)
						D.M:EnableMatrix("RenderMultiply", MA)
						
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
						
							D.M:DrawModel()
							
							render.SetColorModulation(1, 1, 1)
							render.SetBlend(1)
							
							if CustomLight then
								render.SuppressEngineLighting(false)
							end
							
						D.M:DisableMatrix("RenderMultiply")
					end
				cam.End3D()
			end
		end,
		[2] = function()
		
		end,
		[3] = function()
		
		end
	}
	
	if D.A then Switch[Type]() end
end

GOLU.Addons.HUD.ProcessUI = function(Array, D)
	local DC = DisableClipping(true)
	for K, V in pairs(Array) do
		GOLU.Addons.HUD.ProcessSingleUI(K, V, D)
	end
	DisableClipping(DC)
end

local __DefaultGlobalCode = [[local P = LocalPlayer()
if not IsValid(P) then return end

local Health = math.max(P:Health(), 0)
local Armor = P:Armor()

__Data.LClickTimer = __Data.LClickTimer_Pressed and 0 or __Data.LClickTimer + 1
__Data.RClickTimer = __Data.RClickTimer_Pressed and 0 or __Data.RClickTimer + 1

local Ammo         = 0
local AltAmmo      = 0
local TotalAmmo    = 0
local TotalAltAmmo = 0
local MaxAmmo      = 0
local MaxAltAmmo   = 0

local SingleAmmo = false
local SingleAltAmmo = false

local AmmoName = ""
local AltAmmoName = ""

local AmmoType = 0
local AltAmmoType = 0

local Velocity = P:GetVelocity()

__Data.ShakeX = __Data.ShakeX or 0
__Data.ShakeY = __Data.ShakeY or 0

local LocalVelocity = P:WorldToLocal(P:GetPos() + Velocity) - P:WorldToLocal(P:GetPos())

__Data.ShakeX = __Data.ShakeX + ((LocalVelocity.y / 400) - __Data.ShakeX) * 0.1
__Data.ShakeY = __Data.ShakeY + ((LocalVelocity.x / 400) - __Data.ShakeY) * 0.1

local Length__ = math.sqrt(__Data.ShakeX^2 + __Data.ShakeY^2)
if Length__ > 1 then
   local Scale = 1 / Length__
   __Data.ShakeX = __Data.ShakeX * Scale
   __Data.ShakeY = __Data.ShakeY * Scale
end

local Weapon = P:GetActiveWeapon()

if IsValid(Weapon) then
   local DetectAmmoType = function(AName)
      if AName == "" then return 0 end

      AName = AName:lower()

      if(string.find(AName, "shot"))then return 1 end
      if(string.find(AName, "pistol") or string.find(AName, "9") or (string.find(AName, "smg") and not string.find(AName, "grenade")))then return 2 end
      if(string.find(AName, "rocket") or string.find(AName, "rpg"))then return 3 end
      if(string.find(AName, "rifle") or string.find(AName, "sniper") or string.find(AName, "12"))then return 4 end
      if(string.find(AName, "magnum") or string.find(AName, "357"))then return 5 end
      if(string.find(AName, "ar2") and not string.find(AName, "alt"))then return 6 end

      return 0
   end

   if Weapon.Clip1 then
      Ammo = Weapon:Clip1()
      MaxAmmo = Weapon:GetMaxClip1()
      TotalAmmo = P:GetAmmoCount(Weapon:GetPrimaryAmmoType())

      AmmoName = game.GetAmmoName(Weapon:GetPrimaryAmmoType()) or ""

      AmmoType = DetectAmmoType(AmmoName)
   end
   if Weapon.Clip2 then
      AltAmmo = Weapon:Clip2()
      MaxAltAmmo = Weapon:GetMaxClip2()
      TotalAltAmmo = P:GetAmmoCount(Weapon:GetSecondaryAmmoType())

      AltAmmoName = game.GetAmmoName(Weapon:GetSecondaryAmmoType()) or ""

      AltAmmoType = DetectAmmoType(AltAmmoName)
   end

   local Class = Weapon:GetClass()
   SingleAmmo    = Class == "weapon_rpg" or Class == "weapon_frag" or Class == "weapon_slam"
   SingleAltAmmo = Class == "weapon_ar2" or Class == "weapon_smg1"
end

local SW, SH = ScrW(), ScrH()

local Hit = P:GetEyeTrace(MASK_SHOT)
if Hit.Entity == nil then Hit.Entity = game.GetWorld() end

local CameraPosition = MainEyePos()
local CameraRotation = MainEyeAngles()

if __Data.OldCameraRotation1 == nil then __Data.OldCameraRotation1 = CameraRotation
else __Data.OldCameraRotation1 = LerpAngle(0.01, __Data.OldCameraRotation1, CameraRotation) end

if __Data.OldCameraRotation2 == nil then __Data.OldCameraRotation2 = CameraRotation
else __Data.OldCameraRotation2 = LerpAngle(0.085, __Data.OldCameraRotation2, CameraRotation) end

if __Data.OldCameraRotation3 == nil then __Data.OldCameraRotation3 = CameraRotation
else __Data.OldCameraRotation3 = LerpAngle(0.25, __Data.OldCameraRotation3, CameraRotation) end

local MainGlobalCodeResult = {
   -- Игрок
   P = P,
   -- Ширина экрана
   SW = SW,
   -- Высота экрана
   SH = SH,
   
   -- Результат Trace из глаз игрока
   Hit = Hit,
   
   -- Здоровье (без отрицательных чисел)
   Health = Health,
   -- Броня
   Armor  = Armor,
   
   -- Сколько сейчас патронов
   Ammo = Ammo,
   -- Сколько сейчас альт. патронов
   AltAmmo = AltAmmo,
   
   -- Сколько всего патронов
   TotalAmmo = TotalAmmo,
   -- Сколько всего альт. патронов
   TotalAltAmmo = TotalAltAmmo,
   
   -- Максимум патронов
   MaxAmmo = MaxAmmo,
   -- Максимум альт. патронов
   MaxAltAmmo = MaxAltAmmo,
   
   -- Используются одиночные патроны?
   SingleAmmo = SingleAmmo,
   -- Используются одиночные альт. патроны?
   SingleAltAmmo = SingleAltAmmo,
   
   -- Оружие в руках
   Weapon = Weapon,
   
   -- Сколько кадров прошло с последнего клика левой кнопки мыши?
   LClickTimer = __Data.LClickTimer,
   -- Сколько кадров прошло с последнего клика правой кнопки мыши?
   RClickTimer = __Data.RClickTimer,

   -- Иллюзия тряски при движении по X
   ShakeX = __Data.ShakeX,
   -- Иллюзия тряски при движении по Y
   ShakeY = __Data.ShakeY,
   
   -- Позиция камеры
   CameraPosition = CameraPosition,
   -- Поворот камеры
   CameraRotation = CameraRotation,
   
   -- Плавный медленный поворот камеры
   CameraRotationSlowSmooth = __Data.OldCameraRotation1,
   -- Плавный поворот камеры
   CameraRotationSmooth = __Data.OldCameraRotation2,
   -- Плавный быстрый поворот камеры
   CameraRotationFastSmooth = __Data.OldCameraRotation3,
   
   -- Название патронов
   AmmoName = AmmoName,
   -- Название альт. патронов
   AltAmmoName = AltAmmoName,
   
   -- (0: неизвестные, 1: дробь, 2: пистолет, 3: рокета, 4: винтовка, 5: магнум, 6: AR2)
   -- Тип патронов
   AmmoType = AmmoType,
   -- Тип альт. патронов
   AltAmmoType = AltAmmoType
}]]
local __DefaultElementCode = [[local MainElementCodeResult = {}]]

local Config_Default = {
    hud_global_replacements = "[{”Name”:”MainGlobalCode”,”Value”:””},{”Name”:”MainElementCode”,”Value”:””}]",
	
	hud_global_code = "[”<MainGlobalCode>⧵n⧵nreturn MainGlobalCodeResult”]",
	hud_element_code = "[”<MainElementCode>⧵n⧵nreturn MainElementCodeResult”]",
	
	hud_health     = 2,
	hud_armor      = 2,
	hud_ammo       = 2,
	hud_secondammo = 2,
	hud_crosshair  = 2,
	hud_other      = 2,
	
	hud_health_order     = 0,
	hud_armor_order      = 0,
	hud_ammo_order       = 0,
	hud_secondammo_order = 0,
	hud_crosshair_order  = 0,
	hud_other_order      = 0,
	
	hud_health_show     = 4,
	hud_armor_show      = 4,
	hud_ammo_show       = 2,
	hud_secondammo_show = 3,
	hud_crosshair_show  = 2,
	hud_other_show      = 0,
	
	hud_health_render     = "[{”TB”:”2”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text Shadow”,”TS”:”60”,”T”:”⧵”♥: ⧵” .. D.Health”,”TO”:”1”,”Y”:”D.SH”,”BC”:”Color(255, 255, 255, 0)”},{”TC”:”Color(255, 255, 255, 255)”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text”,”TS”:”60”,”T”:”⧵”♥: ⧵” .. D.Health”,”Y”:”D.SH”,”BC”:”Color(255, 255, 255, 0)”}]",
	hud_armor_render      = "[{”TB”:”2”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text Shadow”,”TS”:”60”,”T”:”⧵”⛨: ⧵” .. D.Armor”,”X”:”200”,”TO”:”1”,”Y”:”D.SH”,”BC”:”Color(255, 255, 255, 0)”},{”TC”:”Color(255, 255, 255, 255)”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text”,”TS”:”60”,”T”:”⧵”⛨: ⧵” .. D.Armor”,”X”:”200”,”Y”:”D.SH”,”BC”:”Color(255, 255, 255, 0)”}]",
	hud_ammo_render       = "[{”TB”:”2”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text Shadow”,”TS”:”60”,”T”:”(D.SingleAmmo and D.TotalAmmo or (D.Ammo .. ⧵”/⧵” .. D.MaxAmmo)) .. ⧵” :✪⧵” .. ((D.SingleAmmo or D.TotalAmmo <= 0) and ⧵”⧵” or ⧵” [+⧵” .. D.TotalAmmo .. ⧵”]⧵”)”,”X”:”D.SW”,”TO”:”1”,”Y”:”D.SH”,”BC”:”Color(255, 255, 255, 0)”,”TCEX”:”TEXT_ALIGN_RIGHT”},{”TC”:”Color(255, 255, 255, 255)”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text”,”TS”:”60”,”T”:”(D.SingleAmmo and D.TotalAmmo or (D.Ammo .. ⧵”/⧵” .. D.MaxAmmo)) .. ⧵” :✪⧵” .. ((D.SingleAmmo or D.TotalAmmo <= 0) and ⧵”⧵” or ⧵” [+⧵” .. D.TotalAmmo .. ⧵”]⧵”)”,”X”:”D.SW”,”Y”:”D.SH”,”BC”:”Color(255, 255, 255, 0)”,”TCEX”:”TEXT_ALIGN_RIGHT”}]",
	hud_secondammo_render = "[{”TB”:”2”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text Shadow”,”TS”:”60”,”T”:”(D.SingleAltAmmo and D.TotalAltAmmo or (D.AltAmmo .. ⧵”/⧵” .. D.MaxAltAmmo)) .. ⧵” :★⧵” .. ((D.SingleAltAmmo or D.TotalAltAmmo <= 0) and ⧵”⧵” or ⧵” [+⧵” .. D.TotalAltAmmo .. ⧵”]⧵”)”,”X”:”D.SW”,”TO”:”1”,”Y”:”D.SH-60”,”BC”:”Color(255, 255, 255, 0)”,”TCEX”:”TEXT_ALIGN_RIGHT”},{”TC”:”Color(255, 255, 255, 255)”,”Type”:0,”TCEX”:”TEXT_ALIGN_RIGHT”,”Name”:”Text”,”TS”:”60”,”T”:”(D.SingleAltAmmo and D.TotalAltAmmo or (D.AltAmmo .. ⧵”/⧵” .. D.MaxAltAmmo)) .. ⧵” :★⧵” .. ((D.SingleAltAmmo or D.TotalAltAmmo <= 0) and ⧵”⧵” or ⧵” [+⧵” .. D.TotalAltAmmo .. ⧵”]⧵”)”,”X”:”D.SW”,”Y”:”D.SH-60”,”BC”:”Color(255, 255, 255, 0)”,”TCEY”:”TEXT_ALIGN_BOTTOM”}]",
	hud_crosshair_render  = "[{”MAT”:”⧵”golu/hud/Crosshair2⧵””,”W”:”25”,”Type”:0,”H”:”25”,”Name”:”Crosshair”,”X”:”D.SW/2-D.W/2”,”BC”:”Color(255, 255, 255, math.Clamp(D.RClickTimer/100, 0, 1)*255)”,”Y”:”D.SH/2-D.H/2”,”ROT”:”D.T*10”,”A”:”not D.SingleAmmo”}]",
	hud_other_render      = "[]"
}
GOLU.Game.CreateClientConVars(Config_Default)
GOLU.Addons.HUD.Started = true

local Config_Vanilla = GOLU.Other.Merge(Config_Default, {
	hud_global_replacements = "[]",
	
	hud_global_code = "[]",
	hud_element_code = "[]",
	
	hud_health     = 0,
	hud_armor      = 0,
	hud_ammo       = 0,
	hud_secondammo = 0,
	hud_crosshair  = 0,
	hud_other      = 0,
	
	hud_health_render     = "[]",
	hud_armor_render      = "[]",
	hud_ammo_render       = "[]",
	hud_secondammo_render = "[]",
	hud_crosshair_render  = "[]"
})

local Config_Gears = GOLU.Other.Merge(Config_Default, {
	hud_global_replacements = "[{”Name”:”MainGlobalCode”,”Value”:””},{”Name”:”MainElementCode”,”Value”:””},{”Name”:”Font”,”Value”:”⧵”Georgia⧵””},{”Name”:”Gear”,”Value”:”⧵”golu/hud/Gear⧵””},{”Name”:”AmmoColor”,”Value”:”D.SingleAmmo and Color(255, 255, 255, 255) or Color(math.min(255, 510*(1 - D.Ammo/D.MaxAmmo)), math.min(255, 510*D.Ammo/D.MaxAmmo), 0, 255)”},{”Name”:”AltAmmoColor”,”Value”:”D.SingleAltAmmo and Color(255, 255, 255, 255) or Color(math.min(255, 510*(1 - D.AltAmmo/D.MaxAltAmmo)), math.min(255, 510*D.AltAmmo/D.MaxAltAmmo), 0, 255)”},{”Name”:”Color”,”Value”:”Color(255, math.random()*D.Armor, math.random()*D.Armor, 255)”},{”Name”:”HealthColor”,”Value”:”D.Health <= 100 and Color(255, math.floor(D.Health * 255 / 100), math.floor(D.Health * 255 / 100), 255)     or Color(math.floor(255 - (D.Health - 100) * 255 / 100), 255, math.floor(255 - (D.Health - 100) * 255 / 100), 255)”},{”Name”:”Rotation”,”Value”:”D.T*math.max(100/D.P:Health(),0)*10”},{”Name”:”CrosshairSize”,”Value”:”(1 + (2 - 1) * math.exp(-D.LClickTimer / 5)) * 25”},{”Name”:”CrosshairColor”,”Value”:”IsValid(D.Hit.Entity) and D.Hit.Entity:IsNPC() and Color(255, 0, 0, 255) or Color(128, 128, 128, 255)”},{”Name”:”ShakeX”,”Value”:”D.ShakeX*10”},{”Name”:”ShakeY”,”Value”:”D.ShakeY*10”}]",
	
	hud_health     = 2,
	hud_armor      = 2,
	hud_ammo       = 2,
	hud_secondammo = 2,
	hud_crosshair  = 2,

	hud_secondammo_order = -1,
	
	hud_health_show     = 0,
	hud_armor_show      = 4,
	hud_ammo_show       = 2,
	hud_secondammo_show = 3,
	hud_crosshair_show  = 2,
	
	hud_health_render     = "[{”MAT”:”⧵”golu/hud/GradientCircle⧵””,”CROX”:”D.CX”,”W”:”500”,”Type”:0,”H”:”500”,”Name”:”Shadow”,”X”:”-150”,”Y”:”D.SH-D.H+150”,”BC”:”Color(0, 0, 0, 255)”,”CROY”:”D.CY”},{”MAT”:”⧵”golu/hud/GradientCircle⧵””,”W”:”400”,”Type”:0,”H”:”400”,”Name”:”Shadow”,”X”:”-100”,”Y”:”D.SH-D.H+100”,”BC”:”Color(0, 0, 0, 255)”},{”MAT”:”<Gear>”,”W”:”400”,”Type”:0,”H”:”400”,”Name”:”BackgroundGear”,”X”:”-120”,”Y”:”D.SH-D.H+100”,”ROT”:”<Rotation>”,”BC”:”Color(0, 0, 0, 150)”},{”MAT”:”<Gear>”,”W”:”400”,”Type”:0,”H”:”400”,”Name”:”BackgroundGear”,”X”:”-100”,”Y”:”D.SH-D.H+100”,”ROT”:”<Rotation>”,”BC”:”<Color>”},{”TB”:”5”,”W”:”1”,”TC”:”<HealthColor>”,”Type”:0,”H”:”1”,”Name”:”TextHealth”,”TS”:”120”,”T”:”D.Health”,”X”:”150+<ShakeX>”,”TCEY”:”TEXT_ALIGN_CENTER”,”TF”:”<Font>”,”Y”:”D.SH-100+<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TCEX”:”TEXT_ALIGN_CENTER”},{”TC”:”<HealthColor>”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”TextHealth”,”TS”:”120”,”T”:”D.Health”,”X”:”150+<ShakeX>”,”TCEX”:”TEXT_ALIGN_CENTER”,”TCEY”:”TEXT_ALIGN_CENTER”,”Y”:”D.SH-100+<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”}]",
	hud_armor_render      = "[{”MAT”:”⧵”golu/hud/GradientCircle⧵””,”W”:”400”,”Type”:0,”H”:”400”,”Name”:”Shadow”,”X”:”200”,”Y”:”D.SH-D.H+170”,”BC”:”Color(0, 0, 0, 255)”},{”MAT”:”<Gear>”,”X”:”255-10”,”Y”:”D.SH-D.H+140”,”ROT”:”<Rotation>*-1”,”Type”:0,”BC”:”Color(0, 0, 0, 150)”,”Name”:”BackgroundGear”},{”MAT”:”<Gear>”,”X”:”255”,”Type”:0,”BC”:”<Color>”,”Y”:”D.SH-D.H+140”,”ROT”:”<Rotation>*-1”,”Name”:”BackgroundGear”},{”TB”:”5 + math.random() * 5”,”TC”:”Color(255, 0, 0,  (D.Armor/100)*255)”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”TextArmor”,”TS”:”120”,”T”:”D.Armor”,”X”:”400+<ShakeX>”,”TCEY”:”TEXT_ALIGN_CENTER”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH-60+<ShakeY>”,”TF”:”<Font>”,”TCEX”:”TEXT_ALIGN_CENTER”},{”TB”:”5 + math.random() * 5”,”TC”:”Color(255, 250, 0,  (D.Armor/100)*255)”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”TextArmor”,”TS”:”120”,”T”:”D.Armor”,”X”:”400+<ShakeX>”,”TCEX”:”TEXT_ALIGN_CENTER”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH-60+<ShakeY>”,”TF”:”<Font>”,”TCEY”:”TEXT_ALIGN_CENTER”},{”TC”:”Color(255, 250, 0,  (D.Armor/100)*255)”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”TextArmor”,”TS”:”120”,”T”:”D.Armor”,”X”:”400+<ShakeX>”,”TCEY”:”TEXT_ALIGN_CENTER”,”TCEX”:”TEXT_ALIGN_CENTER”,”Y”:”D.SH-60+<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”}]",
	hud_ammo_render       = "[{”MAT”:”⧵”golu/hud/GradientCircle⧵””,”W”:”500”,”Type”:0,”H”:”500”,”Name”:”Shadow”,”X”:”D.SW-350”,”Y”:”D.SH-D.H+150”,”BC”:”Color(0, 0, 0, 255)”},{”MAT”:”<Gear>”,”W”:”400”,”Type”:0,”H”:”400”,”Name”:”BackgroundGear”,”X”:”D.SW-280”,”Y”:”D.SH-D.H+100”,”ROT”:”<Rotation>*-1”,”BC”:”Color(0, 0, 0, 150)”},{”MAT”:”<Gear>”,”W”:”400”,”Type”:0,”H”:”400”,”Name”:”BackgroundGear”,”X”:”D.SW-300”,”Y”:”D.SH-D.H+100”,”ROT”:”<Rotation>*-1”,”BC”:”<Color>”},{”TB”:”5”,”TC”:”Color(255, 255, 255, 255)”,”TCEY”:”TEXT_ALIGN_CENTER”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”TextTotalAmmo”,”TS”:”60”,”T”:”⧵”+⧵” .. D.TotalAmmo”,”X”:”D.SW-10+<ShakeX>”,”BC”:”Color(255, 255, 255, 0)”,”TCEX”:”TEXT_ALIGN_RIGHT”,”Y”:”D.SH-50+<ShakeY>”,”TF”:”<Font>”,”A”:”D.TotalAmmo > 0 and not D.SingleAmmo”},{”TC”:”Color(255, 255, 255, 255)”,”TCEY”:”TEXT_ALIGN_CENTER”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”TextTotalAmmo”,”TS”:”60”,”T”:”⧵”+⧵” .. D.TotalAmmo”,”X”:”D.SW-10+<ShakeX>”,”BC”:”Color(255, 255, 255, 0)”,”TCEX”:”TEXT_ALIGN_RIGHT”,”Y”:”D.SH-50+<ShakeY>”,”TF”:”<Font>”,”A”:”D.TotalAmmo > 0 and not D.SingleAmmo”},{”TB”:”5”,”W”:”1”,”TC”:”<AmmoColor>”,”Type”:0,”H”:”1”,”Name”:”TextAmmo”,”TS”:”120”,”T”:”D.SingleAmmo and D.TotalAmmo or D.Ammo .. ⧵”/⧵” .. D.MaxAmmo”,”X”:”D.SW-100+<ShakeX>”,”TCEX”:”TEXT_ALIGN_RIGHT”,”TF”:”<Font>”,”Y”:”D.SH-120+<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TCEY”:”TEXT_ALIGN_CENTER”},{”TC”:”<AmmoColor>”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”TextAmmo”,”TS”:”120”,”T”:”D.SingleAmmo and D.TotalAmmo or D.Ammo .. ⧵”/⧵” .. D.MaxAmmo”,”X”:”D.SW-100+<ShakeX>”,”TCEY”:”TEXT_ALIGN_CENTER”,”TCEX”:”TEXT_ALIGN_RIGHT”,”Y”:”D.SH-120+<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”}]",
	hud_secondammo_render = "[{”MAT”:”⧵”golu/hud/GradientCircle⧵””,”W”:”400”,”Type”:0,”H”:”400”,”Name”:”Shadow”,”X”:”D.SW-620”,”Y”:”D.SH-D.H+170”,”BC”:”Color(0, 0, 0, 255)”},{”MAT”:”<Gear>”,”X”:”D.SW-555”,”Type”:0,”BC”:”Color(0, 0, 0, 150)”,”Y”:”D.SH-D.H+140”,”ROT”:”<Rotation>”,”Name”:”BackgroundGear”},{”MAT”:”<Gear>”,”X”:”D.SW-565”,”Y”:”D.SH-D.H+140”,”ROT”:”<Rotation>”,”Type”:0,”BC”:”<Color>”,”Name”:”BackgroundGear”},{”TB”:”5”,”W”:”1”,”A”:”D.TotalAltAmmo > 0 and not D.SingleAltAmmo”,”TC”:”Color(255, 250,255, 255)”,”Type”:0,”H”:”1”,”Name”:”TextTotalAltAmmo”,”TS”:”60”,”T”:”⧵”+⧵” .. D.TotalAltAmmo”,”X”:”D.SW-280+<ShakeX>”,”TF”:”<Font>”,”TCEX”:”TEXT_ALIGN_RIGHT”,”Y”:”D.SH-40+<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TCEY”:”TEXT_ALIGN_CENTER”},{”TC”:”Color(255, 250,255, 255)”,”TCEX”:”TEXT_ALIGN_RIGHT”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”TextTotalAltAmmo”,”TS”:”60”,”T”:”⧵”+⧵” .. D.TotalAltAmmo”,”X”:”D.SW-280+<ShakeX>”,”BC”:”Color(255, 255, 255, 0)”,”TCEY”:”TEXT_ALIGN_CENTER”,”Y”:”D.SH-40+<ShakeY>”,”TF”:”<Font>”,”A”:”D.TotalAltAmmo > 0 and not D.SingleAltAmmo”},{”TB”:”5”,”W”:”1”,”TC”:”<AltAmmoColor>”,”Type”:0,”H”:”1”,”Name”:”TextAltAmmo”,”TS”:”100”,”T”:”D.SingleAltAmmo and D.TotalAltAmmo or D.AltAmmo .. ⧵”/⧵” .. D.MaxAltAmmo”,”X”:”D.SW-385+<ShakeX>”,”TF”:”<Font>”,”TCEY”:”TEXT_ALIGN_CENTER”,”Y”:”D.SH-60+<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TCEX”:”TEXT_ALIGN_RIGHT”},{”TC”:”<AltAmmoColor>”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”TextAltAmmo”,”TS”:”100”,”T”:”D.SingleAltAmmo and D.TotalAltAmmo or D.AltAmmo .. ⧵”/⧵” .. D.MaxAltAmmo”,”X”:”D.SW-385+<ShakeX>”,”TCEX”:”TEXT_ALIGN_RIGHT”,”TCEY”:”TEXT_ALIGN_CENTER”,”Y”:”D.SH-60+<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”}]",
	hud_crosshair_render  = "[{”MAT”:”⧵”golu/hud/Crosshair⧵””,”W”:”<CrosshairSize>”,”Type”:0,”H”:”<CrosshairSize>”,”Name”:”Crosshair”,”X”:”(D.SW/2-D.W/2)+<ShakeX>”,”Y”:”(D.SH/2-D.H/2)+<ShakeY>”,”BC”:”<CrosshairColor>”,”A”:”not D.SingleAmmo and D.RClickTimer ~= 0”},{”MAT”:”⧵”golu/hud/CircleDot⧵””,”W”:”<CrosshairSize>+50”,”Type”:0,”H”:”<CrosshairSize>+50”,”Name”:”Circle”,”X”:”(D.SW/2-D.W/2)+<ShakeX>”,”BC”:”<CrosshairColor>”,”Y”:”(D.SH/2-D.H/2)+<ShakeY>”,”ROT”:”D.T*20”,”A”:”IsValid(D.Weapon) and (string.find(D.Weapon:GetClass(), ⧵”shotgun⧵”, 1, true) ~= nil or D.Weapon:GetPrimaryAmmoType() == game.GetAmmoID(⧵”Buckshot⧵”)) and D.RClickTimer ~= 0”}]"
})

local Config_Skull = GOLU.Other.Merge(Config_Default, {
	hud_global_replacements = "[{”Name”:”MainGlobalCode”,”Value”:””},{”Name”:”MainElementCode”,”Value”:””},{”Name”:”Model”,”Value”:”⧵”models/golu/skull_hud.mdl⧵””},{”Name”:”Size”,”Value”:”(D.Health <= 0 and 1 or (1 + ((0.5 + math.sin(D.T * (200/D.Health)) / 2)) * (4/D.Health)))”},{”Name”:”Rotation”,”Value”:”(D.Health <= 0 and math.tan(D.T/2) * 10 or (math.random() * (1-(100/math.min(D.Health, 100)))))”},{”Name”:”Alpha”,”Value”:”math.min(1-(D.Health/100) + 0.1, 1) * 255”},{”Name”:”Color”,”Value”:”Color(D.Health > 0 and 255 or 0, 0, 0, <Alpha>)”},{”Name”:”ArmorAlpha”,”Value”:”(D.Armor/100)*255”},{”Name”:”Font”,”Value”:”⧵”Sylfaen⧵””},{”Name”:”ShakeX”,”Value”:”(D.ShakeX*10)”},{”Name”:”ShakeY”,”Value”:”(D.ShakeY*10)”},{”Name”:”Cartridge”,”Value”:”((D.AmmoType == 1 and ⧵”golu/hud/CartridgeShotgun⧵”) or (D.AmmoType == 2 and ⧵”golu/hud/Cartridge⧵”) or (D.AmmoType == 3 and ⧵”golu/hud/Rocket⧵”) or (D.AmmoType == 4 and ⧵”golu/hud/CartridgeAR2⧵”) or (D.AmmoType == 5 and ⧵”golu/hud/CartridgeMagnum⧵”) or (D.AmmoType == 6 and ⧵”golu/hud/CartridgeRifle⧵”)  or ⧵”golu/hud/CartridgeUnknown⧵”)”},{”Name”:”CartridgeCount”,”Value”:”(D.SingleAmmo and D.TotalAmmo or D.Ammo)”},{”Name”:”CartridgeMargin”,”Value”:”((D.AmmoType == 1 and 0.3) or (D.AmmoType == 2 and 0.3) or (D.AmmoType == 3 and 0.3) or (D.AmmoType == 4 and 0.15) or (D.AmmoType == 5 and 0.2) or (D.AmmoType == 6 and 0.15)  or 0.3)”},{”Name”:”CrosshairSize”,”Value”:”(1 + (2 - 1) * math.exp(-D.LClickTimer / 5))”},{”Name”:”CrosshairVisible”,”Value”:”(D.RClickTimer > 20 and not D.SingleAmmo)”}]",
	
	hud_health     = 2,
	hud_armor      = 2,
	hud_ammo       = 2,
	hud_secondammo = 2,
	hud_crosshair  = 2,
	
	hud_health_show     = 0,
	hud_armor_show      = 4,
	hud_ammo_show       = 2,
	hud_secondammo_show = 3,
	hud_crosshair_show  = 2,
	
	hud_health_render     = "[{”MAT”:”⧵”golu/hud/GradientCircle⧵””,”W”:”500”,”Type”:0,”H”:”500”,”Name”:”Glore Corner”,”X”:”-D.W/2”,”Y”:”D.SH-D.H/2”,”ROT”:”T”,”BC”:”<Color>”},{”MAT”:”⧵”golu/hud/Glore⧵””,”W”:”2000”,”Type”:0,”H”:”2000”,”Name”:”Glore”,”X”:”-D.W/2+175”,”Y”:”D.SH-D.H/2-175”,”ROT”:”D.T * 100”,”BC”:”<Color>”},{”MAT”:”⧵”golu/hud/Glore⧵””,”W”:”2000”,”Type”:0,”H”:”2000”,”Name”:”Glore”,”X”:”-D.W/2+175”,”Y”:”D.SH-D.H/2-175”,”ROT”:”D.T * -200”,”BC”:”<Color>”},{”MAT”:”⧵”golu/hud/Glore⧵””,”W”:”2000”,”Type”:0,”H”:”2000”,”Name”:”Glore”,”X”:”-D.W/2+175”,”Y”:”D.SH-D.H/2-175”,”ROT”:”D.T * -50”,”BC”:”<Color>”},{”MAT”:”⧵”golu/hud/GradientCircle⧵””,”W”:”500 + ((<Size>) * 100)”,”Type”:0,”H”:”500 + ((<Size>) * 100)”,”Name”:”Glore Circle”,”X”:”-D.W/2+175”,”Y”:”D.SH-D.H/2-175”,”ROT”:”D.T * 50”,”BC”:”Color(255, 0, 0, 255)”},{”MAT”:”⧵”golu/hud/GradientCircle⧵””,”W”:”2000”,”Type”:0,”H”:”2000”,”Name”:”Glore Circle Big”,”X”:”-D.W/2+175”,”Y”:”D.SH-D.H/2-175”,”ROT”:”D.T * 50”,”BC”:”Color(255, 0, 0, math.max(<Alpha>-15, 0))”},{”MAT”:”⧵”golu/hud/Glore⧵””,”W”:”2000”,”Type”:0,”H”:”2000”,”Name”:”Shadow Glore”,”X”:”-D.W/2+175”,”Y”:”D.SH-D.H/2-175”,”ROT”:”D.T * (<Alpha>)”,”BC”:”Color(0, 0, 0, math.min(<Alpha>, 128))”},{”MAT”:”⧵”golu/hud/GradientCircle⧵””,”W”:”200 + ((<Size>) * 100)”,”Type”:0,”H”:”200 + ((<Size>) * 100)”,”Name”:”Shadow”,”X”:”-D.W/2+175”,”Y”:”D.SH-D.H/2-175”,”ROT”:”D.T * 50”,”BC”:”Color(0, 0, 0, 255)”},{”MAT”:”⧵”golu/hud/MoreStar⧵””,”W”:”200 + ((<Size>) * 200)”,”Type”:0,”H”:”200 + ((<Size>) * 200)”,”Name”:”Star”,”X”:”-D.W/2+175”,”Y”:”D.SH-D.H/2-175”,”ROT”:”D.T * (<Alpha>)”,”BC”:”Color(0, 0, 0, 50)”},{”MSY”:”<Size>”,”MOD”:”<Model>”,”MSZ”:”<Size>”,”D”:”35”,”L”:”Vector(0, 0, D.Armor > 0 and 1 or 0)”,”MRY”:”D.CameraRotationSmooth.y + 180 + 40 + (<Rotation>)”,”MSX”:”<Size>”,”LA”:”Vector(0, <ArmorAlpha>*10, <ArmorAlpha>*1000)”,”W”:”D.SW”,”Type”:1,”H”:”D.SH”,”Name”:”Skull”,”MPY”:”-16”,”MRZ”:”D.CameraRotationSmooth.r + (<Rotation>)”,”MRX”:”D.CameraRotation.p + (<Rotation>)”,”MPX”:”-28”},{”TB”:”5”,”TC”:”Color(255, 0, 0, 255)”,”A”:”D.Health > 0”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text Shadow”,”TS”:”100”,”T”:”D.Health”,”X”:”250+<Size>*100 + <ShakeX>”,”TO”:”5”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH-130 + <ShakeY>”,”TF”:”<Font>”,”TCEY”:”TEXT_ALIGN_BOTTOM”},{”TC”:”Color(100, 0, 0, 255)”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text”,”TS”:”100”,”T”:”D.Health”,”X”:”250+<Size>*100 + <ShakeX>”,”A”:”D.Health > 0”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Y”:”D.SH-130 + <ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”}]",
	hud_armor_render      = "[{”MAT”:”⧵”sprites/strider_blackball⧵””,”W”:”700 + math.sin(D.T * D.Armor / 10) * 100”,”Type”:0,”H”:”700 + math.sin(D.T * D.Armor / 10) * 100”,”Name”:”Energy”,”X”:”(-D.W/2)+200”,”Y”:”(D.SH-D.H/2)-200”,”ROT”:”D.T * D.Armor * 3”,”BC”:”Color(<ArmorAlpha>, <ArmorAlpha>, <ArmorAlpha>, 1)”},{”MAT”:”⧵”sprites/strider_blackball⧵””,”W”:”700 + math.sin(D.T * D.Armor / 5)”,”Type”:0,”H”:”700 + math.sin(D.T * D.Armor / 5)”,”Name”:”Energy 2”,”X”:”(-D.W/2)+200”,”Y”:”(D.SH-D.H/2)-200”,”ROT”:”D.T * D.Armor”,”BC”:”Color(<ArmorAlpha>, <ArmorAlpha>, <ArmorAlpha>, 1)”},{”TB”:”5”,”TC”:”Color(0, 255, 255, 255)”,”A”:”D.Armor > 0”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text Shadow”,”TS”:”100”,”T”:”D.Armor”,”X”:”250+<Size>*100 + <ShakeX>”,”TO”:”5”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH-60 + <ShakeY>”,”TF”:”<Font>”,”TCEY”:”TEXT_ALIGN_BOTTOM”},{”TC”:”Color(0, 127 + math.random() * 100, 255, 255)”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text”,”TS”:”100”,”T”:”D.Armor”,”X”:”250+<Size>*100 + <ShakeX>”,”A”:”D.Armor > 0”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Y”:”D.SH-60 +<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”}]",
	hud_ammo_render       = "[{”TB”:”5”,”W”:”1”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”TC”:”Color(255, 255, 255, 255)”,”Type”:0,”H”:”1”,”Name”:”Text Max Shadow”,”TS”:”70”,”T”:”⧵”/⧵” .. D.MaxAmmo”,”X”:”D.SW-125 - 100 - 20 + <ShakeX>”,”TO”:”5”,”TF”:”<Font>”,”Y”:”D.SH + <ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”A”:”not D.SingleAmmo”},{”TC”:”Color(100, 100, 100, 255)”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text Max”,”TS”:”70”,”T”:”⧵”/⧵” .. D.MaxAmmo”,”X”:”D.SW-125 - 100 - 20 + <ShakeX>”,”A”:”not D.SingleAmmo”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH + <ShakeY>”,”TF”:”<Font>”,”TCEY”:”TEXT_ALIGN_BOTTOM”},{”TB”:”5”,”W”:”1”,”TCEX”:”TEXT_ALIGN_RIGHT”,”TC”:”Color(255, 255, 255, 255)”,”Type”:0,”H”:”1”,”Name”:”Text Shadow”,”TS”:”100”,”T”:”D.SingleAmmo and D.TotalAmmo or D.Ammo”,”X”:”D.SW-125 - (not D.SingleAmmo and 90 or 0)  - 40 + <ShakeX>”,”TO”:”5”,”TF”:”<Font>”,”Y”:”D.SH + <ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TCEY”:”TEXT_ALIGN_BOTTOM”},{”TC”:”Color(100, 100, 100, 255)”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text”,”TS”:”100”,”T”:”D.SingleAmmo and D.TotalAmmo or D.Ammo”,”X”:”D.SW-125 - (not D.SingleAmmo and 90 or 0) - 40 + <ShakeX>”,”TCEX”:”TEXT_ALIGN_RIGHT”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH + <ShakeY>”,”TF”:”<Font>”,”TCEY”:”TEXT_ALIGN_BOTTOM”},{”TB”:”5”,”TC”:”Color(255, 255, 255, 255)”,”T”:”D.TotalAmmo”,”TF”:”<Font>”,”W”:”1”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text Total Shadow”,”TS”:”50”,”TCEX”:”TEXT_ALIGN_RIGHT”,”X”:”D.SW-125 + 20 + <ShakeX>”,”TO”:”5”,”H”:”1”,”Y”:”D.SH + <ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”A”:”not D.SingleAmmo”},{”TC”:”Color(100, 100, 100, 255)”,”TCEX”:”TEXT_ALIGN_RIGHT”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text Total”,”TS”:”50”,”T”:”D.TotalAmmo”,”X”:”D.SW-125 + 20 + <ShakeX>”,”BC”:”Color(255, 255, 255, 0)”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Y”:”D.SH + <ShakeY>”,”TF”:”<Font>”,”A”:”not D.SingleAmmo”},{”MAT”:”<Cartridge>”,”W”:”150/3”,”Type”:0,”H”:”300/3”,”Name”:”Cartridge 1”,”X”:”D.SW-D.W*1.5”,”A”:”<CartridgeCount> >= 1”,”U1”:”0”,”Y”:”D.SH-D.H+30”,”ROT”:”270”,”U0”:”1”},{”MAT”:”<Cartridge>”,”W”:”150/3”,”Type”:0,”H”:”300/3”,”Name”:”Cartridge 2”,”U0”:”1”,”X”:”D.SW-D.W*1.5”,”U1”:”0”,”BC”:”Color(255, 255, 255, 0.9*255)”,”Y”:”D.SH-D.H*(1+<CartridgeMargin>)+30”,”ROT”:”270”,”A”:”<CartridgeCount> >= 2”},{”MAT”:”<Cartridge>”,”W”:”150/3”,”Type”:0,”H”:”300/3”,”Name”:”Cartridge 3”,”BC”:”Color(255, 255, 255, 0.8*255)”,”X”:”D.SW-D.W*1.5”,”A”:”<CartridgeCount> >= 3”,”U1”:”0”,”Y”:”D.SH-D.H*(1+<CartridgeMargin>*2)+30”,”ROT”:”270”,”U0”:”1”},{”MAT”:”<Cartridge>”,”W”:”150/3”,”Type”:0,”H”:”300/3”,”Name”:”Cartridge 4”,”U0”:”1”,”X”:”D.SW-D.W*1.5”,”U1”:”0”,”BC”:”Color(255, 255, 255, 0.7*255)”,”Y”:”D.SH-D.H*(1+<CartridgeMargin>*3)+30”,”ROT”:”270”,”A”:”<CartridgeCount> >= 4”},{”MAT”:”<Cartridge>”,”W”:”150/3”,”Type”:0,”H”:”300/3”,”U0”:”1”,”A”:”<CartridgeCount> >= 5”,”X”:”D.SW-D.W*1.5”,”U1”:”0”,”BC”:”Color(255, 255, 255, 0.6*255)”,”Y”:”D.SH-D.H*(1+<CartridgeMargin>*4)+30”,”ROT”:”270”,”Name”:”Cartridge 5”},{”MAT”:”<Cartridge>”,”W”:”150/3”,”Type”:0,”H”:”300/3”,”A”:”<CartridgeCount> >= 6”,”Name”:”Cartridge 6”,”X”:”D.SW-D.W*1.5”,”U1”:”0”,”BC”:”Color(255, 255, 255, 0.5*255)”,”Y”:”D.SH-D.H*(1+<CartridgeMargin>*5)+30”,”ROT”:”270”,”U0”:”1”},{”MAT”:”<Cartridge>”,”W”:”150/3”,”Type”:0,”H”:”300/3”,”Name”:”Cartridge 7”,”U0”:”1”,”X”:”D.SW-D.W*1.5”,”U1”:”0”,”BC”:”Color(255, 255, 255, 0.4*255)”,”Y”:”D.SH-D.H*(1+<CartridgeMargin>*6)+30”,”ROT”:”270”,”A”:”<CartridgeCount> >= 7”},{”MAT”:”<Cartridge>”,”W”:”150/3”,”Type”:0,”H”:”300/3”,”U0”:”1”,”A”:”<CartridgeCount> >= 8”,”X”:”D.SW-D.W*1.5”,”U1”:”0”,”BC”:”Color(255, 255, 255, 0.3*255)”,”Y”:”D.SH-D.H*(1+<CartridgeMargin>*7)+30”,”ROT”:”270”,”Name”:”Cartridge 8”},{”MAT”:”<Cartridge>”,”W”:”150/3”,”Type”:0,”H”:”300/3”,”A”:”<CartridgeCount> >= 9”,”Name”:”Cartridge 9”,”X”:”D.SW-D.W*1.5”,”U1”:”0”,”BC”:”Color(255, 255, 255, 0.2*255)”,”Y”:”D.SH-D.H*(1+<CartridgeMargin>*8)+30”,”ROT”:”270”,”U0”:”1”},{”MAT”:”<Cartridge>”,”W”:”150/3”,”Type”:0,”H”:”300/3”,”Name”:”Cartridge 10”,”U0”:”1”,”X”:”D.SW-D.W*1.5”,”U1”:”0”,”BC”:”Color(255, 255, 255, 0.1*255)”,”Y”:”D.SH-D.H*(1+<CartridgeMargin>*9)+30”,”ROT”:”270”,”A”:”<CartridgeCount> >= 10”}]",
	hud_secondammo_render = "[{”TB”:”5”,”W”:”1”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”TC”:”Color(255, 255, 255, 255)”,”Type”:0,”H”:”1”,”Name”:”Text Max Shadow”,”TS”:”70”,”T”:”⧵”/⧵” .. D.MaxAltAmmo”,”X”:”D.SW-125 - 100 - 20 + <ShakeX>”,”TO”:”5”,”TF”:”<Font>”,”Y”:”D.SH + <ShakeY> - 80”,”BC”:”Color(255, 255, 255, 0)”,”A”:”not D.SingleAltAmmo”},{”TC”:”Color(100, 100, 100, 255)”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text Max”,”TS”:”70”,”T”:”⧵”/⧵” .. D.MaxAltAmmo”,”X”:”D.SW-125 - 100 - 20 + <ShakeX>”,”A”:”not D.SingleAltAmmo”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH + <ShakeY> - 80”,”TF”:”<Font>”,”TCEY”:”TEXT_ALIGN_BOTTOM”},{”TB”:”5”,”W”:”1”,”TCEX”:”TEXT_ALIGN_RIGHT”,”TC”:”Color(255, 255, 255, 255)”,”Type”:0,”H”:”1”,”Name”:”Text Shadow”,”TS”:”100”,”T”:”D.SingleAltAmmo and D.TotalAltAmmo or D.AltAmmo”,”X”:”D.SW-125 - (not D.SingleAltAmmo and 90 or 0)  - 40 + <ShakeX>”,”TO”:”5”,”TF”:”<Font>”,”Y”:”D.SH + <ShakeY> - 80”,”BC”:”Color(255, 255, 255, 0)”,”TCEY”:”TEXT_ALIGN_BOTTOM”},{”TC”:”Color(100, 100, 100, 255)”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text”,”TS”:”100”,”T”:”D.SingleAltAmmo and D.TotalAltAmmo or D.AltAmmo”,”X”:”D.SW-125 - (not D.SingleAltAmmo and 90 or 0) - 40 + <ShakeX>”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH + <ShakeY> - 80”,”TF”:”<Font>”,”TCEX”:”TEXT_ALIGN_RIGHT”},{”TB”:”5”,”TC”:”Color(255, 255, 255, 255)”,”T”:”D.TotalAltAmmo”,”TF”:”<Font>”,”W”:”1”,”Type”:0,”TCEX”:”TEXT_ALIGN_RIGHT”,”Name”:”Text Total Shadow”,”TS”:”50”,”A”:”not D.SingleAltAmmo”,”X”:”D.SW-125 + 20 + <ShakeX>”,”TO”:”5”,”H”:”1”,”Y”:”D.SH + <ShakeY> - 80”,”BC”:”Color(255, 255, 255, 0)”,”TCEY”:”TEXT_ALIGN_BOTTOM”},{”TC”:”Color(100, 100, 100, 255)”,”TCEX”:”TEXT_ALIGN_RIGHT”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text Total”,”TS”:”50”,”T”:”D.TotalAltAmmo”,”X”:”D.SW-125 + 20 + <ShakeX>”,”A”:”not D.SingleAltAmmo”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Y”:”D.SH + <ShakeY> - 80”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”}]",
	hud_crosshair_render  = "[{”MAT”:”⧵”golu/hud/CircleDot⧵””,”W”:”200”,”Type”:0,”H”:”200”,”Name”:”Circle 2”,”X”:”D.SW/2-D.W/2 + <ShakeX>”,”BC”:”Color(255, 0, 0, (<CrosshairSize>-1) * 127)”,”Y”:”D.SH/2-D.H/2 + <ShakeY>”,”ROT”:”D.T * <Alpha>”,”A”:”<CrosshairVisible>”},{”MAT”:”⧵”golu/hud/Crosshair3⧵””,”W”:”30 * <CrosshairSize>”,”Type”:0,”H”:”25 * <CrosshairSize>”,”Name”:”Crosshair”,”X”:”D.SW/2-D.W/2 + <ShakeX>”,”BC”:”Color(255, 0, 0, 255)”,”Y”:”D.SH/2-D.H/2 + <ShakeY>”,”ROT”:”D.T * 50”,”A”:”<CrosshairVisible>”},{”MAT”:”⧵”golu/hud/Crosshair3⧵””,”W”:”30 * <CrosshairSize>”,”Type”:0,”H”:”25 * <CrosshairSize>”,”Name”:”Crosshair”,”X”:”D.SW/2-D.W/2 + <ShakeX>”,”BC”:”Color(255, 0, 0, 255)”,”Y”:”D.SH/2-D.H/2 + <ShakeY>”,”ROT”:”D.T * -50”,”A”:”<CrosshairVisible>”},{”MAT”:”⧵”golu/hud/CircleFat⧵””,”W”:”15 * <CrosshairSize>”,”Type”:0,”H”:”15 * <CrosshairSize>”,”Name”:”Circle”,”X”:”D.SW/2-D.W/2 + <ShakeX>”,”Y”:”D.SH/2-D.H/2 + <ShakeY>”,”BC”:”Color(255, 0, 0, 255)”,”A”:”(D.Hit.Entity:IsPlayer() or D.Hit.Entity:IsNPC() or D.Hit.Entity:IsNextBot()) and <CrosshairVisible>”}]"
})

local Config_GOLU = GOLU.Other.Merge(Config_Default, {
	hud_global_replacements = "[{”Name”:”MainGlobalCode”,”Value”:””},{”Name”:”MainElementCode”,”Value”:””},{”Name”:”ShowNoiseOnDeath”,”Value”:”true”},{”Name”:”Color”,”Value”:”D.HudColor.r, D.HudColor.g, D.HudColor.b”},{”Name”:”FullColor”,”Value”:”Color(<Color>, 255)”},{”Name”:”ColorGlow”,”Value”:”Color(D.Rand1, D.Rand1, D.Rand1, 255)”},{”Name”:”Font”,”Value”:”⧵”VT323⧵””},{”Name”:”ShakeX”,”Value”:”(D.ShakeX * math.random(8,12))”},{”Name”:”ShakeY”,”Value”:”(D.ShakeY * math.random(8,12))”},{”Name”:”GOLU_X”,”Value”:”(math.sin(D.T*10*D.GlitchChance(D.Health/4)) * 100 + 100)”},{”Name”:”GOLU_Y”,”Value”:”(math.cos(D.T*10) * (D.GlitchChance(D.Health)*1000) + 50)”},{”Name”:”GOLU_Size”,”Value”:”(1 + (0.5+math.sin(D.T * D.GlitchChance(D.Health)*10)/2)/2)”},{”Name”:”AssemblerColor”,”Value”:”Color(255, 255, 255, 10 + (D.GlitchChance(D.Health) * 400))”},{”Name”:”AssemblerUV”,”Value”:”(1 + D.RareRand)”},{”Name”:”GlowBlur”,”Value”:”math.random(0, 10)”},{”Name”:”CrosshairSize”,”Value”:”(1 + (2 - 1) * math.exp(-D.LClickTimer / 5))”}]",
	
	hud_global_code = "[”<MainGlobalCode>⧵n⧵nlocal GlitchChars = {⧵”█⧵”,⧵”▓⧵”,⧵”▒⧵”,⧵”░⧵”,⧵”⛧⧵”,⧵”☣⧵”,⧵”☠⧵”,⧵”✦⧵”,⧵”✧⧵”,⧵”⚡⧵”,⧵”⨳⧵”,⧵”⨂⧵”,⧵”⨀⧵”,⧵”⊗⧵”,⧵”⊕⧵”,⧵”◇⧵”,⧵”◆⧵”,⧵”▌⧵”,⧵”▐⧵”}⧵n⧵n__Data.__Timer = __Data.__Timer or 0⧵n__Data.__Timer = __Data.__Timer + 1⧵n__Data.__Rand = __Data.__Rand or math.random()⧵n⧵nif __Data.__Timer > 100 then⧵n⇥__Data.__Timer = 0⧵n⇥__Data.__Rand = math.random()⧵nend⧵n⧵nlocal D = {⧵nGlitchChance = function(H)⧵n⧵t⧵t⇥return (0.0001 + 0.9999 * math.exp(-H / 20))⧵nend,⧵nGlitchText = function(S, Chance)⧵n⧵t⧵t⇥S = tostring(S)⧵n⧵t⧵t⇥if not S or S == ⧵”⧵” then return ⧵”⧵” end⧵n⧵t⧵t⇥local R = {}⧵n⧵t⧵t⇥for i = 1, #S do⧵n⧵t⧵t⧵t⧵t⇥⇥local C = S:sub(i, i)⧵n⧵t⧵t⧵t⧵t⇥⇥if math.random() < Chance then⧵n⧵t⧵t⧵t⧵t⧵t⧵t⇥⇥⇥C = GlitchChars[math.random(1, #GlitchChars)]⧵n⧵t⧵t⧵t⧵t⇥⇥end⧵n⧵t⧵t⧵t⧵t⇥⇥table.insert(R, C)⧵n⧵t⧵t⇥end⧵n⧵n⧵t⧵t⇥return table.concat(R)⧵nend,⧵nRand1 = math.random(0.8, 1) * 255,⧵nBlockBar = function(V)⧵n⇥local Block = ⧵”█⧵”⧵n⇥local Empty = ⧵”░⧵”⧵n⇥local Max = 10⧵n⇥local Blocks = math.min(V / 10, Max)⧵n⇥local FBlocks = math.floor(Blocks)⧵n⇥local Partial = Blocks - FBlocks⧵n⇥local Bar = string.rep(Block, FBlocks)⧵n⇥if Partial > 0 then Bar = Bar .. Block end⧵n⇥local Remaining = Max - math.ceil(Blocks)⧵n⇥Bar = Bar .. string.rep(Empty, Remaining)⧵n⇥if V > 100 then Bar = Bar .. ⧵”...⧵” end⧵n⇥return Bar⧵nend,⧵nTime = function()⧵n⇥local hour = tonumber(os.date(⧵”%H⧵”))⧵n⇥local min  = tonumber(os.date(⧵”%M⧵”))⧵n⇥local sec  = tonumber(os.date(⧵”%S⧵”))⧵n⇥local totalSec = hour * 3600 + min * 60 + sec⧵n⇥local remaining = 24*3600 - totalSec⧵n⇥local rHour = math.floor(remaining / 3600)⧵n⇥local rMin  = math.floor((remaining % 3600) / 60)⧵n⇥local rSec  = remaining % 60⧵n⇥return string.format(⧵”%02d:%02d:%02d⧵”, rHour, rMin, rSec)⧵nend,⧵nRareRand = __Data.__Rand,⧵nHudColor = Color((255 - (MainGlobalCodeResult.Armor / 100) * 255), (math.max(0, (MainGlobalCodeResult.Health-100)) / 100) * 255, (MainGlobalCodeResult.Armor / 100) * 255)⧵n}⧵n⧵nif MainGlobalCodeResult.Ammo ~= -1 then⧵n⇥GOLU.Render.AddHalo(MainGlobalCodeResult.Hit.Entity, D.HudColor, 1, 1, 10)⧵nend⧵n⧵nreturn GOLU.Other.Merge(MainGlobalCodeResult, D)”]",
	
	hud_health_order     = -2,
	hud_other_order      = -1,
	
	hud_health_show     = 0,
	hud_armor_show      = 0,
	hud_ammo_show       = 0,
	
	hud_health_render     = "[{”MAT”:”⧵”golu/hud/Noise⧵””,”W”:”D.SW+500”,”Type”:0,”H”:”D.SH*2+500”,”Name”:”Noise”,”X”:”math.random(-500, 0)”,”Y”:”math.random(-500, 0)”,”BC”:”Color(255, 255, 255, D.GlitchChance(D.Health) * 255)”,”A”:”<ShowNoiseOnDeath> or D.Health > 0”},{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text Glow”,”TS”:”120”,”T”:”D.GlitchText(⧵”HP:⧵” .. D.Health .. ⧵”.0%⧵”, D.GlitchChance(D.Health))”,”X”:”50-<ShakeX>”,”TO”:”2”,”Y”:”D.SH-50-<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”TC”:”<FullColor>”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text”,”TS”:”120”,”T”:”D.GlitchText(⧵”HP:⧵” .. D.Health .. ⧵”.0%⧵”, D.GlitchChance(D.Health))”,”X”:”50-<ShakeX>”,”Y”:”D.SH-50-<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”T”:”D.GlitchText(⧵”PROCESS TERMINATED⧵”, D.GlitchChance(100))”,”TF”:”<Font>”,”W”:”1”,”Type”:0,”H”:”1”,”A”:”D.Health <= 0”,”TS”:”200”,”TCEX”:”TEXT_ALIGN_CENTER”,”X”:”D.SW/2-D.W/2-<ShakeX>”,”TO”:”2”,”Name”:”Death Message Glow”,”Y”:”D.SH/2-D.H/2-50-<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TCEY”:”TEXT_ALIGN_CENTER”},{”W”:”1”,”A”:”D.Health <= 0”,”TC”:”<FullColor>”,”Type”:0,”H”:”1”,”Name”:”Death Message”,”TS”:”200”,”T”:”D.GlitchText(⧵”PROCESS TERMINATED⧵”, D.GlitchChance(100))”,”X”:”D.SW/2-D.W/2-<ShakeX>”,”TF”:”<Font>”,”TCEY”:”TEXT_ALIGN_CENTER”,”Y”:”D.SH/2-D.H/2-50-<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TCEX”:”TEXT_ALIGN_CENTER”},{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Bar Glow”,”TS”:”30”,”T”:”D.GlitchText(D.BlockBar(D.Health), D.GlitchChance(D.Health))”,”X”:”50-<ShakeX>”,”TO”:”2”,”Y”:”D.SH-25-<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”TC”:”<FullColor>”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Bar”,”TS”:”30”,”T”:”D.GlitchText(D.BlockBar(D.Health), D.GlitchChance(D.Health))”,”X”:”50-<ShakeX>”,”Y”:”D.SH-25-<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”}]",
	hud_armor_render      = "[{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text Glow”,”TS”:”120”,”T”:”D.GlitchText(⧵”AR:⧵” .. D.Armor .. ⧵”.0%⧵”, D.GlitchChance(D.Health))”,”X”:”50-<ShakeX>”,”TO”:”2”,”Y”:”D.SH-50-<ShakeY>-80”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”TC”:”<FullColor>”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Text”,”TS”:”120”,”T”:”D.GlitchText(⧵”AR:⧵” .. D.Armor .. ⧵”.0%⧵”, D.GlitchChance(D.Health))”,”X”:”50-<ShakeX>”,”Y”:”D.SH-50-<ShakeY>-80”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”}]",
	hud_ammo_render       = "[{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”T”:”D.GlitchText(D.Weapon:GetClass(), D.GlitchChance(D.Health))”,”BC”:”Color(255, 255, 255, 0)”,”W”:”1”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”A”:”IsValid(D.Weapon) and D.Ammo ~= -1”,”TS”:”60”,”H”:”1”,”X”:”D.SW-<ShakeX>”,”TO”:”2”,”TF”:”<Font>”,”Y”:”D.SH/1.25-D.H/2-<ShakeY>-90”,”TCEX”:”TEXT_ALIGN_RIGHT”,”Name”:”Weapon Name Glow”},{”TC”:”<FullColor>”,”TCEX”:”TEXT_ALIGN_RIGHT”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Weapon Name”,”TS”:”60”,”T”:”D.GlitchText(D.Weapon:GetClass(), D.GlitchChance(D.Health))”,”X”:”D.SW-<ShakeX>”,”BC”:”Color(255, 255, 255, 0)”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Y”:”D.SH/1.25-D.H/2-<ShakeY>-90”,”TF”:”<Font>”,”A”:”IsValid(D.Weapon) and D.Ammo ~= -1”},{”TB”:”<GlowBlur>”,”W”:”1”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”TC”:”<ColorGlow>”,”Type”:0,”H”:”1”,”Name”:”Text Glow”,”TS”:”120”,”T”:”D.GlitchText(D.SingleAmmo and (D.TotalAmmo) or (D.Ammo == -1 and ⧵”WEAPON NOT FOUND⧵” or (D.Ammo .. ⧵”|⧵” .. D.MaxAmmo)), D.GlitchChance(D.Health))”,”X”:”D.SW-<ShakeX>”,”TO”:”2”,”TF”:”<Font>”,”Y”:”D.SH/1.25-D.H/2-<ShakeY>”,”BC”:”Color(255, 255, 255, 0)”,”TCEX”:”TEXT_ALIGN_RIGHT”},{”TC”:”<FullColor>”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text”,”TS”:”120”,”T”:”D.GlitchText(D.SingleAmmo and (D.TotalAmmo) or (D.Ammo == -1 and ⧵”WEAPON NOT FOUND⧵” or (D.Ammo .. ⧵”|⧵” .. D.MaxAmmo)), D.GlitchChance(D.Health))”,”X”:”D.SW-<ShakeX>”,”TCEX”:”TEXT_ALIGN_RIGHT”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH/1.25-D.H/2-<ShakeY>”,”TF”:”<Font>”,”TCEY”:”TEXT_ALIGN_BOTTOM”},{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”T”:”D.GlitchText(⧵”~⧵” .. D.TotalAmmo, D.GlitchChance(D.Health))”,”TF”:”<Font>”,”W”:”1”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”A”:”D.Ammo ~= -1 and not D.SingleAmmo”,”TS”:”120”,”TCEX”:”TEXT_ALIGN_RIGHT”,”X”:”D.SW-<ShakeX>”,”TO”:”2”,”Name”:”Text Total Glow”,”Y”:”D.SH/1.25-D.H/2-<ShakeY>+70”,”BC”:”Color(255, 255, 255, 0)”,”H”:”1”},{”W”:”1”,”A”:”D.Ammo ~= -1 and not D.SingleAmmo”,”TC”:”<FullColor>”,”Type”:0,”H”:”1”,”Name”:”Text Total”,”TS”:”120”,”T”:”D.GlitchText(⧵”~⧵” .. D.TotalAmmo, D.GlitchChance(D.Health))”,”X”:”D.SW-<ShakeX>”,”TF”:”<Font>”,”TCEX”:”TEXT_ALIGN_RIGHT”,”Y”:”D.SH/1.25-D.H/2-<ShakeY>+70”,”BC”:”Color(255, 255, 255, 0)”,”TCEY”:”TEXT_ALIGN_BOTTOM”}]",
	hud_secondammo_render = "[{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text Glow”,”TS”:”120”,”T”:”D.GlitchText(D.SingleAltAmmo and (D.TotalAltAmmo) or (D.AltAmmo .. ⧵”|⧵” .. D.MaxAltAmmo), D.GlitchChance(D.Health))”,”X”:”D.SW-<ShakeX>”,”TO”:”2”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH/1.25-D.H/2-<ShakeY>-250”,”TF”:”<Font>”,”TCEX”:”TEXT_ALIGN_RIGHT”},{”TC”:”Color(0, 255, 0, 255)”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text”,”TS”:”120”,”T”:”D.GlitchText(D.SingleAltAmmo and (D.TotalAltAmmo) or (D.AltAmmo .. ⧵”|⧵” .. D.MaxAltAmmo), D.GlitchChance(D.Health))”,”X”:”D.SW-<ShakeX>”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH/1.25-D.H/2-<ShakeY>-250”,”TF”:”<Font>”,”TCEX”:”TEXT_ALIGN_RIGHT”},{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”T”:”D.GlitchText(⧵”~⧵” .. D.TotalAltAmmo, D.GlitchChance(D.Health))”,”BC”:”Color(255, 255, 255, 0)”,”W”:”1”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”A”:”D.AltAmmo ~= -1 and not D.SingleAltAmmo”,”TS”:”120”,”H”:”1”,”X”:”D.SW-<ShakeX>”,”TO”:”2”,”TF”:”<Font>”,”Y”:”D.SH/1.25-D.H/2-<ShakeY>+70-250”,”TCEX”:”TEXT_ALIGN_RIGHT”,”Name”:”Text Total Glow”},{”TC”:”Color(0, 255, 0, 255)”,”TCEY”:”TEXT_ALIGN_BOTTOM”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Text Total”,”TS”:”120”,”T”:”D.GlitchText(⧵”~⧵” .. D.TotalAltAmmo, D.GlitchChance(D.Health))”,”X”:”D.SW-<ShakeX>”,”BC”:”Color(255, 255, 255, 0)”,”TCEX”:”TEXT_ALIGN_RIGHT”,”Y”:”D.SH/1.25-D.H/2-<ShakeY>+70-250”,”TF”:”<Font>”,”A”:”D.AltAmmo ~= -1 and not D.SingleAltAmmo”}]",
	hud_crosshair_render  = "[{”TC”:”<FullColor>”,”TCEY”:”TEXT_ALIGN_CENTER”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Distance”,”TS”:”30”,”T”:”D.P:EyePos():Distance(D.Hit.HitPos)/32”,”X”:”D.SW/2-D.W/2+<ShakeX>”,”A”:”not D.SingleAmmo and D.RClickTimer < 20”,”TCEX”:”TEXT_ALIGN_CENTER”,”Y”:”D.SH/2-D.H/2+<ShakeY>-50”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”MAT”:”⧵”golu/hud/Manji⧵””,”W”:”20*<CrosshairSize>”,”Type”:0,”TCEX”:”TEXT_ALIGN_CENTER”,”Name”:”Crosshair”,”TS”:”30”,”H”:”20*<CrosshairSize>”,”X”:”D.SW/2-D.W/2+<ShakeX>”,”A”:”not D.SingleAmmo and D.RClickTimer > 20”,”ROT”:”D.T*-1000”,”Y”:”D.SH/2-D.H/2+<ShakeY>”,”BC”:”<FullColor>”,”TCEY”:”TEXT_ALIGN_CENTER”},{”MAT”:”⧵”golu/hud/Manji⧵””,”W”:”20”,”Type”:0,”TCEX”:”TEXT_ALIGN_CENTER”,”Name”:”Crosshair”,”TS”:”30”,”H”:”20”,”X”:”D.SW/2-D.W/2+<ShakeX>”,”A”:”not D.SingleAmmo and D.RClickTimer > 20”,”ROT”:”D.T*100”,”Y”:”D.SH/2-D.H/2+<ShakeY>”,”BC”:”<FullColor>”,”TCEY”:”TEXT_ALIGN_CENTER”},{”W”:”50”,”Type”:0,”H”:”5”,”A”:”not D.SingleAmmo”,”TS”:”30”,”X”:”(D.SW/2-D.W/2)-(100*math.sqrt(<CrosshairSize>))+<ShakeX>”,”TCEX”:”TEXT_ALIGN_CENTER”,”Name”:”Crosshair Line”,”Y”:”D.SH/2-D.H/2+<ShakeY>”,”BC”:”<FullColor>”,”TCEY”:”TEXT_ALIGN_CENTER”},{”W”:”50”,”Type”:0,”TCEX”:”TEXT_ALIGN_CENTER”,”Name”:”Crosshair Line”,”TS”:”30”,”X”:”(D.SW/2-D.W/2)+(100*math.sqrt(<CrosshairSize>))+<ShakeX>”,”TCEY”:”TEXT_ALIGN_CENTER”,”A”:”not D.SingleAmmo”,”Y”:”D.SH/2-D.H/2+<ShakeY>”,”BC”:”<FullColor>”,”H”:”5”},{”MOD”:”D.Hit.Entity”,”D”:”D.AutoSize”,”MRY”:”D.CameraRotation.y + D.T * -100 + math.random(-5, 5)”,”MMAT”:”⧵”hlmv/debugwireframe⧵””,”W”:”300+<ShakeX>”,”Type”:1,”H”:”500+<ShakeY>”,”Name”:”Model Glow”,”MPY”:”-20+ math.random(-2, 2)”,”MPZ”:”math.random(-2, 2)”,”MPX”:”-10+ math.random(-2, 2)”,”A”:”IsValid(D.Hit.Entity)”,”MRZ”:”D.CameraRotation.r + math.random(-5, 5)”,”Y”:”D.SH/2-D.H/2”,”MRX”:”D.CameraRotation.p + math.random(-5, 5)”,”MC”:”<ColorGlow>”},{”MMAT”:”⧵”hlmv/debugwireframe⧵””,”W”:”300+<ShakeX>”,”D”:”D.AutoSize”,”H”:”500+<ShakeY>”,”Name”:”Model”,”MPY”:”-20”,”Type”:1,”MRY”:”D.CameraRotation.y + D.T * -100”,”A”:”IsValid(D.Hit.Entity)”,”MOD”:”D.Hit.Entity”,”Y”:”D.SH/2-D.H/2”,”MPX”:”-10”,”MC”:”<FullColor>”},{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Model Class Glow”,”TS”:”60”,”T”:”D.GlitchText(D.Hit.Entity:GetClass(), D.GlitchChance(D.Health))”,”X”:”50-<ShakeX>”,”TO”:”2”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH/2-100-<ShakeY>”,”TF”:”<Font>”,”A”:”IsValid(D.Hit.Entity)”},{”TC”:”<FullColor>”,”Type”:0,”TCEY”:”TEXT_ALIGN_BOTTOM”,”Name”:”Model Class”,”TS”:”60”,”T”:”D.GlitchText(D.Hit.Entity:GetClass(), D.GlitchChance(D.Health))”,”X”:”50-<ShakeX>”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”D.SH/2-100-<ShakeY>”,”TF”:”<Font>”,”A”:”IsValid(D.Hit.Entity)”}]",
	hud_other_render      = "[{”MAT”:”⧵”golu/hud/GradientCircle⧵””,”W”:”200”,”Type”:0,”H”:”200”,”U0”:”1”,”X”:”D.SW/2-D.W/2+<ShakeX>”,”Name”:”Skull Glow”,”Y”:”-5+<ShakeY>”,”BC”:”<FullColor>”,”U1”:”0”},{”MMAT”:”D.Health == 0 and ⧵”hlmv/debugwireframe⧵” or nil”,”W”:”D.SW+<ShakeX>”,”Type”:1,”H”:”D.SH/4+<ShakeY>”,”Name”:”Skull”,”D”:”7”,”MRZ”:”D.CameraRotationSmooth.r”,”MRY”:”D.CameraRotationSmooth.y + 180”,”LD”:”-D.CameraRotation:Forward()”,”MRX”:”D.CameraRotationFastSmooth.p - 20”,”FOV”:”175”,”L”:”Vector(<Color>) * Vector(10000, 10000, 10000)”,”MOD”:”⧵”models/golu/skull_hud.mdl⧵””},{”MAT”:”⧵”golu/hud/GridOverlay⧵””,”W”:”D.SW+10”,”Type”:0,”H”:”D.SH+10”,”Name”:”Overlay”,”X”:”math.random(0,-10)”,”Y”:”math.random(0,-10)”,”BC”:”Color(<Color>, 50 + (D.GlitchChance(D.Health) * 500))”},{”MAT”:”⧵”golu/hud/Assembler⧵””,”W”:”D.SW/6”,”Type”:0,”H”:”D.SH*2”,”Name”:”Assembler”,”X”:”D.SW-D.W+math.random(-1,1)”,”U1”:”<AssemblerUV>”,”BC”:”<AssemblerColor>”,”Y”:”math.random(-1,1)+((D.T*-1000) % (D.SH+D.H))-D.H”},{”MAT”:”⧵”golu/hud/Assembler⧵””,”W”:”D.SW/6”,”Type”:0,”H”:”D.SH*2”,”Name”:”Assembler”,”X”:”D.SW-D.W+math.random(-1,1)”,”U1”:”<AssemblerUV>”,”BC”:”<AssemblerColor>”,”Y”:”math.random(-1,1)+((D.T*-1000+D.SH) % (D.SH+D.H))-D.H”},{”MAT”:”⧵”golu/hud/Assembler⧵””,”W”:”D.SW/6”,”Type”:0,”H”:”D.SH*2”,”U0”:”<AssemblerUV>”,”X”:”math.random(-1,1)”,”Name”:”Assembler Left”,”Y”:”math.random(-1,1)+((D.T*-1000+D.SH/2) % (D.SH+D.H))-D.H”,”BC”:”<AssemblerColor>”,”U1”:”0”},{”MAT”:”⧵”golu/hud/Assembler⧵””,”W”:”D.SW/6”,”Type”:0,”H”:”D.SH*2”,”U0”:”<AssemblerUV>”,”X”:”math.random(-1,1)”,”Name”:”Assembler Left”,”Y”:”math.random(-1,1)+((D.T*-1000+D.SH+D.SH/2) % (D.SH+D.H))-D.H”,”BC”:”<AssemblerColor>”,”U1”:”0”},{”TB”:”<GlowBlur>”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Random Glow”,”TS”:”30”,”T”:”D.GlitchText(math.random(), D.GlitchChance(D.Health))”,”X”:”<ShakeX>”,”TO”:”2”,”TC”:”<ColorGlow>”,”Y”:”<ShakeY>-10”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”TC”:”<FullColor>”,”Type”:0,”H”:”1”,”Name”:”Random”,”TS”:”30”,”T”:”D.GlitchText(math.random(), D.GlitchChance(D.Health))”,”X”:”<ShakeX>”,”W”:”1”,”Y”:”<ShakeY>-10”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”TB”:”<GlowBlur>”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Random Glow”,”TS”:”30”,”T”:”D.GlitchText(D.RareRand, D.GlitchChance(D.Health))”,”X”:”<ShakeX>”,”TO”:”2”,”TC”:”<ColorGlow>”,”Y”:”<ShakeY>-10+20”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”TC”:”<FullColor>”,”Type”:0,”H”:”1”,”Name”:”Random”,”TS”:”30”,”T”:”D.GlitchText(D.RareRand, D.GlitchChance(D.Health))”,”X”:”<ShakeX>”,”W”:”1”,”Y”:”<ShakeY>-10+20”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”TB”:”<GlowBlur>”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Random Glow”,”TS”:”30”,”T”:”D.GlitchText(GOLU.String.ToBase64(D.RareRand), D.GlitchChance(D.Health))”,”X”:”<ShakeX>”,”TO”:”2”,”TC”:”<ColorGlow>”,”Y”:”<ShakeY>-10+40”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”TC”:”<FullColor>”,”Type”:0,”H”:”1”,”Name”:”Random”,”TS”:”30”,”T”:”D.GlitchText(GOLU.String.ToBase64(D.RareRand), D.GlitchChance(D.Health))”,”X”:”<ShakeX>”,”W”:”1”,”Y”:”<ShakeY>-10+40”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Time Glow”,”TS”:”60”,”T”:”D.GlitchText(D.Time(), D.GlitchChance(D.Health))”,”X”:”(D.SW/2 - D.W/2)-<ShakeX>”,”TO”:”2”,”TCEX”:”TEXT_ALIGN_CENTER”,”Y”:”<ShakeY>-10”,”TF”:”<Font>”,”BC”:”Color(255, 255, 255, 0)”},{”TC”:”<FullColor>”,”Type”:0,”H”:”1”,”Name”:”Time”,”TS”:”60”,”T”:”D.GlitchText(D.Time(), D.GlitchChance(D.Health))”,”X”:”(D.SW/2 - D.W/2)-<ShakeX>”,”W”:”1”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”<ShakeY>-10”,”TF”:”<Font>”,”TCEX”:”TEXT_ALIGN_CENTER”},{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”FPS Glow”,”TS”:”60”,”T”:”D.GlitchText(math.Round(1 / RealFrameTime()), D.GlitchChance(D.Health))”,”X”:”(D.SW/2 - D.W/2)-<ShakeX>”,”TO”:”2”,”TCEX”:”TEXT_ALIGN_CENTER”,”Y”:”<ShakeY>-10+160”,”BC”:”Color(255, 255, 255, 0)”,”TF”:”<Font>”},{”W”:”1”,”Type”:0,”H”:”1”,”Name”:”FPS”,”TS”:”60”,”T”:”D.GlitchText(math.Round(1 / RealFrameTime()), D.GlitchChance(D.Health))”,”X”:”(D.SW/2 - D.W/2)-<ShakeX>”,”TC”:”<FullColor>”,”TCEX”:”TEXT_ALIGN_CENTER”,”Y”:”<ShakeY>-10+160”,”TF”:”<Font>”,”BC”:”Color(255, 255, 255, 0)”},{”MAT”:”⧵”golu/hud/GradientCircle⧵””,”W”:”500*<GOLU_Size>”,”Type”:0,”H”:”500*<GOLU_Size>”,”U0”:”1”,”X”:”D.SW-D.W-<GOLU_X>+200*<GOLU_Size>”,”Name”:”Golu Body Glow”,”Y”:”(<GOLU_Y>/2)-150*<GOLU_Size>”,”BC”:”<FullColor>”,”U1”:”0”},{”MAT”:”⧵”golu/GoluBody⧵””,”W”:”200*<GOLU_Size>”,”Type”:0,”H”:”200*<GOLU_Size>”,”U0”:”1”,”X”:”D.SW-D.W-<GOLU_X>+25*<GOLU_Size>”,”Name”:”Golu Body”,”Y”:”<GOLU_Y>/2”,”ROT”:”D.T * 100”,”U1”:”0”},{”MAT”:”⧵”golu/GoluBody⧵””,”W”:”200*<GOLU_Size>”,”Type”:0,”H”:”200*<GOLU_Size>”,”U0”:”1”,”X”:”D.SW-D.W-<GOLU_X>+25*<GOLU_Size>”,”Name”:”Golu Body”,”BC”:”Color(255, 255, 255, 128)”,”U1”:”0”,”ROT”:”D.T * -75”,”Y”:”<GOLU_Y>/2”},{”MAT”:”⧵”golu/GoluBody⧵””,”W”:”150*<GOLU_Size>”,”Type”:0,”H”:”200*<GOLU_Size>”,”U0”:”1”,”X”:”D.SW-D.W-<GOLU_X>”,”Name”:”Golu Body”,”Y”:”<GOLU_Y>/2”,”ROT”:”D.T * 300”,”U1”:”0”},{”MAT”:”⧵”golu/GoluBody⧵””,”W”:”150*<GOLU_Size>”,”Type”:0,”H”:”200*<GOLU_Size>”,”U0”:”1”,”X”:”D.SW-D.W-<GOLU_X>”,”Name”:”Golu Body”,”U1”:”0”,”Y”:”<GOLU_Y>/2”,”ROT”:”D.T * -1000”,”BC”:”Color(255, 255, 255, 128)”},{”MAT”:”⧵”golu/Golu⧵””,”W”:”150*<GOLU_Size>”,”Type”:0,”H”:”150*<GOLU_Size>”,”U0”:”1”,”X”:”D.SW-D.W-<GOLU_X>”,”U1”:”0”,”Name”:”GOLUFACE”,”Y”:”<GOLU_Y>”},{”TB”:”<GlowBlur>”,”TC”:”<ColorGlow>”,”TCEY”:”TEXT_ALIGN_CENTER”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Golu Name Glow”,”TS”:”60”,”T”:”D.GlitchText(⧵”⧵⧵⧵⧵⧵⧵⧵⧵⧵⧵⧵⧵ GOLU ///⧵”, D.GlitchChance(D.Health))”,”X”:”D.SW-D.W-<GOLU_X>-75*<GOLU_Size>”,”TO”:”2”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”(<GOLU_Y>)+200*<GOLU_Size>”,”TF”:”<Font>”,”TCEX”:”TEXT_ALIGN_CENTER”},{”TC”:”<FullColor>”,”W”:”1”,”Type”:0,”H”:”1”,”Name”:”Golu Name”,”TS”:”60”,”T”:”D.GlitchText(⧵”⧵⧵⧵⧵⧵⧵⧵⧵⧵⧵⧵⧵ GOLU ///⧵”, D.GlitchChance(D.Health))”,”X”:”D.SW-D.W-<GOLU_X>-75*<GOLU_Size>”,”TCEY”:”TEXT_ALIGN_CENTER”,”BC”:”Color(255, 255, 255, 0)”,”Y”:”(<GOLU_Y>)+200*<GOLU_Size>”,”TF”:”<Font>”,”TCEX”:”TEXT_ALIGN_CENTER”}]"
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
	--[[              ]] ["CROX"] = {"D.CX", "0"},
	--[[              ]] ["CROY"] = {"D.CY", "0"},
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
	--[[              ]] ["MRX" ] = {"D.CameraRotation.p", "0"},
	--[[              ]] ["MRY" ] = {"D.CameraRotation.y + 180", "0"},
	--[[              ]] ["MRZ" ] = {"D.CameraRotation.r", "0"},
	--[[              ]] ["MCEX"] = {"0"},
	--[[              ]] ["MCEY"] = {"0"},
	--[[              ]] ["MCEZ"] = {"0"},
	--[[              ]] ["MMAT"] = {"nil"},
	--[[              ]] ["MC"  ] = {"Color(255, 255, 255, 255)"},
	--[[              ]] ["L"   ] = {"Vector(0, 0, 0)"},
	--[[              ]] ["LA"  ] = {"Vector(0, 0, 0)"},
	--[[              ]] ["LD"  ] = {"D.CameraRotation:Forward()", "Vector(0, 0, 0)"},
	--[[ Развёртка U0 ]] ["U0"  ] = {"0"},
	--[[ Развёртка V0 ]] ["V0"  ] = {"0"},
	--[[ Развёртка U1 ]] ["U1"  ] = {"1"},
	--[[ Развёртка V1 ]] ["V1"  ] = {"1"}
}

local __G = {}
local ApplyGlobalReplacements = function(Code)
	return GOLU.String.Replacements(Code, __G)
end

surface.CreateFont("GOLU_HUD_Mono", {
	font = "Consolas",
	size = 14,
	weight = 500,
	antialias = true
})
GOLU.Addons.HUD.LuaTextEntry = function(Multiline)
	if Multiline == nil then Multiline = false end

	local P = vgui.Create("DPanel")
	P.Paint = nil

	local TE = vgui.Create("DTextEntry", P)
	TE:SetUpdateOnType(true)
	TE:SetFont("GOLU_HUD_Mono")
	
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
		TE__:SetFont("GOLU_HUD_Mono")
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
	hud_crosshair_render  = "",
	hud_other_render      = ""
}
local UpdateHUDHierarchy = function(ConVar, New)
	if New == nil then New = GOLU.Game.CCV_S(ConVar) end
	
	local T = GOLU.String.FromJSON(New) or {}
	
	local Process = function(Array)
		local Error = ""
	
		for K, V in pairs(Array) do
			V["Ignore"] = V["Ignore"] or {}
			
			if type(V["Name"]) ~= "string" then V["Name"] = "ERROR" end
			
			local Name = "[\""  .. ConVar .. "\"] " .. "\"" .. V["Name"] .. "\": "
			
			local F
			
			local Formula = function(Data, DataValue)
				local ErrorValue = DataValue[2] or DataValue[1]
				local Value = V[Data] or DataValue[1]
				F = GOLU.Other.StringFormula(Name .. Data, ApplyGlobalReplacements(Value), ErrorValue, {"D"})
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
		["hud_crosshair_render" ] = function(V) local R = Process(V) GOLU.Addons.HUD.Crosshair  = R[1] __CurrentError.hud_crosshair_render  = R[2] end,
		["hud_other_render"     ] = function(V) local R = Process(V) GOLU.Addons.HUD.Other      = R[1] __CurrentError.hud_other_render      = R[2] end
	}
	
	Switch[ConVar](T)
end
local UpdateGlobalOrElementCode = function(New, ThatGlobal)
	local UpdFunc = function(ThatGlobal__)
		local ConVar = ThatGlobal__ and "hud_global_code" or "hud_element_code"
		local New__ = New
		if New__ == nil then New__ = GOLU.Game.CCV_S(ConVar) end
		
		New__ = ((GOLU.String.FromJSON(New__) or {})[1]) or ""
		
		local F = GOLU.Other.StringFormula((ThatGlobal__ and "GlobalCode" or "ElementCode"), ApplyGlobalReplacements(New__), nil, {"__Data"}, false)
		
		if ThatGlobal__ then
			GOLU.Addons.HUD.GlobalCode = F
		else
			GOLU.Addons.HUD.ElementCode = F
		end
	end
	
	if New == nil then
		UpdFunc(true )
		UpdFunc(false)
	else
		UpdFunc(ThatGlobal == true)
	end
end
local UpdateGlobalReplacements = function(New)
	if New == nil then New = GOLU.Game.CCV_S("hud_global_replacements") end
	
	local T = GOLU.String.FromJSON(New) or {}
	
	GOLU.Addons.HUD.GlobalReplacements = T
	
	for K, V in pairs(GOLU.Addons.HUD.GlobalReplacements) do
		local V__ = V.Value
		if V__ == "" then
			if V.Name == "MainGlobalCode"  then V__ = __DefaultGlobalCode  end
			if V.Name == "MainElementCode" then V__ = __DefaultElementCode end
		end
		__G[V.Name] = V__
	end
	
	UpdateHUDHierarchy("hud_health_render"    , nil)
	UpdateHUDHierarchy("hud_armor_render"     , nil)
	UpdateHUDHierarchy("hud_ammo_render"      , nil)
	UpdateHUDHierarchy("hud_secondammo_render", nil)
	UpdateHUDHierarchy("hud_crosshair_render" , nil)
	UpdateHUDHierarchy("hud_other_render"     , nil)
	
	UpdateGlobalOrElementCode(nil)
end

UpdateGlobalReplacements(nil)

hook.Add("PopulateToolMenu", "GOLU_Options_HUD", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "HUD", "HUD", "", "",
	function(Panel)
		Panel:ClearControls()

		Panel:AddItem(GOLU.UI.Config("hud", {
			[""          ] = Config_Default,
			["Отключён"  ] = Config_Vanilla,
			["Шестерёнки"] = Config_Gears,
			["Череп"     ] = Config_Skull,
			["GOLU"      ] = Config_GOLU
		}))
		
		local TextCode = function(Name, ThatGlobal, ConVar)
			local P = vgui.Create("DListLayout")
			
			local Info = vgui.Create("DLabel", P)
			Info:Dock(TOP)
			Info:SetTextColor(Color(0, 0, 0))
			Info:SetFont("DermaDefault")
			Info:SetText(Name)
			
			local Errors = vgui.Create("DLabel", P)
			Errors:Dock(TOP)
			Errors:SetTextColor(Color(255, 0, 0))
			Errors:SetFont("DermaDefault")
			Errors.Think = function(Self)
				local Error = ""
				local F = ThatGlobal and GOLU.Addons.HUD.GlobalCode or GOLU.Addons.HUD.ElementCode
				if F ~= nil and F[3] ~= nil then
					Error = F[3]
				end
				Self:SetText(Error)
			end
			
			local Code = GOLU.Addons.HUD.LuaTextEntry(true)
			Code:SetTall(300)
			Code.TextEntry:SetText((GOLU.String.FromJSON(GOLU.Game.CCV_S(ConVar)) or {})[1] or "")
			
			local Update__ = false
			local Edit__ = false
			Code.TextEntry.OnValueChange = function(Self, New)
				if Update__ then return end
				Edit__ = true
				GOLU.Game.CCV(ConVar):SetString(GOLU.String.ToJSON({New}))
				Edit__ = false
			end
			
			P:Add(Code)
			
			cvars.AddChangeCallback(GOLU.Constant.ConVarPrefix .. ConVar, function(Self, Old, New)
				Update__ = true
				if not Edit__ then
					Code.TextEntry:SetText((GOLU.String.FromJSON(New) or {})[1] or "")
				end
				UpdateGlobalOrElementCode(New, ThatGlobal)
				Update__ = false
			end, "GOLU_HUDHierarchy_ConVar_" .. (ThatGlobal and "Global" or "Element") .. "Code")
			
			Panel:AddItem(P)
		end
		
		TextCode("Глобальный код (Вызывается каждый кадр, перед рендером всего)", true , "hud_global_code" )
		TextCode("Код элемента (Вызывается для каждого элемента каждый кадр)"  , false, "hud_element_code")
		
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
					if Element["Name"] == "MainGlobalCode" or Element["Name"] == "MainElementCode" then
						if Element["Value"] == (Element["Name"] == "MainGlobalCode" and __DefaultGlobalCode or __DefaultElementCode) then
							Element["Value"] = ""
						end
					end
				
					Self.Elements[i] = Element
					
					Self:UpdateConVar()
				end
				
				if Element["Value"] == nil then
					Element["Value"] = "()"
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
				
				local __GetText__ = function()
					local V__ = Element["Value"]
					
					if V__ == "" then
						if Element["Name"] == "MainGlobalCode"  then V__ = __DefaultGlobalCode  end
						if Element["Name"] == "MainElementCode" then V__ = __DefaultElementCode end
					end
					
					return V__
				end
				
				Value__.TextEntry:SetText(__GetText__())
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
		RenderPack("Остальное"             , "other"     )
	end)
end)