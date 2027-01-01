local EUF_NativePlayerPoint, EUF_NativePlayerRelative, EUF_NativePlayerRelativePoint, EUF_NativePlayerX, EUF_NativePlayerY = PlayerFrame:GetPoint(1)
local EUF_NativeTargetPoint, EUF_NativeTargetRelative, EUF_NativeTargetRelativePoint, EUF_NativeTargetX, EUF_NativeTargetY = TargetFrame:GetPoint(1)
local EUF_OriginalUnitPopupShowMenu = UnitPopup_ShowMenu
if EUF_OriginalUnitPopupShowMenu then
 UnitPopup_ShowMenu = function(dropdownMenu, which, unit, name, userData)
  EUF_OriginalUnitPopupShowMenu(dropdownMenu, which, unit, name, userData)
  if dropdownMenu == PlayerFrameDropDown and (not UIDROPDOWNMENU_MENU_LEVEL or UIDROPDOWNMENU_MENU_LEVEL == 1) then
   local options = {{"默认位置","native"},{"中上","upper"},{"中下","lower"}}
   for i=1,table.getn(options) do
    local position = options[i][2]
    local info = {text=options[i][1], notCheckable=1, func=function()
     EUF_PlayerPosition = position
     EUF_PlayerFrameTargetFrameGap_Update()
     CloseDropDownMenus()
    end}
    UIDropDownMenu_AddButton(info)
   end
  end
 end
end

function EUF_HpMpXp_OnLoad()
	this:RegisterEvent("VARIABLES_LOADED");
	this:RegisterEvent("UNIT_MANA");
	this:RegisterEvent("UNIT_HEALTH");
	this:RegisterEvent("UNIT_RAGE");
	this:RegisterEvent("UNIT_FOCUS");
	this:RegisterEvent("UNIT_ENERGY");
	this:RegisterEvent("UNIT_DISPLAYPOWER");
	this:RegisterEvent("PLAYER_ENTERING_WORLD");
	this:RegisterEvent("UPDATE_SHAPESHIFT_FORMS");
	this:RegisterEvent("PLAYER_TARGET_CHANGED");
	this:RegisterEvent("PARTY_MEMBERS_CHANGED");
	this:RegisterEvent("PLAYER_XP_UPDATE");
 this:RegisterEvent("PLAYER_LEVEL_UP");

end;

function EUF_HpMpXp_OnEvent(event)
	if event == "UNIT_HEALTH" then
		EUF_HP_Update(arg1);
	elseif event == "UNIT_MANA" or event == "UNIT_FOCUS" or event == "UNIT_ENERGY" or event == "UNIT_RAGE" or event == "UPDATE_SHAPESHIFT_FORMS" then
		EUF_MP_Update(arg1);
	elseif event == "PARTY_MEMBERS_CHANGED" then
		EUF_PartyFrameHPMP_Update();
		
	elseif event == "PLAYER_TARGET_CHANGED" then
		EUF_TargetFrameHPMP_Update();
	elseif event == "PLAYER_ENTERING_WORLD" then
		EUF_Frame_Update();
	elseif event == "UNIT_LEVEL" or event == "UNIT_DISPLAYPOWER" then
		EUF_HP_Update(arg1);
		EUF_MP_Update(arg1);
	elseif event == "PLAYER_XP_UPDATE" then
		EUF_PlayerFrameXp_Update();
	elseif event == "PLAYER_LEVEL_UP" then
		EUF_PlayerFrameDisplay_Update();
	elseif event == "VARIABLES_LOADED" then
		if EUF_PlayerPosition ~= "native" and EUF_PlayerPosition ~= "upper" and EUF_PlayerPosition ~= "lower" then EUF_PlayerPosition = "lower"; end
		EUF_HpMpXp_Init();		
	end;
end;

