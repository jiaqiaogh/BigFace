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