if not CLIENT then return end

Logger.Info("НАЧАЛО РАЗРУШЕНИЯ HUD...")

if GOLU == nil then error("GOLU НЕТУ В СИСТЕМЕ((((((((") end

-- Скрытие интерфейса
hook.Add("HUDShouldDraw", "GOLU_HideHUD", function(N)
	if N == "CHudHealth"  and GOLU.Game.CCV_N("hud_health") > 0 then return false end
	if N == "CHudBattery" and GOLU.Game.CCV_N("hud_armor" ) > 0 then return false end
	if N == "CHudAmmo"    and GOLU.Game.CCV_N("hud_ammo"  ) > 0 then return false end
end)


-- РИСОВАНИЕ
hook.Add("HUDPaint", "GOLU_HUD", function()
	if GOLU.Addons.HUD == nil then return end

	local P = LocalPlayer()
	if not IsValid(P) then return end

	local W, H = ScrW(), ScrH()

	if GOLU.Game.CCV_N("hud_health") > 1 and GOLU.Addons.HUD.Health ~= nil then
		GOLU.Addons.HUD.ProcessUI(GOLU.Addons.HUD.Health, P, W, H)
	end
	
	if GOLU.Game.CCV_N("hud_armor") > 1 and GOLU.Addons.HUD.Armor ~= nil then
		GOLU.Addons.HUD.ProcessUI(GOLU.Addons.HUD.Armor, P, W, H)
	end
	
	if GOLU.Game.CCV_N("hud_ammo") > 1 and GOLU.Addons.HUD.Ammo ~= nil then
		GOLU.Addons.HUD.ProcessUI(GOLU.Addons.HUD.Ammo, P, W, H)
	end
end)