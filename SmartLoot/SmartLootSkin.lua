-- SmartLoot 皮肤模块
local _G = getfenv(0)

local backdrop = {
    bgFile = "Interface\\ChatFrame\\ChatFrameBackground", tile = true, tileSize = 16,
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 16,
    insets = {left = 4, right = 4, top = 4, bottom = 4},
}

local gradientOn = {"VERTICAL", .1, .1, .1, 0, .25, .25, .25, 1}
local gradientOff = {"VERTICAL", 0, 0, 0, 1, 0, 0, 0, 1}

-- 简化为硬编码的默认值
local skinDefaults = {
    BackdropBorder = {r = 0.5, g = 0.5, b = 0.5, a = 1},
    Backdrop = {r = 0, g = 0, b = 0, a = 0.9},
    FadeHeight = {enable = false, value = 500, force = false},
    Gradient = true,
}

function SmartLoot:Skin(frame, header, bba, ba, fh, bd)
    if not frame then return end
    
    frame:SetBackdrop(bd or backdrop)
    frame:SetBackdropBorderColor(skinDefaults.BackdropBorder.r or .5, skinDefaults.BackdropBorder.g or .5, skinDefaults.BackdropBorder.b or .5, bba or skinDefaults.BackdropBorder.a or 1)
    frame:SetBackdropColor(skinDefaults.Backdrop.r or 0, skinDefaults.Backdrop.g or 0, skinDefaults.Backdrop.b or 0, ba or skinDefaults.Backdrop.a or .9)

    if not frame.tfade then frame.tfade = frame:CreateTexture(nil, "BORDER") end
    frame.tfade:SetTexture("Interface\\ChatFrame\\ChatFrameBackground")

    if skinDefaults.FadeHeight.enable and (skinDefaults.FadeHeight.force or not fh) then 
        fh = skinDefaults.FadeHeight.value <= math.ceil(frame:GetHeight()) and skinDefaults.FadeHeight.value or math.ceil(frame:GetHeight())
    end 

    frame.tfade:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4)
    if fh then frame.tfade:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -4, -fh)
    else frame.tfade:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -4, 4) end

    frame.tfade:SetBlendMode("ADD")
    frame.tfade:SetGradientAlpha(unpack(skinDefaults.Gradient and gradientOn or gradientOff)) 
    frame.tfade:Hide()
    
    if header and _G[frame:GetName().."Header"] then
        _G[frame:GetName().."Header"]:Hide()
        _G[frame:GetName().."Header"]:SetPoint("TOP", frame, "TOP", 0, 7)
    end
    
end

function SmartLoot:QualityBorder(button)
    local frame = button.wrapper or button
    local border = frame:CreateTexture(button:GetName() .. "QualBorder", "OVERLAY")
    border:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    border:SetBlendMode("ADD")
    border:SetAlpha(0.5)
    border:SetHeight(button:GetHeight()*1.8)
    border:SetWidth(button:GetWidth()*1.8)
    border:SetPoint("CENTER", frame, "CENTER", 0, 1)
    border:Hide()
    return border
end

function SmartLoot:QualityBorderResize(frame, hmult, ymult, hoff, yoff)
    local border = _G[frame:GetName().."QualBorder"]
    local width, height = frame:GetWidth(), frame:GetHeight()
    border:SetHeight(height*(ymult or 1.62))
    border:SetWidth(width*(hmult or 1.69))
    border:SetPoint("CENTER", frame, "CENTER", hoff or 5, yoff or 1)
end

function SmartLoot:BackdropFrame(frame, bgcolor, bordercolor)
    frame:SetBackdrop(  {   bgFile = "Interface/Tooltips/UI-Tooltip-Background",
                                        edgeFile = "Interface/Tooltips/UI-Tooltip-Border", 
                                        tile = true, tileSize = 32, edgeSize = 15, 
                                        insets = { left = 4, right = 4, top = 4, bottom = 4 }})
    frame:SetBackdropColor(unpack(bgcolor))
    frame:SetBackdropBorderColor(unpack(bordercolor))
end

function SmartLoot:ItemButtonWrapper(button, woff, hoff, edgesize, borderinset)
    local wrapper = button.wrapper or CreateFrame("Frame", button:GetName().."Wrapper", button)
    wrapper:SetWidth(button:GetWidth()+(woff or 10))
    wrapper:SetHeight(button:GetHeight()+(hoff or 10))
    wrapper:ClearAllPoints()
    wrapper:SetPoint("CENTER", button, "CENTER")
    self:Skin(wrapper)
    if edgesize then
        local backdrop = wrapper:GetBackdrop()
        backdrop.edgeSize = edgesize
        wrapper:SetBackdrop(backdrop)
    end
    wrapper:SetBackdropColor(1, 1, 1, 0)
    wrapper:SetBackdropBorderColor(.7, .7, .7, 1)
    wrapper:Show()
    return wrapper
end