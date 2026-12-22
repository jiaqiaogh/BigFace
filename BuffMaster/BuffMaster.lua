-- Shared target aura families, copied from original AUF adapter.
function BuffMaster_TargetAnchors()
 if getglobal("LunaLUFUnittargetDebuffFrame1") then return "LunaLUFUnittargetBuffFrame", "LunaLUFUnittargetDebuffFrame" end
 if getglobal("XPerl_Target_BuffFrame") then return "XPerl_Target_BuffFrame_Buff", "XPerl_Target_BuffFrame_DeBuff" end
 if getglobal("DUF_TargetFrame_Debuffs_1") then return "DUF_TargetFrame_Buffs_", "DUF_TargetFrame_Debuffs_" end
 if getglobal("pfUITargetDebuff1") then return "pfUITargetBuff", "pfUITargetDebuff" end
 return "TargetFrameBuff", "TargetFrameDebuff"
end
function BuffMaster_SetTimerFont(label, size)
 local font, _, flags = GameFontNormalSmall:GetFont()
 label:SetFont(font, size or 20, flags or "OUTLINE")
end
 BuffMaster_Value001 = 24 
if (GetLocale() == "zhCN") then
 BUFFMASTER_TITLE = "增益魔法" BUFFMASTER_SHOW_TIMELEFT = "显示增益魔法的详细秒数" BUFFMASTER_SHOW_PARTY_BUFF = "显示队伍成员的增益魔法" BUFFMASTER_SHOW_TARGET_BUFF = "显示目标的完整的增益魔法" 
elseif (GetLocale() == "zhTW") then
 BUFFMASTER_TITLE = "增益魔法" BUFFMASTER_SHOW_TIMELEFT = "顯示增益魔法的剩餘時間" BUFFMASTER_SHOW_PARTY_BUFF = "顯示隊伍成員的增益魔法" 
