if not CLIENT then return end

GOLU.Addons.HUD = GOLU.Addons.HUD or {}
GOLU.Addons.HUD.GlobalValues = GOLU.Addons.HUD.GlobalValues or {}
GOLU.Addons.HUD.Health       = GOLU.Addons.HUD.Health       or {}
GOLU.Addons.HUD.Armor        = GOLU.Addons.HUD.Armor        or {}
GOLU.Addons.HUD.Ammo         = GOLU.Addons.HUD.Ammo         or {}

GOLU.Addons.HUD.ProcessSingleUI = function(K, V, P, SW, SH)
	local Type = V["Type"] or 0
	V["Ignore"] = V["Ignore"] or {}
	
	local X, Y, W, H
	
	local G = {}
	for K, V in pairs(GOLU.Addons.HUD.GlobalValues) do
		G[V.Name] = V.Value
	end
	
	local RunFunc = function(F, Def)
		if F == nil then Logger.Error("Функция пустая в GOLU.Addons.HUD.ProcessSingleUI!") end
		return F(CurTime(), SW, SH, X, Y, W, H, G) or Def
	end
	
	local Switch = {
		[0] = function()
			W = 300
			H = 300
		
			X = RunFunc(V["Ignore"]["X"], 0)
			Y = RunFunc(V["Ignore"]["Y"], 0)
		
			draw.RoundedBox(
				6,
				X, Y,
				W, H,
				Color(20, 20, 20, 200)
			)
		end,
		[1] = function()
		
		end,
		[2] = function()
		
		end,
		[3] = function()
		
		end
	}
	
	Switch[Type]()
end

GOLU.Addons.HUD.ProcessUI = function(Array, P, W, H)
	for K, V in pairs(Array) do
		GOLU.Addons.HUD.ProcessSingleUI(K, V, P, W, H)
	end
end

local Config_Default = {
    hud_global_values = "[]",
	
	hud_health  = 2,
	hud_armor   = 2,
	hud_ammo    = 2,
	
	hud_health_render = "[]",
	hud_armor_render  = "[]",
	hud_ammo_render   = "[]"
}
GOLU.Game.CreateClientConVars(Config_Default)

local Config_Vanilla = GOLU.Other.Merge(Config_Default, {
	hud_global_values = "[]",
	
	hud_health  = 0,
	hud_armor   = 0,
	hud_ammo    = 0,
	
	hud_health_render = "[]",
	hud_armor_render  = "[]",
	hud_ammo_render   = "[]"
})

local __CurrentError = {
	hud_health_render = "",
	hud_armor_render  = "",
	hud_ammo_render   = ""
}
local UpdateHUDHierarchy = function(ConVar, New)
	if New == nil then New = GOLU.Game.CCV_S(ConVar) end
	
	local T = GOLU.String.FromJSON(New)
	
	local AcceptValues = { "T", "SW", "SH", "X", "Y", "W", "H", "G" }
	
	local Process = function(Array)
		local Error = ""
	
		for K, V in pairs(Array) do
			V["Ignore"] = V["Ignore"] or {}
			
			local Name = "\"" .. V["Name"] .. "\": "
			
			local F
			
			F = GOLU.Other.StringFormula(Name .. "X", V["X"], 0, "number", AcceptValues)
			if(not F[1])then Error = F[3] end
			V["Ignore"]["X"] = F[2]
			
			F = GOLU.Other.StringFormula(Name .. "Y", V["Y"], 0, "number", AcceptValues)
			if(not F[1])then Error = F[3] end
			V["Ignore"]["Y"] = F[2]
		end
		
		return {Array, Error}
	end
	
	local Switch = {
		["hud_health_render"] = function(V) local R = Process(V) GOLU.Addons.HUD.Health = R[1] __CurrentError.hud_health_render = R[2] end,
		["hud_armor_render" ] = function(V) local R = Process(V) GOLU.Addons.HUD.Armor  = R[1] __CurrentError.hud_armor_render  = R[2] end,
		["hud_ammo_render"  ] = function(V) local R = Process(V) GOLU.Addons.HUD.Ammo   = R[1] __CurrentError.hud_ammo_render   = R[2] end
	}
	
	Switch[ConVar](T)
end
local UpdateGlobalValues = function(New)
	if New == nil then New = GOLU.Game.CCV_S("hud_global_values") end
	
	local T = GOLU.String.FromJSON(New)
	
	GOLU.Addons.HUD.GlobalValues = T
	
	UpdateHUDHierarchy("hud_health_render", nil)
	UpdateHUDHierarchy("hud_armor_render" , nil)
	UpdateHUDHierarchy("hud_ammo_render"  , nil)
end
UpdateGlobalValues(nil)

