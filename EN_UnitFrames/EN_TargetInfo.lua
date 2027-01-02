TargetFrame.TargetHitIndicator = TargetFrame:CreateFontString("TargetHitIndicator", "OVERLAY")
TargetFrame.TargetHitIndicator:SetFontObject(NumberFontNormalHuge)
TargetFrame.TargetHitIndicator:SetPoint( "BOTTOM", TargetFrame, "TOP", 50, 0)

-- Independent native combat feedback slots; reuse the existing animation.
local EUF_FeedbackSlots={}
local EUF_FeedbackOffsets={{0,0},{-42,30},{42,30},{-84,60},{0,60},{84,60},{-42,90},{42,90}}
local function EUF_InitFeedbackSlots()
 local previous=this
 for i=1,8 do
  local slot=CreateFrame("Frame",nil,TargetFrame)
  slot:SetAllPoints(TargetFrame)
  slot:SetFrameLevel(TargetFrame:GetFrameLevel()+5)
  local label=slot:CreateFontString(nil,"OVERLAY")
  label:SetFontObject(NumberFontNormalHuge)
  local offset=EUF_FeedbackOffsets[i]
  label:SetPoint("BOTTOM",TargetFrame,"TOP",50+offset[1],offset[2])
  this=slot
  CombatFeedback_Initialize(label,30)
  label:Hide()
  slot:SetScript("OnUpdate",function()
   if this.feedbackStartTime then CombatFeedback_OnUpdate(arg1) end
  end)
  EUF_FeedbackSlots[i]=slot
 end
 this=previous
end

local function EUF_ShowFeedback(action,effect,amount,school,yellow)
 local slot
 for _,candidate in ipairs(EUF_FeedbackSlots) do
  if not candidate.feedbackText:IsShown() then slot=candidate; break end
  if not slot or (candidate.feedbackStartTime or 0)<(slot.feedbackStartTime or 0) then slot=candidate end
 end
 if not slot then return end
 local previous=this
 this=slot
 CombatFeedback_OnCombatEvent(action,effect,amount,school)
 if yellow then slot.feedbackText:SetTextColor(1,1,0) end
 this=previous
end

local function EUF_ClearFeedbackSlots()
 for _,slot in ipairs(EUF_FeedbackSlots) do
  slot.feedbackText:Hide()
  slot.feedbackStartTime=nil
 end
end

-- Match duplicate native/chat feedback without replacing the native animation.
local EUF_FeedbackRecent={}
local function EUF_FeedbackDuplicate(source, action, amount)
 local now=GetTime()
 local target=UnitName("target")
 local key=action..":"..tostring(amount or 0)
 for i=table.getn(EUF_FeedbackRecent),1,-1 do
  local entry=EUF_FeedbackRecent[i]
  if now-entry.time>0.2 or entry.target~=target then
   table.remove(EUF_FeedbackRecent,i)
  elseif entry.source~=source and entry.key==key then
   table.remove(EUF_FeedbackRecent,i)
   return true
  end
 end
 table.insert(EUF_FeedbackRecent,{source=source,key=key,time=now,target=target})
 return false
end

local function EUF_SpellFeedback(message)
 if not message or not UnitExists("target") then return end
 local _,_,name,amount=string.find(message,"^你的.-致命一击对(.+)造成(%d+)点")
 local effect="CRITICAL"
 if not name then
  _,_,name,amount=string.find(message,"^你的.-击中(.+)造成(%d+)点")
  effect=""
 end
 if not name then
  _,_,name,amount=string.find(message,"^你的.-对(.+)造成(%d+)点")
  effect=""
 end
 local action="WOUND"
 if not name then
  _,_,name=string.find(message,"^你的.-被(.+)抵抗了")
  action="RESIST"
 end
 if not name then
  _,_,name=string.find(message,"^你的.-失败。(.+)对此免疫")
  action="IMMUNE"
 end
 if not name or name~=UnitName("target") then return end
 amount=tonumber(amount) or 0
 if EUF_FeedbackDuplicate("chat",action,amount) then return end
 EUF_ShowFeedback(action,effect,amount,2,true)
end

