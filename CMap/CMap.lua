local elapsed = 0
local rotating = {}

local function CRotateTexture(self, change)
	self.angle = self.angle - change
	if self.angle < 0 then self.angle = self.angle + 360 end
	if self.angle > 360 then self.angle = self.angle - 360 end
	local s = math.sin(math.rad(self.angle))
	local c = math.cos(math.rad(self.angle))
	self:SetTexCoord(0.5-s, 0.5+c, 0.5+c, 0.5+s, 0.5-c, 0.5-s, 0.5+s, 0.5-c)
end

local function CCreateBorder(path, scale, r, g, b, a, speed)
	local texture = Minimap:CreateTexture()
	texture:SetBlendMode("ADD")
	texture:SetTexture(path)
	texture:SetWidth(180 * scale)
	texture:SetHeight(180 * scale)
	texture:SetVertexColor(r, g, b)
	texture:SetAlpha(a)
	texture:SetPoint("CENTER", Minimap, "CENTER", 0, 0)
	texture:SetDrawLayer("ARTWORK")
	texture:Show()
	if speed then
		texture.angle = 0
		rotating[texture] = speed
	end
end

local function CMap_OnUpdate()
	elapsed = elapsed + arg1
	if elapsed >= 1/60 then
		for texture, speed in pairs(rotating) do
			CRotateTexture(texture, speed * elapsed)
		end
		elapsed = 0
	end
end

local function CMap_OnEvent()
	this:UnregisterEvent("PLAYER_ENTERING_WORLD")
	MinimapBorder:Hide()
	MinimapBorderTop:Hide()
	MinimapToggleButton:Hide()
	GameTimeFrame:Hide()
	MinimapZoneText:Hide()
	MinimapZoomIn:Hide()
	MinimapZoomOut:Hide()
	Minimap:SetMaskTexture("Textures\\MinimapMask")
	CCreateBorder("SPELLS\\AURARUNE256.BLP", 1.4, 0.3098039215686275, 0.4784313725490196, 1, 1, -16)
	CCreateBorder("SPELLS\\AuraRune_A.blp", 2.1, 0.196078431372549, 0.2901960784313725, 1, 0.3799999952316284, 4)
	CCreateBorder("SPELLS\\T_VFX_HERO_CIRCLE.BLP", 1.6, 0, 0.2235294117647059, 1, 0.3)
	this:SetScript("OnUpdate", CMap_OnUpdate)
end

local frame = CreateFrame("Frame", "CMap_Main")
frame:SetScript("OnEvent", CMap_OnEvent)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
