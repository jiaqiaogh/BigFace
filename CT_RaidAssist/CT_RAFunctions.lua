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