local EUF_PartyLayoutDebug = true -- temporary layout preview
local EUF_PartyPreview = CreateFrame("Frame")
local previewElapsed = 0
EUF_PartyPreview:SetScript("OnUpdate",function()
 if not EUF_PartyLayoutDebug then return end
 previewElapsed=previewElapsed+(arg1 or 0)
 if previewElapsed<0.2 then return end
 previewElapsed=0
 for i=1,4 do
  local prefix="PartyMemberFrame"..i
  local f=getglobal(prefix)
  if not UnitExists("party"..i) then
   f:Show()
   SetPortraitTexture(f.portrait,"player")
   getglobal(prefix.."Name"):SetText("队员 "..i)
   local hp=getglobal(prefix.."HealthBar")
   local mp=getglobal(prefix.."ManaBar")
   hp:SetMinMaxValues(0,100); hp:SetValue(100-i*10); hp:SetStatusBarColor(EUF_GetPercentColor(100-i*10,100))
   mp:SetMinMaxValues(0,100); mp:SetValue(80); mp:SetStatusBarColor(0,0,1)
   getglobal("EUF_PartyFrame"..i.."HP"):SetText((100-i*10).."/100")
   getglobal("EUF_PartyFrame"..i.."MP"):SetText("80/100")
   local level=getglobal("EUF_PartyInfo"..i.."Level")
   if level then level:SetText("60") end
   local class=getglobal("EUF_PartyInfo"..i.."Class")
   if class then class:SetText(UnitClass("player") or "") end
   local icon=getglobal("EUF_PartyFrame"..i.."PortraitIcon")
   local holder=getglobal("EUF_PartyFrame"..i.."Portrait")
   local _,token=UnitClass("player")
   if icon and holder and token and EUF_SetPortraitTexture then EUF_SetPortraitTexture(icon,token); holder:Show() end
  end
  if not UnitExists("partypet"..i) then
   local pet=getglobal(prefix.."PetFrame")
   if pet then
    pet:Show()
    local portrait=getglobal(prefix.."PetFramePortrait") or pet.portrait
    if portrait then SetPortraitTexture(portrait,"player") end
    local hp=getglobal(prefix.."PetFrameHealthBar") or pet.healthbar
    if hp then hp:SetMinMaxValues(0,100); hp:SetValue(75) end
    local name=getglobal(prefix.."PetFrameName")
    if name then name:SetText("宠物 "..i) end
   end
  end
 end
end)

function EUF_HpMpXp_Init()
	PetFrame:SetPoint("TOPLEFT","PlayerFrame","TOPLEFT",72,-72); 
	PetName:SetPoint("BOTTOMLEFT","PetFrame","BOTTOMLEFT",50,31); 
	PartyMemberFrame1:ClearAllPoints();
	PartyMemberFrame1:SetPoint("TOPLEFT","UIParent","TOPLEFT",20,-160);
	PartyMemberFrame2:SetPoint("TOPLEFT","PartyMemberFrame1PetFrame","BOTTOMLEFT",-23,-30);
	PartyMemberFrame3:SetPoint("TOPLEFT","PartyMemberFrame2PetFrame","BOTTOMLEFT",-23,-30);
	PartyMemberFrame4:SetPoint("TOPLEFT","PartyMemberFrame3PetFrame","BOTTOMLEFT",-23,-30);
	        for i = 1, 4 do
			local f = getglobal("PartyMemberFrame" .. i)
            local ft = getglobal("PartyMemberFrame" .. i .. "Texture")
			ft:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame")
			ft:SetTexCoord(1,0,0,1)
			ft:ClearAllPoints()
			ft:SetPoint("TOPLEFT",f,"TOPLEFT",-15,6)
			ft:SetWidth(180)
			ft:SetHeight(90)
			f.portrait:SetWidth(48)
			f.portrait:SetHeight(48)
			f.portrait:ClearAllPoints()
			f.portrait:SetPoint("LEFT", f, "LEFT", 12, -8)
            local disconnect = getglobal("PartyMemberFrame" .. i .. "Disconnect")
            local portrait = getglobal("PartyMemberFrame" .. i .. "Portrait")
            if disconnect and portrait then
                disconnect:ClearAllPoints()
                disconnect:SetPoint("CENTER", portrait, "CENTER", 0, 0)
                disconnect:SetWidth(64)
                disconnect:SetHeight(64)
            end
            local fh = getglobal("PartyMemberFrame" .. i .. "HealthBar")
            fh:SetWidth(100)
            fh:SetHeight(32)
            fh:SetPoint("TOPLEFT",65,-10)
            local bg=fh:CreateTexture("EUF_PartyFrame"..i.."HealthBackground","BACKGROUND")
            bg:SetAllPoints(fh)
            bg:SetTexture(0,0,0,1)
            local fm = getglobal("PartyMemberFrame" .. i .. "ManaBar")
            fm:SetWidth(100)
            fm:SetHeight(10)
            fm:SetPoint("TOPLEFT",65,-42)
            local partydebuff = getglobal("PartyMemberFrame" .. i .. "Debuff1")
            local anchor = getglobal("BufferMasterPartyDebuffFrame" .. i .. "Debuff1") or getglobal("EUF_PartyBuffFrame" .. i .. "DeBuff1")
            if anchor then
                partydebuff:ClearAllPoints()
                partydebuff:SetPoint("CENTER", anchor, "CENTER", 0, 0)
            end
            local fn = getglobal("PartyMemberFrame" .. i .. "Name")
            fn:ClearAllPoints()
            fn:SetFont("Fonts\\FRIZQT__.TTF", 18)
            fn:SetPoint("BOTTOM",fh, "TOP", 0, 1)
		end
	EUF_Frame_Update();