else BUFFMASTER_TITLE = "Buff Master" BUFFMASTER_SHOW_TIMELEFT = "Show time left of buff" BUFFMASTER_SHOW_PARTY_BUFF = "Show party members' buffs" 
end BuffMaster_OriginalPartyMemberBuffTooltip_Update = nil BuffMaster_SuppressPartyRefresh = nil 
local BuffMaster_OriginalBuffButton_OnUpdate 
local BuffMaster_OriginalBuffFrame_Enchant_OnUpdate 
local BuffMaster_OriginalBuffFrame_UpdateDuration BUFFMASTER_SHOW_PARTY_BUFF_ENABLED = nil 
function BuffMaster_FormatTime(BuffMaster_Value008) 
local BuffMaster_Value009,BuffMaster_Value010 BuffMaster_Value009 = math.floor(BuffMaster_Value008/60) BuffMaster_Value010 = math.floor(BuffMaster_Value008 - BuffMaster_Value009*60) 
return string.format("%d:%02d", BuffMaster_Value009, BuffMaster_Value010) 
end 
function BuffMaster_OnLoad() BuffMaster_Value011 = BuffMasterFrame BuffMaster_RegisterMod( "BuffMaster", "Interface\\Icons\\Spell_Nature_BloodLust", BUFFMASTER_TITLE, "", nil ) BuffMaster_RegisterCheckBox( "BuffMaster", BUFFMASTER_SHOW_TIMELEFT, nil, "BuffMasterShowTimeLeft", 1, 
function (BuffMaster_Value012) 
if ( BuffMaster_Value012 == 1 ) then
 
if (not BuffMaster_OriginalBuffFrame_UpdateDuration) then
 BuffMaster_OriginalBuffFrame_UpdateDuration = BuffFrame_UpdateDuration BuffFrame_UpdateDuration = BuffMaster_UpdateDuration 
end 
if (not BuffMaster_OriginalBuffButton_OnUpdate) then
 BuffMaster_OriginalBuffButton_OnUpdate = BuffButton_OnUpdate BuffButton_OnUpdate = BuffMaster_UpdateBuffButton 
end 
if (not BuffMaster_OriginalBuffFrame_Enchant_OnUpdate) then
 BuffMaster_OriginalBuffFrame_Enchant_OnUpdate = BuffFrame_Enchant_OnUpdate BuffFrame_Enchant_OnUpdate = BuffMaster_UpdateEnchant 
end SHOW_BUFF_DURATIONS = "1" 
else 
if (BuffMaster_OriginalBuffFrame_UpdateDuration) then
 BuffFrame_UpdateDuration = BuffMaster_OriginalBuffFrame_UpdateDuration BuffMaster_OriginalBuffFrame_UpdateDuration = nil 
end 
if (BuffMaster_OriginalBuffButton_OnUpdate) then
 BuffButton_OnUpdate = BuffMaster_OriginalBuffButton_OnUpdate BuffMaster_OriginalBuffButton_OnUpdate = nil 
end 
if (BuffMaster_OriginalBuffFrame_Enchant_OnUpdate) then
 BuffFrame_Enchant_OnUpdate = BuffMaster_OriginalBuffFrame_Enchant_OnUpdate BuffMaster_OriginalBuffFrame_Enchant_OnUpdate = nil 
end 
end 
end ) BuffMaster_RegisterCheckBox( "BuffMaster", BUFFMASTER_SHOW_PARTY_BUFF, nil, "EnablePartyBuffer", 1, 
function (BuffMaster_Value012) 
if (BuffMaster_Value012 == 1 and not BUFFMASTER_SHOW_PARTY_BUFF_ENABLED) then
 BufferMasterPartyBuffFrame1:RegisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyBuffFrame1:RegisterEvent("UNIT_AURA") BufferMasterPartyBuffFrame1:Show() BufferMasterPartyBuffFrame2:RegisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyBuffFrame2:RegisterEvent("UNIT_AURA") BufferMasterPartyBuffFrame2:Show() BufferMasterPartyBuffFrame3:RegisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyBuffFrame3:RegisterEvent("UNIT_AURA") BufferMasterPartyBuffFrame3:Show() BufferMasterPartyBuffFrame4:RegisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyBuffFrame4:RegisterEvent("UNIT_AURA") BufferMasterPartyBuffFrame4:Show() BufferMasterPartyDebuffFrame1:RegisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyDebuffFrame1:RegisterEvent("UNIT_AURA") BufferMasterPartyDebuffFrame1:Show() BufferMasterPartyDebuffFrame2:RegisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyDebuffFrame2:RegisterEvent("UNIT_AURA") BufferMasterPartyDebuffFrame2:Show() BufferMasterPartyDebuffFrame3:RegisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyDebuffFrame3:RegisterEvent("UNIT_AURA") BufferMasterPartyDebuffFrame3:Show() BufferMasterPartyDebuffFrame4:RegisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyDebuffFrame4:RegisterEvent("UNIT_AURA") BufferMasterPartyDebuffFrame4:Show() BuffMaster_UpdatePartyBuffs("party1", "BufferMasterPartyBuffFrame1") BuffMaster_UpdatePartyBuffs("party2", "BufferMasterPartyBuffFrame2") BuffMaster_UpdatePartyBuffs("party3", "BufferMasterPartyBuffFrame3") BuffMaster_UpdatePartyBuffs("party4", "BufferMasterPartyBuffFrame4") BuffMaster_UpdatePartyDebuffs("party1", "BufferMasterPartyDebuffFrame1") BuffMaster_UpdatePartyDebuffs("party2", "BufferMasterPartyDebuffFrame2") BuffMaster_UpdatePartyDebuffs("party3", "BufferMasterPartyDebuffFrame3") BuffMaster_UpdatePartyDebuffs("party4", "BufferMasterPartyDebuffFrame4") 
if (not BuffMaster_OriginalPartyMemberFrame_RefreshBuffs) then
 BuffMaster_OriginalPartyMemberFrame_RefreshBuffs = PartyMemberFrame_RefreshBuffs PartyMemberFrame_RefreshBuffs = BuffMaster_SuppressPartyRefresh 
end 
if (not BuffMaster_OriginalPartyMemberBuffTooltip_Update) then
 BuffMaster_OriginalPartyMemberBuffTooltip_Update = PartyMemberBuffTooltip_Update PartyMemberBuffTooltip_Update = BuffMaster_HidePartyTooltip 
end 
for i=1, MAX_PARTY_DEBUFFS do
 getglobal("PartyMemberFrame1Debuff"..i):Hide() getglobal("PartyMemberFrame2Debuff"..i):Hide() getglobal("PartyMemberFrame3Debuff"..i):Hide() getglobal("PartyMemberFrame4Debuff"..i):Hide() 
end BUFFMASTER_SHOW_PARTY_BUFF_ENABLED = 1 
elseif (BuffMaster_Value012 == 0 and BUFFMASTER_SHOW_PARTY_BUFF_ENABLED) then
 BufferMasterPartyBuffFrame1:UnregisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyBuffFrame1:UnregisterEvent("UNIT_AURA") BufferMasterPartyBuffFrame1:Hide() BufferMasterPartyBuffFrame2:UnregisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyBuffFrame2:UnregisterEvent("UNIT_AURA") BufferMasterPartyBuffFrame2:Hide() BufferMasterPartyBuffFrame3:UnregisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyBuffFrame3:UnregisterEvent("UNIT_AURA") BufferMasterPartyBuffFrame3:Hide() BufferMasterPartyBuffFrame4:UnregisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyBuffFrame4:UnregisterEvent("UNIT_AURA") BufferMasterPartyBuffFrame4:Hide() BufferMasterPartyDebuffFrame1:UnregisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyDebuffFrame1:UnregisterEvent("UNIT_AURA") BufferMasterPartyDebuffFrame1:Hide() BufferMasterPartyDebuffFrame2:UnregisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyDebuffFrame2:UnregisterEvent("UNIT_AURA") BufferMasterPartyDebuffFrame2:Hide() BufferMasterPartyDebuffFrame3:UnregisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyDebuffFrame3:UnregisterEvent("UNIT_AURA") BufferMasterPartyDebuffFrame3:Hide() BufferMasterPartyDebuffFrame4:UnregisterEvent("PARTY_MEMBERS_CHANGED") BufferMasterPartyDebuffFrame4:UnregisterEvent("UNIT_AURA") BufferMasterPartyDebuffFrame4:Hide() 
if (BuffMaster_OriginalPartyMemberFrame_RefreshBuffs) then
 PartyMemberFrame_RefreshBuffs = BuffMaster_OriginalPartyMemberFrame_RefreshBuffs BuffMaster_OriginalPartyMemberFrame_RefreshBuffs = nil 
end 
if (BuffMaster_OriginalPartyMemberBuffTooltip_Update) then
 PartyMemberBuffTooltip_Update = BuffMaster_OriginalPartyMemberBuffTooltip_Update BuffMaster_OriginalPartyMemberBuffTooltip_Update = nil 
end BUFFMASTER_SHOW_PARTY_BUFF_ENABLED = nil 
end 
end ) BuffMaster_RegisterCheckBox( "BuffMaster", BUFFMASTER_SHOW_TARGET_BUFF, nil, "EnableTargetBuffer", 1, 
function (BuffMaster_Value012) 
if (BuffMaster_Value012 == 1) then
 
if (not BuffMaster_OriginalTargetDebuffButton_Update) then
 BuffMaster_OriginalTargetDebuffButton_Update = TargetDebuffButton_Update TargetDebuffButton_Update = BuffMaster_UpdateTargetAuras TargetDebuffButton_Update() 
end 
else 
if (BuffMaster_OriginalTargetDebuffButton_Update) then
 TargetDebuffButton_Update = BuffMaster_OriginalTargetDebuffButton_Update BuffMaster_OriginalTargetDebuffButton_Update = nil TargetDebuffButton_Update() 
end 
end 
end ) 
end 
function BufferMasterPartyBuffFrame_OnEvent(BuffMaster_Value022) BuffMaster_UpdatePartyBuffs() 
end 
function BufferMasterPartyDebuffFrame_OnEvent(BuffMaster_Value022) BuffMaster_UpdatePartyDebuffs() 
end 
function BuffMaster_UpdatePartyBuffs(BuffMaster_Value023, BuffMaster_Value024) 
local buff, buffButton 
for i=1, MAX_PARTY_TOOLTIP_BUFFS do
 
