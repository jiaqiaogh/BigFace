-- Purge entrys not seen since X weeks
-- 修改by狗血编剧男 2020.3.29
SCCN_PURGEWEEKS = 4;

-------------------------------------------------
-- DEFAULT VARIABLES
-------------------------------------------------
	if( not ChatMODCharacterSettings.SCCN_storage ) then ChatMODCharacterSettings.SCCN_storage = { Skyhawk = { c=7, t=123} }; end;
	if( not ChatMODSettings.SCCN_mousescroll ) then ChatMODSettings.SCCN_mousescroll   = 1; end;
	if( not ChatMODSettings.SCCN_hidechanname ) then ChatMODSettings.SCCN_hidechanname = 0; end;
	if( not ChatMODSettings.SCCN_shortchanname ) then ChatMODSettings.SCCN_shortchanname = 1; end;
	if( not ChatMODSettings.SCCN_colornicks ) then ChatMODSettings.SCCN_colornicks   = 1; end;
	if( not ChatMODSettings.SCCN_topeditbox ) then ChatMODSettings.SCCN_topeditbox   = 0; end;
	if( not ChatMODSettings.SCCN_timestamp ) then ChatMODSettings.SCCN_timestamp     = 1; end;
	if( not ChatMODSettings.SCCN_hyperlinker )  then ChatMODSettings.SCCN_hyperlinker = 1; end;
	if( not ChatMODSettings.SCCN_selfhighlight )  then ChatMODSettings.SCCN_selfhighlight = 1; end;
	if( not ChatMODSettings.SCCN_clickinvite )  then ChatMODSettings.SCCN_clickinvite = 1; end;
	if( not ChatMODSettings.SCCN_editboxkeys )  then ChatMODSettings.SCCN_editboxkeys = 1; end;
	if( not ChatMODSettings.SCCN_chatstring )  then ChatMODSettings.SCCN_chatstring = 1; end;
	if( not ChatMODSettings.SCCN_selfhighlightmsg )  then ChatMODSettings.SCCN_selfhighlightmsg = 1; end;
	if( not SCCN_SHOWLEVEL )  then SCCN_SHOWLEVEL = 1; end;
	if( not ChatMODSettings.SCCN_Highlight_Text ) then ChatMODSettings.SCCN_Highlight_Text = {}; end;
	if( not ChatMODSettings.SCCN_Highlight ) then ChatMODSettings.SCCN_Highlight = 0; end;
	if( not ChatMODSettings.SCCN_AutoBGMap ) then ChatMODSettings.SCCN_AutoBGMap = 0; end;
	if( not ChatMODSettings.SCCN_Chan_Replace ) then ChatMODSettings.SCCN_Chan_Replace = {
	[1] = "公会",
	[2] = "小队",
	[3] = "官员",
	[4] = "团队",
	[5] = "世界频道",
	[6] = "",
	[7] = "",
	[8] = "",
	[9] = "",
	}; end;
	if( not ChatMODSettings.SCCN_Chan_ReplaceWith ) then ChatMODSettings.SCCN_Chan_ReplaceWith = {
	[1] = "会",
	[2] = "队",
	[3] = "官",
	[4] = "团",
	[5] = "世",
	[6] = "",
	[7] = "",
	[8] = "",
	[9] = "",	
	}; end;
	if( not ChatMODSettings.SCCN_chatsound ) then ChatMODSettings.SCCN_chatsound = {[1] = 1,[2] = 2,[3] = 3,[4] = 4,[5] = 5,} end
	if( not ChatMODSettings.SCCN_InChatHighlight ) then ChatMODSettings.SCCN_InChatHighlight = 1; end;	
	if( not ChatMODSettings.SCCN_AllSticky ) then ChatMODSettings.SCCN_AllSticky = 1; end;
	if( not ChatMODSettings.SCCN_NOFADE ) then ChatMODSettings.SCCN_NOFADE = 0; end;
	if( not ChatMODSettings.SCCN_disablewhocheck ) then ChatMODSettings.SCCN_disablewhocheck = 0; end;

	SCCN_IGNORE_HNAMES = {
	"ist",
	"with",
	"duel",
	"gm",
	"fight",
	"unkown",
	"stimme",
	"won",
	"core",
	"done",
	"quest",
	"general",
    "defense",
    "party",
    "raid",
    "battleground",
    "gruppe",
    "gilde"     
	}
	
	
	-- misc
	
	ChatMOD_Loaded = true;
	SCCN_OutsideBG = 1;
	SCCNOnScreenMessage = "";
	local ChatFrame_OnEvent_Org;
	local ORG_AddMessage = nil;
	SCCN_EntrysConverted = 0;
	SCCN_INVITEFOUND = nil;
	
-- because RAID_CLASS_COLORS is not working always as intended (dont figured out why exactly) I using this.
	local SCCN_RAID_COLORS = {
		HUNTER = "|cffABD473",
		WARLOCK = "|cff9482C9",
		PRIEST = "|cffFFFFFF",
		PALADIN = "|cffF58CBA",
		MAGE = "|cff69CCFF",
		ROGUE = "|cffFFF569",
		DRUID = "|cffFF7D0A",
		SHAMAN = "|cff2773FF",
		WARRIOR = "|cffC79C6E",
		DEFAULT = "|cffa0a0a0"};
-- Some Colors
	local COLOR = { 
		RED     = "|cffff0000",
		GREEN   = "|cff10ff10",
		BLUE    = "|cff0000ff",
		MAGENTA = "|cffff00ff",
		YELLOW  = "|cffffff00",
		ORANGE  = "|cffff9c00",
		CYAN    = "|cff00ffff",
		WHITE   = "|cffffffff",
		SILVER  = "|ca0a0a0a0"
	}
-------------------------------------------------
-- DEFAULT FUNCTIONS
-------------------------------------------------
function solColorChatNicks_OnLoad()
	-- Register Events
		this:RegisterEvent("VARIABLES_LOADED");
		this:RegisterEvent("FRIENDLIST_UPDATE");
		this:RegisterEvent("RAID_ROSTER_UPDATE");
		this:RegisterEvent("GUILD_ROSTER_UPDATE");
		this:RegisterEvent("PARTY_MEMBERS_CHANGED");
		this:RegisterEvent("UPDATE_WORLD_STATES"); 
		this:RegisterEvent("ZONE_CHANGED_NEW_AREA");
		this:RegisterEvent("GOSSIP_SHOW");
		this:RegisterEvent("CHAT_MSG_GUILD");
		this:RegisterEvent("CHAT_MSG_WHISPER");
		this:RegisterEvent("CHAT_MSG_OFFICER");
		this:RegisterEvent("CHAT_MSG_PARTY");
		this:RegisterEvent("CHAT_MSG_RAID");
		this:RegisterEvent("CHAT_MSG_RAID_LEADER");
		this:RegisterEvent("UNIT_FOCUS");
		this:RegisterEvent("PLAYER_TARGET_CHANGED");
		if ChatMODSettings.SCCN_disablewhocheck == 1 then this:RegisterEvent("WHO_LIST_UPDATE") end;
		this:RegisterEvent("CHAT_MSG_SYSTEM");
		table.insert(UISpecialFrames, "SCCNConfigForm")
	--聊天框初始默认位置
		--[[for i=1, NUM_CHAT_WINDOWS do
			FCF_DockUpdate()
		end
		ChatFrame1:ClearAllPoints();
		ChatFrame1:SetPoint("BOTTOMLEFT", "UIParent", "BOTTOMLEFT", 0, 32);
		ChatFrame1:SetWidth(296);
		ChatFrame1:SetHeight(120);
		ChatFrame1:SetUserPlaced(1)--]]
	--屏蔽红字
	    ChatMODSettings.ErrorRedirect_IsEnabled = false;
	    ChatMODSettings.ErrorRedirect_Frame = "";

	    ErrorRedirect_Org_AddMessage = UIErrorsFrame.AddMessage;
	    UIErrorsFrame.AddMessage = ErrorRedirect_AddMessage;
end

