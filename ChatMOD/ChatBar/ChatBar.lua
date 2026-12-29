--------------------------------------------------------------------------
-- ChatBar.lua 
--------------------------------------------------------------------------
--[[
ChatBar

Author: AnduinLothar KarlKFI@cosmosui.org
Graphics: Vynn

-Button Bar for openning chat messages of each type.

Change Log:
v1.0
-Initial Release
v1.1
-Addon Channels Hidden added GuildMap
-Text has been made Localizable
-Officer chat shows up if you CanEditOfficerNote()
-Buttons now correctly update when raid, party, and guild changes
-Hide Text now correctly says Show Text
-Fixed button for channel 8 to diplay and tooltip correctly
-Added Reset Position Option
-Added Options to hide the each button by chat type or channel name (hide from button menu, show from main sub menu)
-Added option to use Channel Numbers as text overlay
-Added VisibilityOptions, however autohide is a bit finicky atm.
v1.2
-VisibilityOptions AutoHide is now smarter and shows whenever ChatBar is sliding or being dragged or the cursor is over its menu
-Fixed Eclipse onload error
-Fixed Whisper abreviation
v1.3
-Fixed nil SetText errors
-Fixed channel 10 nil errors
-Added Channel Reorder (from ChannelManager) if you have Sky installed (uses many library functions)
v1.4
-Fixed a nil loading error
v1.5
-Fixed saved variables issue with 1.11 not saving nils
-Fixed a nill bug with the right-click menu


2023-08-04
删除材质相关内容，
修改按钮为频道名首字,
增加自定义按钮显示的文本功能（方法在下面几行）
增加<ROLL点>按钮
增加<战场>按钮
增加按钮显示于聊天窗口上方或者下方的设置选项 (右键点击“说”的左边或者“R”的右边<不显示按钮标签的位置>出现设置菜单)
增加按钮文字大小切换

]]--

--------------------------------------------------
-- Globals
--------------------------------------------------

-- 自定义按钮文本（用于显示在按钮上。频道前两字母 = 要显示的），可自行按照格式添加。
-- 前面为首字母大写，第二个小写。   后面只能一个中文汉字或最多两个字母。
-- *****每行结束要有英文逗号*****
-- 自定义按钮文本
CHATBAR_CUSTOM_NAME = {
    ["Ch"] = "中",
    ["Wo"] = "世1",
}
-- 字体放大倍数
ChartBar_ButtonText_BeiShu = 1.4
ChatMODCharacterSettings.ChartBar_IsLargeFontSize = false;
-- 默认按钮字体大小
ChartBar_ButtonText_FontSize = 15
if ChartBar_ButtonText_FontSize > 25 or ChartBar_ButtonText_FontSize < 10 then
	ChartBar_ButtonText_FontSize = 15
end
-- 按钮最大个数
CHAT_BAR_MAX_BUTTONS = 20;
CHAT_BAR_UPDATE_DELAY = 30;
-- 垂直显示
ChatMODCharacterSettings.ChatBar_VerticalDisplay = false;
-- 反向显示
ChatMODCharacterSettings.ChatBar_AlternateOrientation = false;
-- 显示在聊天窗口下方
ChatMODCharacterSettings.ChatBar_ShowBelow = true;

ChatMODCharacterSettings.ChatBar_TextChannelNumbers = false;
-- 垂直显示开关
ChatBar_VerticalDisplay_Sliding = false;
-- 反向显示开关
ChatBar_AlternateDisplay_Sliding = false;
ChatMODCharacterSettings.ChatBar_HideSpecialChannels = true;
ChatBar_LastTell = nil;
ChatMODCharacterSettings.ChatBar_StoredStickies = { };
ChatMODCharacterSettings.ChatBar_HiddenButtons = { };



--------------------------------------------------
-- Retell Hook
--------------------------------------------------

local SendChatMessage_orig = SendChatMessage;
function ChatBar_SendChatMessage(text, type, language, target)
	SendChatMessage_orig(text, type, language, target);
	-- saves target for 'Retell'
	if ( type == "WHISPER" ) then
		ChatBar_LastTell = target;
	end
end
SendChatMessage = ChatBar_SendChatMessage;

--------------------------------------------------
-- Button Functions
--------------------------------------------------

function ChatBar_StandardButtonClick(button)
	local chatFrame = SELECTED_DOCK_FRAME
	if ( not chatFrame ) then
		chatFrame = DEFAULT_CHAT_FRAME;
	end
	if (button == "RightButton") then
		ToggleDropDownMenu(1, this.ChatID, ChatBar_DropDown, this:GetName(), 10, 0, "TOPRIGHT");
	else
		local chatType = ChatBar_ChatTypes[this.ChatID].type;
		chatFrame.editBox:Show();
		if (chatFrame.editBox.chatType == chatType) then
			ChatFrame_OpenChat("", chatFrame);
		else
			chatFrame.editBox.chatType = chatType;
		end
		ChatEdit_UpdateHeader(chatFrame.editBox);
	end
end

function ChatBar_WhisperButtonClick(button)
	local chatFrame = SELECTED_DOCK_FRAME
	if ( not chatFrame ) then
		chatFrame = DEFAULT_CHAT_FRAME;
	end
	if (button == "RightButton") then
		ToggleDropDownMenu(1, this.ChatID, ChatBar_DropDown, this:GetName(), 10, 0, "TOPRIGHT");
	else
		local chatType = ChatBar_ChatTypes[this.ChatID].type;
		--ChatFrame_SendTell(name, SELECTED_DOCK_FRAME)
		if (chatFrame.editBox.chatType == chatType) then
			ChatFrame_OpenChat("", chatFrame);
		else
			ChatFrame_ReplyTell(chatFrame);
			if (not chatFrame.editBox:IsVisible()) or (chatFrame.editBox.chatType ~= chatType) then
				if chatType == "WHISPER" then
					ChatFrame_OpenChat("/w ", chatFrame);
				else
					chatFrame.editBox:SetText("/roll");
					ChatEdit_SendText(chatFrame.editBox,0);
				end
			end
		end
	end
