SCCN_LOCAL_CLASS = {};
SCCN_HELP = {};
SCCN_CMDSTATUS = {};
SCCN_STRIPCHAN = {};
SCCN_CUSTOM_INV = {};
SCCN_LOCAL_ZONE = {};
SCCN_TRANSLATE  = {};
SCCN_ILINK  = {};
-- key binding header



-- General info, could be overwritten by translation:
SCCN_WELCOME = "|cff68ccefAddon:|cffCDCDCD ChatMOD by SkyHawk\n";
SCCN_WELCOME = SCCN_WELCOME.."|cff68ccefVersion:|cffCDCDCD ".."\n\n";	
SCCN_WELCOME = SCCN_WELCOME.."\n请通过小地图按钮打开设置菜单。";
SCCN_WELCOME = SCCN_WELCOME.."|cff68ccefAuthor:|cffCDCDCD Marco `sOLARiZ`Goetze\n";
SCCN_WELCOME = SCCN_WELCOME.."|cff68ccefAuthor's Webpage:|cffCDCDCD www.SOLARIZ.de\n";
SCCN_WELCOME = SCCN_WELCOME.."|cff68ccefAuthor's Realm:|cffCDCDCD EU-Aegwynn\n";
SCCN_WELCOME = SCCN_WELCOME.."|cff68ccefAuthor's Charname:|cffCDCDCD SkyHawk\n";
SCCN_WELCOME = SCCN_WELCOME.."|cff68ccefAuthor's Class:|cffCDCDCD Druid\n";
SCCN_WELCOME = SCCN_WELCOME.."|cff68ccefAuthor's Guild:|cffCDCDCD United, Alliance\n";
SCCN_LASTCHANGED = "|cff68ccefabout:\n";
-- NEW
SCCN_LASTCHANGED = SCCN_LASTCHANGED.."|cff10ff10";
SCCN_LASTCHANGED = SCCN_LASTCHANGED.."";

if ( GetLocale() == "zhCN" ) then
	SCCN_INIT_CHANNEL_LOCAL			= "General";
	SCCN_GUI_HIGHLIGHT1				= "输入您需要高亮显示的信息";
	SCCN_LOCAL_CLASS["WARLOCK"] 	= "术士";
	SCCN_LOCAL_CLASS["HUNTER"] 	= "猎人";
	SCCN_LOCAL_CLASS["PRIEST"] 	= "牧师";
	SCCN_LOCAL_CLASS["PALADIN"] 	= "圣骑士";
	SCCN_LOCAL_CLASS["MAGE"] 	= "法师";
	SCCN_LOCAL_CLASS["ROGUE"] 	= "盗贼";
	SCCN_LOCAL_CLASS["DRUID"] 	= "德鲁伊";
	SCCN_LOCAL_CLASS["SHAMAN"] 	= "萨满祭司";
	SCCN_LOCAL_CLASS["WARRIOR"] 	= "战士";
	SCCN_LOCAL_ZONE["alterac"]	= "奥特兰克山谷";
	SCCN_LOCAL_ZONE["warsong"]	= "战歌峡谷";
	SCCN_LOCAL_ZONE["arathi"]	= "阿拉希盆地";
	SCCN_CONFAB			= "|cffff0000你有安装Confab。为了兼容性，SCCN的输入框相关功能取消！";
	SCCN_CMDSTATUS[1]		= "隐藏频道名称:";
	SCCN_CMDSTATUS[2]		= "按职业颜色显示玩家姓名:";
	SCCN_CMDSTATUS[3]		= "使用鼠标滚轮上下翻页:";
	SCCN_CMDSTATUS[4]		= "对话输入框顶置:";
	SCCN_CMDSTATUS[5]		= "加入消息时间:";
	SCCN_CMDSTATUS[6]		= "小地图上的队伍成员以职业颜色标记:";
	SCCN_CMDSTATUS[7]		= "URL可点选复制:";
	SCCN_CMDSTATUS[8]		= "明显标示自己的名字:";
	SCCN_CMDSTATUS[9]		= "对话框中的邀请信息可以被点选:";
	SCCN_CMDSTATUS[10]		= "对话编辑不需按住<ALT>:";
	SCCN_CMDSTATUS[11]		= "自定密语消息:";
	SCCN_CMDSTATUS[12]		= "额外显示包含自己名字的消息:";
	SCCN_CMDSTATUS[13]		= "显示玩家等级:";
	SCCN_CMDSTATUS[14] 		= "战场自动打开小地图:";
	SCCN_CMDSTATUS[15] 		= "自定义高亮:";
	SCCN_CMDSTATUS[16] 		= "简略频道名:";
	SCCN_CMDSTATUS[19]				= "In Chat Highlight:";	
	SCCN_CMDSTATUS[20]				= "Remeber last Chatroom (sticky):";	
	SCCN_CMDSTATUS[21]				= "Don't Fade chattext automaticaly:";
	-- cursom invite word in the local language
	SCCN_CUSTOM_INV[0]		= "邀请";
	SCCN_CUSTOM_INV[1] 		= "组";
	SCCN_CUSTOM_INV[2] 		= "组我";
	SCCN_CUSTOM_INV[3] 		= "组下";
	SCCN_CUSTOM_INV[4] 		= "组一下";
	-- Whispers customized
	SCCN_CUSTOM_CHT_FROM		= "%s说：";
	SCCN_CUSTOM_CHT_TO		= "密%s：";	
	-- hide this channels aditional, feel free to add your own
	SCCN_STRIPCHAN[1]		= "工会";
	SCCN_STRIPCHAN[2]		= "团队";
	SCCN_STRIPCHAN[3]		= "小队";		
	SCCN_STRIPCHAN[4]		= "世界防务";
	SCCN_STRIPCHAN[5]		= "官员";