function solColorChatNicks_OnEvent(event)
 if strsub(event, 1, 16) == "VARIABLES_LOADED" then
        ChatMOD_LoadSettings()
		-- Fade controll
		if ChatMODSettings.SCCN_NOFADE == 1 then
			SCCNnofade();
		end
		-- confab compatibility
		if ( CONFAB_VERSION ) then
			SCCN_write(SCCN_CONFAB);
			ChatMODSettings.SCCN_topeditbox   = 9;
		else
			-- top editbox
			SCCN_EditBox(ChatMODSettings.SCCN_topeditbox);
		end

        if SendChatMessage_Org == nil then
            SendChatMessage_Org = SendChatMessage
            SendChatMessage = ChatMOD_SendChatMessage
        end

		if ChatFrame_OnEvent_Org == nil then
			ChatFrame_OnEvent_Org = ChatFrame_OnEvent;
			ChatFrame_OnEvent = solColorChatNicks_ChatFrame_OnEvent;
		  	-- Sticky 
			ChatMOD_sticky(ChatMODSettings.SCCN_AllSticky);
		end
		if( ChatMODSettings.SCCN_hyperlinker == 1 ) then
		  -- catches URL's
			SCCN_Org_SetItemRef = SetItemRef;
			SetItemRef = SCCN_SetItemRef;
		end
		-- Native frame timer; preserve the original delayed tasks.
        local timer = CreateFrame("Frame", nil, UIParent);
        local elapsed, stage = 0, 0;
        local dkp = DKPT_ChatFrame_OnEvent ~= nil;
        timer:SetScript("OnUpdate", function()
            elapsed = elapsed + arg1;
            if stage == 0 and elapsed >= 3 then
                stage = 1; SCCN_write(" ");
            end
            if stage == 1 and elapsed >= 5 then
                stage = 2; solColorChatNicks_PurgeDB();
                if not dkp then timer:SetScript("OnUpdate", nil); timer:Hide(); end
            end
            if stage == 2 and dkp and elapsed >= 20 then
                stage = 3; timer:SetScript("OnUpdate", nil); timer:Hide();
                if DKPT_ChatFrame_OnEvent then SCCN_DKPTABLE_WORKAROUND(); end
            end
        end);
		-- refill
		if IsInGuild() then GuildRoster(); end
		if GetNumFriends() > 0 then ShowFriends(); end
		-- store original chat Editbox history buffer size
		SCCN_EditBoxKeysToggle(ChatMODSettings.SCCN_editboxkeys);
		-- replacing chat some customized strings
		SCCN_CustomizeChatString(ChatMODSettings.SCCN_chatstring);
		-- config dialog fillin
		SCCN_Config_OnLoad();
		-- Sound dialog setup
		SCCN_CHATSOUND_ONLOAD();
 elseif ( event == "CHAT_MSG_WHISPER" or event == "CHAT_MSG_GUILD" or event == "CHAT_MSG_OFFICER" or event == "CHAT_MSG_PARTY" or event == "CHAT_MSG_RAID" or event == "CHAT_MSG_RAID_LEADER") then
		local msgtype = string.sub (event, 10)
		if ChatMODSettings.SCCN_chatsound then
			if ( ChatMODSettings.SCCN_chatsound[1] or ChatMODSettings.SCCN_chatsound[2] or ChatMODSettings.SCCN_chatsound[3] or ChatMODSettings.SCCN_chatsound[4] or ChatMODSettings.SCCN_chatsound[5] ) then
				if msgtype then
						if( ChatMODSettings.SCCN_chatsound[5] > 0 and msgtype == "WHISPER" ) then
							SCCN_PLAYSOUND(ChatMODSettings.SCCN_chatsound[5]);
						elseif( ChatMODSettings.SCCN_chatsound[4] > 0 and msgtype == "RAID" ) then
							SCCN_PLAYSOUND(ChatMODSettings.SCCN_chatsound[4]);
						elseif( ChatMODSettings.SCCN_chatsound[3] > 0 and msgtype == "PARTY" ) then
							SCCN_PLAYSOUND(ChatMODSettings.SCCN_chatsound[3]);
						elseif( ChatMODSettings.SCCN_chatsound[2] > 0 and msgtype == "OFFICER" ) then
							SCCN_PLAYSOUND(ChatMODSettings.SCCN_chatsound[2]);
						elseif( ChatMODSettings.SCCN_chatsound[1] > 0 and msgtype == "GUILD" ) then
							SCCN_PLAYSOUND(ChatMODSettings.SCCN_chatsound[1]);
						end
				end
			end
		end
 elseif strsub(event, 1, 17) == "FRIENDLIST_UPDATE" then
	solColorChatNicks_InsertFriends();	
 elseif strsub(event, 1, 19) == "GUILD_ROSTER_UPDATE" then
	solColorChatNicks_InsertGuildMembers();
 elseif strsub(event, 1, 21) == "ZONE_CHANGED_NEW_AREA" then
	SCCN_BG_AutoMap();
 elseif event == "UNIT_FOCUS" or event == "PLAYER_TARGET_CHANGED" then
		solColorChatNicks_InsertTarget();
 elseif event == "WHO_LIST_UPDATE" and ChatMODSettings.SCCN_disablewhocheck == 1 then
		solColorChatNicks_InsertWhoList();
 elseif event == "CHAT_MSG_SYSTEM" and ChatMODSettings.SCCN_disablewhocheck == 1 then
		solColorChatNicks_InsertWhoText(arg1);
 end
end

function SCCN_DKPTABLE_WORKAROUND() 
	ChatFrame_OnEvent_Org = DKPT_ChatFrame_OnEvent;
	ChatFrame_OnEvent = solColorChatNicks_ChatFrame_OnEvent;
	SCCN_write("DKP_Table fix applied.");
end


function solColorChatNicks_PurgeDB()
	SCCN_purged = 0;
	SCCN_keept  = 0;
	SCCN_EntrysConverted = 0;
	SCCN_OldStorage = ChatMODCharacterSettings.SCCN_storage;
	ChatMODCharacterSettings.SCCN_storage = nil;
	ChatMODCharacterSettings.SCCN_storage = {};
	table.foreach(SCCN_OldStorage, solColorChatNicks_PurgeEntry);
	if( SCCN_EntrysConverted > 0 ) then
		SCCN_write("Purged: "..SCCN_purged..", Keept: "..SCCN_keept.." Converted to ".." :"..SCCN_EntrysConverted);
		SCCN_EntrysConverted = nil;
	else
		SCCN_write("|CFF00FF00ChatMOD");
	end	
	SCCN_OldStorage = nil;
	SCCN_purged = nil;
	SCCN_keept  = nil;
end

function solColorChatNicks_PurgeEntry(k,v)
		if( (SCCN_OldStorage[k]["t"] + (3600*24*7*SCCN_PURGEWEEKS) ) < time() ) then 
			SCCN_purged = SCCN_purged + 1;
		else
			local keyName = ChatMOD_prepName(k);
			ChatMODCharacterSettings.SCCN_storage[keyName] = { t=SCCN_OldStorage[k]["t"], c=SCCN_OldStorage[k]["c"] }
			SCCN_keept = SCCN_keept + 1;
		end
end

function ChatMOD_prepName(name)
	if name then 
		return string.lower(name)
	end
end

function SCCN_write(msg)
	if( msg ~= nil ) then
		--DEFAULT_CHAT_FRAME:AddMessage(" "..msg);
	end
end

function ChatMOD_sticky(state)
			if state == 1 then
				ChatTypeInfo["SAY"].sticky 		= 1;
				ChatTypeInfo["PARTY"].sticky 	= 1;
				ChatTypeInfo["GUILD"].sticky 	= 1;
				ChatTypeInfo["WHISPER"].sticky 	= 0; -- Use the 'R' key ;p 
				ChatTypeInfo["RAID"].sticky 	= 1;
				ChatTypeInfo["OFFICER"].sticky 	= 1;
				ChatTypeInfo["CHANNEL"].sticky 	= 1;
				ChatTypeInfo["CHANNEL1"].sticky 	= 1;
				ChatTypeInfo["CHANNEL2"].sticky 	= 1;
				ChatTypeInfo["CHANNEL3"].sticky 	= 1;
				ChatTypeInfo["CHANNEL4"].sticky 	= 1;
				ChatTypeInfo["CHANNEL5"].sticky 	= 1;
				ChatTypeInfo["CHANNEL6"].sticky 	= 1;
				ChatTypeInfo["CHANNEL7"].sticky 	= 1;
				ChatTypeInfo["CHANNEL8"].sticky 	= 1;
				ChatTypeInfo["CHANNEL9"].sticky 	= 1;
			else
				-- blizzards default stiky behavior
				ChatTypeInfo["SAY"].sticky 		= 1;
				ChatTypeInfo["PARTY"].sticky 	= 1;
				ChatTypeInfo["GUILD"].sticky 	= 1;
				ChatTypeInfo["WHISPER"].sticky 	= 0;
				ChatTypeInfo["RAID"].sticky 	= 1;
				ChatTypeInfo["OFFICER"].sticky 	= 0;
				ChatTypeInfo["CHANNEL"].sticky 	= 0;
				ChatTypeInfo["CHANNEL1"].sticky 	= 0;
				ChatTypeInfo["CHANNEL2"].sticky 	= 0;
				ChatTypeInfo["CHANNEL3"].sticky 	= 0;
				ChatTypeInfo["CHANNEL4"].sticky 	= 0;
				ChatTypeInfo["CHANNEL5"].sticky 	= 0;
				ChatTypeInfo["CHANNEL6"].sticky 	= 0;
				ChatTypeInfo["CHANNEL7"].sticky 	= 0;
				ChatTypeInfo["CHANNEL8"].sticky 	= 0;
				ChatTypeInfo["CHANNEL9"].sticky 	= 0;
			end	