end
function ChatBar_RollButtonClick()
	DEFAULT_CHAT_FRAME.editBox:SetText("/roll")
	ChatEdit_SendText(DEFAULT_CHAT_FRAME.editBox,0)
end


function ChatBar_ChannelShortText(index)
	local channelNum, channelName = GetChannelName(index);
	if (channelNum ~= 0) then
		if (ChatMODCharacterSettings.ChatBar_TextChannelNumbers) then
			return channelNum;
		else
			local newChannelName = strsub(channelName,1,3);
			-- 因为截取的是3个字符,判断长度是否大于1,大于1说明是英文
			if getStringLength(newChannelName) > 1 then
				newChannelName = strsub(channelName,1,2);
			end
			if ChatBar_k_include(CHATBAR_CUSTOM_NAME, newChannelName) then
				newChannelName = CHATBAR_CUSTOM_NAME[newChannelName];
			end
			return newChannelName;
		end
	end
end

-- 判断表中是否存在指定的键
function ChatBar_k_include(tab, value)
	for k, v in pairs(tab) do
		if k == value then
			return true;
		end
	end
	return false;
end

-- 判断表中是否存在指定的值
function ChatBar_v_include(tab, value)
	for k, v in pairs(tab) do
		if v == value then
			return true;
		end
	end
	return false;
end

-- 获取字符串的长度（任何单个字符长度都为1）
function getStringLength(inputstr)
    if not inputstr or type(inputstr) ~= "string" then
        return nil
    end
    local length = 0  -- 字符的个数
    local i = 1
    while true do
        local curByte = string.byte(inputstr, i)
        local byteCount = 1
        if curByte > 239 then
            byteCount = 4  -- 4字节字符
        elseif curByte > 223 then
            byteCount = 3  -- 汉字
        elseif curByte > 128 then
            byteCount = 2  -- 双字节字符
        else
            byteCount = 1  -- 单字节字符
        end
        i = i + byteCount
        length = length + 1
        if i > string.len(inputstr) then
            break
        end
    end
    return length
end



function ChatBar_ChannelText(index)
	local channelNum, channelName = GetChannelName(index);
	if (channelNum ~= 0) then
		return channelNum..") "..channelName;
	end
	return "";
end

function ChatBar_ChannelClick(button, index)
	if (not index) then
		index = 1;
	end
	local chatFrame = SELECTED_DOCK_FRAME
	if ( not chatFrame ) then
		chatFrame = DEFAULT_CHAT_FRAME;
	end
	if (button == "RightButton") then
		ToggleDropDownMenu(1, this.ChatID, ChatBar_DropDown, this:GetName(), 10, 0, "TOPRIGHT");
	else
		chatFrame.editBox:Show();
		if (chatFrame.editBox.chatType == "CHANNEL") and (chatFrame.editBox.channelTarget == index) then
			ChatFrame_OpenChat("", chatFrame);
		else
			chatFrame.editBox.chatType = "CHANNEL";
			chatFrame.editBox.channelTarget = index
			ChatEdit_UpdateHeader(chatFrame.editBox);
		end
	end

end

function ChatBar_ChannelShow(index)
	local channelNum, channelName = GetChannelName(index);
	if (channelNum ~= 0) then
		if (ChatMODCharacterSettings.ChatBar_HideSpecialChannels) then
			--Special Hidden Whisper Ignores
			if ( IsAddOnLoaded("CallToArms") ) and (channelName == CTA_DEFAULT_RAID_CHANNEL) then
				--Hide CallToArms channel
				return;
			elseif ( IsAddOnLoaded("CT_RaidAssist") ) and (channelName == CT_RA_Channel) then
				--Hide CT_RaidAssist channel
				return;
			elseif ( IsAddOnLoaded("GuildMap") ) and (GuildMapConfig) and (channelName == GuildMapConfig.channel) then
				--Hide GuildMap channel
				return;
			end
		end
		return (not ChatMODCharacterSettings.ChatBar_HiddenButtons[ChatBar_GetFirstWord(channelName)]);
	end
end

--------------------------------------------------
-- Button Info
--------------------------------------------------

