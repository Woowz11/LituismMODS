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

local models = {}

-- создаём 10 моделей один раз
for i = 1, 10 do
    local m = ClientsideModel("models/Gibs/HGIBS.mdl", RENDERGROUP_OPAQUE)
    m:SetNoDraw(true)
	--m:SetMaterial("models/wireframe")
    table.insert(models, m)
end

local camAng = nil
local camSpeed = 30

local modelAng = nil 

surface.CreateFont("GOLU_HUDFont", {
    font = "DermaDefaultBold",
    size = 64,
    weight = 800,
    antialias = true,
})

hook.Add("HUDPaint", "GOLU_HUD", function()
	local P = LocalPlayer()
	if not IsValid(P) then return end

	local W, H = ScrW(), ScrH()

	if GOLU.Game.CCV_N("hud_health") > 1 then
		local eyePos = P:EyePos()
		local eyeAng = P:EyeAngles()

		local camOffset = Vector(50, -40, -20)

		local offsetForward = eyeAng:Forward() * camOffset.x
		local offsetRight   = eyeAng:Right()   * camOffset.y
		local offsetUp      = eyeAng:Up()      * camOffset.z
		local modelPos = eyePos + offsetForward + offsetRight + offsetUp

		local ta = eyeAng
		ta:RotateAroundAxis(ta:Up(), -150)
		
		modelAng = LerpAngle(FrameTime() * camSpeed, modelAng or ta, ta)

		local th = math.max(P:Health(), 0)
		local h = math.min(th / 100, 1)
		local ih = (1/h)
		local nh = math.abs(100-th)/100

		cam.Start3D(eyePos, nil, 90, 0, 0, W, H, 1, 1000)
			for i, m in ipairs(models) do
				m:SetPos(modelPos)
				m:SetAngles(modelAng + Angle(math.random(0,20*nh),math.random(0,20*nh),math.random(0,20*nh)))
				m:SetModelScale(0.5 + 0.5 + math.sin(CurTime() * ih) / 2, 0)
				m:DrawModel()
			end
		cam.End3D()
		
		local text = "♥: " .. LocalPlayer():Health()
		local font = "GOLU_HUDFont"

		surface.SetFont(font)

		local textWidth, textHeight = surface.GetTextSize(text)

		local x, y = (0.5 + math.sin(CurTime() * ih) / 2 * 100) + 300, H - textHeight - 125

		surface.SetTextColor(0, 0, 0, 200)
		surface.SetTextPos(x + 2, y + 2)
		surface.DrawText(text)

		surface.SetTextColor(255, h * 255, h * 255, 255)
		surface.SetTextPos(x, y)
		surface.DrawText(text)
	end
end)