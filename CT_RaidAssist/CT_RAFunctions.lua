-- CT_RaidAssist legacy functional helpers (original code, command registration removed)
-- Raid actions and helpers
function CT_RA_CheckReady()
	if ( CT_RA_Level >= 1 ) then
		SendChatMessage("<团队助手> " .. UnitName("player") .. "开始进行准备检查。", "RAID");
		CT_RA_AddMessage("CHECKREADY");
		local numValid = 0;
		for i = 1, GetNumRaidMembers(), 1 do
			local name, rank, subgroup, level, class, fileName, zone, online, isDead = GetRaidRosterInfo(i);
			if ( name ~= UnitName("player") and CT_RA_Stats[name] and CT_RA_Stats[name]["Reporting"] and online and CT_RA_Stats[name]["Version"] and CT_RA_Stats[name]["Version"] >= 1.097 ) then
				numValid = numValid + 1;
				CT_RA_Stats[name]["notready"] = 1;
			end
		end
--		if ( numValid == 1 ) then
			CT_RA_Print("<团队助手> 正在检查|c00FFFFFF" .. numValid .. "|r 团队成员的准备状态。", 1, 1, 0);
--		else
--			CT_RA_Print("<团队助手> 正在检查|c00FFFFFF" .. numValid .. "|r 团队成员的准备状态。", 1, 1, 0);
--		end
		CT_RA_UpdateFrame.readyTimer = 30;
		CT_RA_UpdateRaidGroup(0);
	else
		CT_RA_Print("<团队助手> 你必须是团队领袖或助理才能那么做！", 1, 1, 0);
	end
end

function CT_RA_CheckVote(question)
	if ( CT_RA_Level >= 1 ) then
		SendChatMessage("<团队助手> " .. UnitName("player") .. "发起了一次投票:" .. question, "RAID");
		CT_RA_AddMessage("VOTE " .. question);
		CT_RA_Print("<团队助手> 正在进行投票：|c00FFFFFF" .. question .. "|r", 1, 1, 0);
		CT_RA_UpdateFrame.voteTimer = 30;
	else
		CT_RA_Print("<团队助手> 你必须是团队领袖或助理才能那么做！", 1, 1, 0);
	end
end

function CT_RA_CheckRly()
	if ( CT_RA_Level >= 1 ) then
--~ 		SendChatMessage("<CTRaid> " .. UnitName("player") .. " asks the raid: O RLY?", "RAID");
		CT_RA_AddMessage("CHECKRLY");
		local numValid = 0;
		for i = 1, GetNumRaidMembers(), 1 do
			local name, rank, subgroup, level, class, fileName, zone, online, isDead = GetRaidRosterInfo(i);
			if ( name ~= UnitName("player") and CT_RA_Stats[name] and CT_RA_Stats[name]["Reporting"] and online and CT_RA_Stats[name]["Version"] and CT_RA_Stats[name]["Version"] >= 1.097 ) then
				numValid = numValid + 1;
				CT_RA_Stats[name]["rly"] = 1;
			end
		end
		if ( numValid == 1 ) then
			CT_RA_Print("<团队助手> 在|c00FFFFFF" .. numValid .. "|r名团队成员中检查是否准备好。", 1, 1, 0);
		else
			CT_RA_Print("<团队助手> 在|c00FFFFFF" .. numValid .. "|r名团队成员中检查是否准备好。", 1, 1, 0);
		end
		CT_RA_UpdateFrame.rlyTimer = 30;
		CT_RA_UpdateRaidGroup(0);
	else
		CT_RA_Print("<团队助手> 你必须是团队领袖或者助理才能那么做！", 1, 1, 0);
	end
end

