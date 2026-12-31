local function Round(num)
			local idp = num > 3 and 0 or 1
			local mult = 10^(idp or 0)

			return math.floor(num * mult + 0.5) / mult
		end

local simulatedCast
local function GetCastInfo(name)
			local cast = simulatedCast or EUF_GetCast(name)
			if not cast then return end

			local timeEnd, timeStart = cast.timeEnd, cast.timeStart
			local getTime = GetTime()

			if getTime < timeEnd then
				local t = timeEnd - getTime
				local timer = Round(t)
				local maxValue = timeEnd - timeStart
				local value, sparkPosition

				if cast.inverse then
					value = mod(t, timeEnd - timeStart)
					sparkPosition = t / (timeEnd - timeStart)
				else
					value = mod((getTime - timeStart), timeEnd - timeStart)
					sparkPosition = (getTime - timeStart) / (timeEnd - timeStart)
				end

				if sparkPosition < 0 then
					sparkPosition = 0
				end

				return cast, value, maxValue, sparkPosition, timer
			end
		end

local castbar = CreateFrame("StatusBar", "Focus_TargetCastingBar", TargetFrame)
castbar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
castbar:SetStatusBarColor(1, 1, 0)
castbar:SetHeight(16)
castbar:SetWidth(120)
castbar:SetPoint("TOPLEFT", TargetFrame,"TOPLEFT" , 7, -24)
castbar:SetValue(0)
castbar:Hide()

castbar.spark = castbar:CreateTexture("Focus_TargetCastingBarSpark", "OVERLAY")
castbar.spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
castbar.spark:SetHeight(26)
castbar.spark:SetWidth(26)
castbar.spark:SetBlendMode("ADD")


castbar.text = castbar:CreateFontString("Focus_TargetCastingBarText", "OVERLAY")
castbar.text:SetTextColor(1, 1, 1)
castbar.text:SetFont(STANDARD_TEXT_FONT, 12,  'OUTLINE')
castbar.text:SetShadowColor(0, 0, 0)
castbar.text:SetPoint("CENTER", castbar, 0, 0)
castbar.text:SetText("Drain Life")

castbar.timer = castbar:CreateFontString("Focus_TargetCastingBarTimer", "OVERLAY")
castbar.timer:SetTextColor(1, 1, 1)
castbar.timer:SetFont(STANDARD_TEXT_FONT, 12,  'OUTLINE')
castbar.timer:SetShadowColor(0, 0, 0)
castbar.timer:SetPoint("LEFT", castbar.text,"RIGHT" , 0, 0)
castbar.timer:SetText("2.0")

castbar.icon = castbar:CreateTexture("Focus_TargetCastingBarIcon", "OVERLAY", nil, 7)
castbar.icon:SetWidth(18)
castbar.icon:SetHeight(18)
castbar.icon:SetPoint("LEFT", castbar, -25, 0)
castbar.icon:SetTexture("Interface\\Icons\\Spell_shadow_lifedrain02")



local function CastingBarOnUpdate()
    if not UnitExists("target") then castbar:Hide(); TargetName:Show(); return end
	if simulatedCast and GetTime() >= simulatedCast.timeEnd then simulatedCast=nil end
	local cast, value, maxValue, sparkPosition, timer = GetCastInfo(UnitName("target"))

	if cast and cast.calibrating then
		TargetName:Hide()
		castbar:SetMinMaxValues(0, 1)
		castbar:SetValue(0)
		castbar.spark:Hide()
		castbar.timer:Hide()
		castbar.text:SetText('正在校对施法时间')
		castbar.icon:SetTexture(cast.icon)
		castbar:Show()
	elseif cast then
		TargetName:Hide()
		castbar.spark:Show()
		castbar.timer:Show()
		castbar:SetMinMaxValues(0, maxValue)
		castbar:SetValue(value)
		castbar.spark:SetPoint("CENTER", castbar, "LEFT", sparkPosition * castbar:GetWidth(), 0)
		castbar.timer:SetText(timer)



		if not castbar:IsVisible() or castbar.text:GetText() ~= cast.spell then
			castbar.text:SetText(cast.spell)
			castbar.icon:SetTexture(cast.icon)


			UIFrameFadeIn(castbar, 0.1)
		end
	else
		TargetName:Show()
		castbar:Hide()
	end
end

local shouldRegister = true
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_TARGET_CHANGED")
f:SetScript("OnEvent", function()
 simulatedCast=nil

	if TargetFrame:IsVisible() then
        if shouldRegister then
            f:SetScript("OnUpdate", CastingBarOnUpdate)
            shouldRegister = false
        end
    else
        f:SetScript("OnUpdate", nil)
        castbar:Hide(); TargetName:Show()
        shouldRegister = true
    end
end)

function EUF_SimulateTargetCast()
 ConsoleExec("CombatDamage 1")
 if not UnitExists("target") then return end
 local now=GetTime()
 simulatedCast={spell="寒冰箭",icon="Interface\\Icons\\Spell_frost_frostbolt02",timeStart=now,timeEnd=now+3}
 f:SetScript("OnUpdate",CastingBarOnUpdate)
 shouldRegister=false
 CastingBarOnUpdate()
end