end

-------------------------------------------------
-- CHAT FRAME MANIPULATION FUNCTIONS
-------------------------------------------------
function SCCNclearChat()
	local chatFrame;
	for i = 1, 7 do
		chatFrame = getglobal("ChatFrame"..i);
		if( (chatFrame ~= nil) and chatFrame:IsVisible() ) then
			chatFrame:Clear();
		end
	end
end

function SCCNnofade()
	if ChatMODSettings.SCCN_NOFADE == 1 then
		for i=1,7 do
			local frame = getglobal("ChatFrame"..i)
			frame:SetFading(0)
			frame:SetTimeVisible(3600)
		end
	else
		for i=1,7 do
			local frame = getglobal("ChatFrame"..i)
			frame:SetFading(1)
			frame:SetTimeVisible(300)
		end	
	end
end

function solColorChatNicks_ChatFrame_OnEvent(event)
		if( not this.ORG_AddMessage ) then
			this.ORG_AddMessage = this.AddMessage
			this.AddMessage = S_AddMessage
		end;
		if ChatMODSettings.SCCN_colornicks == 1 then 
			this.solColorChatNicks_Name = arg2;
		end
		-- Strip channel name
		if arg9 and event ~= nil and event ~= "CHAT_MSG_CHANNEL_NOTICE" then
			local _, _, strippedChannelName = string.find(arg9, "(.-)%s.*");
			this.solColorChatNicks_Channelname = strippedChannelName;
		end	 
	 -- Call original handler
	if event and ChatFrame_OnEvent_Org then ChatFrame_OnEvent_Org(event); end;
end

-- Normalize only the sender separator, before the existing chat formatting.
local ChatMOD_NameEvents = {
 CHAT_MSG_SAY=true, CHAT_MSG_YELL=true, CHAT_MSG_PARTY=true,
 CHAT_MSG_RAID=true, CHAT_MSG_RAID_LEADER=true, CHAT_MSG_RAID_WARNING=true,
 CHAT_MSG_GUILD=true, CHAT_MSG_OFFICER=true, CHAT_MSG_WHISPER=true,
 CHAT_MSG_WHISPER_INFORM=true, CHAT_MSG_CHANNEL=true, CHAT_MSG_BATTLEGROUND=true,
 CHAT_MSG_BATTLEGROUND_LEADER=true
}
local function ChatMOD_NormalizeNameSeparator(text, sender)
 if not sender or not ChatMOD_NameEvents[event] then return text end
 local pos = 1
 while true do
  local first, last, name = string.find(text, "|Hplayer:([^|]+)|h.-|h", pos)
  if not first then return text end
  if name == sender or string.sub(name,1,string.len(sender)+1) == sender..":" then
   local tail = string.sub(text,last+1)
   local color = ""
   if string.sub(tail,1,2) == "|r" then color="|r"; tail=string.sub(tail,3) end
   local _, finish
   -- UTF-8 punctuation must be matched as a whole, not a byte class.
   if not finish then _,finish=string.find(tail,"^%s*说：") end
   if not finish then _,finish=string.find(tail,"^%s*说:") end
   if not finish then _,finish=string.find(tail,"^%s*喊道：") end
   if not finish then _,finish=string.find(tail,"^%s*喊道:") end
   if not finish then _,finish=string.find(tail,"^%s*悄悄地说：") end
   if not finish then _,finish=string.find(tail,"^%s*悄悄地说:") end
   if not finish then _,finish=string.find(tail,"^%s*：") end
   if not finish then _,finish=string.find(tail,"^%s*:") end
   if finish then
    local body = string.sub(tail,finish+1)
    body = string.gsub(body,"^%s+","")
    while string.sub(body,1,3) == "　" do
     body = string.gsub(string.sub(body,4),"^%s+","")
    end
    local separator = event == "CHAT_MSG_SAY" and "说: " or ": "
    return string.sub(text,1,last)..color..separator..body
   end
   return text
  end
  pos=last+1
 end
end

-- Normalize native input header formats before the native layout calculation.
local ChatMOD_OriginalUpdateHeader = ChatEdit_UpdateHeader
function ChatEdit_UpdateHeader(editBox)
 local keys = {"CHAT_SAY_SEND","CHAT_YELL_SEND","CHAT_PARTY_SEND","CHAT_RAID_SEND",
  "CHAT_RAID_WARNING_SEND","CHAT_GUILD_SEND","CHAT_OFFICER_SEND","CHAT_WHISPER_SEND",
  "CHAT_CHANNEL_SEND","CHAT_BATTLEGROUND_SEND","CHAT_EMOTE_SEND"}
 local originals = {}
 for _, key in ipairs(keys) do
  local value = getglobal(key)
  if type(value) == "string" then
   originals[key] = value
   local normalized = string.gsub(value,"：",":")
   normalized = string.gsub(normalized,"%s*:%s*$",": ")
   setglobal(key,normalized)
  end
 end
 ChatMOD_OriginalUpdateHeader(editBox)
 for key,value in pairs(originals) do setglobal(key,value) end
end

-- Cycle available chat destinations without replacing the typed text.
local function ChatMOD_CycleChatChannel()
 local box = this
 if not box then return end
 local channels = {{kind="SAY"}}
 if GetNumPartyMembers()>0 then table.insert(channels,{kind="PARTY"}) end
 if GetNumRaidMembers()>0 then table.insert(channels,{kind="RAID"}) end
 if IsInGuild() then table.insert(channels,{kind="GUILD"}) end
 for i=1,10 do
  local id,name=GetChannelName(i)
  if id and id>0 and name then table.insert(channels,{kind="CHANNEL",id=id}) end
 end
 local index=0
 for i,v in ipairs(channels) do
  if box.chatType==v.kind and (v.kind~="CHANNEL" or tonumber(box.channelTarget)==v.id) then index=i; break end
 end
 local nextChannel=channels[math.mod(index,table.getn(channels))+1]
 box.chatType=nextChannel.kind
 if nextChannel.id then box.channelTarget=nextChannel.id end
 ChatEdit_UpdateHeader(box)
end
local ChatMOD_OriginalTab = ChatFrameEditBox:GetScript("OnTabPressed")
ChatFrameEditBox:SetScript("OnTabPressed",function()
 if string.sub(this:GetText() or "",1,1)=="/" then
  if ChatMOD_OriginalTab then ChatMOD_OriginalTab() end
  return
 end
 ChatMOD_CycleChatChannel()
end)

local ChatMOD_SenderZones={}
local function ChatMOD_StoreSenderZone(name,zone)
 local key=ChatMOD_prepName(name)
 if key then
  if type(zone)=="string" and zone~="" then ChatMOD_SenderZones[key]=zone
  else ChatMOD_SenderZones[key]=nil end
 end
end

local function ChatMOD_AppendSenderLevel(text,sender)
 if not text or not sender or not ChatMOD_NameEvents[event] or SCCN_SHOWLEVEL~=1 then return text end
 local level
 if sender==UnitName("player") then level=UnitLevel("player") end
 if not level then
  local key=ChatMOD_prepName(sender)
  local record=key and ChatMODCharacterSettings.SCCN_storage[key]
  level=record and record.l
 end
 level=tonumber(level)
 local zone=sender==UnitName("player") and GetZoneText() or ChatMOD_SenderZones[ChatMOD_prepName(sender)]
 local suffix=""
 if zone and zone~="" then
  local color=zone==GetZoneText() and "|cff00ff00" or "|cffffffff"
  suffix=color.."("..zone..")|r"
 end
 if level and level>=1 and level<60 then suffix=suffix..":"..level end
 if suffix=="" then return text end
 local pos=1
 while true do
  local first,last,name,display=string.find(text,"|Hplayer:([^|]+)|h(.-)|h",pos)
  if not first then return text end
  if name==sender or string.sub(name,1,string.len(sender)+1)==sender..":" then
   local a,b=string.find(display,sender,1,true)
   if a then
    display=string.sub(display,1,b)..suffix..string.sub(display,b+1)
    local _,headerEnd=string.find(text,"|h",first, true)
    return string.sub(text,1,headerEnd)..display..string.sub(text,last-1)
   end
   return text
  end
  pos=last+1
 end
end

