if not CLIENT then return end

Logger.Info("НАЧАЛО РАЗРУШЕНИЯ HUD...")

if GOLU == nil then error("GOLU НЕТУ В СИСТЕМЕ((((((((") end

-- Скрытие интерфейса
hook.Add("HUDShouldDraw", "GOLU_HideHUD", function(N)
	if not GOLU.Addons.HUD.Started then return true end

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
	if GOLU.Addons.HUD == nil or not GOLU.Addons.HUD.Started then return end

	local GlobalCode = GOLU.Addons.HUD.GlobalCode
	
	if(not GlobalCode[1] or GlobalCode[2] == nil)then return end

	local D = GlobalCode[2](__Data)
	
	if D == nil then return end
	
	if type(D) ~= "table"then GlobalCode[3] = "Возвращается не таблица!" return end

	local Show = function(EnumShow)
		local P = LocalPlayer()
		if not IsValid(P) then return false end
		local Weapon = P:GetActiveWeapon()
	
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

	local Render = function(Array, ConVar)
		if GOLU.Game.CCV_N(ConVar) > 1 and Array ~= nil and Show(GOLU.Game.CCV_N(ConVar .. "_show")) then
			GOLU.Addons.HUD.ProcessUI(Array, D)
		end
	end
	
	local Order = {
		{GOLU.Addons.HUD.Health    , "hud_health"    },
		{GOLU.Addons.HUD.Armor     , "hud_armor"     },
		{GOLU.Addons.HUD.Ammo      , "hud_ammo"      },
		{GOLU.Addons.HUD.SecondAmmo, "hud_secondammo"},
		{GOLU.Addons.HUD.Crosshair , "hud_crosshair" },
		{GOLU.Addons.HUD.Other     , "hud_other"     }
	}
	
	table.sort(Order, function(A, B) return (GOLU.Game.CCV_N(A[2] .. "_order") or 0) < (GOLU.Game.CCV_N(B[2] .. "_order") or 0) end)
	
	for K, V in ipairs(Order) do
		Render(V[1], V[2])
	end
end)

hook.Add("KeyPress", "GOLU_HUD_Attack", function(Player, Key)
	if Key == IN_ATTACK then
		__Data.LClickTimer_Pressed = true
	end
	if Key == IN_ATTACK2 then
		__Data.RClickTimer_Pressed = true
	end
end)

hook.Add("KeyRelease", "GOLU_Hud_Attack_Release", function(Player, Key)
	if Key == IN_ATTACK then
		__Data.LClickTimer_Pressed = false
	end
	if Key == IN_ATTACK2 then
		__Data.RClickTimer_Pressed = false
	end
end)