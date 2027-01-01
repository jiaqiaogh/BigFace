TargetFrame.TargetHitIndicator = TargetFrame:CreateFontString("TargetHitIndicator", "OVERLAY")
TargetFrame.TargetHitIndicator:SetFontObject(NumberFontNormalHuge)
TargetFrame.TargetHitIndicator:SetPoint( "BOTTOM", TargetFrame, "TOP", 50, 0)

function EUF_TargetInfo_OnLoad()
 this:RegisterEvent("PLAYER_TARGET_CHANGED")
 this:RegisterEvent("PLAYER_ENTERING_WORLD")
	CombatFeedback_Initialize(TargetHitIndicator, 30)
    this:RegisterEvent("UNIT_COMBAT")
end
function EUF_TargetInfo_OnEvent(event)
 EUF_TargetInfo:SetText(EUF_GetUnitInfoString("target",1,1,1,1,1))
	if ( event == "UNIT_COMBAT" ) then
		if ( arg1 == "target" ) then
			CombatFeedback_OnCombatEvent(arg2, arg3, arg4, arg5)
			-- Native feedback handles damage, healing, energize and critical size.
			-- Match spell failure text to the world combat text where identifiable.
			if arg2 == "RESIST" or (arg2 == "WOUND" and arg4 == 0 and arg3 == "RESIST") then
				this.feedbackText:SetTextColor(1, 1, 0)
			elseif arg2 ~= "HEAL" and arg2 ~= "ENERGIZE" and tonumber(arg5) and tonumber(arg5) > 0 then
				this.feedbackText:SetTextColor(1, 1, 0)
			end
		end
		return
	end
end

function EUF_TargetInfo_Update(elapsed)
	if this.feedbackStartTime then
		CombatFeedback_OnUpdate(elapsed)
	end
end;

function EUF_GetUnitInfoString(unit, withLevel, withLevelTag, withRace, withClass, withElite)
	local tempstring = "";
	local isElite = 0;
	if (withLevel == 1) then
		local level= UnitLevel(unit);	
		if ( not (level and level >= 1)) then
			level = "??";
		end
		if (withLevelTag == 1) then
			level = string.format(EUF_TEXT_LEVELTAG, level);
		end
		tempstring = tempstring .. level .. " ";
	end
	
	if (withElite == 1) then
		local unitclf = UnitClassification(unit);
		if (unitclf and unitclf ~= "normal" and UnitHealth(unit) > 0) then
			isElite = 1;
			if (unitclf == "elite") then
				tempstring = tempstring .. EUF_TEXT_ELITE .. " ";
			elseif (unitclf == "worldboss") then
				tempstring = tempstring .. "|cffffffff" .. EUF_TEXT_WORLDBOSS .. "|r ";
			elseif (unitclf == "rare") then
				tempstring = tempstring .. "|cffffffff" .. EUF_TEXT_RARE .. "|r ";
			elseif (unitclf == "rareelite") then
				tempstring = tempstring .. "|cffffffff" .. EUF_TEXT_RAREELITE .. "|r ";
			end
		end
	end

	if (withRace == 1 and isElite == 0) then
		if (UnitRace(unit) and UnitIsPlayer(unit)) then
			tempstring = tempstring .. UnitRace(unit) .. " ";
		elseif (UnitPlayerControlled(unit)) then
			if (UnitCreatureFamily(unit)) then
				tempstring = tempstring .. UnitCreatureFamily(unit) .. " ";
			end
		else
			if (UnitCreatureType(unit)) then
				tempstring = tempstring .. UnitCreatureType(unit) .. " ";
			end
		end
	end

	if (withClass == 1) then
		local class = UnitClass(unit);
		if class then
			tempstring = tempstring .. class;
		end
	end

	return tempstring;
end

