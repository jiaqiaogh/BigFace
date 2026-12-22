local alertFrame = CreateFrame("Frame") alertFrame:Hide() alertFrame.Bg = alertFrame:CreateTexture(nil, "BACKGROUND") alertFrame.Bg:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight") alertFrame.Bg:SetBlendMode("ADD") alertFrame.Bg:SetPoint("TOP", "UIParent", 0, -160) alertFrame.Bg:SetWidth(200) alertFrame.Bg:SetHeight(40) alertFrame.Bg:SetVertexColor(1, 1, 1, 0.5) alertFrame.text = alertFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal") alertFrame.text:SetFont(STANDARD_TEXT_FONT, 40) alertFrame.text:SetPoint("TOP", "UIParent", 0, -168) alertFrame:SetScript("OnUpdate", function() this.timer = this.timer + 0.03 if (this.timer > this.totalTime) then this:Hide() end if (this.timer <= 0.5) then this:SetAlpha(this.timer * 2) elseif (this.timer > 2) then this:SetAlpha(1-this.timer/this.totalTime) end end) alertFrame:SetScript("OnShow", function() this.totalTime = 3.2 this.timer = 0 end) alertFrame:SetScript("OnEvent", function() if (event == "PLAYER_REGEN_DISABLED") then this.text:SetText("进入战斗") this.text:SetTextColor(1, 0, 0) elseif (event == "PLAYER_REGEN_ENABLED") then this.text:SetText("离开战斗") this.text:SetTextColor(0, 1, 0) end this:Show() end)
local function setEnabled(arg)
    if arg == 1 then alertFrame:RegisterEvent("PLAYER_REGEN_ENABLED") alertFrame:RegisterEvent("PLAYER_REGEN_DISABLED") else alertFrame:UnregisterEvent("PLAYER_REGEN_ENABLED") alertFrame:UnregisterEvent("PLAYER_REGEN_DISABLED") end
end
local loader=CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent",function()
    CombatAlertSettings=CombatAlertSettings or {}
    LittleFeature_RegisterOptions("LittleFeatureCombatAlert","战斗状态提醒",CombatAlertSettings,{
        {"enabled","战斗状态提醒",1,setEnabled}
    })
end)
