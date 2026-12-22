-- BigFace UI template v1.0 | BanzaiAlert 2026.12.21.11
local function BigFace_CreateMapButton(name, texture, title, x, y)
    local icon = CreateFrame("Button",name.."MinimapButton",Minimap)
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
        GameTooltip:AddLine("点击打开菜单，拖动调整位置",1,1,1)
        GameTooltip:Show()
    end)
    icon:SetScript("OnLeave",function() press(false) GameTooltip:Hide() end)

    return icon
end

local button = BigFace_CreateMapButton("Ones", "Interface\\Icons\\INV_Misc_Bag_01", "Ones 背包管理")
button:RegisterForDrag("LeftButton")
local menu = CreateFrame("Frame","OnesMinimapMenu",UIParent,"UIDropDownMenuTemplate")
local function toggle(frame)
    if frame:IsVisible() then frame:Hide() else frame:Show() end
end
local pending = CreateFrame("Frame")
local function options(module)
    if not module or not module.nativeOptions then return end
    pending:SetScript("OnUpdate",function()
        pending:SetScript("OnUpdate",nil)
        module:OpenMenu(button)
    end)
end
local entries = {
    {"人物背包设置",function() options(OneBag) end},
    {"银行背包设置",function() options(OneBank) end},
    {"打开/关闭钥匙包",function() OneRing:ToggleKeyRing() end},
    {"跨角色背包设置",function() options(OneView) end},
    {"打开/关闭跨角色背包",function() toggle(OneViewFrame) end},
    {"背包容量统计设置",function() toggle(BSM_Options) end},
}
local function position()
    local angle = OnesMinimapAngle or 225
    local radius = Minimap:GetWidth()/2 + 5
    button:ClearAllPoints()
    button:SetPoint("CENTER",Minimap,"CENTER",radius*cos(angle),radius*sin(angle))
end
button:SetScript("OnClick",function()
    UIDropDownMenu_Initialize(menu,function()
        for _,entry in ipairs(entries) do
            UIDropDownMenu_AddButton({text=entry[1],notCheckable=1,func=entry[2]})
        end
    end,"MENU")
    OneCore:OpenLeftMenu(menu,button)
end)
button:SetScript("OnDragStart",function()
    CloseDropDownMenus()
    button:SetScript("OnUpdate",function()
        local x,y = GetCursorPosition()
        local scale = Minimap:GetEffectiveScale()
        local cx,cy = Minimap:GetCenter()
        if cx and cy then
            OnesMinimapAngle = atan2(y/scale-cy,x/scale-cx)
            position()
        end
    end)
end)
button:SetScript("OnDragStop",function() button:SetScript("OnUpdate",nil); button:GetScript("OnMouseUp")() end)
button:RegisterEvent("PLAYER_LOGIN")
button:SetScript("OnEvent",function() position(); button:Show() end)
button:Hide()