if (not BuffMaster_Value023) then
 buff = UnitBuff("party"..this:GetID(), i) 
else buff = UnitBuff(BuffMaster_Value023, i) 
end 
if (not BuffMaster_Value024) then
 BuffMaster_Value024 = this:GetName() 
end 
if ( buff ) then
 getglobal(BuffMaster_Value024.."Buff"..i.."Icon"):SetTexture(buff) getglobal(BuffMaster_Value024.."Buff"..i):Show() 
else getglobal(BuffMaster_Value024.."Buff"..i):Hide() 
end 
end 
end 
function BuffMaster_UpdatePartyDebuffs(BuffMaster_Value023, BuffMaster_Value024) 
local buff, buffButton 
for i=1, MAX_PARTY_TOOLTIP_DEBUFFS do
 
if (not BuffMaster_Value023) then
 buff = UnitDebuff("party"..this:GetID(), i) 
else buff = UnitDebuff(BuffMaster_Value023, i) 
end 
if (not BuffMaster_Value024) then
 BuffMaster_Value024 = this:GetName() 
end 
if ( buff ) then
 getglobal(BuffMaster_Value024.."Debuff"..i.."Icon"):SetTexture(buff) getglobal(BuffMaster_Value024.."Debuff"..i):Show() 
else getglobal(BuffMaster_Value024.."Debuff"..i):Hide() 
end 
end 
end 
function BuffMaster_HidePartyTooltip() PartyMemberBuffTooltip:Hide() 
end 
function BuffMaster_SuppressPartyRefresh() 
end 
function BuffMaster_UpdateDuration(buffButton, timeLeft) 
local duration = getglobal(buffButton:GetName().."Duration")
local font,size,flags = GameFontNormalSmall:GetFont()
duration:SetFont(font,14,flags)
duration:ClearAllPoints()
duration:SetPoint("TOP",buffButton,"BOTTOM",0,0)
duration:SetJustifyH("CENTER") 
if ( SHOW_BUFF_DURATIONS == "1" and timeLeft ) then
 duration:SetText(BuffMaster_FormatTime(timeLeft)) 