end;

-- PlayerFrame
function EUF_PlayerFramePosition_Update()
 local x,y=GetPlayerMapPosition("player")
 EUF_PlayerFramePosition:SetText(string.format("(%s, %s)",math.floor((x or 0)*100),math.floor((y or 0)*100)))
end


-- HP/MP/XP
function EUF_HP_Update(unit)
 if not unit then return end
 local text, frame
 if unit == "player" then text=EUF_PlayerFrameHPPercent; frame=PlayerFrameHealthBar
 elseif unit == "target" then text=EUF_TargetFrameHPPercent; frame=TargetFrameHealthBar
 elseif string.find(unit,"^party%d$") then
  local id=string.sub(unit,-1)
  text=getglobal("EUF_PartyFrame"..id.."HP")
  frame=getglobal("PartyMemberFrame"..id.."HealthBar")
  text:ClearAllPoints()
  text:SetFont("Fonts\\FRIZQT__.TTF", 13)
  text:SetPoint("CENTER", frame, "CENTER", 0, 0)
 else return end
 local current,maximum=UnitHealth(unit),UnitHealthMax(unit)
 local value=""
 if maximum and maximum>0 then
  if unit=="player" or unit=="target" then value=math.floor(current*100/maximum).."%"
  else value=current.."/"..maximum end
 end
 if maximum and maximum>0 then frame:SetStatusBarColor(EUF_GetPercentColor(current,maximum)) end
 text:SetText(value)
end


function EUF_MP_Update(unit)
 if not unit then return end
 local text, frame
 if unit == "player" then text=EUF_PlayerFrameMPPercent; frame=PlayerFrameManaBar
 elseif unit == "target" then text=EUF_TargetFrameMPPercent; frame=TargetFrameManaBar
 elseif string.find(unit,"^party%d$") then
  local id=string.sub(unit,-1)
  text=getglobal("EUF_PartyFrame"..id.."MP")
  frame=getglobal("PartyMemberFrame"..id.."ManaBar")
  text:ClearAllPoints()
  text:SetFont("Fonts\\FRIZQT__.TTF", 13)
  text:SetPoint("CENTER", frame, "CENTER", 0, 0)
 else return end
 local current,maximum=UnitMana(unit),UnitManaMax(unit)
 local value=""
 if maximum and maximum>0 then
  if unit=="player" or unit=="target" then value=math.floor(current*100/maximum).."%"
  else value=current.."/"..maximum end
 end
 if unit~="player" and unit~="target" and UnitPowerType(unit)~=0 then value="" end
 text:SetText(value)
end


-- XP
function EUF_PlayerFrameXp_Update()
	local playerXP = UnitXP("player");
	local playerXPMax = UnitXPMax("player"); 
	local playerXPRest = GetXPExhaustion();
	if not playerXPRest then 
		EUF_PlayerFrameXP:SetText(string.format("%s / %s", playerXP, playerXPMax));
	else 
		EUF_PlayerFrameXP:SetText(string.format("%s/%s (+%s)", playerXP, playerXPMax, playerXPRest/2)); 
	end 
	EUF_PlayerFrameXPBar:SetMinMaxValues(min(0, playerXP), playerXPMax) 
	EUF_PlayerFrameXPBar:SetValue(playerXP); 