function CT_RA_Invite(msg)
	if ( not GetGuildInfo("player") ) then
		CT_RA_Print("<团队助手> 你必须在一个公会中才能批量邀请。");
		return;
	end
	if ( ( not CT_RA_Level or CT_RA_Level == 0 ) and GetNumRaidMembers() > 0 ) then
		CT_RA_Print("<团队助手> 你必须是团队领袖或助理才能批量邀请。", 1, 1, 0);
		return;
	end
	local inZone = "";
	if ( CT_RA_ZoneInvite ) then
		inZone = " 在 " .. GetRealZoneText();
	end
	local useless, useless, min, max = string.find(msg, "^(%d+)-(%d+)$");
	min = tonumber(min);
	max = tonumber(max);
	if ( min and max ) then
		if ( min > max ) then
			local temp = min;
			min = max;
			max = temp;
		end
		if ( min < 1 ) then min = 1; end
		if ( max > 60 ) then max = 60; end
		if ( min == max ) then
			SendChatMessage("等级" .. min .. inZone .. " 的玩家将在10秒钟内收到团队邀请，请离开你当前的队伍。", "GUILD");
		else
			SendChatMessage("等级" .. min .. "到" .. max .. inZone .. " 的玩家将在10秒钟内收到团队邀请，请离开你当前的队伍。", "GUILD");
		end
		GuildRoster();
		CT_RA_MinLevel = min;
		CT_RA_MaxLevel = max;
		CT_RA_UpdateFrame.startinviting = 10;
	else
		useless, useless, min = string.find(msg, "^(%d+)$");
		min = tonumber(min);
		if ( min ) then
			if ( min < 1 ) then min = 1; end
			if ( min > 60 ) then min = 60; end
			GuildRoster();
			SendChatMessage("等级" .. min .. inZone .. " 的玩家将在10秒钟内收到团队邀请，请离开你当前的队伍。", "GUILD");
			CT_RA_MinLevel = min;
			CT_RA_MaxLevel = min;
			CT_RA_UpdateFrame.startinviting = 10;
		else
			if ( CT_RA_ZoneInvite ) then
				CT_RA_Print("<团队助手> 语法错误。用法：|c00FFFFFF/razinvite 等级|r 或 |c00FFFFFF/rainvite 最低等级-最高等级|r.", 1, 0.5, 0);
				CT_RA_Print("<团队助手> 这条命令可以批量邀请当前区域公会内的每一个符合等级要求的成员（如果最高等级一项留空，则只邀请指定等级的成员）。", 1, 0.5, 0);
			else
				CT_RA_Print("<团队助手> 语法错误。用法：|c00FFFFFF/rainvite 等级|r 或 |c00FFFFFF/rainvite 最低等级-最高等级|r.", 1, 0.5, 0);
				CT_RA_Print("<团队助手> 这条命令可以批量邀请公会内的每一个符合等级要求的成员（如果最高等级一项留空，则只邀请指定等级的成员）。", 1, 0.5, 0);
			end
		end
	end
end


oldSendChatMessage = SendChatMessage;
function SendChatMessage(msg, type, language, target)
	if ( type == "RAID" ) then
		if ( CT_RA_Squelch > 0 and CT_RA_Level < 1 ) then
			CT_RA_Print("<团队助手> 现在你不能在团队频道发言（禁言模式启用）。", 1, 0.5, 0);
			return;
		end
	end
	oldSendChatMessage(msg, type, language, target);
end
-- Existing CT_RaidAssist actions retained for its interface buttons.
function CT_RA_Action_RAUPDATE()
	if ( CT_RA_Level >= 1 ) then
		CT_RA_AddMessage("SR");
		CT_RA_Print("<团队助手> 团队状态已更新。", 1, 0.5, 0);
	else
		CT_RA_Print("<团队助手> 你必须是团队领袖或者助理才能那么做！", 1, 0.5, 0);
	end
end,

function CT_RA_Action_RADUR()
	if ( CT_RA_Level >= 1 ) then
		CT_RADurability_Shown = { };
		CT_RADurability_Sorting = {
			["curr"] = 4,
			[3] = { "a", "a" },
			[4] = { "a", "a" }
		};
		CT_RA_DurabilityFrame.type = "RADUR";
		CT_RA_DurabilityFrame.arg = nil;
		CT_RADurability_Update();
		ShowUIPanel(CT_RA_DurabilityFrame);
		CT_RA_DurabilityFrameValueTab:SetText("耐久度百分比");
		CT_RA_DurabilityFrameValueTab:Show();
		for i = 1, 5, 1 do
			getglobal("CT_RA_DurabilityFrameResistTab" .. i):Hide();
		end
		CT_RA_DurabilityFrameTitle:SetText("耐久度检查");
		CT_RA_AddMessage("DURC");
	else
		CT_RA_Print("<团队助手> 你必须是团队领袖或者助理才能那么做！", 1, 0.5, 0);
	end
end,

function CT_RA_Action_RAREG()
	if ( CT_RA_Level >= 1 ) then
		CT_RADurability_Shown = { };
		CT_RADurability_Sorting = {
			["curr"] = 3,
			[3] = { "a", "a" },
			[4] = { "a", "a" }
		};
		CT_RA_DurabilityFrame.type = "RAREG";
		CT_RA_DurabilityFrame.arg = nil;
		CT_RA_DurabilityFrameValueTab:SetText("施法材料数量");
		CT_RA_DurabilityFrameValueTab:Show();
		for i = 1, 5, 1 do
			getglobal("CT_RA_DurabilityFrameResistTab" .. i):Hide();
		end
		CT_RADurability_Update();
		ShowUIPanel(CT_RA_DurabilityFrame);
		CT_RA_DurabilityFrameTitle:SetText("施法材料检查");
		CT_RA_AddMessage("REAC");
	else
		CT_RA_Print("<团队助手> 你必须是团队领袖或者助理才能那么做！", 1, 0.5, 0);
	end
end,

