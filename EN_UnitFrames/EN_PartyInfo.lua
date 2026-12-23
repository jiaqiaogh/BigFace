function EUF_PartyInfo_OnLoad()
	this:RegisterEvent("VARIABLES_LOADED");
	this:RegisterEvent("PARTY_MEMBERS_CHANGED");
	this:RegisterEvent("PLAYER_ENTERING_WORLD");
end;

function EUF_PartyInfo_OnEvent(event)
	if event == "VARIABLES_LOADED" or event == "PLAYER_ENTERING_WORLD" or event == "PARTY_MEMBERS_CHANGED" then
		--EN_Msg(event, arg1);
		EUF_FramePartyInfo_Update();
	end;
end;

function EUF_PartyInfo_Update(unit)
 if not unit then return end
 local found,_,id=string.find(unit,"^party(%d)$")
 if not found then return end
 getglobal("EUF_PartyInfo"..id.."Class"):SetText(UnitClass(unit) or "")
 local level=UnitLevel(unit)
 getglobal("EUF_PartyInfo"..id.."Level"):SetText(level and (level<1 and "??" or level) or "")
end


function EUF_FramePartyInfo_Update()
	local i;
	for i = 1, GetNumPartyMembers(), 1 do
		EUF_PartyInfo_Update("party"..i);
	end;
end;