-- ItemLink Channels
    SCCN_ILINK[1]                   = "General -"
    SCCN_ILINK[2]                   = "Trade -"
    SCCN_ILINK[3]                   = "LookingForGroup -"
    SCCN_ILINK[4]                   = "LocalDefense -"
    SCCN_ILINK[5]                   = "WorldDefense"	
	-- some general channel name translation for the GUI
	SCCN_TRANSLATE[1]				= "工会";
	SCCN_TRANSLATE[2]				= "官员";
	SCCN_TRANSLATE[3]				= "小队";
	SCCN_TRANSLATE[4]				= "团队";
	SCCN_TRANSLATE[5]				= "密语";	
	SCCN_Highlighter				= "文字高亮";
	SCCN_Config						= "ChatMOD 设置";
	SCCN_Changelog					= "插件命令";	
	-- General info, could be overwritten by translation:
SCCN_WELCOME = "|cff68ccefAddon:|cffCDCDCD ChatMOD\n";
SCCN_WELCOME = SCCN_WELCOME.."|cff68ccef版本:|cffCDCDCD 1.05b\n";	
SCCN_WELCOME = SCCN_WELCOME.."\n请通过小地图按钮打开设置菜单。";

-- NEW
SCCN_LASTCHANGED = "|cff68ccef接上页\n";
SCCN_LASTCHANGED = SCCN_LASTCHANGED.."\n请通过小地图按钮打开设置菜单。";

