EUF_MAX_PARTY_DEBUFFS = 16;
EUF_MAX_PARTY_BUFFS = 16;

local function EUF_PartyMemberFrame_RefreshBuffs()
	local id;
	local buffButtonName;
	local buffImage;
	local idx;

	id = this:GetID();

	idx = 1;
	for i=1, 16 do
		if ( idx <= EUF_MAX_PARTY_BUFFS ) then
			buffImage = UnitBuff("party"..id, i);
			if ( buffImage ) then
				buffButtonName = "EUF_PartyBuffFrame"..id.."Buff"..idx;
				getglobal(buffButtonName.."Icon"):SetTexture(buffImage);
				getglobal(buffButtonName):SetID(i);
				getglobal(buffButtonName):Show();
				idx = idx + 1;
			end
		end
	end
	for i=idx, EUF_MAX_PARTY_BUFFS do
		getglobal("EUF_PartyBuffFrame"..id.."Buff"..i):Hide();
	end

	idx = 1;
	for i=1, 16 do
		if ( idx <= EUF_MAX_PARTY_DEBUFFS ) then
			buffImage = UnitDebuff("party"..id, i);
			if ( buffImage ) then
				buffButtonName = "EUF_PartyBuffFrame"..id.."DeBuff"..idx;
				getglobal(buffButtonName.."Icon"):SetTexture(buffImage);
				getglobal(buffButtonName):SetID(i);
				getglobal(buffButtonName):Show();
				idx = idx + 1;
			end
		end
	end
	for i=idx, EUF_MAX_PARTY_DEBUFFS do
		getglobal("EUF_PartyBuffFrame"..id.."DeBuff"..i):Hide();
	end

end

local function EUF_PetFrame_RefreshBuffs()
	local buffButtonName;
	local buffImage;
	local idx;

	idx = 1;
	for i=1, 16 do
		if ( idx <= EUF_MAX_PARTY_BUFFS ) then
			buffImage = UnitBuff("pet", i);
			if ( buffImage ) then
				buffButtonName = "EUF_PetBuffFrameBuff"..idx;
				getglobal(buffButtonName.."Icon"):SetTexture(buffImage);
				getglobal(buffButtonName):SetID(i);
				getglobal(buffButtonName):Show();
				idx = idx + 1;
			end
		end
	end
	for i=idx, EUF_MAX_PARTY_BUFFS do
		getglobal("EUF_PetBuffFrameBuff"..i):Hide();
	end

	idx = 1;
	for i=1, 16 do
		if ( idx <= EUF_MAX_PARTY_DEBUFFS ) then
			buffImage = UnitDebuff("pet", i);
			if ( buffImage ) then
				buffButtonName = "EUF_PetBuffFrameDeBuff"..idx;
				getglobal(buffButtonName.."Icon"):SetTexture(buffImage);
				getglobal(buffButtonName):SetID(i);
				getglobal(buffButtonName):Show();
				idx = idx + 1;
			end
		end
	end
	for i=idx, EUF_MAX_PARTY_DEBUFFS do
		getglobal("EUF_PetBuffFrameDeBuff"..i):Hide();
	end

end

local function EUF_PartyMemberFrame_RefreshPetBuffs(id)
	local buffButtonName;
	local buffImage;
	local idx;

	if ( not id ) then
		id = this:GetID();
	end

	idx = 1;
	for i=1, 16 do
		if ( idx <= EUF_MAX_PARTY_BUFFS ) then
			buffImage = UnitBuff("partypet"..id, i);
			if ( buffImage ) then
				buffButtonName = "EUF_PartyPetBuffFrame"..id.."Buff"..idx;
				getglobal(buffButtonName.."Icon"):SetTexture(buffImage);
				getglobal(buffButtonName):SetID(i);
				getglobal(buffButtonName):Show();
				idx = idx + 1;
			end
		end
	end
	for i=idx, EUF_MAX_PARTY_BUFFS do
		getglobal("EUF_PartyPetBuffFrame"..id.."Buff"..i):Hide();
	end

	idx = 1;
	for i=1, 16 do
		if ( idx <= EUF_MAX_PARTY_DEBUFFS ) then
			buffImage = UnitDebuff("partypet"..id, i);
			if ( buffImage ) then
				buffButtonName = "EUF_PartyPetBuffFrame"..id.."DeBuff"..idx;
				getglobal(buffButtonName.."Icon"):SetTexture(buffImage);
				getglobal(buffButtonName):SetID(i);
				getglobal(buffButtonName):Show();
				idx = idx + 1;
			end
		end
	end
	for i=idx, EUF_MAX_PARTY_DEBUFFS do
		getglobal("EUF_PartyPetBuffFrame"..id.."DeBuff"..i):Hide();
	end

end



function EUF_TargetDebuffButton_Update()
	ORG_TargetDebuffButton_Update();
	local unitTarget = nil;
	if UnitIsUnit("player", "target") then
		unitTarget = "player";
	end;
	local i = 1;
	while (not unitTarget) and i <= GetNumPartyMembers() do
		if UnitIsUnit("target", "party" .. i) then
			unitTarget = "party" .. i;
		end;
		i = i + 1;
	end; 
	i = 1;
	while (not unitTarget) and i <= GetNumRaidMembers() do
		if UnitIsUnit("target", "raid" .. i) then
			unitTarget = "raid" .. i;
		end;
		i = i + 1;
	end;
	if unitTarget then
		EUF_CurrentTarget = unitTarget;  -- used for target 16 buffs
		for i=6, 16 do
			local buff = UnitBuff(unitTarget, i);
			local button = getglobal("EUF_TargetFrameBuff"..i);
			if ( buff ) then
				getglobal("EUF_TargetFrameBuff"..i.."Icon"):SetTexture(buff);
				button:Show();
				button:SetID(i);
			else
				button:Hide();
			end
		end
 else
  for i=6,16 do getglobal("EUF_TargetFrameBuff"..i):Hide() end
	end;
end;

ORG_TargetDebuffButton_Update = TargetDebuffButton_Update;
TargetDebuffButton_Update = EUF_TargetDebuffButton_Update;

function EUF_TargetFrame_OnHide()
	ORG_TargetFrame_OnHide();
	for i=6, 16 do
		getglobal("EUF_TargetFrameBuff"..i):Hide();
	end
end;

ORG_TargetFrame_OnHide = TargetFrame_OnHide;
TargetFrame_OnHide = EUF_TargetFrame_OnHide;


-- Keep the original layout without replacing a separately installed BuffMaster.
local layoutInit = CreateFrame("Frame")
layoutInit:RegisterEvent("PLAYER_LOGIN")
layoutInit:SetScript("OnEvent", function()
    layoutInit:UnregisterEvent("PLAYER_LOGIN")
    if not getglobal("BufferMasterPartyDebuffFrame1Debuff1") then
        PartyMemberFrame_RefreshBuffs = EUF_PartyMemberFrame_RefreshBuffs
        PetFrame_RefreshBuffs = EUF_PetFrame_RefreshBuffs
        PartyMemberFrame_RefreshPetBuffs = EUF_PartyMemberFrame_RefreshPetBuffs
        PartyMemberBuffTooltip_Update = function() end
    end
end)