ChatBar_ChatTypes = {
	{
		type = "SAY",
		shortText = function() return CHATBAR_SAY_ABRV; end,
		text = function() return CHAT_MSG_SAY; end,
		textColor = {r = 1, b = 1, g = 1},
		click = ChatBar_StandardButtonClick,
		show = function()
			return (not ChatMODCharacterSettings.ChatBar_HiddenButtons[CHAT_MSG_SAY]);
		end
	},
	{
		type = "YELL",
		shortText = function() return CHATBAR_YELL_ABRV; end,
		text = function() return CHAT_MSG_YELL; end,
		textColor = {r = 255/255, b = 64/255, g = 64/255},
		click = ChatBar_StandardButtonClick,
		show = function()
			return (not ChatMODCharacterSettings.ChatBar_HiddenButtons[CHAT_MSG_YELL]);
		end
	},
	{
		type = "PARTY",
		shortText = function() return CHATBAR_PARTY_ABRV; end,
		text = function() return CHAT_MSG_PARTY; end,
		textColor = {r = 170/255, b = 170/255, g = 255/255},
		click = ChatBar_StandardButtonClick,
		show = function()
			return UnitExists("party1") and (not ChatMODCharacterSettings.ChatBar_HiddenButtons[CHAT_MSG_PARTY]);
		end
	},

	{
		type = "RAID",
		shortText = function() return CHATBAR_RAID_ABRV; end,
		text = function() return CHAT_MSG_RAID; end,
		textColor = {r = 255/255, b = 127/255, g = 0},
		click = ChatBar_StandardButtonClick,
		show = function()
			return (GetNumRaidMembers() > 0) and (not ChatMODCharacterSettings.ChatBar_HiddenButtons[CHAT_MSG_RAID]);
		end
	},
	{
		type = "GUILD",
		shortText = function() return CHATBAR_GUILD_ABRV; end,
		text = function() return CHAT_MSG_GUILD; end,
		textColor = {r = 64/255, b = 255/255, g = 64/255},
		click = ChatBar_StandardButtonClick,
		show = function()
			return IsInGuild() and (not ChatMODCharacterSettings.ChatBar_HiddenButtons[CHAT_MSG_GUILD]);
		end
	},
	{
		type = "OFFICER",
		shortText = function() return CHATBAR_OFFICER_ABRV; end,
		text = function() return CHAT_MSG_OFFICER; end,
		textColor = {r = 125/255, b = 255/255, g = 125/255},
		click = ChatBar_StandardButtonClick,
		show = function()
			return CanEditOfficerNote() and (not ChatMODCharacterSettings.ChatBar_HiddenButtons[CHAT_MSG_OFFICER]);
		end
	},
	{
		type = "WHISPER",
		shortText = function() return CHATBAR_WHISPER_ABRV; end,
		text = function() return CHAT_MSG_WHISPER_INFORM; end,
		textColor = {r = 235/255, b = 97/255, g = 235/255},
		click = ChatBar_WhisperButtonClick,
		show = function()
			return (not ChatMODCharacterSettings.ChatBar_HiddenButtons[CHAT_MSG_WHISPER_INFORM]);
		end
	},
	{
		type = "BATTLEGROUND",
		shortText = function() return CHATBAR_BG_ABRV; end,
		text = function() return "战场"; end,
		textColor = {r = 255/255, b = 69/255, g = 0},
		click = ChatBar_StandardButtonClick,
		show = function()
			local zone_text = GetZoneText();
			return (ChatBar_v_include(CHATBAR_LOCAL_ZONE, zone_text)) and (not ChatMODCharacterSettings.ChatBar_HiddenButtons[CHATBAR_BG_ABRV]);
		end
	},
	{
		type = "EMOTE",
		shortText = function() return CHATBAR_EMOTE_ABRV; end,
		text = function() return CHAT_MSG_EMOTE; end,
		textColor = {r = 230/255, b = 126/255, g = 77/255},
		click = ChatBar_StandardButtonClick,
		show = function()
			return (not ChatMODCharacterSettings.ChatBar_HiddenButtons[CHAT_MSG_EMOTE]);
		end
	},
	{
		type = "CHANNEL1",
		shortText = function() return ChatBar_ChannelShortText(1); end,
		text = function() return ChatBar_ChannelText(1); end,
		textColor = {r = 1, b = 0.8, g = 0.6},
		click = function(button) ChatBar_ChannelClick(button, 1); end,
		show = function() return ChatBar_ChannelShow(1); end
	},
	{
		type = "CHANNEL2",
		shortText = function() return ChatBar_ChannelShortText(2); end,
		text = function() return ChatBar_ChannelText(2); end,
		textColor = {r = 1, b = 0.8, g = 0.6},
		click = function(button) ChatBar_ChannelClick(button, 2); end,
		show = function() return ChatBar_ChannelShow(2); end
	},
	{
		type = "CHANNEL3",
		shortText = function() return ChatBar_ChannelShortText(3); end,
		text = function() return ChatBar_ChannelText(3); end,
		textColor = {r = 1, b = 0.8, g = 0.6},
		click = function(button) ChatBar_ChannelClick(button, 3); end,
		show = function() return ChatBar_ChannelShow(3); end
	},
	{
		type = "CHANNEL4",
		shortText = function() return ChatBar_ChannelShortText(4); end,
		text = function() return ChatBar_ChannelText(4); end,
		textColor = {r = 1, b = 0.8, g = 0.6},
		click = function(button) ChatBar_ChannelClick(button, 4); end,
		show = function() return ChatBar_ChannelShow(4); end
	},
	{
		type = "CHANNEL5",
		shortText = function() return ChatBar_ChannelShortText(5); end,
		text = function() return ChatBar_ChannelText(5); end,
		textColor = {r = 1, b = 0.8, g = 0.6},
		click = function(button) ChatBar_ChannelClick(button, 5); end,
		show = function() return ChatBar_ChannelShow(5); end
	},
	{
		type = "CHANNEL6",
		shortText = function() return ChatBar_ChannelShortText(6); end,
		text = function() return ChatBar_ChannelText(6); end,
		textColor = {r = 1, b = 0.8, g = 0.6},
		click = function(button) ChatBar_ChannelClick(button, 6); end,
		show = function() return ChatBar_ChannelShow(6); end
	},
	{
		type = "CHANNEL7",
		shortText = function() return ChatBar_ChannelShortText(7); end,
		text = function() return ChatBar_ChannelText(7); end,
		textColor = {r = 1, b = 0.8, g = 0.6},
		click = function(button) ChatBar_ChannelClick(button, 7); end,
		show = function() return ChatBar_ChannelShow(7); end
	},
	{
		type = "CHANNEL8",
		shortText = function() return ChatBar_ChannelShortText(8); end,
		text = function() return ChatBar_ChannelText(8); end,
		textColor = {r = 1, b = 0.8, g = 0.6},
		click = function(button) ChatBar_ChannelClick(button, 8); end,
		show = function() return ChatBar_ChannelShow(8); end
	},
	{
		type = "CHANNEL9",
		shortText = function() return ChatBar_ChannelShortText(9); end,
		text = function() return ChatBar_ChannelText(9); end,
		textColor = {r = 1, b = 0.8, g = 0.6},
		click = function(button) ChatBar_ChannelClick(button, 9); end,
		show = function() return ChatBar_ChannelShow(9); end
	},
	{
		type = "CHANNEL10",
		shortText = function() return ChatBar_ChannelShortText(10); end,
		text = function() return ChatBar_ChannelText(10); end,
		textColor = {r = 1, b = 0.8, g = 0.6},
		click = function(button) ChatBar_ChannelClick(button, 10); end,
		show = function() return ChatBar_ChannelShow(10); end
	},
	{
		type = "ROLL",
		shortText = function() return "R" end,
		text = function() return "R点" end,
		textColor = {r = 1, b = 0.8, g = 0.6},
		click = ChatBar_WhisperButtonClick,
		show = function() return true end
	}
	
};