if (timeLeft < BUFF_WARNING_TIME) then
 duration:SetVertexColor(RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b) 
elseif ( timeLeft < BUFF_DURATION_WARNING_TIME ) then
 duration:SetVertexColor(HIGHLIGHT_FONT_COLOR.r, HIGHLIGHT_FONT_COLOR.g, HIGHLIGHT_FONT_COLOR.b) 
else duration:SetVertexColor(0.0, 1.0, 0.0) 
end duration:Show() 
else duration:Hide() 
end 
end 
function BuffMaster_UpdateBuffButton() 
local buffDuration = getglobal(this:GetName().."Duration") 
if ( this.untilCancelled == 1 ) then
 buffDuration:SetText("|cff00ff00N/A|r") 
return 
end 
local buffIndex = this.buffIndex 
local timeLeft = GetPlayerBuffTimeLeft(buffIndex) 
if ( timeLeft < BUFF_WARNING_TIME ) then
 this:SetAlpha(BUFF_ALPHA_VALUE) 
else this:SetAlpha(1.0) 
end BuffFrame_UpdateDuration(this, timeLeft) 
if ( BuffFrameUpdateTime > 0 ) then
 
return 
end 
if ( GameTooltip:IsOwned(this) ) then
 GameTooltip:SetPlayerBuff(buffIndex) 
