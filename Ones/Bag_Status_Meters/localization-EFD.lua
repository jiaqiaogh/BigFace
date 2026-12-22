--French (frFR)Translation: kiki
--German (deDE) Translation: SirPennt
--由于文字冲突，去除了法文和德文的翻译

BSM_VERSION         = "v1.3.6中文修正版";

if ( GetLocale() == "zhCN" ) then
	BF_ENABLE_BSM = "开启背包状态仪表";
	BSM_MOVING_HELP_TEXT = "左键打开背包\n右键打开离线银行\nALT+左键移动位置"
	BSM_OPEN_OPTION_HELP_TEXT = "打开设置"

	BINDING_HEADER_BSM = "背包状态仪表";
	BINDING_NAME_BSM_OPTIONS = "背包状态选项";

	BSM_MSG             = "|cffffff00背包状态选项|r: ";

	BSM_AMMO	    = { "箭袋", "弹药" };
	BSM_FREEBAGSLOTS    = "背包空间:";
	BSM_BAG             = "包裹 ";
	BSM_BACKPACK        = "背包";
	BSM_FULL            = "已经满了！";

	BSM_OPTIONS         = "背包状态选项";
	BSM_OPTIONS_INDIVID = "背包状态仪表";
	BSM_OPTIONS_OVERALL = "背包状态仪表";
	BSM_OPTIONS_GLOBAL  = "全局设置";
	BSM_OPTIONS_DEFAULT = "恢复缺省";
	BSM_OPTIONS_CLOSE   = "关闭";

	BSM_TEXT_HIDE       = "隐藏背包状态仪表";
	BSM_TEXT_SHOW       = "显示背包状态仪表";
	BSM_TEXT_BACK       = "显示背景状态条";
	BSM_TEXT_INDIVIDUAL = "开启单独的背包状态显示";
	BSM_TEXT_OVERLAY    = "在背包上显示状态";
	BSM_TEXT_BAR        = "在背包状态上显示背景条";
	BSM_TEXT_LABELSTAT  = "只用文字显示背包状态";
	BSM_TEXT_DROPDOWN   = "使用下拉方式显示背包状态";
	BSM_TEXT_BINDINGS   = "显示背包的按键绑定状态";
	BSM_TEXT_OVERALL    = "开起背包状态仪表";
	BSM_TEXT_OVERALLLOCK= "锁定背包状态仪表的位置";
	BSM_TEXT_OVERALLPOS = "设置仪表位置(横坐标 纵坐标)：";
	BSM_TEXT_SET        = "设置";
	BSM_TEXT_LABELS     = "显示文字标题";
	BSM_TEXT_COLOR      = "颜色表示";
	BSM_TEXT_TOTALS     = "显示总的背包槽数";
	BSM_TEXT_SLOTS      = "显示剩余背包槽数而不是已使用背包槽数";
	BSM_TEXT_TITLE      = "在仪表上显示标题文字";
	BSM_TEXT_NOTIFY     = "当背包满了发出警告";
	BSM_TEXT_OPTBUTTON  = "显示选项按钮";