ChatBar_BarTypes = {};

--------------------------------------------------
-- Frame Scripts
--------------------------------------------------

function ChatBar_OnLoad()
	this:RegisterEvent("PLAYER_LOGIN");
	this:RegisterEvent("UPDATE_CHAT_COLOR");
	this:RegisterEvent("CHAT_MSG_CHANNEL_NOTICE");
	this:RegisterEvent("PARTY_MEMBERS_CHANGED");
	this:RegisterEvent("RAID_ROSTER_UPDATE");
	this:RegisterEvent("PLAYER_GUILD_UPDATE");
	this:RegisterEvent("VARIABLES_LOADED");
	this:RegisterForDrag("LeftButton");
	this.velocity = 0;

end



function ChatBar_OnEvent(event)
	if ( event == "PLAYER_LOGIN") then
		ChatBar_RemoveMessageGroup();
		ChatFrame1:ClearAllPoints();
		ChatFrame1:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",5,60)
	elseif ( event == "UPDATE_CHAT_COLOR" ) then
		ChatBarFrame.count = 0;
	elseif ( event == "CHAT_MSG_CHANNEL_NOTICE" ) then
		ChatBarFrame.count = 0;
	elseif ( event == "PARTY_MEMBERS_CHANGED" ) then
		ChatBarFrame.count = 0;
	elseif ( event == "RAID_ROSTER_UPDATE" ) then
		ChatBarFrame.count = 0;
	elseif ( event == "PLAYER_GUILD_UPDATE" ) then
		ChatBarFrame.count = 0;
	elseif ( event == "CHAT_MSG_CHANNEL" ) and (type(arg8) == "number") then
		if (ChatBar_BarTypes["CHANNEL"..arg8]) then
			UIFrameFlash(getglobal("ChatBarFrameButton"..ChatBar_BarTypes["CHANNEL"..arg8].."Flash"), .5, .5, 1.1);
		end
	elseif (event == "CHAT_MSG_SAY") or (event == "CHAT_MSG_YELL") or (event == "CHAT_MSG_PARTY") or (event == "CHAT_MSG_RAID") or 
		(event == "CHAT_MSG_GUILD") or (event == "CHAT_MSG_OFFICER") or (event == "CHAT_MSG_WHISPER") or (event == "CHAT_MSG_EMOTE" or string.find(event,"CHAT_MSG_BG")) then
		if (ChatBar_BarTypes[strsub(event,10)]) then
			UIFrameFlash(getglobal("ChatBarFrameButton"..ChatBar_BarTypes[strsub(event,10)].."Flash"), .5, .5, 1.1);
		end
	elseif ( event == "VARIABLES_LOADED" ) then
        ChatMOD_LoadSettings()
		-- if (not ChatBarFrame:IsUserPlaced()) then
		-- 	ChatBar_Reset()
		-- end
		ChatBar_UpdateButtonOrientation();
		ChatBar_UpdateButtonFlashing();

		--Update live Stickies
		for chatType, enabled in ChatMODCharacterSettings.ChatBar_StoredStickies do
			if (enabled) then
				ChatTypeInfo[chatType].sticky = enabled;
			end
		end
	end
end

--ConstantInitialVelocity = 10;
ConstantVelocityModifier = 1.25;
ConstantJerk = 3*ConstantVelocityModifier;
ConstantSnapLimit = 2;

function ChatBar_RemoveMessageGroup()
	--加入世界频道
	--JoinChannelByName(Getchannel_name(), nil, 1)
	--屏蔽世界频道进出
	for i=1, 7 do
		local chatFrame = getglobal("ChatFrame"..i);
		if ( (chatFrame ~= nil) and chatFrame:IsVisible() ) then
			ChatFrame_RemoveMessageGroup(chatFrame, "CHANNEL")
		end
	end
end

function ChatBar_OnUpdate(elapsed)
	
	if (this.slidingEnabled) and (this.isSliding) and (this.velocity) and (this.endsize) then
		local currSize = ChatBar_GetSize();
		if (math.abs(currSize - this.endsize) < ConstantSnapLimit) then
			ChatBar_SetSize(this.endsize);
			ChatBarFrame.isSliding = nil;
			this.velocity = 0;
			if (ChatBar_VerticalDisplay_Sliding or ChatBar_AlternateDisplay_Sliding) and (this:GetWidth() <= 26) and (this:GetHeight() <= 26) then
				if (ChatBar_VerticalDisplay_Sliding) then
					ChatBar_VerticalDisplay_Sliding = nil;
					ChatBar_Toggle_VerticalButtonOrientation();
				elseif (ChatBar_AlternateDisplay_Sliding) then
					ChatBar_AlternateDisplay_Sliding = nil;
					ChatBar_Toggle_AlternateButtonOrientation();
				end
				ChatBar_UpdateOrientationPoint();
			else
				ChatBar_UpdateOrientationPoint(true);
			end
		else
			local desiredVelocity = ConstantVelocityModifier * (this.endsize - currSize);
			local acceleration = ConstantJerk * (desiredVelocity - this.velocity);
			this.velocity = this.velocity + acceleration * elapsed;
			ChatBar_SetSize(currSize + this.velocity * elapsed);
		end
		local frame, init, final, step;

		for i=1, CHAT_BAR_MAX_BUTTONS do
			frame = getglobal("ChatBarFrameButton".. i);
			if (currSize >= i*25+18) then
				frame:Show();
			else
				frame:Hide();
			end
		end
	elseif (this.count) then
		if (this.count > CHAT_BAR_UPDATE_DELAY) then
			this.count = nil;
			ChatBarFrame.slidingEnabled = true;
			ChatBar_UpdateButtons();
		else
			this.count = this.count+1;
		end
	end
	
