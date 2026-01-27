if not CLIENT then return end

Logger.Info("НАЧАЛО РАЗРУШЕНИЯ HUD...")

if GOLU == nil then error("GOLU НЕТУ В СИСТЕМЕ((((((((") end

-- Скрытие интерфейса
hook.Add("HUDShouldDraw", "GOLU_HideHUD", function(N)
	if N == "CHudHealth"        and GOLU.Game.CCV_N("hud_health"    ) > 0 then return false end
	if N == "CHudBattery"       and GOLU.Game.CCV_N("hud_armor"     ) > 0 then return false end
	if N == "CHudAmmo"          and GOLU.Game.CCV_N("hud_ammo"      ) > 0 then return false end
	if N == "CHudSecondaryAmmo" and GOLU.Game.CCV_N("hud_secondammo") > 0 then return false end
	if N == "CHudCrosshair"     and GOLU.Game.CCV_N("hud_crosshair" ) > 0 then return false end
end)


-- РИСОВАНИЕ
local __Data = {
	LClickTimer = 0,
	LClickTimer_Pressed = false,
	RClickTimer = 0,
	RClickTimer_Pressed = false,
	ShakeX = 0,
	ShakeY = 0,
	OldCameraRotation1 = nil,
	OldCameraRotation2 = nil,
	OldCameraRotation3 = nil
}

hook.Add("HUDPaint", "GOLU_HUD", function()
	if GOLU.Addons.HUD == nil then return end

	local P = LocalPlayer()
	if not IsValid(P) then return end
	
	local Health = math.max(P:Health(), 0)
	local Armor  = P:Armor()
	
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

	local W, H = ScrW(), ScrH()
	
	local Hit = P:GetEyeTrace(MASK_SHOT)
	if Hit.Entity == nil then Hit.Entity = game.GetWorld() end

	local CameraPosition = MainEyePos()
	local CameraRotation = MainEyeAngles()

	if __Data.OldCameraRotation1 == nil then
		__Data.OldCameraRotation1 = CameraRotation
	else
		__Data.OldCameraRotation1 = LerpAngle(0.01, __Data.OldCameraRotation1, CameraRotation)
	end
	if __Data.OldCameraRotation2 == nil then
		__Data.OldCameraRotation2 = CameraRotation
	else
		__Data.OldCameraRotation2 = LerpAngle(0.085, __Data.OldCameraRotation2, CameraRotation)
	end
	if __Data.OldCameraRotation3 == nil then
		__Data.OldCameraRotation3 = CameraRotation
	else
		__Data.OldCameraRotation3 = LerpAngle(0.25, __Data.OldCameraRotation3, CameraRotation)
	end

	local Show = function(EnumShow)
		if EnumShow == 0 then return true  end
		if EnumShow == 1 then return false end
		if EnumShow == 2 then
			if P:InVehicle() then return false end
		
			if not IsValid(Weapon) then return false end
			
			local Class = Weapon:GetClass()
			if Class == "weapon_rpg" or Class == "weapon_frag" or Class == "weapon_slam" then return true end
			
			if not Weapon.Clip1 or Weapon:Clip1() == nil then return false end
			if Weapon:GetMaxClip1() <= 0 then return false end
			
			return true
		end
		if EnumShow == 3 then
			if P:InVehicle() then return false end
		
			if not IsValid(Weapon) then return false end
			
			local Class = Weapon:GetClass()
			if Class == "weapon_ar2" or Class == "weapon_smg1" then return true end
			
			if not Weapon.Clip2 or Weapon:Clip2() == nil then return false end
			if Weapon:GetMaxClip2() <= 0 then return false end
			
			return false
		end
		if EnumShow == 4 then
			return P:Health() > 0
		end
		if EnumShow == 5 then
			return not P:InVehicle()
		end
	end

	local Render = function(Array, ConVar, HUD)
		if GOLU.Game.CCV_N(ConVar) > 1 and Array ~= nil and Show(GOLU.Game.CCV_N(ConVar .. "_show")) then
			GOLU.Addons.HUD.ProcessUI(Array, P, W, H, Hit, Health,
			Armor, Ammo, AltAmmo, TotalAmmo, TotalAltAmmo, MaxAmmo,
			MaxAltAmmo, SingleAmmo, SingleAltAmmo, Weapon, __Data.LClickTimer,
			__Data.RClickTimer, __Data.ShakeX, __Data.ShakeY, CameraPosition,
			CameraRotation, __Data.OldCameraRotation1, __Data.OldCameraRotation2,
			__Data.OldCameraRotation3, AmmoName, AltAmmoName, AmmoType, AltAmmoType)
		end
	end
	
	local Order = {
		{GOLU.Addons.HUD.Health    , "hud_health"    },
		{GOLU.Addons.HUD.Armor     , "hud_armor"     },
		{GOLU.Addons.HUD.Ammo      , "hud_ammo"      },
		{GOLU.Addons.HUD.SecondAmmo, "hud_secondammo"},
		{GOLU.Addons.HUD.Crosshair , "hud_crosshair" }
	}
	
	table.sort(Order, function(A, B) return (GOLU.Game.CCV_N(A[2] .. "_order") or 0) < (GOLU.Game.CCV_N(B[2] .. "_order") or 0) end)
	
	for K, V in ipairs(Order) do
		Render(V[1], V[2])
	end
end)

hook.Add("KeyPress", "GOLU_Attack", function(Player, Key)
	if Key == IN_ATTACK then
		__Data.LClickTimer_Pressed = true
	end
	if Key == IN_ATTACK2 then
		__Data.RClickTimer_Pressed = true
	end
end)

hook.Add("KeyRelease", "GOLU_Attack", function(Player, Key)
	if Key == IN_ATTACK then
		__Data.LClickTimer_Pressed = false
	end
	if Key == IN_ATTACK2 then
		__Data.RClickTimer_Pressed = false
	end
end)