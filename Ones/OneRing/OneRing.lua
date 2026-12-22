--$Id: OneRing.lua 12749 2006-10-03 02:19:17Z kergoth $
OneRing = OneCore:NewModule("OneRing")
local L = OneCore:GetRingLocale()

function OneRing:OnInitialize()
    
    -- OneRingFrameName:ClearAllPoints()
    -- OneRingFrameName:SetPoint("TOPLEFT", "OneRingFrame", "TOPLEFT", 58, -9)
	OneRingFrameName:SetText(L["Keyring"])
    OneRingFrameConfigButton:Hide()
	OneRingFramePackUpButton:Hide()--隐藏多余的整理按钮
    OneRingFrameBagButton:Hide()
    OneRingFrameMoneyFrame:Hide()
    
	self.fBags = {-2}
    self.rBags = {-2}

    self.frame = OneRingFrame
	self.frame.handler = self
    self.frame.bags = {}
    
    self:LoadProfile("OneRingDB")
end

function OneRing:OnEnable()
   	self:BindEvent("BAG_UPDATE",			  function() self:UpdateBag(arg1) end)
	self:BindEvent("BAG_UPDATE_COOLDOWN",	  function() self:UpdateBag(arg1) end)
    
    self:BindHook("ToggleKeyRing")
end

function OneRing:OnCustomShow()
    if not OneBag.frame:IsVisible() then 
        this:ClearAllPoints() 
        this:SetPoint("CENTER", UIParent, "CENTER", 0, 0) 
    else 
        this:ClearAllPoints() 
        this:SetPoint("BOTTOMLEFT", OneBagFrame, "TOPLEFT", 0, 8) 
    end
end

function OneRing:OnCustomHide()
end

function OneRing:GetDefaults()
    if not self.defaults then
        self.defaults = {
            cols = 4,
            scale = 1,
            alpha = 1,
            colors = {
                mouseover 	= {r = 0, g = .7, b = 1},
                ammo 		= {r = 1, g = 1, b = 0},
                soul 		= {r = .5, g = .5, b = 1}, 
                prof 		= {r = 1, g = 0, b = 1},
                bground     = {r = 0, g = 0, b = 0, a = .45},
                glow        = false,
                rarity 		= true,
            },
            show = {
                ['*'] = true
            },
            strata = 3,
            locked = false,
            clamped = true,
            bagBreak = false,
        }
    end
    
    return self.defaults
end

function OneRing:ToggleKeyRing()
    if self.frame:IsVisible() then self.frame:Hide() else self.frame:Show() end
end

local startup = CreateFrame("Frame")
startup:RegisterEvent("PLAYER_LOGIN")
startup:SetScript("OnEvent", function()
    startup:UnregisterEvent("PLAYER_LOGIN")
    OneRing:OnInitialize()
    OneRing:OnEnable()
    OneRing.active = true
end)