end

function ChatBar_GetSize()
	if (ChatMODCharacterSettings.ChatBar_VerticalDisplay) then
		return ChatBarFrame:GetHeight();
	else
		return ChatBarFrame:GetWidth();
	end
end

function ChatBar_SetSize(size)
	if (ChatMODCharacterSettings.ChatBar_VerticalDisplay) then
		ChatBarFrame:SetHeight(size);
	else
		ChatBarFrame:SetWidth(size);
	end
end

function ChatBar_Button_OnLoad()
	this.Text = getglobal("ChatBarFrameButton"..this:GetID().."Text");
	this.ChatID = this:GetID();
	this:SetFrameLevel(this:GetFrameLevel()+1);
	this:RegisterForClicks("LeftButtonDown", "RightButtonDown");
end

function ChatBar_Button_OnClick()
	ChatBar_ChatTypes[this.ChatID].click(arg1);
end

function ChatBar_Button_OnEnter()
	if (this.ChatID) then
		ChatBarFrameTooltip:SetOwner(this, "ANCHOR_TOPLEFT");
		ChatBarFrameTooltip:SetText(ChatBar_ChatTypes[this.ChatID].text());
	end
end

function ChatBar_Button_OnLeave()
	if (ChatBarFrameTooltip:IsOwned(this)) then
		ChatBarFrameTooltip:Hide();
	end
end

function ChatBar_OnMouseDown(button)
	if (button == "RightButton") then
		ToggleDropDownMenu(1, "ChatBarMenu", ChatBar_DropDown, "cursor");
	else
		local x, y = GetCursorPosition();
		this.xOffset = x - this:GetLeft();
		this.yOffset = y - this:GetBottom();
	end
end

function ChatBar_OnDragStart()
	if (not this.isSliding) then
		local x, y = GetCursorPosition();
		this:ClearAllPoints();
		this:SetPoint("BOTTOMLEFT", "UIParent", "BOTTOMLEFT", x-this.xOffset, y-this.yOffset);
		this:StartMoving();
		this.isMoving = true;
	end
end

function ChatBar_OnDragStop()
	this:StopMovingOrSizing();
	this.isMoving = false;
	ChatBar_UpdateOrientationPoint(true);
end

--------------------------------------------------
-- DropDown Menu
--------------------------------------------------

function ChatBar_DropDownOnLoad()
	UIDropDownMenu_Initialize(this, ChatBar_LoadDropDownMenu, "MENU");
end

function ChatBar_LoadDropDownMenu()
	if (not UIDROPDOWNMENU_MENU_VALUE) then
		return;
	end
	
	if (UIDROPDOWNMENU_MENU_VALUE == "ChatBarMenu") then
		ChatBar_CreateFrameMenu();
	elseif (UIDROPDOWNMENU_MENU_VALUE == "HiddenButtonsMenu") then
		ChatBar_CreateHiddenButtonsMenu();
	else
		ChatBar_CreateButtonMenu();
	end
	
end

function ChatBar_CreateFrameMenu()
	--Title
	local info = {};
	info.text = CHATBAR_MENU_MAIN_TITLE;
	info.notClickable = 1;
	info.isTitle = 1;
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	--放大字体
	local info = {};
	info.text = "放大字体";
	info.func = ChatBar_Toggle_ChangeFontSize;
	if (ChatMODCharacterSettings.ChartBar_IsLargeFontSize) then
		info.checked = 1;
	end
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	
	--Vertical
	local info = {};
	info.text = CHATBAR_MENU_MAIN_VERTICAL;
	info.func = ChatBar_Toggle_VerticalButtonOrientationSlide;
	if (ChatMODCharacterSettings.ChatBar_VerticalDisplay) then
		info.checked = 1;
	end
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);

	--调整位置到聊天窗口下方或下方
	local info = {};
	info.func = ChatBar_Toggle_ShowBelow;
	if (ChatMODCharacterSettings.ChatBar_ShowBelow) then
		info.text = CHATBAR_MENU_MAIN_SHOWBELOW;
	else
		info.text = CHATBAR_MENU_MAIN_SHOWABOVE;
	end
	if (not ChatBarFrame:IsUserPlaced()) then
		UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	end

	--Alt Button
	local info = {};
	info.text = CHATBAR_MENU_MAIN_REVERSE;
	info.func = ChatBar_Toggle_AlternateButtonOrientationSlide;
	if (ChatMODCharacterSettings.ChatBar_AlternateOrientation) then
		info.checked = 1;
	end
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);

	--Use Channel ID on Buttons
	local info = {};
	info.text = CHATBAR_MENU_MAIN_CHANNELID;
	info.func = ChatBar_Toggle_TextChannelNumbers;
	info.keepShownOnClick = 1;
	if (ChatMODCharacterSettings.ChatBar_TextChannelNumbers) then
		info.checked = 1;
	end
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);

	-- Hide Special
	local info = {};
	info.text = CHATBAR_MENU_MAIN_ADDONCHANNELS;
	info.func = ChatBar_Toggle_HideSpecialChannels;
	if (ChatMODCharacterSettings.ChatBar_HideSpecialChannels) then
		info.checked = 1;
	end
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL); 
	
	
	if (ChatBar_GetTableSize(ChatMODCharacterSettings.ChatBar_HiddenButtons) > 0) then
		--Show Hidden Buttons
		local info = {};
		info.text = CHATBAR_MENU_MAIN_HIDDENBUTTONS;
		info.hasArrow = 1;
		info.func = nil;
		info.value = "HiddenButtonsMenu";
		UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	end
	
	--Reset Position
	local info = {};
	info.text = CHATBAR_MENU_MAIN_RESET;
	info.func = ChatBar_Reset;
	if (not ChatBarFrame:IsUserPlaced()) then
		info.checked = 1;
	end
	UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);