end 
end 
function BuffMaster_UpdateEnchant(elapsed) 
local hasMainHandEnchant, mainHandExpiration, mainHandCharges, hasOffHandEnchant, offHandExpiration, offHandCharges = GetWeaponEnchantInfo() 
if ( not hasMainHandEnchant and not hasOffHandEnchant ) then
 TempEnchant1:Hide() TempEnchant1Duration:Hide() TempEnchant2:Hide() TempEnchant2Duration:Hide() BuffFrame:SetPoint("TOPRIGHT", "TemporaryEnchantFrame", "TOPRIGHT", 0, 0) 
return 
end 
local enchantButton 
local textureName 
local buffAlphaValue 
local enchantIndex = 0 
if ( hasOffHandEnchant ) then
 enchantIndex = enchantIndex + 1 textureName = GetInventoryItemTexture("player", 17) TempEnchant1:SetID(17) TempEnchant1Icon:SetTexture(textureName) TempEnchant1:Show() hasEnchant = 1 
if (offHandCharges>0) then
 TempEnchant1Count:SetText("|cff00ff00"..offHandCharges.."|r") TempEnchant1Count:Show() 
else TempEnchant1Count:Hide() 
end 
if ( offHandExpiration ) then
 offHandExpiration = offHandExpiration/1000 
end BuffFrame_UpdateDuration(TempEnchant1, offHandExpiration) 
if ( offHandExpiration and offHandExpiration < BUFF_WARNING_TIME ) then
 TempEnchant1:SetAlpha(BUFF_ALPHA_VALUE) 
else TempEnchant1:SetAlpha(1.0) 
end 
end 
if ( hasMainHandEnchant ) then
 enchantIndex = enchantIndex + 1 enchantButton = getglobal("TempEnchant"..enchantIndex) textureName = GetInventoryItemTexture("player", 16) enchantButton:SetID(16) getglobal(enchantButton:GetName().."Icon"):SetTexture(textureName) 
local enchantCount = getglobal(enchantButton:GetName().."Count") enchantButton:Show() hasEnchant = 1 
if (mainHandCharges>0) then
 enchantCount:SetText("|cff00ff00"..mainHandCharges.."|r") enchantCount:Show() 
else enchantCount:Hide() 
end 
if ( mainHandExpiration ) then
 mainHandExpiration = mainHandExpiration/1000 
end BuffFrame_UpdateDuration(enchantButton, mainHandExpiration) 
if ( mainHandExpiration and mainHandExpiration < BUFF_WARNING_TIME ) then
 enchantButton:SetAlpha(BUFF_ALPHA_VALUE) 
else enchantButton:SetAlpha(1.0) 
end 
end 
for i=enchantIndex+1, 2 do
 getglobal("TempEnchant"..i):Hide() getglobal("TempEnchant"..i.."Duration"):Hide() getglobal("TempEnchant"..i.."Count"):Hide() 
end TemporaryEnchantFrame:SetWidth(enchantIndex * 32) BuffFrame:SetPoint("TOPRIGHT", "TemporaryEnchantFrame", "TOPLEFT", -5, 0) 
end BuffMaster_Value025 = 16 BuffMaster_Value026 = 16 
function BuffMaster_EnsureTargetBuffs() 
local BuffMaster_Value028 
local BuffMaster_Value029 
for BuffMaster_Value028 = 1, BuffMaster_Value025, 1 do
 BuffMaster_Value029 = getglobal("TargetFrameBuff"..BuffMaster_Value028) 
if (not BuffMaster_Value029) then
 BuffMaster_CreateTargetBuff("TargetFrameBuff"..BuffMaster_Value028) 