-- Target facing error: shake the complete TargetFrame and pulse a red overlay.
-- Keep the existing target layout, health/mana colors and names unchanged.
local EUF_FacingAlert = CreateFrame("Frame", nil, UIParent)
local EUF_FacingAlertOverlay = CreateFrame("Frame", nil, TargetFrame)
EUF_FacingAlertOverlay:SetAllPoints(TargetFrame)
EUF_FacingAlertOverlay:SetFrameLevel(TargetFrame:GetFrameLevel() + 15)
EUF_FacingAlertOverlay:EnableMouse(false)
local EUF_FacingAlertRed = EUF_FacingAlertOverlay:CreateTexture(nil, "OVERLAY")
EUF_FacingAlertRed:SetAllPoints(EUF_FacingAlertOverlay)
EUF_FacingAlertRed:SetTexture(1, 0, 0)
EUF_FacingAlertRed:SetBlendMode("ADD")
EUF_FacingAlertOverlay:Hide()

local EUF_FacingAlertPoints = {}
local EUF_FacingAlertActive = false
local EUF_FacingAlertShaking = false
local EUF_FacingAlertStart = 0

local function EUF_FacingAlertSavePoints()
 EUF_FacingAlertPoints = {}
 for i = 1, TargetFrame:GetNumPoints() do
  local point, relative, relativePoint, x, y = TargetFrame:GetPoint(i)
  table.insert(EUF_FacingAlertPoints, {point, relative, relativePoint, x or 0, y or 0})
 end
end

local function EUF_FacingAlertMove(offset)
 if table.getn(EUF_FacingAlertPoints) == 0 then return end
 TargetFrame:ClearAllPoints()
 for _, p in ipairs(EUF_FacingAlertPoints) do
  TargetFrame:SetPoint(p[1], p[2] or UIParent, p[3] or p[1], p[4] + offset, p[5])
 end
end

local function EUF_FacingAlertStop()
 if EUF_FacingAlertShaking then EUF_FacingAlertMove(0) end
 EUF_FacingAlertActive = false
 EUF_FacingAlertShaking = false
 EUF_FacingAlertOverlay:Hide()
 EUF_FacingAlert:SetScript("OnUpdate", nil)
end

local function EUF_FacingAlertUpdate()
 if not TargetFrame:IsShown() or not UnitExists("target") then
  EUF_FacingAlertStop()
  return
 end
 local elapsed = GetTime() - EUF_FacingAlertStart
 if elapsed < 0.4 then
  local offset = math.sin(elapsed * 85) * 8 * (1 - elapsed / 0.4)
  EUF_FacingAlertMove(offset)
 elseif EUF_FacingAlertShaking then
  EUF_FacingAlertMove(0)
  EUF_FacingAlertShaking = false
 end
 if elapsed >= 2 then
  EUF_FacingAlertStop()
  return
 end
 local fade = math.min(1, (2 - elapsed) / 0.3)
 local breath = (1 - math.cos(elapsed * math.pi * 3)) / 2
 EUF_FacingAlertRed:SetAlpha((0.12 + breath * 0.4) * fade)
end

EUF_FacingAlert:RegisterEvent("UI_ERROR_MESSAGE")
EUF_FacingAlert:RegisterEvent("PLAYER_TARGET_CHANGED")
EUF_FacingAlert:SetScript("OnEvent", function()
 if event == "PLAYER_TARGET_CHANGED" then
  EUF_FacingAlertStop()
  return
 end
 if arg1 ~= "你必须面对目标" or not UnitExists("target") or not TargetFrame:IsShown() then return end
 if not EUF_FacingAlertActive then EUF_FacingAlertSavePoints() end
 EUF_FacingAlertActive = true
 EUF_FacingAlertShaking = true
 EUF_FacingAlertStart = GetTime()
 EUF_FacingAlertOverlay:Show()
 EUF_FacingAlert:SetScript("OnUpdate", EUF_FacingAlertUpdate)
 EUF_FacingAlertUpdate()
end)
