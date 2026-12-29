local function clamp(x, min, max) return x < min and min or x > max and max or x end
local function Round(x) if x-math.floor(x)>0.5 then x=x+0.5 end return math.floor(x) end
local function HexColors(r,g,b) return format("|cff%02x%02x%02x",r*255,g*255,b*255) end
local function UnitColor(unit)
    local _,class=UnitClass(unit)
    local c=RAID_CLASS_COLORS[class]
    if c then return c.r,c.g,c.b end
    return 1,1,1
end
--参考pfui,Cartographer,Modui
local WorldMap = CreateFrame("Frame")
local otherRegion=CreateFrame("Button","MapMasterWorldOtherRegion",WorldMapFrame,"UIPanelButtonTemplate")
otherRegion:SetWidth(130) otherRegion:SetHeight(24)
otherRegion:SetPoint("LEFT",WorldMapZoneDropDown,"RIGHT",0,0)
otherRegion:SetText("传送到其它地区")
MapMaster_CreateExistingCoordinatePicker(WorldMapFrame,nil,nil,function() return "world",GetCurrentMapContinent() end,otherRegion)
WorldMap:RegisterEvent("PLAYER_ENTERING_WORLD")
WorldMap:SetScript("OnEvent", function()
    UIPanelWindows["WorldMapFrame"] = { area = "center" }

	WorldMapFrame:SetScript("OnShow", function()
		WorldMapFrame:SetAlpha(0.75)
		WorldMapFrame:SetScale(0.75)
		UpdateMicroButtons()
		PlaySound("igQuestLogOpen")
		CloseDropDownMenus()
		SetMapToCurrentZone()
		WorldMapFrame_PingPlayerPosition()
		this:EnableKeyboard(false)						--可以在世界地图状态下按键
		table.insert(UISpecialFrames, "WorldMapFrame")	--ESC提前关闭世界地图
		this:EnableMouseWheel(1)
		BlackoutWorld:Hide()
		WorldMapZoomOutButton:Hide()
		WorldMapMagnifyingGlassButton:Hide()
		this:SetClampedToScreen(true)
		
	--玩家导航箭头始终不透明、大小1.3倍
	if not this.playerModel then
		for _,v in ipairs({WorldMapFrame:GetChildren()}) do
			if v:GetFrameType() == "Model" and not v:GetName() then
				this.playerModel = v
				break
			end
		end	
	end
	this.playerModel:SetAlpha(1)
	this.playerModel:SetModelScale(1.95)
	this.playerModel:SetFrameLevel(3)
	end)

	WorldMapFrame:SetScript("OnHide", function()
		SetMapToCurrentZone()
	end)

	WorldMapFrame:SetScript("OnMouseWheel", function()
		if IsShiftKeyDown() then
			alpha = clamp(this:GetAlpha() + arg1/10, 0.1, 1.0)
			this:SetAlpha(alpha)
			this.playerModel:SetAlpha(1)
		elseif IsControlKeyDown() then
			scale = clamp(this:GetScale() + arg1/10, 0.1, 1.0)
			this:SetScale(scale)
		end
	end)

	WorldMapFrame:SetMovable(true)
	WorldMapFrame:EnableMouse(true)

	WorldMapFrame:SetAlpha(0.95)
	WorldMapFrame:SetScale(0.9)

	WorldMapFrame:ClearAllPoints()
	WorldMapFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
	WorldMapFrame:SetWidth(WorldMapButton:GetWidth()+22)
	WorldMapFrame:SetHeight(WorldMapButton:GetHeight()+100)
	UIPanelWindows["WorldMapFrame"] = nil
		
	WorldMapFrame:RegisterForDrag("LeftButton")
	WorldMapFrame:SetScript("OnDragStart", function()
		this:StartMoving()
	end)
	
	WorldMapFrame:SetScript("OnDragStop", function()
		this:StopMovingOrSizing()
		local x,y = this:GetCenter()
		local z = UIParent:GetEffectiveScale() / 2 / this:GetScale()
		x = x - GetScreenWidth() * z
		y = y - GetScreenHeight() * z
		this:ClearAllPoints()
		this:SetPoint("CENTER", "UIParent", "CENTER", x, y)
	end)
	
	--显示坐标：来自MapCoords
	if not WorldMapButton.coords then
		local r, g, b = UnitColor("player")
		WorldMapButton.coords = CreateFrame("Frame", "WorldMapButtonCoords", WorldMapFrame)
		WorldMapButton.coords.text = WorldMapButton.coords:CreateFontString(nil, "ARTWORK")
		WorldMapButton.coords.text:SetPoint("BOTTOM", WorldMapFrame, "BOTTOM", 0, 9)
		WorldMapButton.coords.text:SetFontObject(GameFontNormal)
		WorldMapButton.coords:SetScript("OnUpdate", function()
			local x, y = GetCursorPosition()
			local px, py = GetPlayerMapPosition("player")
			local scale = WorldMapFrame:GetEffectiveScale()
			x = x / scale
			y = y / scale
			local width  = WorldMapButton:GetWidth()
			local height = WorldMapButton:GetHeight()
			local centerX, centerY = WorldMapFrame:GetCenter()
			local adjustedX = (x - (centerX - (width/2))) / width
			local adjustedY = (centerY + (height/2) - y) / height
			x = (adjustedX + 0.0022) * 100
			y = (adjustedY + -0.0262) * 100

			if MouseIsOver(WorldMapButton) then
				WorldMapButton.coords.text:SetText("鼠标 "..format("%d,%d",x,y).."      "..HexColors(r, g, b).."玩家|r "..Round(px * 100)..","..Round(py * 100))
			else
				WorldMapButton.coords.text:SetText("")
			end
		end)
	end
end)