function S_AddMessage(this,text,r,g,b,id)
	
	if text and event and string.find(event,"CHAT_MSG") then
		text = ChatMOD_NormalizeNameSeparator(text, arg2);
		-- Check to Ignore / Hide spam of GEM and CTRA / CastParty
		-- this:ORG_AddMessage(text,r,g,b,id);
		local SkipMessage = false;
		if text then
			if string.find(text, "<GEM%d*%p%d*>") 	then SkipMessage = true end;   	-- Guild Event Manager
			if string.find(text, "SYNCE_") 			then SkipMessage = true end;	-- Damage Meters
			if string.find(text, "SYNC_") 			then SkipMessage = true end;	-- Damage Meters
			if string.find(text, "<HA%d>%d*") 		then SkipMessage = true end;	-- Heal Assist
			if string.find(text, "RN%s%d*%s%d*%s%d*") 		then SkipMessage = true end;	-- RA
			if string.find(text, "KLHTM%s")			then SkipMessage = true end; 	-- KLH Threat Meter
			if string.find(text, "%s<CECB>%s") 		then SkipMessage = true end;   	-- CECB
		end
		if text == nil or SkipMessage == true then
			-- this:ORG_AddMessage(text,r,g,b,id);
			SkipMessage = false;
			return false;
		end
		-- ChatLink Support
    	-- if string.find(text, "CLINK") then
	--	  text = string.gsub (text, "{CLINK:(%x+):(%d-):(%d-):(%d-):(%d-):([^}]-)}", "|c%1|Hitem:%2:%3:%4:%5|h[%6]|h|r")
	--  end
        		
		-- URL detection
		if( ChatMODSettings.SCCN_hyperlinker == 1 and text ~= nil ) then
			SCCN_URLFOUND = nil;
			-- numeric IP's 123.123.123.123:12345
			if SCCN_URLFOUND == nil then text = string.gsub(text, "(%s?)(%d%d?%d?%.%d%d?%d?%.%d%d?%d?%.%d%d?%d?:%d%d?%d?%d?%d?)(%s?)", SCCN_GetURL); end;
			-- TeamSpeak like IP's sub.domain.org:12345 or domain.de:123
			if SCCN_URLFOUND == nil then text = string.gsub(text, "(%s?)([%w_-]+%.?[%w_-]+%.[%w_-]+:%d%d%d?%d?%d?)(%s?)", SCCN_GetURL); end;
			-- complete http urls
			if SCCN_URLFOUND == nil then text = string.gsub(text, "(%s?)(%a+://[%w_/%.%?%%=~&-'%-]+)(%s?)", SCCN_GetURL); end;
			-- www.URL.de
			if SCCN_URLFOUND == nil then text = string.gsub(text, "(%s?)(www%.[%w_/%.%?%%=~&-'%-]+)(%s?)", SCCN_GetURL); end;
			-- test@test.de
			if SCCN_URLFOUND == nil then text = string.gsub(text, "(%s?)([_%w-%.~-]+@[_%w-]+%.[_%w-%.]+)(%s?)", SCCN_GetURL); end;
		end	  
		-- clickinvite
		if( ChatMODSettings.SCCN_clickinvite == 1 and text ~= nil and arg2 ~= nil ) then
		 SCCN_INVITEFOUND = nil; 
		 -- invite
		 if SCCN_INVITEFOUND == nil then text = string.gsub(text, "%s+(invite)(.?)", SCCN_ClickInvite,1); end
		 if SCCN_INVITEFOUND == nil then text = string.gsub(text, "%s+(inv)(.?)", SCCN_ClickInvite,1); end
		 if SCCN_INVITEFOUND == nil and SCCN_CUSTOM_INV ~= nil then
				-- custom invite word in localization
			for i=0, table.getn(SCCN_CUSTOM_INV) do
				if SCCN_INVITEFOUND == nil then text = string.gsub(text, "%s+("..SCCN_CUSTOM_INV[i]..")(.?)", SCCN_ClickInvite,1); end
			end
		 end
		end		

		-- Name Highlight
		if text and ChatMODSettings.SCCN_InChatHighlight == 1 and arg8 ~= 3 and arg8 ~= 4 and SCCN_URLFOUND == nil and SCCN_INVITEFOUND == nil then
			local rWord = "";
			for rWord in string.gfind(text, "%a+") do
				if string.len(rWord) > 3 and string.find(rWord,"^%x*$") == nil and string.find(rWord,"^%a*$") ~= nil then
					if ChatMODSettings.SCCN_selfhighlight == 1 and ( rWord == UnitName("player") or rWord == string.lower(UnitName("player")) )then
					-- blub
					else
						-- check if name blacklisted if yes skip this name
						local temp = string.lower(rWord);
						if SCCN_IGNORE_HNAMES[temp] ~= 1 then
							local xName = SCCN_ForgottenChatNickName(rWord);
							if (string.len(xName)-string.len(rWord)) > 3 then
								xName = "|Hplayer:"..rWord.."|h"..xName.."|h";
								text = string.gsub(text,"%s"..rWord.."([^%]%d%a])"," "..xName.."|r%1");
							end
						end
					end
				end
			end
		end	  
			  
		if ChatMODSettings.SCCN_hidechanname == 1 and this.solColorChatNicks_Channelname then
			-- Remove channel name	
			text = string.gsub(text, ".%s" .. this.solColorChatNicks_Channelname, "", 1);
			this.solColorChatNicks_Channelname = nil;	  
		end
		if ( (ChatMODSettings.SCCN_hidechanname == 1) and text ~= nil ) then  
			-- Strip custom Channels
			local text_new = string.gsub(text,"%[(%d*)%p%s(%a*)%]%s",SCCN_STRIPCHANNAMEFUNC_NEW);
			if text_new ~= nil and text ~= text_new then
				text = text_new;
			else
				--remove Guild, Party, Raid from chat channel name  
				for i=1, table.getn(SCCN_STRIPCHAN) do
					text = string.gsub(text, "(%[)(%d?)(.?%s?"..SCCN_STRIPCHAN[i].."%s?)(%])(%s?)", SCCN_STRIPCHANNAMEFUNC,1);
				end
			end
		elseif ( ChatMODSettings.SCCN_shortchanname == 1 ) then
			-- Short Channel Names
			local temp = nil;
			if text ~= nil then
				for i = 1, 9 do
					if ChatMODSettings.SCCN_Chan_Replace[i] ~= nil and ChatMODSettings.SCCN_Chan_ReplaceWith[i] ~= nil then
						temp = string.gsub(text, ChatMODSettings.SCCN_Chan_Replace[i].."]%s", ChatMODSettings.SCCN_Chan_ReplaceWith[i].."]", 1)
						if temp ~= text then
							text = temp;
							temp = nil;
							break;
						end
					end		
				end
			end
		end
			
		-- color self in text
		if( ChatMODSettings.SCCN_selfhighlight == 1 and text ~= nil ) then
			if( arg8 ~= 3 and arg8 ~= 4 ) then
				if( arg2 ~= nil and arg2 ~= UnitName("player") and UnitName("player") ~= nil and string.len(text) >= string.len(UnitName("player")) ) then
					if string.find(string.lower(text), string.lower(UnitName("player"))) then
						text = string.gsub(text, "[^:^%[]".."("..UnitName("player")..")" , " "..COLOR["YELLOW"]..">"..COLOR["RED"].." %1 "..COLOR["YELLOW"].."<|r");
						text = string.gsub(text, "[^:^%[]".."("..string.lower(UnitName("player"))..")" , " "..COLOR["YELLOW"]..">"..COLOR["RED"].." %1 "..COLOR["YELLOW"].."<|r");
						-- On Screen Msg
						if( ChatMODSettings.SCCN_selfhighlightmsg == 1 ) then
							if SCCNOnScreenMessage ~= text then
								-- anti spam, twice line output fix
								SCCNOnScreenMessage = text;
								UIErrorsFrame:AddMessage(text, 1, 1, 1, 1.0, UIERRORS_HOLD_TIME);
								PlaySound("FriendJoinGame");
							end
						end
					end
				end
			end
		end

		-- Custom Highlight /SCCN highlight
		SCCN_Custom_Highlighted = false;
		if SCCN_Custom_Highlighted == false then text = SCCN_CustomHighlightProcessor(text,ChatMODSettings.SCCN_Highlight_Text[1]); end;
		if SCCN_Custom_Highlighted == false then text = SCCN_CustomHighlightProcessor(text,ChatMODSettings.SCCN_Highlight_Text[2]); end;
		if SCCN_Custom_Highlighted == false then text = SCCN_CustomHighlightProcessor(text,ChatMODSettings.SCCN_Highlight_Text[3]); end;
			
		-- color nick's
		if this.solColorChatNicks_Name and string.len(this.solColorChatNicks_Name) > 2 and text ~= nil and arg2 ~= nil then
			local outputName = this.solColorChatNicks_Name;
			local temp = string.lower(this.solColorChatNicks_Name);
			if SCCN_IGNORE_HNAMES[temp] ~= 1 then
                if string.len(solColorChatNicks_GetColorFor(this.solColorChatNicks_Name)) > 3 then
			       text = string.gsub(text, "(.-)"..this.solColorChatNicks_Name .. "([%]%s].*)", "%1|r"..solColorChatNicks_GetColorFor(this.solColorChatNicks_Name)..outputName.."|r%2", 1);
				end;
			end
		end
		this.solColorChatNicks_Name = nil;
		text = ChatMOD_AppendSenderLevel(text,arg2);
		
		-- Timestamp
		if( ChatMODSettings.SCCN_timestamp == 1 and text ~= nil ) then
			local hour, minute = GetGameTime();
			local seconds = math.mod(time(), 24 * 60 * 60);
			local hours = math.floor(seconds / (60 * 60));
			seconds = seconds - hours * 60 * 60;
			local minutes = math.floor(seconds / 60);
			local timestamp = format("%02d:%02d", hour, minutes);
			timestamp = "|Hezc:"..UnlinkMessage(text).."|h["..timestamp.."]|h ";
			text = "|CFF33CCFF"..timestamp.."|r"..text;
		end
	end	
	-- output
	if (this.ORG_AddMessage ~= nil) then
		this:ORG_AddMessage(text,r,g,b,id);
	end