end;

function EUF_PlayerFrameHPMP_Update()
	EUF_HP_Update("player");
	EUF_MP_Update("player");
end;

function EUF_TargetFrameHPMP_Update()
	EUF_HP_Update("target");
	EUF_MP_Update("target");
end;

function EUF_PartyFrameHPMP_Update()
	local i;
	for i=1, GetNumPartyMembers() do
		EUF_HP_Update("party"..i);
		EUF_MP_Update("party"..i);
	end;
end;

function EUF_FrameHPMP_Update()
	EUF_PlayerFrameHPMP_Update();
	EUF_TargetFrameHPMP_Update();
	EUF_PartyFrameHPMP_Update();
end;


-- Frame position / display adjust

function EUF_PlayerFrameExtBar_Update()
		EUF_PlayerFramePosition:ClearAllPoints();
		EUF_PlayerFramePosition:SetPoint("CENTER","PlayerFrame","TOPLEFT",262,-31);
		EUF_PlayerFrameHPPercent:ClearAllPoints();
		EUF_PlayerFrameHPPercent:SetPoint("CENTER","PlayerFrame","TOPLEFT",262,-47);
		EUF_PlayerFrameMPPercent:ClearAllPoints();
		EUF_PlayerFrameMPPercent:SetPoint("CENTER","PlayerFrame","TOPLEFT",262,-58);
		EUF_PlayerFrameBackground:Show();
		EUF_PlayerFrameTextureExt:Show();
		EUF_PlayerFrameXPBarBkgExt:SetWidth(192);
		EUF_PlayerFrameXPBarBorderExt:SetWidth(80);
		EUF_PlayerFrameXPBar:SetWidth(190);
		EUF_PlayerFrameXPBarBorderExt:SetTexCoord(0.5703125, 0.8828125, 0, 1);
		EUF_PlayerFrameXP:ClearAllPoints();
		EUF_PlayerFrameXP:SetPoint("CENTER", "PlayerFrame", 90, -19);
end

function EUF_PlayerFrameTargetFrameGap_Update()
 local gap = 0.085
 local height = 0.35
 local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
 local uiScale = UIParent:GetEffectiveScale()
 local ps, ts = PlayerFrame:GetEffectiveScale(), TargetFrame:GetEffectiveScale()
 local x, y = sw * gap, sh * height
 PlayerFrame:ClearAllPoints()
 if EUF_PlayerPosition == "native" then
  PlayerFrame:SetPoint(EUF_NativePlayerPoint or "TOPLEFT", EUF_NativePlayerRelative or UIParent, EUF_NativePlayerRelativePoint or "TOPLEFT", EUF_NativePlayerX or -19, (EUF_NativePlayerY or -4) - 20)
 else
  local playerY = EUF_PlayerPosition == "upper" and sh * (1-height) or y
  PlayerFrame:SetPoint("RIGHT", UIParent, "BOTTOM", -x * uiScale / ps, playerY * uiScale / ps)
 end
 TargetFrame:ClearAllPoints()
 if EUF_PlayerPosition == "native" then
  TargetFrame:SetPoint("LEFT", PlayerFrame, "RIGHT", 2 * x * uiScale / ts, 0)
 else
  local targetY = EUF_PlayerPosition == "upper" and sh * (1-height) or y
  TargetFrame:SetPoint("LEFT", UIParent, "BOTTOM", x * uiScale / ts, targetY * uiScale / ts)
 end
end


function EUF_PlayerFrameDisplay_Update()
 if UnitLevel("player")>=60 then EUF_PlayerFrameXP:Hide(); EUF_PlayerFrameXPBar:Hide()
 else EUF_PlayerFrameXP:Show(); EUF_PlayerFrameXPBar:Show() end
end


function EUF_Frame_Update()
	EUF_PlayerFrameDisplay_Update();
	EUF_FrameHPMP_Update();
	EUF_PlayerFrameXp_Update();
			
	EUF_PlayerFrameExtBar_Update();
	EUF_PlayerFrameTargetFrameGap_Update();
end;