function CT_RA_Action_RAITEM(itemName)
	if ( CT_RA_Level >= 1 ) then
		if ( not itemName ) then
			CT_RA_Print("<团队助手> 用法：|c00FFFFFF/raitem 物品名称|r  注意：你也可以使用物品链接。", 1, 0.5, 0);
			return;
		end
		local _, _, linkName = string.find(itemName, "%[(.+)%]");
		if ( linkName ) then
			itemName = linkName;
		end
		CT_RADurability_Shown = { };
		CT_RADurability_Sorting = {
			["curr"] = 4,
			[3] = { "a", "a" },
			[4] = { "a", "a" }
		};
		CT_RA_DurabilityFrame.type = "RAITEM";
		CT_RA_DurabilityFrame.arg = itemName;
		CT_RA_DurabilityFrameValueTab:SetText("物品数量");
		CT_RA_DurabilityFrameValueTab:Show();
		for i = 1, 5, 1 do
			getglobal("CT_RA_DurabilityFrameResistTab" .. i):Hide();
		end
		CT_RADurability_Update();
		ShowUIPanel(CT_RA_DurabilityFrame);
		CT_RA_DurabilityFrameTitle:SetText("物品检查");
		CT_RA_AddMessage("ITMC " .. itemName);
	else
		CT_RA_Print("<团队助手> 你必须是团队领袖或者助理才能那么做！", 1, 0.5, 0);
	end
end,

function CT_RA_Action_RAVERSION()
		CT_RADurability_Shown = { };
		CT_RADurability_Sorting = {
			["curr"] = 4,
			[3] = { "a", "b" },
			[4] = { "a", "b" }
		};
		CT_RA_DurabilityFrame.type = "RAVERSION";
		CT_RA_DurabilityFrameValueTab:SetText("版本");
		CT_RA_DurabilityFrameValueTab:Show();
		for i = 1, 5, 1 do
			getglobal("CT_RA_DurabilityFrameResistTab" .. i):Hide();
		end
		CT_RADurability_Update();
		ShowUIPanel(CT_RA_DurabilityFrame);
		CT_RA_DurabilityFrameTitle:SetText("版本检查");
		for i = 1, GetNumRaidMembers(), 1 do
			local name = UnitName("raid" .. i);
			if ( CT_RA_Stats[name] and CT_RA_Stats[name]["Version"] ) then
				local name, rank, subgroup, level, class, fileName = GetRaidRosterInfo(i);
				CT_RADurability_Add(name, CT_RA_Stats[name]["Version"], fileName, CT_RA_Stats[name]["Version"]);
			else
				local name, rank, subgroup, level, class, fileName = GetRaidRosterInfo(i);
				CT_RADurability_Add(name, "|c00666666没有找到团队助手|r", fileName, 0);
			end
		end
end,

function CT_RA_Action_RARST(msg)
	if ( CT_RA_Level >= 1 ) then
		CT_RADurability_Shown = { };
		CT_RADurability_Sorting = {
			["curr"] = 3,
			[3] = { "a", "a" },
			[4] = { "b", "b" },
			[5] = { "b", "b" },
			[6] = { "b", "b" },
			[7] = { "b", "b" },
			[8] = { "b", "b" },
		};
		
		CT_RA_DurabilityFrame.type = "RARST";
		CT_RA_DurabilityFrameValueTab:Hide();
		for i = 1, 5, 1 do
			getglobal("CT_RA_DurabilityFrameResistTab" .. i):Show();
		end
		CT_RADurability_Update();
		ShowUIPanel(CT_RA_DurabilityFrame);
		CT_RA_DurabilityFrameTitle:SetText("抗性检查");
		CT_RA_AddMessage("RSTC");
	else
		CT_RA_Print("<团队助手> 你必须是团队领袖或者助理才能那么做！", 1, 0.5, 0);
	end
end,

function CT_RA_Action_RAZONE(msg)
	CT_RADurability_Shown = { };
	CT_RADurability_Sorting = {
		["curr"] = 3,
		[3] = { "a", "a" },
		[4] = { "a", "a" }
	};
	CT_RA_DurabilityFrame.type = "RAZONE";
	CT_RA_DurabilityFrameValueTab:Show();
	for i = 1, 5, 1 do
		getglobal("CT_RA_DurabilityFrameResistTab" .. i):Hide();
	end
	CT_RADurability_Update();
	ShowUIPanel(CT_RA_DurabilityFrame);
	CT_RA_DurabilityFrameTitle:SetText("区域检查");
	CT_RA_DurabilityFrameValueTab:SetText("区域名字");
	
	local name, rank, subgroup, level, class, fileName, zone;
	for i = 1, GetNumRaidMembers(), 1 do
		name, rank, subgroup, level, class, fileName, zone = GetRaidRosterInfo(i);
		if ( name ~= UnitName("player") and zone and zone ~= "" and zone ~= "离线" and zone ~= GetRealZoneText() ) then
			CT_RADurability_Add(name, zone, fileName);
		end
	end
end,

local CT_RA_VisibleReportActions = {
    RADUR = CT_RA_Action_RADUR,
    RAREG = CT_RA_Action_RAREG,
    RAITEM = CT_RA_Action_RAITEM,
    RAVERSION = CT_RA_Action_RAVERSION,
    RARST = CT_RA_Action_RARST,
    RAZONE = CT_RA_Action_RAZONE,
}
function CT_RA_RefreshReport(reportType, argument)
    local action = CT_RA_VisibleReportActions[reportType]
    if action then action(argument) end
end