elseif (GetLocale() == "zhTW") then
	BF_ENABLE_BSM = "開啓背包狀態儀表";
	BSM_MOVING_HELP_TEXT = "按住鼠標左鍵可拖動\n單擊右鍵打開選項設置菜單"
	BSM_OPEN_OPTION_HELP_TEXT = "單擊鼠標左鍵打開選項設置菜單"

	BINDING_HEADER_BSM = "背包狀態儀表";
	BINDING_NAME_BSM_OPTIONS = "背包狀態選項";

	BSM_MSG             = "|cffffff00背包狀態選項|r: ";

	BSM_AMMO	    = { "箭袋", "彈藥" };
	BSM_FREEBAGSLOTS    = "背包空間:";
	BSM_BAG             = "包裹 ";
	BSM_BACKPACK        = "背包";
	BSM_FULL            = "已經滿了！";

	BSM_OPTIONS         = "背包狀態選項";
	BSM_OPTIONS_INDIVID = "背包狀態儀表";
	BSM_OPTIONS_OVERALL = "背包狀態儀表";
	BSM_OPTIONS_GLOBAL  = "全局設置";
	BSM_OPTIONS_DEFAULT = "恢複缺省";
	BSM_OPTIONS_CLOSE   = "關閉";

	BSM_TEXT_HIDE       = "隱藏背包狀態儀表";
	BSM_TEXT_SHOW       = "顯示背包狀態儀表";
	BSM_TEXT_BACK       = "顯示背景狀態條";
	BSM_TEXT_INDIVIDUAL = "開啓單獨的背包狀態顯示";
	BSM_TEXT_OVERLAY    = "在背包上顯示狀態";
	BSM_TEXT_BAR        = "在背包狀態上顯示背景條";
	BSM_TEXT_LABELSTAT  = "只用文字顯示背包狀態";
	BSM_TEXT_DROPDOWN   = "使用下拉方式顯示背包狀態";
	BSM_TEXT_BINDINGS   = "顯示背包的按鍵綁定狀態";
	BSM_TEXT_OVERALL    = "開起背包狀態儀表";
	BSM_TEXT_OVERALLLOCK= "鎖定背包狀態儀表的位置";
	BSM_TEXT_OVERALLPOS = "設置儀表位置(橫坐標 縱坐標)：";
	BSM_TEXT_SET        = "設置";
	BSM_TEXT_LABELS     = "顯示文字標題";
	BSM_TEXT_COLOR      = "顔色表示";
	BSM_TEXT_TOTALS     = "顯示總的背包槽數";
	BSM_TEXT_SLOTS      = "顯示剩余背包槽數而不是已使用背包槽數";
	BSM_TEXT_TITLE      = "在儀表上顯示標題文字";
	BSM_TEXT_NOTIFY     = "當背包滿了發出警告";
	BSM_TEXT_OPTBUTTON  = "顯示選項按鈕";
else
	BF_ENABLE_BSM = "Enable Bag Status Meters";
	BSM_MOVING_HELP_TEXT = "Hold mouse left button to move\nRight click to open option menu"
	BSM_OPEN_OPTION_HELP_TEXT = "Click to open option menu"

	BINDING_HEADER_BSM = "Bag Status Meters";
	BINDING_NAME_BSM_OPTIONS = "BSM Options Pane";

	BSM_MSG             = "|cffffff00Bag Status Meters|r: ";

	BSM_AMMO			= { "Quiver", "Ammo", "Bandolier" };
	BSM_FREEBAGSLOTS	= "Free Bag Slots:";
	BSM_BAG             = "Bag ";
	BSM_BACKPACK        = "Backpack";
	BSM_FULL            = " is now full!";

	BSM_OPTIONS         = "BSM Options";
	BSM_OPTIONS_INDIVID = "Individual Meters";
	BSM_OPTIONS_OVERALL = "Overall Meter";
	BSM_OPTIONS_GLOBAL  = "Global";
	BSM_OPTIONS_DEFAULT = "Default";
	BSM_OPTIONS_CLOSE   = "Close";

	BSM_TEXT_HIDE       = "Hide the overall slot meter";
	BSM_TEXT_SHOW       = "Show the overall slot meter";
	BSM_TEXT_BACK       = "Show background and meter";
	BSM_TEXT_INDIVIDUAL = "Enable individual bag status";
	BSM_TEXT_OVERLAY    = "Enable bag overlay meters";
	BSM_TEXT_BAR        = "Use a bar to display bag status";
	BSM_TEXT_LABELSTAT  = "Use only text to display bag status";
	BSM_TEXT_DROPDOWN   = "Use a dropdown from the overall slot meter to display bag status";
	BSM_TEXT_BINDINGS   = "Show key binding buttons to bags";
	BSM_TEXT_OVERALL    = "Enable the overall meter";
	BSM_TEXT_OVERALLLOCK= "Lock the position of the overall meter";
	BSM_TEXT_OVERALLPOS = "Set the position of the overall meter (x y):";
	BSM_TEXT_SET        = "Set";
	BSM_TEXT_LABELS     = "Show labels";
	BSM_TEXT_COLOR      = "Use color";
	BSM_TEXT_TOTALS     = "Display total bag slots";
	BSM_TEXT_SLOTS      = "Use free slots as opposed to used slots for display";
	BSM_TEXT_TITLE      = "Display the title on the overall meter";
	BSM_TEXT_NOTIFY     = "Enable notifications when bags are full";
	BSM_TEXT_OPTBUTTON  = "Enable the options button";
end
