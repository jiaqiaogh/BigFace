-- Reused BigFace UI template v1.0 (BanzaiAlert menu), with MapMaster menu actions.
function MapMaster_CreateMenu(name, icon, caption, db, height)
    local box = CreateFrame("Frame",name.."Menu",UIParent)
    box:Hide()
    box:SetFrameStrata("DIALOG")
    box:SetWidth(290)
    box:SetHeight(height or 304)
    box:SetPoint("TOPRIGHT",icon,"BOTTOMLEFT",0,0)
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
    table.insert(UISpecialFrames,name.."Menu")
    local title=box:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    title:SetPoint("TOPLEFT",box,"TOPLEFT",18,-16)
    title:SetText(caption)
    local close=CreateFrame("Button",name.."Close",box,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",box,"TOPRIGHT",-3,-3)
    close:SetScript("OnClick",hideMenu)
    return box
end

function MapMaster_BuildMinimap()
    local icon=MapMaster_CreateMapButton("MapMaster","Interface\\Icons\\INV_Misc_Map_01","地图大师")
    MapMaster_EnableMapPosition(icon,MapMasterDB,225)
    local box=MapMaster_CreateMenu("MapMaster",icon,"地图大师",MapMasterDB,185)
    local function action(label,y,callback)
        local b=CreateFrame("Button",nil,box,"UIPanelButtonTemplate")
        b:SetWidth(215) b:SetHeight(25)
        b:SetPoint("TOP",box,"TOP",0,y)
        b:SetText(label)
        b:SetScript("OnClick",function() box:Hide();callback() end)
    end
    action("世界地图",-43,function() ToggleWorldMap() end)
    action("副本地图",-74,function() Atlas_Toggle() end)
    action("快速传送（开／关）",-105,function() MapMaster_ToggleTeleportList() end)
    action("插件设置",-136,function() AtlasOptions_Toggle() end)
    icon:RegisterForClicks("LeftButtonUp","RightButtonUp")
    icon:SetScript("OnClick",function()
        GameTooltip:Hide()
        if arg1=="RightButton" then
            if box:IsShown() then box:Hide() else box:Show() end
        else
            MapMaster_ToggleTeleportList()
        end
    end)
end