Error_Filter = "|CFFF3181C红字提示信息|r过滤设置"
ERRORREDIRECT_COMBOTEXT = { "不启用屏蔽", "屏蔽部分 (预设)", "在综合记录显示", "在战斗记录显示" };
--==============
--=   ENGLISH  =
--==============
else
	SCCN_INIT_CHANNEL_LOCAL			= "General";
	SCCN_GUI_HIGHLIGHT1				= "In this Dialogue you can enter Words which ChatMOD should Highlight. Each Line is one Word.";
	SCCN_LOCAL_CLASS["WARLOCK"] 	= "Warlock";
	SCCN_LOCAL_CLASS["HUNTER"] 		= "Hunter";
	SCCN_LOCAL_CLASS["PRIEST"] 		= "Priest";
	SCCN_LOCAL_CLASS["PALADIN"] 	= "Paladin";
	SCCN_LOCAL_CLASS["MAGE"] 		= "Mage";
	SCCN_LOCAL_CLASS["ROGUE"] 		= "Rogue";
	SCCN_LOCAL_CLASS["DRUID"] 		= "Druid";
	SCCN_LOCAL_CLASS["SHAMAN"] 		= "Shaman";
	SCCN_LOCAL_CLASS["WARRIOR"] 	= "Warrior";
	-- Zones
	SCCN_LOCAL_ZONE["alterac"]	= "Alterac Valley";
	SCCN_LOCAL_ZONE["warsong"]	= "Warsong Gulch";
	SCCN_LOCAL_ZONE["arathi"]	= "Arathi Basin";
	SCCN_CONFAB						= "|cffff0000The Confab Addon was found. SCCN Editbox functions are disabled due to compatibility!";
	SCCN_CMDSTATUS[1]				= "Supress Channelname:";
	SCCN_CMDSTATUS[2]				= "Chat nicknames in classcolor:";
	SCCN_CMDSTATUS[3]				= "Scroll Chat with Mousewheel:";
	SCCN_CMDSTATUS[4]				= "Chat Editbox onTop:";
	SCCN_CMDSTATUS[5]				= "Chat Timestamp:";
	SCCN_CMDSTATUS[6]				= "Class colored Map pins:";
	SCCN_CMDSTATUS[7]				= "Clickable Hyperlinks:";
	SCCN_CMDSTATUS[8]				= "Self Highlight:";
	SCCN_CMDSTATUS[9]				= "Click Invite:";
	SCCN_CMDSTATUS[10]  			= "Use Editbox Keys without <ALT>:";
	SCCN_CMDSTATUS[11] 				= "Custom chat strings:";
	SCCN_CMDSTATUS[12]				= "Self Highlight On Screen:";
	SCCN_CMDSTATUS[13]				= "Hide Chat Buttons:";
	SCCN_CMDSTATUS[14] 				= "BG Minimap Autopopup:";
	SCCN_CMDSTATUS[15] 				= "Custom Highlight:";
	SCCN_CMDSTATUS[16] 				= "Short Channelname:";
	SCCN_CMDSTATUS[19]				= "In Chat Highlight:";	
	SCCN_CMDSTATUS[20]				= "Remeber last Chatroom (sticky):";
	SCCN_CMDSTATUS[21]				= "Don't Fade chattext automaticaly:";	
	-- cursom invite word in the local language
	SCCN_CUSTOM_INV[0] 				= "1nv1t3"; --   :D
	SCCN_CUSTOM_INV[1] 				= "einladen"; --   :D
	-- Whispers customized
	SCCN_CUSTOM_CHT_FROM			= "From %s:";
	SCCN_CUSTOM_CHT_TO				= "To %s:";
	-- hide this channels aditional, feel free to add your own
	SCCN_STRIPCHAN[1]				= "Guild";
	SCCN_STRIPCHAN[2]				= "Raid";
	SCCN_STRIPCHAN[3]				= "Party";
	SCCN_STRIPCHAN[4]				= "LocalDefense";
	SCCN_STRIPCHAN[5]				= "WorldDefense";
	SCCN_STRIPCHAN[6]				= "LookingForGroup";	
	SCCN_STRIPCHAN[7]				= "Trade";
	SCCN_STRIPCHAN[8]				= "General";
	-- ItemLink Channels
    SCCN_ILINK[1]                   = "General -"
    SCCN_ILINK[2]                   = "Trade -"
    SCCN_ILINK[3]                   = "LookingForGroup -"
    SCCN_ILINK[4]                   = "LocalDefense -"
    SCCN_ILINK[5]                   = "WorldDefense"
	-- some general channel name translation for the GUI
	SCCN_TRANSLATE[1]				= "Guild";
	SCCN_TRANSLATE[2]				= "Officer";
	SCCN_TRANSLATE[3]				= "Group";
	SCCN_TRANSLATE[4]				= "Raid";
	SCCN_TRANSLATE[5]				= "Whisper";
	SCCN_Highlighter				= "ChatMOD Highlight";
	SCCN_Config						= "ChatMOD Config";
	SCCN_Changelog					= "ChatMOD Changelog";
	
	--new
	Error_Filter = "Filte"
	ERRORREDIRECT_COMBOTEXT = { "Disable", "Enable, no redirect", "Enable, redirect to general log", "Enable, redirect to combat log" };
end