end

function UnlinkMessage(linkedmessage)
	local message = linkedmessage;
	local part1 = "";
	local part2 = "";
	local part3 = "";
	local pos   = 0;
	local lenbef= strlen(message);
	if (strfind(message,"|c")~=nil) then
		local done = false;
		message = gsub(message,"|r","");
		repeat
			part1 = message;
			pos   = strfind(message,"|c");
			part2 = strsub (part1,pos+10);
			part1 = strsub (part1,1,pos-1);
			message=part1..part2;
			if (strfind(message,"|c") == nil) then
				done = true;
			end
		until (done == true);
	end
	if (strfind(message,"|H")~=nil) then
		local done = false;
		repeat
			part1 = message;
			pos   = strfind(part1,"|H");
			part2 = strsub (part1,pos+2);
			part1 = strsub (part1,1,pos-1);
			pos   = strfind(part2,"|h");
			if not pos then break end;
			part2 = strsub (part2,pos+2);
			pos   = strfind(part2,"|h");
			if not pos then break end;
			part3 = strsub (part2,pos+2);
			part2 = strsub (part2,1,pos-1);
			message=part1..part2..part3;
			if (strfind(message,"|H") == nil) then
				done = true;
			end
		until (done == true);
	end
	message=gsub(message,"/","/1");
	message=gsub(message,"|","/2");
	return message;
end

function SCCN_CustomHighlightProcessor(text,SCCN_Custom_Highlight_Word)
	if SCCN_Custom_Highlight_Word and text and ChatMODSettings.SCCN_Highlight == 1 then
		if ( string.len(text) >= string.len(SCCN_Custom_Highlight_Word) and string.len(SCCN_Custom_Highlight_Word) > 2 ) then 
			if ( string.find(string.lower(text),string.lower(SCCN_Custom_Highlight_Word)) or string.find(text,SCCN_Custom_Highlight_Word) ) then
			-- NO CTRA and NO DMSYNC
				if( text ~= string.gsub(text, "([^:^%[]"..SCCN_Custom_Highlight_Word..")" , "")) then
					text = string.gsub(text, "([^:^%[])"..SCCN_Custom_Highlight_Word, "%1"..COLOR["YELLOW"]..">|r"..COLOR["RED"]..SCCN_Custom_Highlight_Word.."|r"..COLOR["YELLOW"].."<|r");
				else
					text = string.gsub(text, "([^:^%[])"..string.lower(SCCN_Custom_Highlight_Word), "%1"..COLOR["YELLOW"]..">|r"..COLOR["RED"]..string.lower(SCCN_Custom_Highlight_Word).."|r"..COLOR["YELLOW"].."<|r");
				end
				-- On Screen Msg
				if( ChatMODSettings.SCCN_selfhighlightmsg == 1 ) then
					UIErrorsFrame:AddMessage(text, 1, 1, 1, 1.0, UIERRORS_HOLD_TIME);
					PlaySound("FriendJoinGame");
				end
				-- set already highlighted = True
				SCCN_Custom_Highlighted = true;
			end
		end
		return text;
	else
		return text;
	end
end

function SCCN_OnMouseWheel(chatframe, value)
  if( ChatMODSettings.SCCN_mousescroll == 1 ) then
	if IsShiftKeyDown()  then
		-- shift key pressed (Fast scroll)  
		if ( value > 0 ) then
			for i = 1,5 do chatframe:ScrollUp(); end;
		elseif ( value < 0 ) then
			for i = 1,5 do chatframe:ScrollDown(); end;
		end
	elseif IsControlKeyDown() then
		-- to top / to bottom
		if ( value > 0 ) then
			chatframe:ScrollToTop();
		elseif ( value < 0 ) then
			chatframe:ScrollToBottom();
		end		
	else
		-- Normal Scroll without shift key  
		if ( value > 0 ) then
			chatframe:ScrollUp();
		elseif ( value < 0 ) then
			chatframe:ScrollDown();
		end
    end 
  end
end  

function ChatMOD_SendChatMessage (msg, ...)
	-- Pass along to original function.
	SendChatMessage_Org (msg, unpack (arg))
 end


function SCCN_EditBox(where)
	if(where == 1) then
		-- top
		ChatFrameEditBox:ClearAllPoints();
		ChatFrameEditBox:SetPoint("BOTTOMLEFT", "ChatFrame1", "TOPLEFT", -5, 20);
		ChatFrameEditBox:SetPoint("BOTTOMRIGHT", "ChatFrame1", "TOPRIGHT", -5, 20);
	elseif(where == 0) then
		-- bottom
		-- ChatFrameEditBox:ClearAllPoints();
		ChatFrameEditBox:SetPoint("BOTTOMLEFT", "ChatFrame1", "BOTTOMLEFT", -5, -30);
		ChatFrameEditBox:SetPoint("BOTTOMRIGHT", "ChatFrame1", "BOTTOMRIGHT", -5, -30);
	end
end

function SCCN_CustomizeChatString(status)
	if OLD_CHAT_WHISPER_GET == nil then OLD_CHAT_WHISPER_GET = CHAT_WHISPER_GET; end
	if OLD_CHAT_WHISPER_INFORM_GET == nil then OLD_CHAT_WHISPER_INFORM_GET = CHAT_WHISPER_INFORM_GET; end;
	if( status == 1 ) then
		CHAT_WHISPER_GET = SCCN_CUSTOM_CHT_FROM.." ";
		CHAT_WHISPER_INFORM_GET = SCCN_CUSTOM_CHT_TO.." ";
	else
		-- restore original
		CHAT_WHISPER_GET = OLD_CHAT_WHISPER_GET;
		CHAT_WHISPER_INFORM_GET = OLD_CHAT_WHISPER_INFORM_GET;
	end
end

function SCCN_EditBoxKeysToggle(status)
	if SCCN_OrgHistoryLines == nil then SCCN_OrgHistoryLines = ChatFrameEditBox:GetHistoryLines(); end
	if( status == 1 ) then
		ChatFrameEditBox:SetHistoryLines(250);
		ChatFrameEditBox:SetAltArrowKeyMode(false);
	else
		-- restore original
		ChatFrameEditBox:SetHistoryLines(16);
		ChatFrameEditBox:SetHistoryLines(SCCN_OrgHistoryLines);
		ChatFrameEditBox:SetAltArrowKeyMode(true);
	end		
end

function SCCN_STRIPCHANNAMEFUNC(a,b,c,d,e)
	-- a = (%[)
	-- b = (%d?)
	-- c = (.?%s?"..SCCN_STRIPCHAN[i].."%]%s?)
	-- d = (%])
	-- e = (%s?)
	if(ChatMODSettings.SCCN_hidechanname == 1) then 
		if(c ~= nil and string.find(c,"%.") ) then
			return a..b..d..e;
		else
			return;
		end
	end
	--getglobal("SCCNConfigForm".."ver1".."Label"):SetText(COLOR["RED"].."A["..COLOR["WHITE"]..a..COLOR["RED"].."] B["..COLOR["WHITE"]..b..COLOR["RED"].."] C["..COLOR["WHITE"]..c..COLOR["RED"].."] D["..COLOR["WHITE"]..d..COLOR["RED"].."]");
end

function SCCN_STRIPCHANNAMEFUNC_NEW(Num,Name)
	return "|Hscn:["..Num.."] = ["..Num..". "..Name.."]|h["..Num.."]|h ";
end

--聊天框标签材质清除
local SCCN_OriginalSetTabPosition = FCF_SetTabPosition;
function FCF_SetTabPosition(f, x)
	SCCN_OriginalSetTabPosition(f, x);
	local tab = getglobal(f:GetName()..'Tab')
	local a, b, c = tab:GetRegions()
	local d = getglobal(f:GetName()..'TabFlash'):GetRegions()
	
	for _, v in pairs({a, b, c}) do 
		v:Hide()
		v:SetWidth(5)
	end

	d:SetTexture()
	tab:GetHighlightTexture():SetTexture()
end

function SCCN_ChatFrame_OnUpdate()
--[[    local frame3 = this:GetParent():GetName().."BottomButton";
   local frame4 = this:GetParent():GetName();
	   if ( (getglobal(frame4)):AtBottom() ) then
	   if (getglobal(frame3)):IsVisible() then
			getglobal(frame3):Hide();
   end
       else
		getglobal(frame3):Show()
   end ]]
	
