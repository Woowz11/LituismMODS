if not CLIENT then return end

GOLU.Addons.HUD = GOLU.Addons.HUD or {}
GOLU.Addons.HUD.GlobalReplacements = GOLU.Addons.HUD.GlobalReplacements or {}
GOLU.Addons.HUD.Health             = GOLU.Addons.HUD.Health             or {}
GOLU.Addons.HUD.Armor              = GOLU.Addons.HUD.Armor              or {}
GOLU.Addons.HUD.Ammo               = GOLU.Addons.HUD.Ammo               or {}
GOLU.Addons.HUD.SecondAmmo         = GOLU.Addons.HUD.SecondAmmo         or {}
GOLU.Addons.HUD.Crosshair          = GOLU.Addons.HUD.Crosshair          or {}

local __Cached = {
	Font = {},
	Material = {}
}
GOLU.Addons.HUD.ProcessSingleUI = function(K, V, P, SW, SH, Hit, Health, Armor, Ammo, AltAmmo, TotalAmmo, TotalAltAmmo, MaxAmmo, MaxAltAmmo, SingleAmmo, SingleAltAmmo)
	local Type = V["Type"] or 0
	V["Ignore"] = V["Ignore"] or {}
	
	local X = 0
	local Y = 0
	local W = 300
	local H = 300
	local TS = 12
	local CX = 0
	local CY = 0
	
	local RunFunc = function(F, Def)
		if F == nil then Logger.Error("Функция пустая в GOLU.Addons.HUD.ProcessSingleUI!") end
		return F(CurTime(), SW, SH, X, Y, W, H, P, TS, CX, CY, Hit, Health, Armor, Ammo, AltAmmo, TotalAmmo, TotalAltAmmo, MaxAmmo, MaxAltAmmo, SingleAmmo, SingleAltAmmo)
	end
	
	local A = RunFunc(V["Ignore"]["A"])
	
	TS = RunFunc(V["Ignore"]["TS"])
	
	W = RunFunc(V["Ignore"]["W"])
	H = RunFunc(V["Ignore"]["H"])

	X = RunFunc(V["Ignore"]["X"])
	Y = RunFunc(V["Ignore"]["Y"])
	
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
	
	local Switch = {
		[0] = function()
			local DC = DisableClipping(true)
		
			local M = Matrix()
			local CenterRotation = {RunFunc(V["Ignore"]["CROX"]), RunFunc(V["Ignore"]["CROY"])}
			M:Translate(Vector(CenterRotation[1], CenterRotation[2], 0))
			M:Rotate(Angle(0, RunFunc(V["Ignore"]["ROT"]), 0))
			M:Translate(Vector(-CenterRotation[1], -CenterRotation[2], 0))
			
			cam.PushModelMatrix(M)
				local BackgroundColor = RunFunc(V["Ignore"]["BC"])
				if BackgroundColor.a > 0 then
					local Material = RunFunc(V["Ignore"]["MAT"])
					if Material == nil then
						draw.RoundedBox(RunFunc(V["Ignore"]["RAD"]), X, Y, W, H, BackgroundColor)
					else
						surface.SetMaterial(CreateMaterial(Material))
						surface.SetDrawColor(BackgroundColor)
						surface.DrawTexturedRect(X, Y, W, H)
					end
				end
				local Text = RunFunc(V["Ignore"]["T"])
				if Text ~= "" then
					local TextColor = RunFunc(V["Ignore"]["TC"])
					if TextColor.a > 0 then
						draw.SimpleText(Text, CreateFont(RunFunc(V["Ignore"]["TF"]), TS, RunFunc(V["Ignore"]["TB"]))["Name"], X, Y, TextColor, RunFunc(V["Ignore"]["TCEX"]), RunFunc(V["Ignore"]["TCEY"]))
					end
				end
			cam.PopModelMatrix()
		end,
		[1] = function()
		
		end,
		[2] = function()
		
		end,
		[3] = function()
		
		end
	}
	
	if A then Switch[Type]() end
end