end 
end 
end 
function BuffMaster_LayoutTargetAuras(BuffMaster_Value032, BuffMaster_Value033, BuffMaster_Value034, BuffMaster_Value035, BuffMaster_Value036, BuffMaster_Value037) 
local BuffMaster_Value028 
local BuffMaster_Value038, BuffMaster_Value039 
local BuffMaster_Value040, BuffMaster_Value041 
local BuffMaster_Value042, BuffMaster_Value043 
local BuffMaster_Value044, BuffMaster_Value045 
local BuffMaster_Value046, BuffMaster_Value047 
local BuffMaster_Value048, BuffMaster_Value049 
if (UnitIsFriend("player", "target")) then
 BuffMaster_Value038 = "TargetFrameBuff" BuffMaster_Value039 = "TargetFrameDebuff" BuffMaster_Value046 = nil BuffMaster_Value047 = "Border" BuffMaster_Value040 = BuffMaster_Value032 BuffMaster_Value041 = BuffMaster_Value035 BuffMaster_Value044 = BuffMaster_Value033 BuffMaster_Value045 = BuffMaster_Value036 BuffMaster_Value042 = BuffMaster_Value034 BuffMaster_Value043 = BuffMaster_Value037 BuffMaster_Value048 = BuffMaster_Value025 BuffMaster_Value049 = BuffMaster_Value026 
else BuffMaster_Value038 = "TargetFrameDebuff" BuffMaster_Value039 = "TargetFrameBuff" BuffMaster_Value046 = "Border" BuffMaster_Value047 = nil BuffMaster_Value040 = BuffMaster_Value035 BuffMaster_Value041 = BuffMaster_Value032 BuffMaster_Value044 = BuffMaster_Value036 BuffMaster_Value045 = BuffMaster_Value033 BuffMaster_Value042 = BuffMaster_Value037 BuffMaster_Value043 = BuffMaster_Value034 BuffMaster_Value048 = BuffMaster_Value026 BuffMaster_Value049 = BuffMaster_Value025 
end 
local BuffMaster_Value050 
local BuffMaster_Value051 
local BuffMaster_Value052 = math.floor((BuffMaster_Value040 + BuffMaster_Value044 - 1)/BuffMaster_Value044) BuffMaster_Value051 = 1 
while (BuffMaster_Value051 <= BuffMaster_Value052) do
 
local BuffMaster_Value053 = BuffMaster_Value050 
local __index = (BuffMaster_Value051 - 1) * BuffMaster_Value044 + 1 BuffMaster_Value050 = BuffMaster_Value038..__index 
if (not BuffMaster_Value053) then
 getglobal(BuffMaster_Value050):SetPoint("TOPLEFT", "TargetFrame", "BOTTOMLEFT", 5, 32) 
else getglobal(BuffMaster_Value050):SetPoint("TOPLEFT", BuffMaster_Value053, "BOTTOMLEFT", 0, -2) 
end 
local BuffMaster_Value054 = BuffMaster_Value051 * BuffMaster_Value044 
if (BuffMaster_Value054 > BuffMaster_Value048) then
 BuffMaster_Value054 = BuffMaster_Value048 
end 
for BuffMaster_Value028 = __index + 1, BuffMaster_Value054, 1 do
 getglobal(BuffMaster_Value038..BuffMaster_Value028):ClearAllPoints() getglobal(BuffMaster_Value038..BuffMaster_Value028):SetPoint("LEFT", BuffMaster_Value038..(BuffMaster_Value028-1), "RIGHT", 3, 0) 
end BuffMaster_Value051 = BuffMaster_Value051 + 1 
end 
local BuffMaster_Value055 = math.floor((BuffMaster_Value041 + BuffMaster_Value045 - 1)/BuffMaster_Value045) BuffMaster_Value051 = 1 
while (BuffMaster_Value051 <= BuffMaster_Value055) do
 
local BuffMaster_Value053 = BuffMaster_Value050 
local __index = (BuffMaster_Value051 - 1) * BuffMaster_Value045 + 1 BuffMaster_Value050 = BuffMaster_Value039..__index 
if (not BuffMaster_Value053) then
 getglobal(BuffMaster_Value050):SetPoint("TOPLEFT", "TargetFrame", "BOTTOMLEFT", 5, 32) 
