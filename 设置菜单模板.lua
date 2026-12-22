-- BigFace UI template v1.0 | BanzaiAlert 2026.12.21.11
local function BigFace_CreateMenu(name, icon, caption, db, height)
    local box = CreateFrame("Frame",name.."Menu",UIParent)
    box:Hide()
    box:SetFrameStrata("DIALOG")
    box:SetWidth(242)
    box:SetHeight(height or 304)
    box:SetPoint("TOPRIGHT",icon,"BOTTOMLEFT",0,0)
    -- 仅在菜单打开时接收外部点击，按钮和菜单均在此层上方。
    local outside=CreateFrame("Frame",nil,UIParent)
    outside:Hide()
    outside:SetFrameStrata("HIGH")
    outside:SetAllPoints(UIParent)
    outside:EnableMouse(true)
    local function hideMenu() box:Hide() end
    outside:SetScript("OnMouseDown",hideMenu)
    box:SetScript("OnShow",function() outside:Show() end)
    box:SetScript("OnHide",function() outside:Hide() end)
    box:SetClampedToScreen(true)
    box:EnableMouse(true)
    box:SetBackdrop({
        bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
        tile=true,tileSize=32,edgeSize=16,
        insets={left=4,right=4,top=4,bottom=4}
    })
    table.insert(UISpecialFrames,"BanzaiAlertMenu")
    local title=box:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    title:SetPoint("TOPLEFT",box,"TOPLEFT",18,-16)
    title:SetText(caption)
    local close=CreateFrame("Button",name.."Close",box,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",box,"TOPRIGHT",-3,-3)
    close:SetScript("OnClick",hideMenu)

    local function option(key,label,y,onChange)
        local b=CreateFrame("CheckButton",name.."Option"..key,box,"UICheckButtonTemplate")
        b:SetPoint("TOPLEFT",box,"TOPLEFT",13,y)
        b:SetWidth(26)
        b:SetHeight(26)
        getglobal(b:GetName().."Text"):SetText(label)
        b:SetHitRectInsets(0,-164,0,0)
        b:SetChecked(db[key])
        b:SetScript("OnClick",function()
            db[key]=not db[key]
            b:SetChecked(db[key])
            if onChange then onChange(db[key]) end
        end)
    end
    icon:SetScript("OnClick",function()
        GameTooltip:Hide()
        if box:IsShown() then box:Hide() else box:Show() end
    end)
    return box, option
end