function EUF_TargetInfo_OnLoad()
 this:RegisterEvent("PLAYER_TARGET_CHANGED")
 this:RegisterEvent("PLAYER_ENTERING_WORLD")
	CombatFeedback_Initialize(TargetHitIndicator, 30)
    EUF_InitFeedbackSlots()
    this:RegisterEvent("UNIT_COMBAT")
    this:RegisterEvent("CHAT_MSG_SPELL_SELF_DAMAGE")
end
function EUF_TargetInfo_OnEvent(event)
 EUF_TargetInfo:SetText(EUF_GetUnitInfoString("target",1,1,1,1,1))
	if event == "PLAYER_TARGET_CHANGED" then EUF_FeedbackRecent={}; EUF_ClearFeedbackSlots() end
	if event == "CHAT_MSG_SPELL_SELF_DAMAGE" then
		EUF_SpellFeedback(arg1)
		return
	end
	if ( event == "UNIT_COMBAT" ) then
		if ( arg1 == "target" ) then
			local action=arg2
			if arg2=="WOUND" and arg4==0 and (arg3=="RESIST" or arg3=="IMMUNE") then action=arg3 end
			if (action=="WOUND" or action=="RESIST" or action=="IMMUNE") and EUF_FeedbackDuplicate("native",action,arg4) then return end
			local yellow=arg2 == "RESIST" or (arg2 == "WOUND" and arg4 == 0 and arg3 == "RESIST") or (arg2 ~= "HEAL" and arg2 ~= "ENERGIZE" and tonumber(arg5) and tonumber(arg5) > 0)
			EUF_ShowFeedback(arg2,arg3,arg4,arg5,yellow)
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

-- Target facing error: shake the complete TargetFrame and pulse existing regions red.
-- Keep the existing target layout, health/mana colors and names unchanged.
local EUF_FacingAlert = CreateFrame("Frame", nil, UIParent)
local EUF_FacingAlertColors = {}

-- Tint existing regions only; never draw a rectangular overlay.
local function EUF_FacingAlertAdd(object, getter, setter)
 if not object or object == TargetHitIndicator or not object[getter] or not object[setter] or EUF_FacingAlertColors[object] then return end
 local r, g, b, a = object[getter](object)
 if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then return end
 EUF_FacingAlertColors[object] = {getter=getter, setter=setter, r=r, g=g, b=b, a=a}
end

local function EUF_FacingAlertRegions(frame)
 if not frame then return end
 for _, region in ipairs({frame:GetRegions()}) do
  if region:IsObjectType("Texture") then
   EUF_FacingAlertAdd(region, "GetVertexColor", "SetVertexColor")
  elseif region:IsObjectType("FontString") then
   EUF_FacingAlertAdd(region, "GetTextColor", "SetTextColor")
  end
 end
end

local function EUF_FacingAlertCollect()
 EUF_FacingAlertRegions(TargetFrame)
 EUF_FacingAlertRegions(TargetFrameTextureFrame)
 EUF_FacingAlertRegions(EUF_TargetFrame)
 EUF_FacingAlertAdd(TargetFrameHealthBar, "GetStatusBarColor", "SetStatusBarColor")
 EUF_FacingAlertAdd(TargetFrameManaBar, "GetStatusBarColor", "SetStatusBarColor")
 EUF_FacingAlertAdd(TargetName, "GetTextColor", "SetTextColor")
 EUF_FacingAlertAdd(TargetLevelText, "GetTextColor", "SetTextColor")
 EUF_FacingAlertAdd(EUF_TargetInfo, "GetTextColor", "SetTextColor")
 EUF_FacingAlertAdd(EUF_TargetFrameHPPercent, "GetTextColor", "SetTextColor")
 EUF_FacingAlertAdd(EUF_TargetFrameMPPercent, "GetTextColor", "SetTextColor")
 EUF_FacingAlertAdd(TargetFramePortrait, "GetVertexColor", "SetVertexColor")
end

local function EUF_FacingAlertApply(amount)
 for object, color in pairs(EUF_FacingAlertColors) do
  local r, g, b, a = object[color.getter](object)
  -- Keep live health/class color changes made during the animation.
  if not color.lastR or math.abs(r-color.lastR)>0.005 or math.abs(g-color.lastG)>0.005 or math.abs(b-color.lastB)>0.005 or a~=color.lastA then
   color.r, color.g, color.b, color.a = r, g, b, a
  end
  local nr = color.r + (1-color.r)*amount
  local ng = color.g*(1-amount)
  local nb = color.b*(1-amount)
  if color.a ~= nil then
   object[color.setter](object, nr, ng, nb, color.a)
  else
   object[color.setter](object, nr, ng, nb)
  end
  color.lastR, color.lastG, color.lastB, color.lastA = object[color.getter](object)
 end
