
BIGFACE_VERSION = "1.12.0023";

function BigFaceChangelog_ah()
	BIGFACE_CHANGELOG1 = "<HTML><BODY>";
end

function BigFaceChangelog_at(title)
	BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<BR/><H1>" .. title .. "</H1>";
end

function BigFaceChangelog_ar(title, details)
	BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>|cff00e0e0" .. title .. "|r：" .. details .. "</P>";
end

function BigFaceChangelog_af()
	BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "</BODY></HTML>";
end

BigFaceChangelog_ah();

BigFaceChangelog_at("2026.12.25.07");
BigFaceChangelog_ar("更新日志", "恢复像素级滚动及滚轮操作。");
BigFaceChangelog_ar("装备统计", "差值和缺失属性红框仅显示在自身面板。");
BigFaceChangelog_ar("组队聊天泡泡", "挂靠聊天框增强分类。");

BigFaceChangelog_at("2026.12.25.06");
BigFaceChangelog_ar("装备统计", "按自身数值减目标数值显示差值，缺失或独有属性使用独立边框提示。");
BigFaceChangelog_ar("拾取增强", "小地图按钮直接打开原有通报设置，移除头像右键设置入口。");
BigFaceChangelog_ar("组队聊天泡泡", "移除 BigFoot 依赖，注册大脸选项；无大脸时使用小地图菜单。");

BigFaceChangelog_at("2026.12.25.05");
BigFaceChangelog_ar("装备对比", "装备统计面板显示目标与自身属性差值。");
BigFaceChangelog_ar("快捷键增强", "右键菜单显示现有快捷键提示。");

BigFaceChangelog_at("2026.12.25.04");
BigFaceChangelog_ar("NPC对话框居中", "修复拍卖行等窗口未启用可移动属性导致的拖动报错。");

BigFaceChangelog_ar("装备对比", "加入装备统计面板及菜单开关，删除命令行入口。");

BigFaceChangelog_at("2026.12.25.03");
BigFaceChangelog_ar("NPC对话框居中", "邮箱窗口加入现有居中功能，支持延迟加载；声望、技能、荣誉及发送邮件子框体保留父窗口布局。");

BigFaceChangelog_at("2026.12.25.02");
BigFaceChangelog_ar("NPC对话框居中", "人物装备窗口和拍卖行窗口加入现有居中功能，拍卖行支持延迟加载。");

BigFaceChangelog_at("2026.12.25.01");
BigFaceChangelog_ar("NPC对话框居中", "职业训练师窗口加入现有居中功能，支持延迟加载。");

BigFaceChangelog_at("2026.12.24.38");
BigFaceChangelog_ar("团队工具布局", "团队工具按钮根据文字宽度自动调整，每行尽量排列两个或三个；团队工具和信息条均按驱、伤、仇排列。");

BigFaceChangelog_at("2026.12.24.37");
BigFaceChangelog_ar("信息条提示", "自动交接任务和任务通告的当前状态提示统一使用半角冒号。");

BigFaceChangelog_at("2026.12.24.36");
BigFaceChangelog_ar("信息条任务挂载", "新增副本重置、自动交接任务三态、任务通告开关；修复背包入口和地图打开时坐标刷新。");

BigFaceChangelog_at("2026.12.24.35");
BigFaceChangelog_ar("信息条快捷入口", "耐久、好友、地图坐标、背包支持点击打开关闭对应界面，悬停高亮。");

BigFaceChangelog_at("2026.12.24.34");
BigFaceChangelog_ar("信息条背景", "背景改为55%不透明度，左右各40像素渐变至完全透明，保持原有布局与挂载机制。");

BigFaceChangelog_at("2026.12.24.33");
BigFaceChangelog_ar("大脸信息条", "新增内置信息条，地图与坐标居中，左右固定间距自动布局，支持模块双向挂载。");

BigFaceChangelog_at("2026.12.24.32");
BigFaceChangelog_ar("染色相关", "修复银行染色遍历布局参数报错；萨满祭司职业颜色调整为深蓝色。");

BigFaceChangelog_at("2026.12.24.31");
BigFaceChangelog_ar("职业染色", "扩展好友、公会及团队列表，统一职业颜色与地区颜色，离线保持灰色。");

BigFaceChangelog_at("2026.12.24.30");
BigFaceChangelog_ar("职业染色", "查询列表名字和职业按职业染色，同地区绿色、其他地区白色，独立开关。");

BigFaceChangelog_at("2026.12.24.29");
BigFaceChangelog_ar("染色相关", "独立注册染色分类；装备品质染色排除灰白品质，采用四层原生发光贴图向内递减透明度。");

BigFaceChangelog_at("2026.12.24.28");
BigFaceChangelog_ar("装备品质染色", "采用 Fizzle 原生发光贴图并加粗，扩展交易、查看装备、拍卖、商人、邮件、战利品和任务物品染色。");

BigFaceChangelog_at("2026.12.24.27");
BigFaceChangelog_ar("装备品质染色", "渐变贴图改用 ADD 混合模式，修复物品图标被黑色区域遮挡。");

BigFaceChangelog_at("2026.12.24.26");
BigFaceChangelog_ar("装备品质染色", "复用客户端低血量渐变贴图，品质颜色圆角内扩散，静态显示。");

BigFaceChangelog_at("2026.12.24.25");
BigFaceChangelog_ar("装备品质染色", "新增人物装备、背包及银行品质边框，独立开关，3像素边框。");

BigFaceChangelog_at("2026.12.24.24");
BigFaceChangelog_ar("任务相关", "滑条档位文字简化为关闭、单个任务、全部任务。");

BigFaceChangelog_at("2026.12.24.23");
BigFaceChangelog_ar("任务相关", "修正滑条档位文字及通告勾选项布局。");

