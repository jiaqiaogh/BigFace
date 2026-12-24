-- KLHThreatMeter: BigFace team tools and standalone minimap (WoW 1.12.1)
local category="RaidToolkit"
local mapIcon="Interface\\Icons\\Ability_Seal"
local label

local function refresh()
    if label then
        if klhtm.isenabled then
            label:SetTextColor(0,1,0.4)
        else
            label:SetTextColor(0.5,0.5,0.5)
        end
    end
end

local function setEnabled(value)
    local active=(value==1)
    klhtm.isenabled=active
    if KLHTM_Frame and KLHTM_SetVisible then
        KLHTM_SetVisible(active)
    end
    refresh()
end

local function toggle()
    local value=klhtm.isenabled and 0 or 1
    setEnabled(value)
    if BigFace_SetModVariable and BigFace_GetModVariable then
        BigFace_SetModVariable(category,"EnableKTM",value)
        for i=1,20 do
            local check=getglobal("ModOptionCheckButton"..i)
            if check and check.mod==category and check.variable=="EnableKTM" then
                check:SetChecked(value==1 and 1 or nil)
            end
        end
    end
end

local function showSettings()
    if KLHTM_ToggleOptionsGui then KLHTM_ToggleOptionsGui() end
end

local function registerBigFace()
    if not ModManagement_RegisterMod or not ModManagement_RegisterCheckBox
        or not ModManagement_RegisterButton or not BigFace_GetModVariable
        or not BigFace_SetModVariable or not BigFace_InfoBar_Register then return false end
    ModManagement_RegisterMod(category,"Interface\\Icons\\INV_Bijou_Orange",RAID_TOOLKIT_TITLE or "团队工具")
    ModManagement_RegisterCheckBox(category,"仇恨统计",nil,"EnableKTM",0,setEnabled)
    ModManagement_RegisterButton(category,"开启/关闭仇恨统计",toggle)
    ModManagement_RegisterButton(category,"插件设置",showSettings)
    setEnabled(BigFace_GetModVariable(category,"EnableKTM")==1 and 1 or 0)

    local button=CreateFrame("Button","KLHThreatMeterInfoBarButton",UIParent)
    button:SetHeight(22)
    label=button:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    label:SetPoint("CENTER",button,"CENTER",0,0)
    label:SetText("仇")
    button:SetWidth(math.max(1,label:GetStringWidth()))
    refresh()
    button:RegisterForClicks("LeftButtonUp")
    button:SetScript("OnClick",toggle)
    button:SetScript("OnEnter",function()
        GameTooltip:SetOwner(button,"ANCHOR_BOTTOM")
        GameTooltip:SetText("仇恨统计",0,1,0.4)
        GameTooltip:AddLine(klhtm.isenabled and "当前:开启" or "当前:关闭",1,1,1)
        GameTooltip:AddLine("单击启用或关闭功能",1,1,1)
        GameTooltip:Show()
        label:SetTextColor(1,1,0.5)
    end)
    button:SetScript("OnLeave",function()
        GameTooltip:Hide()
        refresh()
    end)
    BigFace_InfoBar_Register("仇恨统计","RIGHT",button)
    return true
end

local function standalone()
    if type(KLHTMStandaloneDB)~="table" then KLHTMStandaloneDB={} end
    local db=KLHTMStandaloneDB
    local icon=LittleFeature_CreateMapButton("KLHThreatMeter",mapIcon,"仇恨统计")
    LittleFeature_EnableMapPosition(icon,db,225)
    local menu=LittleFeature_CreateMenu("KLHThreatMeter",icon,"仇恨统计",db,185)
    menu:SetWidth(244)
    local actions={
        {"开启/关闭仇恨统计",toggle},
        {"显示/隐藏统计窗口",function()
            if klhtm.isenabled then
                KLHTM_SetVisible(not KLHTM_Frame:IsShown())
            end
        end},
        {"插件设置",showSettings}
    }
    for i,entry in ipairs(actions) do
        local button=CreateFrame("Button","KLHTMMenuAction"..i,menu,"UIPanelButtonTemplate")
        button:SetWidth(206)
        button:SetHeight(25)
        button:SetPoint("TOP",menu,"TOP",0,-37-(i-1)*36)
        button:SetText(entry[1])
        local action=entry[2]
        button:SetScript("OnClick",function() action() end)
    end
    icon:SetScript("OnClick",function()
        GameTooltip:Hide()
        if menu:IsShown() then menu:Hide() else menu:Show() end
    end)
end

local startup=CreateFrame("Frame")
startup:RegisterEvent("PLAYER_LOGIN")
startup:SetScript("OnEvent",function()
    startup:UnregisterAllEvents()
    if not registerBigFace() then standalone() end
end)