end

local function EUF_FacingAlertRestore()
 EUF_FacingAlertApply(0)
 EUF_FacingAlertColors = {}
end

local EUF_FacingAlertPoints = {}
local EUF_FacingAlertActive = false
local EUF_FacingAlertShaking = false
local EUF_FacingAlertStart = 0
local EUF_RangeAlertActive = false
local EUF_RangeAlertNext = 0
local EUF_RangeBars = {{"ActionButton",0},{"MultiBarBottomLeftButton",60},{"MultiBarBottomRightButton",48},{"MultiBarRightButton",24},{"MultiBarLeftButton",36}}

local function EUF_TargetOutOfRange()
 if not IsActionInRange or not UnitExists("target") or not UnitCanAttack("player", "target") or not TargetFrame:IsShown() then return false end
 for _, bar in ipairs(EUF_RangeBars) do
  for i=1,12 do
   local button = getglobal(bar[1]..i)
   if button and button:IsVisible() then
    local slot = button.action
    if not slot then
     if bar[2]==0 then
      if ActionButton_GetPagedID then slot=ActionButton_GetPagedID(button) else slot=i+((GetActionBarPage() or 1)-1)*12 end
     else slot=i+bar[2] end
    end
    if slot and HasAction(slot) and IsActionInRange(slot)==0 then return true end
   end
  end
 end
 return false
end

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
 if not EUF_RangeAlertActive then EUF_FacingAlertRestore() end
end

local function EUF_FacingAlertUpdate()
 if not TargetFrame:IsShown() or not UnitExists("target") then
  EUF_RangeAlertActive = false
  EUF_FacingAlertStop()
  return
 end
 if not EUF_FacingAlertActive then
  if EUF_RangeAlertActive then EUF_FacingAlertApply(0.77) end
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
  if EUF_RangeAlertActive then EUF_FacingAlertApply(0.77) end
  return
 end
 local fade = math.min(1, (2 - elapsed) / 0.3)
 local breath = (1 - math.cos(elapsed * math.pi * 3)) / 2
 EUF_FacingAlertApply((0.12 + breath * 0.65) * fade)
end

EUF_FacingAlert:RegisterEvent("UI_ERROR_MESSAGE")
EUF_FacingAlert:RegisterEvent("PLAYER_TARGET_CHANGED")
EUF_FacingAlert:SetScript("OnEvent", function()
 if event == "PLAYER_TARGET_CHANGED" then
  EUF_RangeAlertActive = false
  EUF_RangeAlertNext = 0
  EUF_FacingAlertStop()
  return
 end
 if (arg1 ~= "你必须面对目标" and arg1 ~= "距离太远。" and arg1 ~= "距离太远" and arg1 ~= ERR_OUT_OF_RANGE and arg1 ~= SPELL_FAILED_OUT_OF_RANGE and arg1 ~= ERR_TOO_FAR_TO_ATTACK) or not UnitExists("target") or not TargetFrame:IsShown() then return end
 if not EUF_FacingAlertActive then EUF_FacingAlertSavePoints() end
 EUF_FacingAlertActive = true
 EUF_FacingAlertShaking = true
 EUF_FacingAlertStart = GetTime()
 EUF_FacingAlertCollect()
 EUF_FacingAlertUpdate()
end)

-- Range tint shares the existing alert colors; only UI errors start shaking.
EUF_FacingAlert:SetScript("OnUpdate", function()
 local now=GetTime()
 if now>=EUF_RangeAlertNext then
  EUF_RangeAlertNext=now+0.15
  local out=EUF_TargetOutOfRange()
  if out~=EUF_RangeAlertActive then
   EUF_RangeAlertActive=out
   if out then EUF_FacingAlertCollect()
   elseif not EUF_FacingAlertActive then EUF_FacingAlertRestore() end
  end
 end
 if EUF_FacingAlertActive or EUF_RangeAlertActive then EUF_FacingAlertUpdate() end
end)