end

function ChatBar_CreateHiddenButtonsMenu()
	for k,v in ChatMODCharacterSettings.ChatBar_HiddenButtons do
		--Show Button
		local info = {};
		info.text = format(CHATBAR_MENU_SHOW_BUTTON, k);
		local ctype = k;
		info.func = function() ChatMODCharacterSettings.ChatBar_HiddenButtons[ctype]=nil ChatBarFrame.count = 0; end;
		info.notCheckable = 1;
		UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	end
end

function ChatBar_CreateButtonMenu()
	local buttonHeader = ChatBar_ChatTypes[UIDROPDOWNMENU_MENU_VALUE].type;
	if (buttonHeader ~= "ROLL") then
		--Title
		local info = {};
		info.text = ChatBar_ChatTypes[UIDROPDOWNMENU_MENU_VALUE].text();
		info.notClickable = 1;
		info.isTitle = 1;
		UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
		
		local chatType, channelIndex = string.gfind(buttonHeader, "([^%d]*)([%d]+)$")();
		if (channelIndex) then
			local channelNum, channelName = GetChannelName(tonumber(channelIndex));
			--Leave
			local info = {};
			info.text = CHATBAR_MENU_CHANNEL_LEAVE;
			info.func = function() LeaveChannelByName(channelNum) end;
			UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);

			--Channel User List
			local info = {};
			info.text = CHATBAR_MENU_CHANNEL_LIST;
			info.func = function() ListChannelByName(channelNum) end;
			UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
			
			--Hide Button
			local channelShortName = ChatBar_GetFirstWord(channelName);
			local info = {};
			info.text = format(CHATBAR_MENU_HIDE_BUTTON, channelShortName);
			info.func = function() ChatMODCharacterSettings.ChatBar_HiddenButtons[channelShortName]=true; ChatBarFrame.count = 0; end;
			UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
		else
			--Hide Button
			local info = {};
			local localizedChatType = ChatBar_ChatTypes[UIDROPDOWNMENU_MENU_VALUE].text()
			info.text = format(CHATBAR_MENU_HIDE_BUTTON, localizedChatType);
			info.func = function() ChatMODCharacterSettings.ChatBar_HiddenButtons[localizedChatType]=true; ChatBarFrame.count = 0; end;
			UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
		end
		
		if (buttonHeader == "WHISPER") then
			local chatFrame = SELECTED_DOCK_FRAME
			if ( not chatFrame ) then
				chatFrame = DEFAULT_CHAT_FRAME;
			end
			
			--Reply
			local info = {};
			info.text = CHATBAR_MENU_WHISPER_REPLY;
			info.func = function()
				ChatFrame_ReplyTell(chatFrame)
			end;
			if (ChatEdit_GetLastTellTarget(ChatFrameEditBox) == "") then
				info.disabled = 1;
			end
			UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
			
			--Retell
			local info = {};
			info.text = CHATBAR_MENU_WHISPER_RETELL;
			info.func = function()
				ChatFrame_SendTell(ChatBar_LastTell, chatFrame)
			end;
			if (not ChatBar_LastTell) then
				info.disabled = 1;
			end
			UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
		end
		
		--Sticky
		local info = {};
		if (chatType) then
			info.text = CHATBAR_MENU_CHANNEL_STICKY;
		else
			info.text = CHATBAR_MENU_STICKY;
			chatType = buttonHeader;
		end
		info.func = function()
			if (ChatTypeInfo[chatType].sticky == 1) then
				ChatTypeInfo[chatType].sticky = 0;
				ChatMODCharacterSettings.ChatBar_StoredStickies[chatType] = 0;
			else
				ChatTypeInfo[chatType].sticky = 1;
				ChatMODCharacterSettings.ChatBar_StoredStickies[chatType] = 1;
			end
		end;
		if (ChatTypeInfo[chatType].sticky == 1) then
			info.checked = 1;
		end
		if (not ChatTypeInfo[chatType]) then
			info.disabled = 1;
		end
		UIDropDownMenu_AddButton(info, UIDROPDOWNMENU_MENU_LEVEL);
	end
end

--------------------------------------------------
-- Update Functions
--------------------------------------------------

