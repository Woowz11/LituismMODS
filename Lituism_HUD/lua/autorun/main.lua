if not CLIENT then return end

Logger.Info("НАЧАЛО РАЗРУШЕНИЯ HUD...")

-- Скрытие интерфейса
local HideThatHUD = {
	["CHudHealth"] = false
}
hook.Add("HUDShouldDraw", "GOLU_HideHUD", function(N) if HideThatHUD[N] ~= nil then return HideThatHUD[N] end end)




-- РИСОВАНИЕ
hook.Add("HUDPaint", "GOLU_HUD", function()
	local P = LocalPlayer()
	if not IsValid(P) then return end
	
	local W, H = ScrW(), ScrH()
	
	surface.SetDrawColor(50, 0, 0, 150)
	surface.DrawRect(20, H - 120, 300, 100)

	-- Health
	local hp = math.max(P:Health(), 0)
	draw.SimpleText(
		"HEALTH: "..hp,
		"DermaLarge",
		30, H - 110,
		Color(255, 0, 0),
		TEXT_ALIGN_LEFT
	)

	-- Armor
	local armor = math.max(P:Armor(), 0)
	draw.SimpleText(
		"ARMOR: "..armor,
		"DermaLarge",
		30, H - 80,
		Color(0, 0, 255),
		TEXT_ALIGN_LEFT
	)

	-- Ammo
	local wep = P:GetActiveWeapon()
	if IsValid(wep) and wep:Clip1() >= 0 then
		draw.SimpleText(
			"AMMO: "..wep:Clip1().." / "..P:GetAmmoCount(wep:GetPrimaryAmmoType()),
			"DermaLarge",
			30, H - 50,
			Color(255, 255, 0),
			TEXT_ALIGN_LEFT
		)
	end

	-- Литуимский glitch эффект: символ бесконечности
	for i = 1, 3 do
		draw.SimpleText(
			"∞",
			"Trebuchet24",
			W / 2 + math.random(-5, 5),
			H / 2 + math.random(-5, 5),
			Color(255, 0, 0, 50),
			TEXT_ALIGN_CENTER
		)
	end
end)