else getglobal(BuffMaster_Value050):SetPoint("TOPLEFT", BuffMaster_Value053, "BOTTOMLEFT", 0, -2) 
end 
local BuffMaster_Value054 = BuffMaster_Value051 * BuffMaster_Value045 
if (BuffMaster_Value054 > BuffMaster_Value049) then
 BuffMaster_Value054 = BuffMaster_Value049 
end 
for BuffMaster_Value028 = __index + 1, BuffMaster_Value054, 1 do
 getglobal(BuffMaster_Value039..BuffMaster_Value028):ClearAllPoints() getglobal(BuffMaster_Value039..BuffMaster_Value028):SetPoint("LEFT", BuffMaster_Value039..(BuffMaster_Value028-1), "RIGHT", 3, 0) 
end BuffMaster_Value051 = BuffMaster_Value051 + 1 
end 
if (BuffMaster_Value042) then
 
for BuffMaster_Value028 = 1, BuffMaster_Value048, 1 do
 getglobal(BuffMaster_Value038..BuffMaster_Value028):SetWidth(17) getglobal(BuffMaster_Value038..BuffMaster_Value028):SetHeight(17) 
if (BuffMaster_Value046) then
 getglobal(BuffMaster_Value038..BuffMaster_Value028..BuffMaster_Value046):SetWidth(19) getglobal(BuffMaster_Value038..BuffMaster_Value028..BuffMaster_Value046):SetHeight(19) 
end 
end 
else 
for BuffMaster_Value028 = 1, BuffMaster_Value048, 1 do
 getglobal(BuffMaster_Value038..BuffMaster_Value028):SetWidth(21) getglobal(BuffMaster_Value038..BuffMaster_Value028):SetHeight(21) 
if (BuffMaster_Value046) then
 getglobal(BuffMaster_Value038..BuffMaster_Value028..BuffMaster_Value046):SetWidth(23) getglobal(BuffMaster_Value038..BuffMaster_Value028..BuffMaster_Value046):SetHeight(23) 
end 
end 
end 
if (BuffMaster_Value043) then
 
for BuffMaster_Value028 = 1, BuffMaster_Value049, 1 do
 getglobal(BuffMaster_Value039..BuffMaster_Value028):SetWidth(17) getglobal(BuffMaster_Value039..BuffMaster_Value028):SetHeight(17) 
if (BuffMaster_Value047) then
 getglobal(BuffMaster_Value039..BuffMaster_Value028..BuffMaster_Value047):SetWidth(19) getglobal(BuffMaster_Value039..BuffMaster_Value028..BuffMaster_Value047):SetHeight(19) 
end 
end 
else 
for BuffMaster_Value028 = 1, BuffMaster_Value048, 1 do
 getglobal(BuffMaster_Value039..BuffMaster_Value028):SetWidth(21) getglobal(BuffMaster_Value039..BuffMaster_Value028):SetHeight(21) 
if (BuffMaster_Value047) then
 getglobal(BuffMaster_Value039..BuffMaster_Value028..BuffMaster_Value047):SetWidth(23) getglobal(BuffMaster_Value039..BuffMaster_Value028..BuffMaster_Value047):SetHeight(23) 
end 
end 
end 
end 
function BuffMaster_CollectTargetAuras() 
local BuffMaster_Value028 
local BuffMaster_Value057, BuffMaster_Value058 
local BuffMaster_Value032 = 0 
for BuffMaster_Value028 = 1, BuffMaster_Value025, 1 do
 BuffMaster_Value057 = UnitBuff("target", BuffMaster_Value028) BuffMaster_Value058 = getglobal("TargetFrameBuff"..BuffMaster_Value028) 
if (not BuffMaster_Value058) then
 BuffMaster_EnsureTargetBuffs() BuffMaster_Value058 = getglobal("TargetFrameBuff"..BuffMaster_Value028) 
end 
if ( BuffMaster_Value057 ) then
 getglobal("TargetFrameBuff"..BuffMaster_Value028.."Icon"):SetTexture(BuffMaster_Value057) BuffMaster_Value058:Show() BuffMaster_Value032 = BuffMaster_Value032 + 1 
