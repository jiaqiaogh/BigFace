local EUF_CLASS_TEXTURE = "Interface\\AddOns\\EN_UnitFrames\\EN_ClassIcon";
local EUF_CLASS_ICON = {
	["WARRIOR"] = {0, 0.25, 0, 0.25},
	["MAGE"] = {0.25, 0.49609375, 0, 0.25},
	["ROGUE"] = {0.49609375, 0.7421875, 0, 0.25},
	["DRUID"] = {0.7421875, 0.98828125, 0, 0.25},
	["HUNTER"] = {0, 0.25, 0.25, 0.5},
	["SHAMAN"] = {0.25, 0.49609375, 0.25, 0.5},
	["PRIEST"] = {0.49609375, 0.7421875, 0.25, 0.5},
	["WARLOCK"] = {0.7421875, 0.98828125, 0.25, 0.5},
	["PALADIN"] = {0, 0.25, 0.5, 0.75},
}

function EUF_SetClass(portrait, unit)
 if not unit then return end
 local category
 if unit=="player" then category="PlayerFrame"
 elseif unit=="target" then category="TargetFrame"
 elseif string.find(unit,"^party%d$") then category="PartyFrame"..string.sub(unit,-1)
 else return end
 local frame=getglobal("EUF_"..category.."Portrait")
 local _,class=UnitClass(unit)
 if class and EUF_CLASS_ICON[class] and UnitIsPlayer(unit) then
  EUF_SetPortraitTexture(getglobal("EUF_"..category.."PortraitIcon"),class)
  frame:Show()
 else frame:Hide() end
end

function EUF_SetPortraitTexture(portrait, class)
	-- Set 8 class icon
	portrait:SetTexture(EUF_CLASS_TEXTURE);
	portrait:SetTexCoord(EUF_CLASS_ICON[class][1],EUF_CLASS_ICON[class][2],EUF_CLASS_ICON[class][3],EUF_CLASS_ICON[class][4]);
end;

function EUF_UnitFrame_OnEvent(event)
	EOR_UnitFrame_OnEvent(event);
	if ((event == "UNIT_PORTRAIT_UPDATE") and (arg1 == this.unit)) then
		EUF_SetClass(this.portrait, this.unit)
	end	
end

function EUF_UnitFrame_Update()
	EOR_UnitFrame_Update();
	EUF_SetClass(this.portrait, this.unit)
	return;
end

EOR_UnitFrame_OnEvent = UnitFrame_OnEvent;
UnitFrame_OnEvent = EUF_UnitFrame_OnEvent;

EOR_UnitFrame_Update = UnitFrame_Update;
UnitFrame_Update = EUF_UnitFrame_Update;

local init=CreateFrame("Frame")
init:RegisterEvent("PLAYER_ENTERING_WORLD")
init:SetScript("OnEvent",function()
 EUF_SetClass(PlayerPortrait,"player")
 EUF_SetClass(TargetPortrait,"target")
 for i=1,GetNumPartyMembers() do EUF_SetClass(nil,"party"..i) end
end)