--[[    local DownButton	= getglobal(this:GetParent():GetName().."DownButton");
   local UpButton	= getglobal(this:GetParent():GetName().."UpButton");
   DownButton:Hide()
   UpButton:Hide() ]]
end


function SCCN_ChatFrame_OnLoad()
	--“到最底部”按钮的位置
--[[ 	local frame1 = this:GetParent():GetName().."BottomButton"
	local frame2 = this:GetParent():GetName()
	getglobal(frame1):SetPoint("RIGHT", getglobal(frame2), "RIGHT", 0, 0)
	getglobal(frame1):SetPoint("LEFT", getglobal(frame2), "RIGHT", -25, 0)
	getglobal(frame1):SetPoint("TOP", getglobal(frame2), "BOTTOM", 0, 20)
	getglobal(frame1):SetPoint("BOTTOM", getglobal(frame2), "BOTTOM", 0, 0) ]]
	
	--“菜单”按钮的位置
--[[ 	ChatFrameMenuButton:ClearAllPoints() 
	ChatFrameMenuButton:SetPoint('BOTTOMRIGHT', ChatFrame1, 'TOPRIGHT', 5, 0)
	ChatFrameMenuButton:SetScale(.85)
	EnableAutohide(ChatFrameMenuButton, 0.5) ]]
end

function SCCN_KeyBinding_ChatFrameEditBox(kommando)
	if (not ChatFrameEditBox:IsVisible()) then
		ChatFrame_OpenChat(kommando);
	else
		ChatFrameEditBox:SetText(kommando);
	end;
	ChatFrameEditBox:Show();
	ChatEdit_ParseText(ChatFrame1.editBox,0);
end

function SCCN_SET_CHAT_TO(prefix)
		prefix = "/"..prefix.." "
    	if ChatFrameEditBox:IsVisible() then
    		ChatFrameEditBox:SetText(prefix);
        else
            ChatFrame_OpenChat(prefix);
        end;
        ChatEdit_ParseText(ChatFrame1.editBox, 0);
end

-------------------------------------------------
-- MOD INTERFACE FOR 3rd PARTY MODS
-------------------------------------------------
function SCCN_ForgottenChatNickName(Name)
	if Name then
		local FCcolor = solColorChatNicks_GetColorFor(Name);
		if( FCcolor ~= nil ) then
			return solColorChatNicks_GetColorFor(Name)..Name.."|r";
		else
			return Name;
		end
	end
end

-------------------------------------------------
-- INFORMATION GATHERING FUNCTIONS
-------------------------------------------------
-- Color management
function solColorChatNicks_GetColorFor(name)
	-- Default color
	local color = "";
	-- lowercase
	local LOWname = ChatMOD_prepName(name);
	-- Check if unit name exists in storage
	if( ChatMODCharacterSettings.SCCN_storage[LOWname] ~= nil ) then
		color = solColorChatNicks_GetClassColor(ChatMODCharacterSettings.SCCN_storage[LOWname]["c"]);
	elseif( name == UnitName("player") ) then
	 -- You are the person. That's easy
		local _, class = UnitClass("player");
		local class = solColorChatNicks_ClassToNum(class);
		color = solColorChatNicks_GetClassColor(class);
		ChatMODCharacterSettings.SCCN_storage[LOWname] = { c = class, t=time() };
	end
   
	return color;
end
		
function solColorChatNicks_InsertFriends()
  -- add current online friends
  for i = 1, GetNumFriends() do
    local name, level, class, zone, online = GetFriendInfo(i);
    ChatMOD_StoreSenderZone(name,online and zone);
	local LOWname = ChatMOD_prepName(name);
	local class = solColorChatNicks_ClassToNum(class);
	if( class ~= nil and name ~= nil and class > 0 ) then
		ChatMODCharacterSettings.SCCN_storage[LOWname] = { c = class, t=time(), l = level };
	end
  end
end	

function solColorChatNicks_InsertGuildMembers()
  -- add current online guild members
  for i = 1, GetNumGuildMembers() do
	local name,_,_,level,class,zone,_,_,online = GetGuildRosterInfo(i);
    ChatMOD_StoreSenderZone(name,online and zone);
	local LOWname = ChatMOD_prepName(name);
	local class = solColorChatNicks_ClassToNum(class);
	if( class ~= nil and name ~= nil and class > 0 ) then
		ChatMODCharacterSettings.SCCN_storage[LOWname] = { c = class, t=time(), l = level };
	end
  end
end

function solColorChatNicks_InsertRaidMembers()
  for i = 1, GetNumRaidMembers() do
    local name, _, _, level, class,_,zone,online = GetRaidRosterInfo(i);
    ChatMOD_StoreSenderZone(name,online and zone);
	local LOWname = ChatMOD_prepName(name);
	local class = solColorChatNicks_ClassToNum(class);
	if( class ~= nil and name ~= nil and class > 0 ) then
		ChatMODCharacterSettings.SCCN_storage[LOWname] = { c = class, t=time(), l = level };
	end
  end	
end

function solColorChatNicks_InsertPartyMembers()
  for i = 1, GetNumPartyMembers() do
    local unit = "party" .. i;
    local _, class = UnitClass(unit);
	local name     = UnitName(unit);
	local LOWname = ChatMOD_prepName(name);
 	local class    = solColorChatNicks_ClassToNum(class);
	if( class ~= nil and name ~= nil and class > 0) then
		ChatMODCharacterSettings.SCCN_storage[LOWname] = { c = class, t=time() };
	end   
  end	
end

function solColorChatNicks_InsertTarget()
	local _, classname = UnitClass("target");
	local name = UnitName("target");
	local level = UnitLevel("target");
	local LOWname = ChatMOD_prepName(name);
	local class = solColorChatNicks_ClassToNum(classname);
	if( class ~= nil and name ~= nil and UnitIsPlayer("target") and class > 0) then
		ChatMODCharacterSettings.SCCN_storage[LOWname] = { c = class, t=time(), l = level };
	end
end

function solColorChatNicks_InsertWhoList()
	local numWhoResults = GetNumWhoResults();
	for i = 1, numWhoResults, 1 do
		local name, _, level, _, classname, zone = GetWhoInfo(i);
        ChatMOD_StoreSenderZone(name,zone);
		local LOWname = ChatMOD_prepName(name);
		local classname = string.upper(classname);
		local class = solColorChatNicks_ClassToNum(classname);
		if( class ~= nil and name ~= nil and classname ~= nil) then
			ChatMODCharacterSettings.SCCN_storage[LOWname] = { c = class, t=time() };
		end
	end
end

function solColorChatNicks_InsertWhoText(arg)
	for name, regA, regB in string.gfind(arg, "%[(.-)%].+ %d+ .- (.-) (.-) .+") do
		if string.find(regB,"-") or string.find(regB,"<") then
			classname = string.upper(regA)
		else
			classname = string.upper(regB)
		end
		if string.find(classname,"%[") then
			return false;
		end
		local class = solColorChatNicks_ClassToNum(classname);
		local LOWname = ChatMOD_prepName(name);
		ChatMODCharacterSettings.SCCN_storage[LOWname] = { c = class, t=time() };
	end
end


-------------------------------------------------
-- CONVERTER / GET FROM ARRAY   FUNCTIONS
-------------------------------------------------
function solColorChatNicks_ClassToNum(class)
	if(class == "WARLOCK" or class == SCCN_LOCAL_CLASS["WARLOCK"]) then
		return 1;
	elseif(class == "HUNTER" or class == SCCN_LOCAL_CLASS["HUNTER"]) then
		return 2;
	elseif(class == "PRIEST" or class == SCCN_LOCAL_CLASS["PRIEST"]) then
		return 3;
	elseif(class == "PALADIN" or class == SCCN_LOCAL_CLASS["PALADIN"]) then		
		return 4;
	elseif(class == "MAGE" or class == SCCN_LOCAL_CLASS["MAGE"]) then	
		return 5;
	elseif(class == "ROGUE" or class == SCCN_LOCAL_CLASS["ROGUE"]) then
		return 6;
	elseif(class == "DRUID" or class == SCCN_LOCAL_CLASS["DRUID"]) then
		return 7;
	elseif(class == "SHAMAN" or class == SCCN_LOCAL_CLASS["SHAMAN"]) then
		return 8;
	elseif(class == "WARRIOR" or class == SCCN_LOCAL_CLASS["WARRIOR"]) then
		return 9;
	end
	return 0;
end