else BuffMaster_Value058:Hide() 
end BuffMaster_Value058.id = BuffMaster_Value028 
end 
local BuffMaster_Value059, BuffMaster_Value060, BuffMaster_Value061, BuffMaster_Value062, BuffMaster_Value063 
local BuffMaster_Value064 
local BuffMaster_Value035 = 0 
for BuffMaster_Value028 = 1, BuffMaster_Value026, 1 do
 
local BuffMaster_Value065 = getglobal("TargetFrameDebuff"..BuffMaster_Value028.."Border") BuffMaster_Value059, BuffMaster_Value061, BuffMaster_Value062 = UnitDebuff("target", BuffMaster_Value028) BuffMaster_Value060 = getglobal("TargetFrameDebuff"..BuffMaster_Value028) 
if ( BuffMaster_Value059 ) then
 getglobal("TargetFrameDebuff"..BuffMaster_Value028.."Icon"):SetTexture(BuffMaster_Value059) BuffMaster_Value064 = getglobal("TargetFrameDebuff"..BuffMaster_Value028.."Count") 
if ( BuffMaster_Value062 ) then
 BuffMaster_Value063 = DebuffTypeColor[BuffMaster_Value062] 
else BuffMaster_Value063 = DebuffTypeColor["none"] 
end 
if ( BuffMaster_Value061 > 1 ) then
 BuffMaster_Value064:SetText(BuffMaster_Value061) BuffMaster_Value064:Show() 
else BuffMaster_Value064:Hide() 
end BuffMaster_Value065:SetVertexColor(BuffMaster_Value063.r, BuffMaster_Value063.g, BuffMaster_Value063.b) BuffMaster_Value060:Show() BuffMaster_Value035 = BuffMaster_Value035 + 1 
else BuffMaster_Value060:Hide() 
end BuffMaster_Value060.id = BuffMaster_Value028 
end 
return BuffMaster_Value032, BuffMaster_Value035 
end 
function BuffMaster_CreateTargetBuff(BuffMaster_Value066) 
return CreateFrame("Button", BuffMaster_Value066, TargetFrame, "TargetBuffButtonTemplate") 
end 
function BuffMaster_UpdateTargetAuras()
local prefix = BuffMaster_TargetAnchors()
if prefix ~= "TargetFrameBuff" then
 if BuffMaster_OriginalTargetDebuffButton_Update then return BuffMaster_OriginalTargetDebuffButton_Update() end
 return
end 
local buff, buffButton 
local button 
local numBuffs = 0 
local BuffMaster_Value032, BuffMaster_Value035 = BuffMaster_CollectTargetAuras() 
local BuffMaster_Value067, BuffMaster_Value068 
local BuffMaster_Value069, BuffMaster_Value070 
if ( TargetofTargetFrame:IsShown() ) then
 
if (BuffMaster_Value032 <= 8) then
 BuffMaster_Value067 = 4 BuffMaster_Value069 = nil 
else BuffMaster_Value067 = 5 BuffMaster_Value069 = 1 
end 
if (BuffMaster_Value035 <= 8) then
 BuffMaster_Value068 = 4 BuffMaster_Value070 = nil 
else BuffMaster_Value068 = 5 BuffMaster_Value070 = 1 
end 
else 
if (BuffMaster_Value032 <= 10) then
 BuffMaster_Value067 = 5 BuffMaster_Value069 = nil 
else BuffMaster_Value067 = 6 BuffMaster_Value069 = 1 
end 
if (BuffMaster_Value035 <= 10) then
 BuffMaster_Value068 = 5 BuffMaster_Value070 = nil 
else BuffMaster_Value068 = 6 BuffMaster_Value070 = 1 
end 
end BuffMaster_LayoutTargetAuras(BuffMaster_Value032, BuffMaster_Value067, BuffMaster_Value069, BuffMaster_Value035, BuffMaster_Value068, BuffMaster_Value070) 
end 
