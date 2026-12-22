-- BigFace UI template v1.0 | BanzaiAlert 2026.12.21.11
local function BigFace_CreateMapButton(name, texture, title, x, y)
    local icon = CreateFrame("Button",name.."MapButton",Minimap)
    icon:SetWidth(32)
    icon:SetHeight(32)
    icon:SetFrameStrata("DIALOG")
    icon:SetFrameLevel(Minimap:GetFrameLevel()+8)
    icon:SetPoint("CENTER",Minimap,"CENTER",x or -56,y or -56)
    icon:RegisterForClicks("LeftButtonUp")
    local face = icon:CreateTexture(nil,"ARTWORK")
    face:SetTexture(texture)
    face:SetWidth(21)
    face:SetHeight(21)
    local function press(down)
        local offset=down and 1 or 0
        local shade=down and 0.75 or 1
        face:ClearAllPoints()
        face:SetPoint("CENTER",icon,"CENTER",offset,-offset)
        face:SetVertexColor(shade,shade,shade)
    end
    local function release() press(false) end
    release()
    icon:SetScript("OnMouseDown",function()
        if arg1=="LeftButton" then press(true) end
    end)
    icon:SetScript("OnMouseUp",release)
    icon:SetScript("OnHide",release)
    local rim = icon:CreateTexture(nil,"OVERLAY")
    rim:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    rim:SetWidth(54)
    rim:SetHeight(54)
    rim:SetPoint("TOPLEFT",icon,"TOPLEFT",0,0)
    icon:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    icon:SetScript("OnEnter",function()
        GameTooltip:SetOwner(icon,"ANCHOR_LEFT")
        GameTooltip:SetText(title)
        GameTooltip:AddLine("左键打开或关闭设置菜单",1,1,1)
        GameTooltip:Show()
    end)
    icon:SetScript("OnLeave",function() press(false) GameTooltip:Hide() end)

    return icon
end