function ChatBar_UpdateButtons()
	ChatBar_BarTypes = {};
	local i = 1;
	local buttonIndex = 1;
	local font = getglobal("ChatFrame1"):GetFont();
	while (ChatBar_ChatTypes[i]) and (buttonIndex <= CHAT_BAR_MAX_BUTTONS) do
		if (ChatBar_ChatTypes[i].show()) then
			local info = ChatTypeInfo[ChatBar_ChatTypes[i].type];
			ChatBar_BarTypes[ChatBar_ChatTypes[i].type] = buttonIndex;
			local button = getglobal("ChatBarFrameButton"..buttonIndex);
			local up = getglobal(button:GetName().."UpTex_Spec");
			local down = getglobal(button:GetName().."DownTex_Spec");
			if ChatBar_ChatTypes[i].type == "ROLL" then
				button.Text:SetText("");
				button:SetHitRectInsets(-8,8,3,3);
				up:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Dice");
				down:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Dice");
				up:SetTexCoord(0,1,0,0.45);
				down:SetTexCoord(0,1,0,0.45);
				up:ClearAllPoints();
				down:ClearAllPoints();
				up:SetPoint("CENTER",button.Text,"CENTER");
				down:SetPoint("CENTER",button.Text,"CENTER");
				up:SetWidth(40); up:SetHeight(20);
				down:SetWidth(40); down:SetHeight(20);
				up:Show(); down:Hide();
			else
				button.Text:SetText(ChatBar_ChatTypes[i].shortText());
				button:SetHitRectInsets(0,0,0,0);
				up:SetTexture(nil); down:SetTexture(nil);
			end
			

			local r = ChatBar_ChatTypes[i].textColor.r
			local b = ChatBar_ChatTypes[i].textColor.b
			local g = ChatBar_ChatTypes[i].textColor.g
			
			getglobal("ChatBarFrameButton".. buttonIndex).Text:SetTextColor(r, b, g);
			if (ChatMODCharacterSettings.ChartBar_IsLargeFontSize) then
				getglobal("ChatBarFrameButton".. buttonIndex.."Text"):SetFont(font,ChartBar_ButtonText_FontSize * ChartBar_ButtonText_BeiShu,"OUTLINE")
			else
				getglobal("ChatBarFrameButton".. buttonIndex.."Text"):SetFont(font,ChartBar_ButtonText_FontSize,"OUTLINE")
			end
			getglobal("ChatBarFrameButton".. buttonIndex).ChatID = i;
			buttonIndex = buttonIndex+1;
		end
		i = i+1;
	end
	if not ChatMODCharacterSettings.ChatBar_VerticalDisplay and not ChatMODCharacterSettings.ChatBar_AlternateOrientation then
		for j=2,CHAT_BAR_MAX_BUTTONS do
			local button=getglobal("ChatBarFrameButton"..j);
			button:ClearAllPoints();
			button:SetPoint("LEFT","ChatBarFrameButton"..(j-1),"RIGHT",ChatBar_BarTypes.ROLL==j and 10 or 0,0);
		end
	end
	local size = (buttonIndex-1)*25 + 20;
	if (ChatMODCharacterSettings.ChatBar_VerticalDisplay) then
		ChatBarFrame:SetWidth(25);
		if (ChatBarFrame:GetTop()) then
			ChatBar_StartSlidingTo(size);
		else
			ChatBarFrame:SetHeight(size);
		end
	else
		ChatBarFrame:SetHeight(25);
		if (ChatBarFrame:GetRight()) then
			ChatBar_StartSlidingTo(size);
		else
			ChatBarFrame:SetWidth(size);
		end
	end
	while (buttonIndex <= CHAT_BAR_MAX_BUTTONS) do
		getglobal("ChatBarFrameButton".. buttonIndex).ChatID = nil;
		buttonIndex = buttonIndex+1;
	end

end

function ChatBar_StartSlidingTo(size)
	ChatBarFrame.endsize = size;
	ChatBarFrame.isSliding = true;
end



-- 更新按钮和按钮文本
function ChatBar_UpdateButtonOrientation()
	local button = ChatBarFrameButton1;
	button:ClearAllPoints();
	button.Text:ClearAllPoints();
	if (ChatMODCharacterSettings.ChatBar_VerticalDisplay) then
		if (ChatMODCharacterSettings.ChatBar_AlternateOrientation) then
			button:SetPoint("TOP", "ChatBarFrame", "TOP", 0, -10);
		else
			button:SetPoint("BOTTOM", "ChatBarFrame", "BOTTOM", 0, 10);
		end
			button.Text:SetPoint("CENTER", button);
	else
		if (ChatMODCharacterSettings.ChatBar_AlternateOrientation) then
			button:SetPoint("RIGHT", "ChatBarFrame", "RIGHT", -10, 0);
		else
			button:SetPoint("LEFT", "ChatBarFrame", "LEFT", 10, 0);
		end
			button.Text:SetPoint("CENTER", button);
	end
	for i=2, CHAT_BAR_MAX_BUTTONS do
		button = getglobal("ChatBarFrameButton"..i);
		button:ClearAllPoints();
		button.Text:ClearAllPoints();
		if (ChatMODCharacterSettings.ChatBar_VerticalDisplay) then
			if (ChatMODCharacterSettings.ChatBar_AlternateOrientation) then
				button:SetPoint("TOP", "ChatBarFrameButton"..(i-1), "BOTTOM");
			else
				button:SetPoint("BOTTOM", "ChatBarFrameButton"..(i-1), "TOP");
			end
				button.Text:SetPoint("CENTER", button);
		else
			if (ChatMODCharacterSettings.ChatBar_AlternateOrientation) then
				button:SetPoint("RIGHT", "ChatBarFrameButton"..(i-1), "LEFT");
			else
				button:SetPoint("LEFT", "ChatBarFrameButton"..(i-1), "RIGHT", ChatBar_BarTypes.ROLL == i and 10 or 0, 0);
			end
				button.Text:SetPoint("CENTER", button);
		end
	end
end

function ChatBar_UpdateButtonFlashing()
	local frame = ChatBarFrame;
	frame:UnregisterEvent("CHAT_MSG_SAY");
	frame:UnregisterEvent("CHAT_MSG_YELL");
	frame:UnregisterEvent("CHAT_MSG_PARTY");
	frame:UnregisterEvent("CHAT_MSG_RAID");
	frame:UnregisterEvent("CHAT_MSG_GUILD");
	frame:UnregisterEvent("CHAT_MSG_OFFICER");
	frame:UnregisterEvent("CHAT_MSG_WHISPER");
	frame:UnregisterEvent("CHAT_MSG_EMOTE");
	frame:UnregisterEvent("CHAT_MSG_CHANNEL");
end


function ChatBar_Reset()
	ChatBarFrame:ClearAllPoints();
	if (ChatMODCharacterSettings.ChatBar_ShowBelow) then
		ChatBarFrame:SetPoint("BOTTOMLEFT", "ChatFrame1", "TOPLEFT", 0, 30);
	else
		ChatBarFrame:SetPoint("TOPLEFT", "ChatFrame1", "BOTTOMLEFT", 0, -30);
	end
	ChatBarFrame:SetUserPlaced(0);
