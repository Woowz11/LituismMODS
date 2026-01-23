if not CLIENT then return end

Logger.Info("НАЧАЛО РАЗРУШЕНИЯ HUD...")

if GOLU == nil then error("GOLU НЕТУ В СИСТЕМЕ((((((((") end

-- Скрытие интерфейса
hook.Add("HUDShouldDraw", "GOLU_HideHUD", function(N)
	if N == "CHudHealth" and GOLU.Game.CCV_B("hud_custom_health") then return false end
end)


-- РИСОВАНИЕ

local modelEnt = ClientsideModel("models/Gibs/HGIBS.mdl", RENDERGROUP_OPAQUE)
modelEnt:SetNoDraw(true)

local camAng = nil
local camSpeed = 30

local modelAng = nil 

hook.Add("HUDPaint", "GOLU_HUD", function()
	local P = LocalPlayer()
	if not IsValid(P) then return end

	local W, H = ScrW(), ScrH()

	local eyePos = P:EyePos()
	local eyeAng = P:EyeAngles()

	local camOffset = Vector(50, 40, 0)

	local offsetForward = eyeAng:Forward() * camOffset.x
	local offsetRight   = eyeAng:Right()   * camOffset.y
	local offsetUp      = eyeAng:Up()      * camOffset.z
	local modelPos = eyePos + offsetForward + offsetRight + offsetUp

	local ta = eyeAng
	ta:RotateAroundAxis(ta:Up(), 150)
	
	modelAng = LerpAngle(FrameTime() * camSpeed, modelAng or ta, ta)

	cam.Start3D(eyePos, nil, 90, 0, 0, W, H, 1, 1000)
		modelEnt:SetPos(modelPos)
		modelEnt:SetAngles(modelAng)
		modelEnt:SetModelScale(1, 0)
		modelEnt:DrawModel()
	cam.End3D()
end)