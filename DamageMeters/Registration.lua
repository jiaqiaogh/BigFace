-- DamageMeters registration: BigFace RaidToolkit / standalone minimap
local category="RaidToolkit"
local iconPath="Interface\\Icons\\Ability_Warrior_SavageBlow"
local function ready()
    if not DamageMeters_Enabled then DamageMeters_On() end
end
local function toggle()
    ready()
    DamageMeters_ToggleShow()
end
local function registerBigFace()
    if not ModManagement_RegisterMod or not ModManagement_RegisterCheckBox
        or not ModManagement_RegisterButton or not BigFace_InfoBar_Register
        or not BigFace_GetModVariable then return false end
    ModManagement_RegisterMod(category,"Interface\\Icons\\INV_Bijou_Orange",RAID_TOOLKIT_TITLE or "团队工具")
    ModManagement_RegisterCheckBox(category,DAMAGE_METER_ENABLE_TEXT or "伤害统计",nil,"EnableDamageMeter",0,function(value)
        if value==1 then
            if not DamageMeters_Enabled then DamageMeters_On() end
        elseif DamageMeters_Enabled then DamageMeters_Off() end
    end)
    ModManagement_RegisterButton(category,"显示/隐藏伤害统计",toggle)
    ModManagement_RegisterButton(category,"清除伤害数据",function() ready() DamageMeters_Clear() end)
    ModManagement_RegisterButton(category,"原版设置",function()
        ready()
        if not DamageMetersFrame:IsShown() then DamageMeters_Show() end
        DamageMeters_ShowMainMenu()
    end)
    if BigFace_GetModVariable(category,"EnableDamageMeter")==1 then DamageMeters_On() end
    local button=CreateFrame("Button","DamageMetersInfoBarButton",UIParent)
    button:SetHeight(22)
    local label=button:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    label:SetPoint("CENTER",button,"CENTER")
    label:SetText("伤")
    label:SetTextColor(1,0.85,0.15)
    button:SetWidth(math.max(1,label:GetStringWidth()))
    button:RegisterForClicks("LeftButtonUp")
    button:SetScript("OnClick",toggle)
    button:SetScript("OnEnter",function()
        GameTooltip:SetOwner(button,"ANCHOR_BOTTOM")
        GameTooltip:SetText("伤害统计",1,0.85,0.15)
        GameTooltip:AddLine("单击打开或关闭统计面板",1,1,1)
        GameTooltip:Show()
        label:SetTextColor(1,1,0.5)
    end)
    button:SetScript("OnLeave",function()
        GameTooltip:Hide()
        label:SetTextColor(1,0.85,0.15)
    end)
    BigFace_InfoBar_Register("伤害统计","RIGHT",button)
    return true
end
local function standalone()
    if type(DamageMetersStandaloneDB)~="table" then DamageMetersStandaloneDB={} end
    local db=DamageMetersStandaloneDB
    ready()
    local icon=LittleFeature_CreateMapButton("DamageMeters",iconPath,"伤害统计")
    LittleFeature_EnableMapPosition(icon,db,225)
    local box=LittleFeature_CreateMenu("DamageMeters",icon,"伤害统计",db,235)
    box:SetWidth(244)
    local actions={
        {"显示/隐藏统计",toggle},
        {"清除统计",function() DamageMeters_Clear() end},
        {"暂停/继续",DamageMeters_TogglePause},
        {"切换统计类别",function() DamageMeters_CycleQuant(true,true) end},
        {"原版设置菜单",function()
            if not DamageMetersFrame:IsShown() then DamageMeters_Show() end
            DamageMeters_ShowMainMenu()
        end}
    }
    for i,entry in ipairs(actions) do
        local button=CreateFrame("Button","DamageMetersMenuAction"..i,box,"UIPanelButtonTemplate")
        button:SetWidth(206)
        button:SetHeight(25)
        button:SetPoint("TOP",box,"TOP",0,-37-(i-1)*35)
        button:SetText(entry[1])
        local action=entry[2]
        button:SetScript("OnClick",function() action() end)
    end
    icon:SetScript("OnClick",function()
        GameTooltip:Hide()
        if box:IsShown() then box:Hide() else box:Show() end
    end)
end
function DamageMeters_Register()
    if not registerBigFace() then standalone() end
end
