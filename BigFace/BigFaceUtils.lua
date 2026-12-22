
--[[ 
		BigFaceUtils.lua
		
		版本：1.12
		更新时间：2006年1月14日
		更新作者：Andy Xiao
]]--

if (GetLocale() == "zhCN") then
	BIGFACE_BAG_PATTERN_MATCH = "(%d+)格(.+)";
	BIGFACE_SWITCH_MESSAGE_ON = "|cff00ff00开启调试开关<|cffffff00%s|r>。|r";
	BIGFACE_SWITCH_MESSAGE_OFF = "|cffff0000关闭调试开关<|cffffff00%s|r>。|r";
elseif (GetLocale() == "zhTW") then
	BIGFACE_BAG_PATTERN_MATCH = "(%d+)格(.+)";
	BIGFACE_SWITCH_MESSAGE_ON = "|cff00ff00開啓調試開關<|cffffff00%s|r>。|r";
	BIGFACE_SWITCH_MESSAGE_OFF = "|cffff0000關閉調試開關<|cffffff00%s|r>。|r";
else
	BIGFACE_BAG_PATTERN_MATCH = "(%d+) Slot (.+)";
	BIGFACE_SWITCH_MESSAGE_ON = "|cff00ff00Debug Switch <|cffffff00%s|r> is on.|r";
	BIGFACE_SWITCH_MESSAGE_OFF = "|cffff0000Debug Switch <|cffffff00%s|r> is off.|r";
end

BigFace_Debug_Filters = {};

-- 获得本地字符串
function bfGetLocalVariable(arg)
	return arg; 
end

-- 取得某项参数
function bfGetConfigVar(key)
	local config = getglobal("BigFace_Config");
	if ( config == nil ) then
		return nil;
	end

	if ( key ) then
		return config[key];
	else
		return nil;
	end
end

-- 设置某项参数
function bfSetConfigVar(key, value)
	local config = getglobal("BigFaceConfig");
	if ( key ) then
		config[key] = value;
	end
end

-- 获得本地的某变量值
function bfGetLocalText(arg)
	local key = bfGetLocalVariable(arg);

	return key;
end

------------------------------------------------------
-- 获得指定的行囊的信息
-- 返回：arg1 行囊大小
--       arg2 行囊类型
------------------------------------------------------
function BigFace_GetBagInfo(bag)
	BigFace_Tooltip_Init();
	BigFaceTooltip:SetInventoryItem("player", bag);

	local text1 = BigFaceTooltipTextLeft1:GetText();
	local text2 = BigFaceTooltipTextLeft2:GetText();
	local text3 = BigFaceTooltipTextLeft3:GetText();
	local text4 = BigFaceTooltipTextLeft4:GetText();

	BigFaceTooltip:Hide();

	local st, ed, slots, type;
	local pattern_string;

	if (text2) then
		st, ed, slots, type = string.find(text2, BIGFACE_BAG_PATTERN_MATCH);
		if (st and ed) then
			return slots, type;
		end
	end

	if (text3) then
		st, ed, slots, type = string.find(text3, BIGFACE_BAG_PATTERN_MATCH);
		if (st and ed) then
			return slots, type;
		end
	end

	if (text4) then
		st, ed, slots, type = string.find(text4, BIGFACE_BAG_PATTERN_MATCH);
		if (st and ed) then
			return slots, type;
		end
	end
end

------------------------------------------------------
-- 判断指定的变量是否是一个标量
------------------------------------------------------
function BigFace_IsScalar(arg)
	if (type(arg) == "table" or type(arg) == "function" or type(arg) == "userdata") then
		return nil;
	else
		return true;
	end
end

------------------------------------------------------
-- 获得变量的固定值
-- 如果变量为空，输出(nil)。
-- 如果变量为函数或者表，输出(function)或者(table)
------------------------------------------------------
function BigFace_GetScalarValue(arg)
	if (not arg) then
		arg = "(nil)";
	elseif (not BigFace_IsScalar(arg)) then
		arg = "("..type(arg)..")";
	end

	return arg;
end

------------------------------------------------------
-- 获得变量的可打印形式文字
------------------------------------------------------
function BigFace_GetPrintableValue(arg)
	if (type(arg) == "table") then
		local string = "{ ";
		local seperator = "";
		local key, value;

		for key, value in arg do
			if (type(value) == "table") then
				string = string .. seperator .. key .. " => " .. BigFace_GetPrintableValue(value);
			else
				string = string .. seperator .. key .. " => " .. BigFace_GetPrintableValue(value);
			end
			seperator = ", ";
		end
		string = string .. " }";

		return string;
	else
		return BigFace_GetScalarValue(arg);
	end
end

------------------------------------------------------
-- 打印标量文字到指定地方
-- 参数： arg <输入> 变量
--        callback <输入> 文字输出的callback函数
------------------------------------------------------
function BigFace_Print(message, header, callback)
	local actual_message;

	if (header) then
		actual_message = header .. " " .. BigFace_GetPrintableValue(message);
	else
		actual_message = BigFace_GetPrintableValue(message);
	end

	if (callback and type(callback) == "function") then
		callback(actual_message);
	else
		DEFAULT_CHAT_FRAME:AddMessage(actual_message);
	end
end

------------------------------------------------------
-- 打印调试信息
-- 参数： message <输入> 变量
--        switch <输入> 过滤信息
-- 说明：switch是用来仅仅打开一个开关用的，比如你只想
-- 打开快速拾取的开关，就可以使用
-- BigFace_DebugPrint("xxx", "autoloot");
------------------------------------------------------
function BigFace_DebugPrint(message, switch)
	if (BigFace_Debug_Filters[switch] or BigFace_Debug_Filters["all"]) then
		BigFace_Print(message, switch);
	end
end

------------------------------------------------------
-- 开启/关闭调试开关
------------------------------------------------------
function BigFace_ToggleSwitch(switch)
	if (BigFace_Debug_Filters[switch]) then
		BigFace_Debug_Filters[switch] = nil;
		BigFace_Print(BIGFACE_SWITCH_MESSAGE_OFF);
	else
		BigFace_Debug_Filters[switch] = 1;
		BigFace_Print(BIGFACE_SWITCH_MESSAGE_ON);
	end
end

SLASH_DBGSWITCH1 = "/dbgswitch";
SlashCmdList["SLASH_DBGSWITCH"] = function(switch)
	BigFace_ToggleSwitch(switch);
end

