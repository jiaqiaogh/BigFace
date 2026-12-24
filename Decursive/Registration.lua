-- Decursive standalone / BigFace registration (WoW 1.12.1)
local category="RaidToolkit"
local iconPath="Interface\\Icons\\Spell_Holy_DispelMagic"

local label
local function refresh()
    if label then
        if DCR_ENABLED then label:SetTextColor(0,1,0.4) else label:SetTextColor(0.5,0.5,0.5) end
    end
end
local function setEnabled(value)
    Dcr_Toggle(value==1 and 1 or nil)
    refresh()
end
local function showList()
    local value=DCR_ENABLED and 0 or 1
    setEnabled(value)
    if BigFace_SetModVariable and BigFace_GetModVariable then
        BigFace_SetModVariable(category,"EnableDecursive",value)
        for i=1,20 do
            local check=getglobal("ModOptionCheckButton"..i)
            if check and check.mod==category and check.variable=="EnableDecursive" then check:SetChecked(value==1 and 1 or nil) end
        end
    end
end
local function registerBigFace()
    if not ModManagement_RegisterMod or not ModManagement_RegisterCheckBox
        or not ModManagement_RegisterButton or not BigFace_GetModVariable
        or not BigFace_InfoBar_Register then return false end
    ModManagement_RegisterMod(category,"Interface\\Icons\\INV_Bijou_Orange",RAID_TOOLKIT_TITLE or "团队工具")
    ModManagement_RegisterCheckBox(category,"一键驱散",nil,"EnableDecursive",0,setEnabled)
    ModManagement_RegisterButton(category,"开启/关闭一键驱散",showList)
    ModManagement_RegisterButton(category,"优先列表",Dcr_ShowHidePriorityListUI)
    ModManagement_RegisterButton(category,"忽略列表",Dcr_ShowHideSkipListUI)
    ModManagement_RegisterButton(category,"插件设置",Dcr_ShowHideOptionsUI)
    if BigFace_GetModVariable(category,"EnableDecursive")==1 then Dcr_Toggle(1) end

    local button=CreateFrame("Button","DecursiveInfoBarButton",UIParent)
    button:SetHeight(22)
    label=button:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    label:SetPoint("CENTER",button,"CENTER",0,0)
    label:SetText("驱")
    refresh()
    button:SetWidth(math.max(1,label:GetStringWidth()))
    button:RegisterForClicks("LeftButtonUp")
    button:SetScript("OnClick",showList)
    button:SetScript("OnEnter",function()
        GameTooltip:SetOwner(button,"ANCHOR_BOTTOM")
        GameTooltip:SetText("一键驱散",0,1,0)
        GameTooltip:AddLine(DCR_ENABLED and "当前:开启" or "当前:关闭",1,1,1)
        GameTooltip:AddLine("单击启用或关闭功能",1,1,1)
        GameTooltip:Show()
        label:SetTextColor(1,1,0.5)
    end)
    button:SetScript("OnLeave",function()
        GameTooltip:Hide()
        refresh()
    end)
    BigFace_InfoBar_Register("一键驱散","RIGHT",button)
    return true
end

local function buildStandalone()
    if type(DecursiveStandaloneDB)~="table" then DecursiveStandaloneDB={} end
    local db=DecursiveStandaloneDB
    Dcr_Toggle(1)
    local icon=LittleFeature_CreateMapButton("Decursive",iconPath,"一键驱散")
    LittleFeature_EnableMapPosition(icon,db,225)
    local box=LittleFeature_CreateMenu("Decursive",icon,"一键驱散",db,245)
    box:SetWidth(244)
    local actions={
        {"一键驱散",Dcr_Clean},
        {"开启/关闭一键驱散",showList},
        {"优先列表",Dcr_ShowHidePriorityListUI},
        {"忽略列表",Dcr_ShowHideSkipListUI},
        {"插件设置",Dcr_ShowHideOptionsUI}
    }
    for i,entry in ipairs(actions) do
        local button=CreateFrame("Button","DecursiveMenuAction"..i,box,"UIPanelButtonTemplate")
        button:SetWidth(206)
        button:SetHeight(25)
        button:SetPoint("TOP",box,"TOP",0,-37-(i-1)*36)
        button:SetText(entry[1])
        local action=entry[2]
        button:SetScript("OnClick",function() action() end)
    end
    icon:SetScript("OnClick",function()
        GameTooltip:Hide()
        if box:IsShown() then box:Hide() else box:Show() end
    end)
end

function Decursive_Register()
    if not registerBigFace() then buildStandalone() end
end