hook.Add("PopulateToolMenu", "GOLU_Options_HUD", function()
	spawnmenu.AddToolMenuOption("Options", GOLU.Constant.OptionsLabel, "HUD", "HUD", "", "",
	function(Panel)
		Panel:ClearControls()

		Panel:AddItem(GOLU.UI.Config("hud", {
			[""       ] = Config_Default,
			["Ванилла"] = Config_Vanilla
		}))
		
		local EditorFrame
		
		local GlobalValues = function(Name, ConVar)
			local H = GOLU.UI.Hierarchy(Name, ConVar, function(Self, i)
				if IsValid(EditorFrame) then EditorFrame:MakePopup() EditorFrame:Center() return end
				
				local Value = Self.Elements[i]
				
				EditorFrame = vgui.Create("DFrame")
				EditorFrame:SetSize(300, 60)
				EditorFrame:Center()
				EditorFrame:SetTitle("Редактирование: \"" .. Value.Name .. "\"")
				EditorFrame:MakePopup()
				
				local Value__ = vgui.Create("DTextEntry", EditorFrame)
				Value__:Dock(FILL)
				Value__:SetUpdateOnType(true)
				Value__:SetText(Value["Value"] or "0")
				Value__:SetTooltip("Назначение переменной (константа)")
				
				Value__.OnValueChange = function(Self__, New)
					Value["Value"] = New

					Self.Elements[i] = Value
					
					Self:UpdateConVar()
				end
				
				EditorFrame.OnClose = function() EditorFrame = nil end
			end)
			
			cvars.AddChangeCallback(GOLU.Constant.ConVarPrefix .. ConVar, function(Self, Old, New) 
				UpdateGlobalValues(New)
			end, "GOLU_HUDHierarchy_ConVar_" .. Name)
			
			return H
		end
		
		Panel:AddItem(GlobalValues("Глобальные переменные", "hud_global_values"))
		
		local Hierarchy = function(Name, ConVar)
			local H = GOLU.UI.Hierarchy(Name, ConVar, function(Self, i)
				if IsValid(EditorFrame) then EditorFrame:MakePopup() EditorFrame:Center() return end
				
				local Element = Self.Elements[i]
				
				local Upd = function()
					Self.Elements[i] = Element
					
					Self:UpdateConVar()
				end
				
				if Element["Type"] == nil then
					Element["Type"] = 0
				end
				
				if Element["X"] == nil then
					Element["X"] = 0
				end
				
				if Element["Y"] == nil then
					Element["Y"] = 0
				end
				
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
				TypeSelect:AddChoice("2: Текст"    , 1)
				TypeSelect:AddChoice("3: Модель"   , 2)
				TypeSelect:AddChoice("4: Остальное", 3)
				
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
SW - Ширина экрана, SH - Высота экрана
X - Позиция элемента по X, Y - Позиция элемента по Y
W - Ширина элемента, H - Высота элемента
G - Глобальные переменные]]
)
					Info:SetFont("DermaDefault")
					Info:SizeToContents()
					
					local Errors = vgui.Create("DLabel", P)
					Errors:Dock(TOP)
					Errors:SetTextColor(Color(255, 0, 0))
					Errors:SetFont("DermaDefault")
					Errors.Think = function(Self) Self:SetText(__CurrentError[ConVar]) end
					
					local Position = vgui.Create("DPanel", P)
					Position:Dock(TOP)
					
					local X = vgui.Create("DTextEntry", Position)
					X:Dock(LEFT)
					X:SetWide(GW / 2)
					X:SetUpdateOnType(true)
					X:SetText(Element["X"])
					X:SetTooltip("Позиция по X")
					
					X.OnValueChange = function(Self, New)
						Element["X"] = New
						
						Upd()
					end
					
					local Y = vgui.Create("DTextEntry", Position)
					Y:Dock(FILL)
					Y:SetUpdateOnType(true)
					Y:SetText(Element["Y"])
					Y:SetTooltip("Позиция по Y")
					
					Y.OnValueChange = function(Self, New)
						Element["Y"] = New

						Upd()
					end
					
					local Type = Element["Type"]
					if Type == 0 then
						
					elseif Type == 1 then
						
					elseif Type == 2 then
						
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
		
		Panel:AddItem(GOLU.UI.Enum("Как рендерить \"Здоровье\"", Enum1, "hud_health"))

		Panel:AddItem(Hierarchy("Рендер \"Здоровье\"", "hud_health_render"))
		
		Panel:AddItem(GOLU.UI.Enum("Как рендерить \"Броня\"", Enum1, "hud_armor" ))
		
		Panel:AddItem(Hierarchy("Рендер \"Броня\"", "hud_armor_render"))
		
		Panel:AddItem(GOLU.UI.Enum("Как рендерить \"Патроны\"", Enum1, "hud_ammo"  ))
		
		Panel:AddItem(Hierarchy("Рендер \"Патроны\"", "hud_ammo_render"))
	end)
end)