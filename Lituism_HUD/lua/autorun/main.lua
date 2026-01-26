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
hook.Add("HUDPaint", "GOLU_HUD", function()
	if GOLU.Addons.HUD == nil then return end

	local P = LocalPlayer()
	if not IsValid(P) then return end
	
	local Health = math.max(P:Health(), 0)
	local Armor  = P:Armor()
	
	local Ammo         = 0
	local AltAmmo      = 0
	local TotalAmmo    = 0
	local TotalAltAmmo = 0
	local MaxAmmo      = 0
	local MaxAltAmmo   = 0
	
	local SingleAmmo = false
	local SingleAltAmmo = false
	
	local Weapon = P:GetActiveWeapon()

	if IsValid(Weapon) then
		if Weapon.Clip1 then
			Ammo = Weapon:Clip1()
			MaxAmmo = Weapon:GetMaxClip1()
			TotalAmmo = P:GetAmmoCount(Weapon:GetPrimaryAmmoType())
		end
		if Weapon.Clip2 then
			AltAmmo = Weapon:Clip2()
			MaxAltAmmo = Weapon:GetMaxClip2()
			TotalAltAmmo = P:GetAmmoCount(Weapon:GetSecondaryAmmoType())
		end
		
		local Class = Weapon:GetClass()
		SingleAmmo    = Class == "weapon_rpg" or Class == "weapon_frag" or Class == "weapon_slam"
		SingleAltAmmo = Class == "weapon_ar2" or Class == "weapon_smg1"
	end

	local W, H = ScrW(), ScrH()
	
	local Hit = P:GetEyeTrace(MASK_SHOT)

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
			GOLU.Addons.HUD.ProcessUI(Array, P, W, H, Hit, Health, Armor, Ammo, AltAmmo, TotalAmmo, TotalAltAmmo, MaxAmmo, MaxAltAmmo, SingleAmmo, SingleAltAmmo)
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