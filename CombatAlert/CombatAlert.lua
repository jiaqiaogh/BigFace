local alertFrame = CreateFrame("Frame") alertFrame:Hide() alertFrame.Bg = alertFrame:CreateTexture(nil, "BACKGROUND") alertFrame.Bg:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight") alertFrame.Bg:SetBlendMode("ADD") alertFrame.Bg:SetPoint("TOP", "UIParent", 0, -160) alertFrame.Bg:SetWidth(200) alertFrame.Bg:SetHeight(40) alertFrame.Bg:SetVertexColor(1, 1, 1, 0.5) alertFrame.text = alertFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal") alertFrame.text:SetFont(STANDARD_TEXT_FONT, 40) alertFrame.text:SetPoint("TOP", "UIParent", 0, -168) alertFrame:SetScript("OnUpdate", function() this.timer = this.timer + 0.03 if (this.timer > this.totalTime) then this:Hide() end if (this.timer <= 0.5) then this:SetAlpha(this.timer * 2) elseif (this.timer > 2) then this:SetAlpha(1-this.timer/this.totalTime) end end) alertFrame:SetScript("OnShow", function() this.totalTime = 3.2 this.timer = 0 end) local function showAlert(entering)
    if entering then
        alertFrame.text:SetText("进入战斗")
        alertFrame.text:SetTextColor(1,0,0)
    else
        alertFrame.text:SetText("脱离战斗")
        alertFrame.text:SetTextColor(0,1,0)
    end
    alertFrame:Hide()
    alertFrame:SetAlpha(0)
    alertFrame:Show()
end
alertFrame:SetScript("OnEvent",function() showAlert(event=="PLAYER_REGEN_DISABLED") end)
local function setEnabled(arg)
    if arg == 1 then alertFrame:RegisterEvent("PLAYER_REGEN_ENABLED") alertFrame:RegisterEvent("PLAYER_REGEN_DISABLED") else alertFrame:UnregisterEvent("PLAYER_REGEN_ENABLED") alertFrame:UnregisterEvent("PLAYER_REGEN_DISABLED") end
end
local loader=CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent",function()
    CombatAlertSettings=CombatAlertSettings or {}
    local db=CombatAlertSettings
    if db.enabled==nil then db.enabled=1 end
    setEnabled(db.enabled)
    local function change(v)
        db.enabled=v
        setEnabled(v)
    end
    local texture="Interface\\Icons\\Ability_Warrior_BattleShout"
    if ModManagement_RegisterMod and ModManagement_RegisterCheckBox and ModManagement_RegisterButton and BigFace_SetModVariable and BigFace_Config then
        ModManagement_RegisterMod("CombatAlert",texture,"状态提醒","",nil)
        ModManagement_RegisterCheckBox("CombatAlert","状态提醒",nil,"enabled",db.enabled,change)
        BigFace_SetModVariable("CombatAlert","enabled",db.enabled)
        ModManagement_RegisterButton("CombatAlert","进入战斗",function() showAlert(true) end)
        ModManagement_RegisterButton("CombatAlert","脱离战斗",function() showAlert(false) end)
    else
        local icon=LittleFeature_CreateMapButton("CombatAlert",texture,"状态提醒")
        LittleFeature_EnableMapPosition(icon,db,225)
        local checks={enabled=db.enabled==1}
        local box,option=LittleFeature_CreateMenu("CombatAlert",icon,"状态提醒",checks,160)
        option("enabled","状态提醒",-43,function(v) change(v and 1 or 0) end)
        local function testButton(name,label,y,entering)
            local button=CreateFrame("Button",name,box,"UIPanelButtonTemplate")
            button:SetWidth(124)
            button:SetHeight(25)
            button:SetPoint("TOPLEFT",box,"TOPLEFT",18,y)
            button:SetText(label)
            button:SetScript("OnClick",function() showAlert(entering) end)
        end
        testButton("CombatAlertTestEnter","进入战斗",-77,true)
        testButton("CombatAlertTestLeave","脱离战斗",-108,false)
        icon:SetScript("OnClick",function()
            GameTooltip:Hide()
            if box:IsShown() then box:Hide() else box:Show() end
        end)
    end
end)
