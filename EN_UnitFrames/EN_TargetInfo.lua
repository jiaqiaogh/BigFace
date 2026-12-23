function EUF_TargetInfo_OnLoad()
 CombatFeedback_Initialize(EUF_TargetHitIndicator, 30)
 this:RegisterEvent("UNIT_COMBAT")
 this:RegisterEvent("UNIT_SPELLMISS")
 this:RegisterEvent("PLAYER_TARGET_CHANGED")
 this:RegisterEvent("PLAYER_ENTERING_WORLD")
end
function EUF_TargetInfo_OnEvent(event)
 if event == "UNIT_COMBAT" then
  if arg1 == "target" then CombatFeedback_OnCombatEvent(arg2, arg3, arg4, arg5) end
  return
 elseif event == "UNIT_SPELLMISS" then
  if arg1 == "target" then CombatFeedback_OnSpellMissEvent(arg2) end
  return
 elseif event == "PLAYER_TARGET_CHANGED" then
  EUF_TargetHitIndicator:Hide()
 end
 EUF_TargetInfo:SetText(EUF_GetUnitInfoString("target",1,1,1,1,1))
end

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