BigFaceChangelog_at("2026.12.24.22");
BigFaceChangelog_ar("任务相关", "合入自动交接任务及任务进度通告，独立注册三档滑条和勾选项。");

BigFaceChangelog_at("2026.12.24.21");
BigFaceChangelog_ar("便捷拾取", "背包入口使用现有齿轮图标，尺寸30×30，偏移0,-4。");

BigFaceChangelog_at("2026.12.24.20");
BigFaceChangelog_ar("便捷拾取", "原始 LUA 与 XML 界面合并，保留原有 ROLL 规则及设置。");

BigFaceChangelog_at("2026.12.24.19");
BigFaceChangelog_ar("便捷穿戴", "统一开关控制穿戴、卸装箭头及一键卸装，关闭时立即停止卸装队列。");

BigFaceChangelog_at("2026.12.24.18");
BigFaceChangelog_ar("便捷卸装", "卸下装备悬停提示宽度按文字自适应。");

BigFaceChangelog_at("2026.12.24.17");
BigFaceChangelog_ar("便捷卸装", "箭头放大，一键卸装左移，按快捷出售节奏逐件卸装并确认背包更新。");

BigFaceChangelog_at("2026.12.24.16");
BigFaceChangelog_ar("便捷卸装", "装备栏右下角增加卸装按钮，人物面板增加一键卸装。");

BigFaceChangelog_at("2026.12.24.15");
BigFaceChangelog_ar("便捷穿戴", "戒指与饰品优先空槽，双槽已装备时选择替换位置。");

BigFaceChangelog_at("2026.12.24.14");
BigFaceChangelog_ar("自动摧毁", "追加操作提示后刷新原始 Tooltip 高度，修复文字越界。");

BigFaceChangelog_at("2026.12.24.13");
BigFaceChangelog_ar("自动摧毁", "原始背包物品提示框增加 SHIFT+右键与 ALT+左键操作提示。");

BigFaceChangelog_at("2026.12.24.12");
BigFaceChangelog_ar("自动摧毁", "恢复上传原始 LUA，独立注册设置项目，原 XML 等效转换为 LUA；其余四项恢复原始代码。");

BigFaceChangelog_at("2026.12.24.11");
BigFaceChangelog_ar("大脸增强", "新增物品绑定与销毁免弹窗、自动摧毁、自动接受复活与灵魂医者免弹窗、自动接受术士召唤、自动下马。");

BigFaceChangelog_at("2026.12.24.10");
BigFaceChangelog_ar("鼠标提示", "美化功能迁移至 zTip，大脸功能增强移除对应实现。");

BigFaceChangelog_at("2026.12.24.09");
BigFaceChangelog_ar("鼠标提示", "合并鼠标信息提示框美化，挂靠鼠标提示设置。");

BigFaceChangelog_at("2026.12.24.08");
BigFaceChangelog_ar("功能增强", "新增放弃任务免弹窗、附魔免弹窗与分解自动入包、界面设置优化、快捷键增强、社交增强、施法条倒计时。");

BigFaceChangelog_at("2026.12.24.07");
BigFaceChangelog_ar("功能增强", "BUFF判断界面改用 LUA 创建，删除独立 XML，增加首行功能行号索引。");

BigFaceChangelog_at("2026.12.24.06");
BigFaceChangelog_ar("功能增强", "四项新增功能统一迁移至 FeatureEnhancement.lua，保留原有功能及设置。");

BigFaceChangelog_at("2026.12.24.05");
BigFaceChangelog_ar("NPC对话框居中", "新增内置功能，保留原版九个框体居中与拖动，默认开启。");

BigFaceChangelog_at("2026.12.22");
BigFaceChangelog_ar("大脸插件", "保留原生设置界面、信息强化、背包管理及插件注册接口，精简无关模块。");

BigFaceChangelog_ar("界面品牌", "统一为大脸 BigFace，替换小地图头像及主界面标识。");
BigFaceChangelog_ar("重置重载", "聊天框右上角增加原版重置按钮，登录时自动创建重载界面和副本重置宏。");
BigFaceChangelog_ar("重置重载", "合并为内置功能，小地图左键松开时打开设置界面。");
BigFaceChangelog_ar("欢迎说明", "更新 GitHub、下载站和作者联系方式。 ");
BigFaceChangelog_ar("设置界面", "支持鼠标左键拖动主界面。");
BigFaceChangelog_ar("设置界面", "恢复原生静态说明控件。");
BigFaceChangelog_af();

function BigFaceChangelog_Register()
	local font1 = {};
	font1.inherits = MasterFont;
	font1.path = "Fonts\\FZXHLJW.TTF";
	font1.height = 15;
	font1.color = {r = 0.8828125, g = 0.84765625, b = 0.6875};

	local font2 = {};
	font2.inherits = MasterFont;
	font2.path = "Fonts\\FZXHLJW.TTF";
	font2.height = 18;
	font2.color = {r = 1.0, g = 0.82, b = 0.09765625};

	local font3 = {};
	font3.inherits = MasterFont;
	font3.path = "Fonts\\FZXHLJW.TTF";
	font3.height = 18;
	font3.color = {r = 0.0, g = 1.0, b = 0.0};

	local font4 = {};
	font4.inherits = MasterFont;
	font4.path = "Fonts\\FZLBJW.TTF";
	font4.height = 15;
	font4.color = {r = 1.0, g = 0.82, b = 0.09765625};

	local callbacks = {};
	callbacks.OnLinkClick = function(linkType, linkContent)
	end

	BigFaceReader_RegisterBook("更新日志", "BIGFACE_CHANGELOG", true, font1, font2, font3, font4, callbacks);
end

BigFaceChangelog_Register();