function solColorChatNicks_ClassNumToRGB(classnum)
	if(classnum == 1) then return {r=100,g=0,b=112}
	elseif(classnum == 2) then return {r=81,g=140,b=11}
	elseif(classnum == 3) then return {r=1,g=1,b=1}
	elseif(classnum == 4) then return {r=255,g=0,b=255}
	elseif(classnum == 5) then return {r=0,g=180,b=240}
	elseif(classnum == 6) then return {r=220,g=200,b=0}
	elseif(classnum == 7) then return {r=240,g=136,b=0}
	elseif(classnum == 8) then return {r=255,g=0,b=255}
	elseif(classnum == 9) then return {r=147,g=112,b=67}
	else return {r=0,g=0,b=0}; end
end

function solColorChatNicks_GetClassColor(class)
	if(class == 1) 		then return SCCN_RAID_COLORS["WARLOCK"];
	elseif(class == 2) 	then return SCCN_RAID_COLORS["HUNTER"];
	elseif(class == 3) 	then return SCCN_RAID_COLORS["PRIEST"];
	elseif(class == 4) 	then return SCCN_RAID_COLORS["PALADIN"];
	elseif(class == 5) 	then return SCCN_RAID_COLORS["MAGE"];
	elseif(class == 6) 	then return SCCN_RAID_COLORS["ROGUE"];
	elseif(class == 7) 	then return SCCN_RAID_COLORS["DRUID"];
	elseif(class == 8) 	then return SCCN_RAID_COLORS["SHAMAN"];
	elseif(class == 9) 	then return SCCN_RAID_COLORS["WARRIOR"];
	end
	return SCCN_RAID_COLORS["DEFAULT"];
end

function SCCN_BG_AutoMap(event)
	if( ChatMODSettings.SCCN_AutoBGMap == 1 ) then
	local zone_text = GetZoneText()
		if (zone_text == SCCN_LOCAL_ZONE["alterac"] or zone_text == SCCN_LOCAL_ZONE["warsong"] or zone_text == SCCN_LOCAL_ZONE["arathi"]) then
			SCCN_write("Zone change into '"..zone_text.."' detected. AutoToggle BGMiniMap...");
			if (SCCN_OutsideBG == 1) then
				ToggleBattlefieldMinimap();
			end
			SCCN_OutsideBG = 0;
		else
			SCCN_OutsideBG = 1;
		end
	end
end


--------------------------------------------------
-- Hyperlink and make clickable in chat Stuff
--------------------------------------------------
function SCCN_HyperlinkWindow(url)
	if( url ~= nil ) then
		EasyCopyText:SetText(url)
		EasyCopy:Show()
	end
end

function SCCN_GetURL(before, URL, after)
	SCCN_URLFOUND = 1;
	return before.."|cff".."9999EE".. "|Href:" .. URL .. "|h[".. URL .."]|h|r" ..  after;
end

function SCCN_SetItemRef(link, text, button)
	if (string.sub(link, 1 , 3) == "ref") then
		SCCN_HyperlinkWindow(string.sub(link,5));
		return;
	elseif (string.sub(link, 1 , 3) == "inv") then 
		InviteByName(string.sub(link,5));
	elseif (string.sub(link, 1 , 3) == "scn") then 
		SCCN_write(string.sub(link,5));	
	elseif (string.sub(link, 1 , 3) == "ezc") then 
		EasyCopyText:SetText(gsub(gsub(strsub(link,5),"/2","|"),"/1","/"));	
		EasyCopy:Show();
	else
		SCCN_Org_SetItemRef(link, text, button);
	end
end

function SCCN_ChanRewrite(before, msg, after)
	-- maybe doing something special herein later
	-- my Idea is to switch from highlighting to hiding or shortening
	
--	after = string.gsub(after , "]", "");
	return before..after;
end

function SCCN_ClickInvite(msg,trail)
	if (trail == nil or trail == " " or trail == "") and arg2 ~= UnitName("player") and event ~= "CHAT_MSG_RAID" and event ~= "CHAT_MSG_RAID_LEADER" and event ~= "CHAT_MSG_RAID_WARNING" then
		SCCN_INVITEFOUND = true;
		return " |Hinv:" .. arg2 .. "|h[|cffffff00"..msg.."|r]|h".." ";
	else
		return " "..msg..trail;
	end
end

--------------------------------------------------
-- Settings actions
--------------------------------------------------
function SCCN_ApplyOption(cmd)
	-- This function handle the Help and general Option calls
	local cmd = string.lower(cmd);
	if    ( cmd == "hidechanname") then
		if ChatMODSettings.SCCN_hidechanname == 0 then 
			ChatMODSettings.SCCN_hidechanname = 1;
			SCCN_write(SCCN_CMDSTATUS[1].."|cff00ff00".." ON");
		else 
			ChatMODSettings.SCCN_hidechanname = 0; 
			SCCN_write(SCCN_CMDSTATUS[1].."|cffff0000".." OFF");
		end;
	elseif( cmd == "colornicks") then
		if ChatMODSettings.SCCN_colornicks == 0 then 
			ChatMODSettings.SCCN_colornicks = 1;
			SCCN_write(SCCN_CMDSTATUS[2].."|cff00ff00".." ON");
		else 
			ChatMODSettings.SCCN_colornicks = 0; 
			SCCN_write(SCCN_CMDSTATUS[2].."|cffff0000".." OFF");
		end;
	elseif( cmd == "mousescroll") then
		if ChatMODSettings.SCCN_mousescroll == 0 then 
			ChatMODSettings.SCCN_mousescroll = 1;
			SCCN_write(SCCN_CMDSTATUS[3].."|cff00ff00".." ON");
		else 
			ChatMODSettings.SCCN_mousescroll = 0; 
			SCCN_write(SCCN_CMDSTATUS[3].."|cffff0000".." OFF");
		end;
	elseif( cmd == "topeditbox") then
		if( CONFAB_VERSION ) then SCCN_write(SCCN_CONFAB); return false; end;
  	    if( ChatMODSettings.SCCN_topeditbox == 1 ) then
			ChatMODSettings.SCCN_topeditbox = 0;
			SCCN_EditBox(0);
			SCCN_write(SCCN_CMDSTATUS[4].."|cffff0000".." OFF");
		else
			ChatMODSettings.SCCN_topeditbox = 1;
			SCCN_EditBox(1);
			SCCN_write(SCCN_CMDSTATUS[4].."|cff00ff00".." ON");
		end	
	elseif( strsub(cmd, 1, 9) == "timestamp") then
		if not (string.len(cmd) > 9) then
			if ChatMODSettings.SCCN_timestamp == 0 then 
				ChatMODSettings.SCCN_timestamp = 1;
				SCCN_write(SCCN_CMDSTATUS[5].."|cff00ff00".." ON");
			else 
				ChatMODSettings.SCCN_timestamp = 0; 
				SCCN_write(SCCN_CMDSTATUS[5].."|cffff0000".." OFF");
			end;
		end
	elseif( cmd == "selfhighlight") then
		if ChatMODSettings.SCCN_selfhighlight == 0 then 
			ChatMODSettings.SCCN_selfhighlight = 1;
			SCCN_write(SCCN_CMDSTATUS[8].."|cff00ff00".." ON");
		else 
			ChatMODSettings.SCCN_selfhighlight = 0; 
			SCCN_write(SCCN_CMDSTATUS[8].."|cffff0000".." OFF");
		end;
	elseif( cmd == "clickinvite") then
		if ChatMODSettings.SCCN_clickinvite == 0 then 
			ChatMODSettings.SCCN_clickinvite = 1;
			SCCN_write(SCCN_CMDSTATUS[9].."|cff00ff00".." ON");
		else 
			ChatMODSettings.SCCN_clickinvite = 0; 
			SCCN_write(SCCN_CMDSTATUS[9].."|cffff0000".." OFF");
		end;
	elseif( cmd == "editboxkeys") then
		if ChatMODSettings.SCCN_editboxkeys == 0 then
			SCCN_EditBoxKeysToggle(1);
			ChatMODSettings.SCCN_editboxkeys = 1;
			SCCN_write(SCCN_CMDSTATUS[10].."|cff00ff00".." ON");
		else 
			SCCN_EditBoxKeysToggle(0);
			ChatMODSettings.SCCN_editboxkeys = 0; 
			SCCN_write(SCCN_CMDSTATUS[10].."|cffff0000".." OFF");
		end;
	elseif( cmd == "selfhighlightmsg") then
		if ChatMODSettings.SCCN_selfhighlightmsg == 0 then 
			ChatMODSettings.SCCN_selfhighlightmsg = 1;
			SCCN_write(SCCN_CMDSTATUS[12].."|cff00ff00".." ON");
		else 
			ChatMODSettings.SCCN_selfhighlightmsg = 0; 
			SCCN_write(SCCN_CMDSTATUS[12].."|cffff0000".." OFF");
		end;		
	elseif( cmd == "chatstring") then
		if ChatMODSettings.SCCN_chatstring == 0 then 
			ChatMODSettings.SCCN_chatstring = 1;
			SCCN_write(SCCN_CMDSTATUS[11].."|cff00ff00".." ON");
			SCCN_CustomizeChatString(1);
		else 
			ChatMODSettings.SCCN_chatstring = 0; 
			SCCN_write(SCCN_CMDSTATUS[11].."|cffff0000".." OFF");
			SCCN_CustomizeChatString(0);
		end;	
	elseif( cmd == "hyperlink") then
		if ChatMODSettings.SCCN_hyperlinker == 0 then 
			ChatMODSettings.SCCN_hyperlinker = 1;
			SCCN_write(SCCN_CMDSTATUS[7].."|cff00ff00".." ON");
			SCCN_Org_SetItemRef = SetItemRef;
			SetItemRef = SCCN_SetItemRef;			
		else
			ChatMODSettings.SCCN_hyperlinker = 0; 
			SCCN_write(SCCN_CMDSTATUS[7].."|cffff0000".." OFF");
			if( SCCN_Org_SetItemRef ) then
				SetItemRef = SCCN_Org_SetItemRef;
			end
		end;		
	elseif( cmd == "showlevel" ) then
		if(SCCN_SHOWLEVEL == 1) then
			SCCN_SHOWLEVEL = 0;
			SCCN_write(SCCN_CMDSTATUS[13].."|cffff0000".." OFF");
		else
			SCCN_SHOWLEVEL = 1;
			SCCN_write(SCCN_CMDSTATUS[13].."|cff00ff00".." ON");
		end
	elseif( cmd == "disablewho" ) then
		if(ChatMODSettings.SCCN_disablewhocheck == 1) then
			ChatMODSettings.SCCN_disablewhocheck = 0;
			SCCN_write("Disable Who Check:".."|cffff0000".." OFF");
			this:RegisterEvent("WHO_LIST_UPDATE")
		else
			ChatMODSettings.SCCN_disablewhocheck = 1;
			SCCN_write("Disable Who Check:".."|cff00ff00".." ON");
			this:UnregisterEvent("WHO_LIST_UPDATE")
		end		
	elseif( cmd == "highlight" ) then
		if(ChatMODSettings.SCCN_Highlight == 1) then
			ChatMODSettings.SCCN_Highlight = 0;
			SCCN_write(SCCN_CMDSTATUS[15].."|cffff0000".." OFF");
		else
			ChatMODSettings.SCCN_Highlight = 1;
			SCCN_write(SCCN_CMDSTATUS[15].."|cff00ff00".." ON");
		end		
	elseif( cmd == "autobgmap" ) then 
		if(ChatMODSettings.SCCN_AutoBGMap == 1) then
			ChatMODSettings.SCCN_AutoBGMap = 0;
			SCCN_write(SCCN_CMDSTATUS[14].."|cffff0000".." OFF");
		else
			ChatMODSettings.SCCN_AutoBGMap = 1;
			SCCN_write(SCCN_CMDSTATUS[14].."|cff00ff00".." ON");
		end		
	elseif( cmd == "shortchanname" ) then 
		if(ChatMODSettings.SCCN_shortchanname == 1) then
			ChatMODSettings.SCCN_shortchanname = 0;
			SCCN_write(SCCN_CMDSTATUS[16].."|cffff0000".." OFF");
		else
			ChatMODSettings.SCCN_shortchanname = 1;
			SCCN_write(SCCN_CMDSTATUS[16].."|cff00ff00".." ON");
		end
	elseif( cmd == "about" ) then
		SCCN_WELCOMESCREEN:Show();
	elseif( cmd == "inchathighlight" ) then
		if(ChatMODSettings.SCCN_InChatHighlight == 1) then
			ChatMODSettings.SCCN_InChatHighlight = 0;
			SCCN_write(SCCN_CMDSTATUS[19].."|cffff0000".." OFF");
		else
			ChatMODSettings.SCCN_InChatHighlight = 1;
			SCCN_write(SCCN_CMDSTATUS[19].."|cff00ff00".." ON");
		end
