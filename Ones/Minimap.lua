-- Ones 2.0-2026.12.22.05: native minimap access to former commands.
local button = CreateFrame("Button", "OnesMinimapButton", Minimap)
button:SetWidth(32)
button:SetHeight(32)
button:SetFrameStrata("MEDIUM")
button:SetFrameLevel(Minimap:GetFrameLevel()+8)
button:RegisterForClicks("LeftButtonUp")
button:RegisterForDrag("LeftButton")
local icon = button:CreateTexture(nil,"ARTWORK")
icon:SetTexture("Interface\\Icons\\INV_Misc_Bag_01")
icon:SetWidth(20); icon:SetHeight(20)
icon:SetPoint("CENTER",button,"CENTER",0,0)
local border = button:CreateTexture(nil,"OVERLAY")
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
border:SetWidth(52); border:SetHeight(52)
border:SetPoint("TOPLEFT",button,"TOPLEFT",0,0)
button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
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
button:SetScript("OnDragStop",function() button:SetScript("OnUpdate",nil) end)
button:SetScript("OnEnter",function()
    GameTooltip:SetOwner(button,"ANCHOR_LEFT")
    GameTooltip:SetText("Ones 背包管理")
    GameTooltip:AddLine("点击打开菜单，拖动调整位置",1,1,1)
    GameTooltip:Show()
end)
button:SetScript("OnLeave",function() GameTooltip:Hide() end)
button:RegisterEvent("PLAYER_LOGIN")
button:SetScript("OnEvent",function() position(); button:Show() end)
button:Hide()