GOLU.Addons.HUD.ProcessUI = function(Array, P, W, H, Hit, Health, Armor, Ammo, AltAmmo, TotalAmmo, TotalAltAmmo, MaxAmmo, MaxAltAmmo, SingleAmmo, SingleAltAmmo)
	local DC = DisableClipping(true)
	for K, V in pairs(Array) do
		GOLU.Addons.HUD.ProcessSingleUI(K, V, P, W, H, Hit, Health, Armor, Ammo, AltAmmo, TotalAmmo, TotalAltAmmo, MaxAmmo, MaxAltAmmo, SingleAmmo, SingleAltAmmo)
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
	hud_crosshair_show  = 5,
	
	hud_health_render     = "[]",
	hud_armor_render      = "[]",
	hud_ammo_render       = "[]",
	hud_secondammo_render = "[]",
	hud_crosshair_render  = "[]"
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
		"SingleAmmo", "SingleAltAmmo"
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
			Formula("T"   , "\"Error\"")
			Formula("ROT" , "0")
			Formula("CROX", "CX")
			Formula("CROY", "CY")
			Formula("MAT" , "nil")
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
			[""       ] = Config_Default,
			["Ванилла"] = Config_Vanilla
		}))
		
		local EditorFrame
		
		local GlobalReplacements = function(Name, ConVar)
			local H = GOLU.UI.Hierarchy(Name, ConVar, function(Self, i)
				if IsValid(EditorFrame) then EditorFrame:MakePopup() EditorFrame:Center() return end
				
				local Element = Self.Elements[i]
				
				local Upd = function()
					Self.Elements[i] = Element
					
					Self:UpdateConVar()
				end
				
				if Element["Value"] == nil then
					Element["Value"] = 1
				end
				
				Upd()
				
				EditorFrame = vgui.Create("DFrame")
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
				
				EditorFrame.OnClose = function() EditorFrame = nil end
			end)
			
			cvars.AddChangeCallback(GOLU.Constant.ConVarPrefix .. ConVar, function(Self, Old, New) 
				UpdateGlobalReplacements(New)
			end, "GOLU_HUDHierarchy_ConVar_" .. Name)
			
			H:SetTall(200)
			
			return H
		end
		
		Panel:AddItem(GlobalReplacements("Глобальная замена", "hud_global_replacements"))
		
		local Hierarchy = function(Name, ConVar)
			local H = GOLU.UI.Hierarchy(Name, ConVar, function(Self, i)
				if IsValid(EditorFrame) then EditorFrame:MakePopup() EditorFrame:Center() return end
				
				local Element = Self.Elements[i]
				
				local Upd = function()
					Self.Elements[i] = Element
					
					Self:UpdateConVar()
				end
				
				if Element["Type"] == nil then Element["Type"] = 0 end
				if Element["A"   ] == nil then Element["A"   ] = "true" end
				if Element["X"   ] == nil then Element["X"   ] = "0" end
				if Element["Y"   ] == nil then Element["Y"   ] = "0" end
				if Element["W"   ] == nil then Element["W"   ] = "300" end
				if Element["H"   ] == nil then Element["H"   ] = "300" end
				if Element["RAD" ] == nil then Element["RAD" ] = "6" end
				if Element["BC"  ] == nil then Element["BC"  ] = "Color(255, 255, 255, 255)" end
				if Element["TC"  ] == nil then Element["TC"  ] = "Color(0, 0, 0, 255)" end
				if Element["TS"  ] == nil then Element["TS"  ] = "12" end
				if Element["TF"  ] == nil then Element["TF"  ] = "\"Arial\"" end
				if Element["TB"  ] == nil then Element["TB"  ] = "0" end
				if Element["TCEX"] == nil then Element["TCEX"] = "TEXT_ALIGN_LEFT" end
				if Element["TCEY"] == nil then Element["TCEY"] = "TEXT_ALIGN_TOP" end
				if Element["T"   ] == nil then Element["T"   ] = "\"\"" end
				if Element["ROT" ] == nil then Element["ROT" ] = "0" end
				if Element["CROX"] == nil then Element["CROX"] = "CX" end
				if Element["CROY"] == nil then Element["CROY"] = "CY" end
				if Element["MAT" ] == nil then Element["MAT" ] = "nil" end
				
				Upd()
				
				EditorFrame = vgui.Create("DFrame")
				local GW = 500
				EditorFrame:SetSize(500, 1000)
				EditorFrame:Center()
				EditorFrame:SetTitle("Редактирование: \"" .. Element.Name .. "\"")
				EditorFrame:MakePopup()
				
				local TypeSelect = vgui.Create("DComboBox", EditorFrame)
				TypeSelect:Dock(TOP)
				
				TypeSelect:AddChoice("1: Панель"   , 0)
				TypeSelect:AddChoice("2: Модель"   , 1)
				TypeSelect:AddChoice("3: Остальное", 2)
				
				TypeSelect:SetValue(TypeSelect:GetOptionTextByData(Element["Type"]))
				
				local P = vgui.Create("DPanel", EditorFrame)
				P:Dock(FILL)
				P.Paint = nil
				local UpdUI = function()
					P:Clear()
					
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
SingleAmmo - Используются одиночные патроны?, SingleAltAmmo - Используются одиночные альтернативные патроны?]]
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
					end
					
					TE1("A", "Видимый?")
					TE2("X", "Позиция по X", "Y", "Позиция по Y")
					TE2("W", "Ширина", "H", "Высота")
					
					local Type = Element["Type"]
					if Type == 0 then
						TE1("RAD" , "Радиус скругления краёв")
						TE1("BC"  , "Цвет заднего фона")
						TE1("TC"  , "Цвет текста")
						TE1("TF"  , "Шрифт текста (Использует шрифты на компьютере)")
						TE1("TB"  , "Блюр текста (0-80)")
						TE1("TS"  , "Размер текста (максимум 250)")
						TE2("TCEX", "Расположение текста по горизонтали", "TCEY", "Расположение текста по вертикали")
						TE1("T"   , "Текст")
						TE2("CROX", "Центр вращения по X", "CROY", "Центр вращения по Y")
						TE1("ROT" , "Вращение")
						TE1("MAT" , "Материал (путь до материала в кавычках)")
					elseif Type == 1 then
						
					else
						
					end
				end
				
				TypeSelect.OnSelect = function(Self, Index, Text, Data) Element["Type"] = Data Upd() UpdUI() end
				
				UpdUI()
				
				EditorFrame.OnClose = function() EditorFrame = nil end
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
			SL:SetMax(100)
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