elseif( cmd == "nofade" ) then
		if(ChatMODSettings.SCCN_NOFADE == 1) then
			ChatMODSettings.SCCN_NOFADE = 0;
			SCCN_write(SCCN_CMDSTATUS[21].."|cffff0000".." OFF");
		else
			ChatMODSettings.SCCN_NOFADE = 1;
			SCCN_write(SCCN_CMDSTATUS[21].."|cff00ff00".." ON");
		end
		SCCNnofade();
elseif( cmd == "sticky" ) then
		if(ChatMODSettings.SCCN_AllSticky == 1) then
			ChatMODSettings.SCCN_AllSticky = 0;
			ChatMOD_sticky(0);
			SCCN_write(SCCN_CMDSTATUS[20].."|cffff0000".." OFF");
		else
			ChatMODSettings.SCCN_AllSticky = 1;
			ChatMOD_sticky(1);
			SCCN_write(SCCN_CMDSTATUS[20].."|cff00ff00".." ON");
		end

else
		SCCNConfigForm:Show();
	end
end

-----------------------------------------------
-- SCCN Config GUI Stuff
-----------------------------------------------
function SCCN_Config_OnLoad()
	-- Setzen der UI Eigenschaften
	-- * Button Config auslesen und setzen
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_hidechanname,1);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_shortchanname,7);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_colornicks,2);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_mousescroll,3);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_topeditbox,4);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_timestamp,5);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_hyperlinker,6);
	--SCCN_Config_SetButtonState(ChatMODSettings.SCCN_selfhighlight,7);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_clickinvite,8);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_editboxkeys,9);
	SCCN_Config_SetButtonState(SCCN_SHOWLEVEL,11);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_AllSticky,14);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_NOFADE,15);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_Highlight,100);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_selfhighlight,101);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_selfhighlightmsg,102);
	SCCN_Config_SetButtonState(ChatMODSettings.SCCN_InChatHighlight,103);	
end 

function SCCN_Config_SetButtonState(val,buttonnr)
	if(val == 0 or val == false or val == nil) then
		getglobal( "SCCN_CONF_CHK"..buttonnr ):SetChecked(0);
	else
		getglobal( "SCCN_CONF_CHK"..buttonnr ):SetChecked(1);
	end
end

function SCCN_CHATSOUND_ONLOAD()
	for i=1,5 do
		local slider = getglobal("SND_SLIDER"..i);
		if ChatMODSettings.SCCN_chatsound[i] == nil then ChatMODSettings.SCCN_chatsound[i] = 0; end;
		slider:SetValue(ChatMODSettings.SCCN_chatsound[i]);
		local label = getglobal("SND_LABEL"..i.."Label");
		if ChatMODSettings.SCCN_chatsound[i] == 0 then 
			v_name = "OFF"; 
		else
			v_name = ChatMODSettings.SCCN_chatsound[i];
		end		
		label:SetText(v_name);
		local label = getglobal("SND_DIZ"..i.."Label");
		label:SetText(SCCN_TRANSLATE[i]);
	end
end

function SCCN_CHATSOUND_SAVE()
	for i=1,5 do
		local slider = getglobal("SND_SLIDER"..i);
		local value  = slider:GetValue();
		if value == nil then value = 0; end
		ChatMODSettings.SCCN_chatsound[i] = value;
		--SCCN_write(i.."="..ChatMODSettings.SCCN_chatsound[i])
	end
	SCCN_CHATSOUND_ONLOAD();
end

function SCCN_CHATSOUND_VALUECHANGED(id)
	if(id > 0 and id < 6) then
		value = this:GetValue();
		if value == nil then value = 0; end
		if value == 0 then 
			v_name = "OFF"; 
		else
			v_name = value;
		end
		if(SND_LABEL2 == nil) then return 0; end;
		-- Status label updaten:
		if 			id == 1	then	getglobal(SND_LABEL1:GetName() .. "Label"):SetText(v_name);
		elseif		id == 2	then	getglobal(SND_LABEL2:GetName() .. "Label"):SetText(v_name);
		elseif 	id == 3	then	getglobal(SND_LABEL3:GetName() .. "Label"):SetText(v_name);
		elseif 	id == 4	then	getglobal(SND_LABEL4:GetName() .. "Label"):SetText(v_name);
		elseif 	id == 5	then	getglobal(SND_LABEL5:GetName() .. "Label"):SetText(v_name);
		end
	end
end

function SCCN_PLAYSOUND(id)
	if id >= 0 and id <= 5 then
		--SCCN_write("PlaySound: "..id);
		PlaySoundFile("Interface\\AddOns\\ChatMOD\\audio\\"..id..".mp3");
		-- PlaySound(SoundName);
	end
end

--hook AddMessage
function ErrorRedirect_AddMessage(objData, msg, r, g, b, a, holdTime)
  if ChatMODSettings.ErrorRedirect_IsEnabled and Error_List[msg] then
    if getglobal(ChatMODSettings.ErrorRedirect_Frame) then
      getglobal(ChatMODSettings.ErrorRedirect_Frame):AddMessage(msg, r, g, b, a)
    end
  else
    ErrorRedirect_Org_AddMessage(objData, msg, r, g, b, a, holdTime);
  end
end