end

--------------------------------------------------
-- Configuration Functions
--------------------------------------------------

function ChatBar_Toggle_ChangeFontSize()
	if (ChatMODCharacterSettings.ChartBar_IsLargeFontSize) then
		ChatMODCharacterSettings.ChartBar_IsLargeFontSize = false
	else
		ChatMODCharacterSettings.ChartBar_IsLargeFontSize = true;
	end
	ChatBar_UpdateButtons();
end

function ChatBar_Toggle_VerticalButtonOrientationSlide()
	if (not ChatBarFrame.isMoving) then
		ChatBar_VerticalDisplay_Sliding = true;
		ChatBar_StartSlidingTo(25);
	end
end

function ChatBar_Toggle_AlternateButtonOrientationSlide()
	if (not ChatBarFrame.isMoving) then
		ChatBar_AlternateDisplay_Sliding = true;
		ChatBar_StartSlidingTo(25);
	end
end

function ChatBar_Toggle_ShowBelow()
	if (ChatMODCharacterSettings.ChatBar_ShowBelow) then
		ChatMODCharacterSettings.ChatBar_ShowBelow = false;
	else
		ChatMODCharacterSettings.ChatBar_ShowBelow = true;
	end
	ChatBar_UpdateButtonOrientation();
	ChatBar_UpdateButtons();
end


function ChatBar_Toggle_VerticalButtonOrientation()
	if (ChatMODCharacterSettings.ChatBar_VerticalDisplay) then
		ChatMODCharacterSettings.ChatBar_VerticalDisplay = false;
	else
		ChatMODCharacterSettings.ChatBar_VerticalDisplay = true;
	end
	ChatBar_UpdateButtonOrientation();
	ChatBar_UpdateButtons();
end

function ChatBar_UpdateOrientationPoint(expanded)
	local x, y;
	if (ChatBarFrame:IsUserPlaced()) then
		if (expanded) then
			if (ChatMODCharacterSettings.ChatBar_AlternateOrientation) then
				x = ChatBarFrame:GetRight();
				y = ChatBarFrame:GetTop();
				ChatBarFrame:ClearAllPoints();
				ChatBarFrame:SetPoint("TOPRIGHT", "UIParent", "BOTTOMLEFT", x, y);
			else
				x = ChatBarFrame:GetLeft();
				y = ChatBarFrame:GetBottom();
				ChatBarFrame:ClearAllPoints();
				ChatBarFrame:SetPoint("BOTTOMLEFT", "UIParent", "BOTTOMLEFT", x, y);
			end
		else
			if (ChatMODCharacterSettings.ChatBar_AlternateOrientation) then
				x = ChatBarFrame:GetLeft()+25;
				y = ChatBarFrame:GetBottom()+25;
				ChatBarFrame:ClearAllPoints();
				ChatBarFrame:SetPoint("TOPRIGHT", "UIParent", "BOTTOMLEFT", x, y);
			else
				x = ChatBarFrame:GetRight()-25;
				y = ChatBarFrame:GetTop()-25;
				ChatBarFrame:ClearAllPoints();
				ChatBarFrame:SetPoint("BOTTOMLEFT", "UIParent", "BOTTOMLEFT", x, y);
			end
		end
	else
		if (ChatMODCharacterSettings.ChatBar_ShowBelow) then
			if (ChatMODCharacterSettings.ChatBar_AlternateOrientation) then
				ChatBarFrame:ClearAllPoints();
				ChatBarFrame:SetPoint("TOPRIGHT", "ChatFrame1", "TOPLEFT", 16, 46);
			else
				ChatBarFrame:ClearAllPoints();
				ChatBarFrame:SetPoint("BOTTOMLEFT", "ChatFrame1", "TOPLEFT", 0, 30);
			end
		else
			if (ChatMODCharacterSettings.ChatBar_AlternateOrientation) then
				ChatBarFrame:ClearAllPoints();
				ChatBarFrame:SetPoint("TOPRIGHT", "ChatFrame1", "TOPLEFT", 16, 46);
			else
				ChatBarFrame:ClearAllPoints();
				ChatBarFrame:SetPoint("TOPLEFT", "ChatFrame1", "BOTTOMLEFT", 0, -30);
			end
		end
	end
end

function ChatBar_Toggle_AlternateButtonOrientation()
	if (ChatMODCharacterSettings.ChatBar_AlternateOrientation) then
		ChatMODCharacterSettings.ChatBar_AlternateOrientation = false;
	else
		ChatMODCharacterSettings.ChatBar_AlternateOrientation = true;
	end
	ChatBar_UpdateButtonOrientation();
	ChatBar_UpdateButtons();
end

function ChatBar_Toggle_HideSpecialChannels()
	if (ChatMODCharacterSettings.ChatBar_HideSpecialChannels) then
		ChatMODCharacterSettings.ChatBar_HideSpecialChannels = false;
	else
		ChatMODCharacterSettings.ChatBar_HideSpecialChannels = true;
	end
	ChatBar_UpdateButtons();
end


function ChatBar_Toggle_TextChannelNumbers()
	if (ChatMODCharacterSettings.ChatBar_TextChannelNumbers) then
		ChatMODCharacterSettings.ChatBar_TextChannelNumbers = false;
	else
		ChatMODCharacterSettings.ChatBar_TextChannelNumbers = true;
	end
	ChatBar_UpdateButtons();
end

--------------------------------------------------
-- Helper Functions
--------------------------------------------------

function ChatBar_GetTableSize(t)
	local i=0;
	for k,v in t do
		if (k and v) then i=i+1 end;
	end
	return i;
end

function ChatBar_GetFirstWord(s)
	local firstWord, count = gsub(s, "%s.*", "")
	return firstWord;
end
