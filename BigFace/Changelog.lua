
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
BigFaceChangelog_at("2027.01.01.03 更新内容");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:任务追踪上限由5个提升至20个。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:所有新接取的任务自动加入追踪列表。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:任务追踪列表支持CTRL+左键放弃任务，并增加操作提示。</P>";
BigFaceChangelog_at("2027.01.01.02 更新内容");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:优化职业染色，统一头像、聊天及鼠标提示的职业颜色标准。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:修复游戏公告中角色名称显示异常的问题。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:修复装备升级提示，完善任务奖励及战袍的升级箭头显示。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>4:恢复自动接取和交付全部任务的原版机制。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>5:任务日志新增清空任务按钮，支持一键放弃全部任务。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>6:NPC任务列表新增绿色背景，标识已完成且可交付的任务。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>7:目标头像新增距离过远红色警报效果。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>8:修复目标头像法术伤害飘字缺失的问题。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>9:目标头像支持最多8条战斗飘字同时显示，保留原生颜色及暴击动画。</P>";
BigFaceChangelog_at("2027.01.01.01");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:目标头像新增方向错误警报，支持震动及红色呼吸效果。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:优化目标头像警报染色，取消矩形红色背景。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:更新地图大师坐标数据（莫高雷-纳拉其营地、刺刃峡谷；雷霆崖；丹莫罗-卡拉诺斯）。</P>";
BigFaceChangelog_at("2026.12.30.01");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:聊天框增强取消玩家所在地名显示及后台WHO查询。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:恢复玩家等级缓存机制，聊天消息即时显示。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:获取玩家最新等级后自动更新缓存。</P>";
BigFaceChangelog_at("2026.12.29.02 更新如下传送坐标点");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:西部荒野（16个坐标点）</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:暮色森林（14个坐标点）</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:荆棘谷-藏宝海湾</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>4:艾尔文森林-西部荒野</P>";
BigFaceChangelog_at("2026.12.29.01");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:统一地图大师坐标保存及读取机制。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:取消坐标自动修正机制，仅保留自定义坐标粘贴框的8位格式化功能。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:完成全部已有坐标数据的规范检查，798个坐标值均符合8位标准。</P>";
BigFaceChangelog_at("2026.12.28.04 更新如下传送坐标点");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:通灵学院-楼梯B(1)</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:通灵学院-楼梯B(2)</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:通灵学院-火炬</P>";
BigFaceChangelog_at("2026.12.28.03");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:修复自动交接任务重复弹出任务窗口及影响其他NPC交互的问题。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:修复私聊窗口化插件导致查询名单被覆盖的问题。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:优化聊天快捷栏，将R点按钮替换为原生金色骰子图标。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>4:优化错误收集窗口布局，新增完整错误信息复制功能。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>5:优化新学技能提示排列方式，固定左侧起点，后续技能自动向左补位。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>6:分离大脸售卖助手与快捷出售功能，快捷出售按钮始终显示。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>7:统一售卖保护机制，将内置保护物品移入可视化不卖列表，支持精准匹配及关键词匹配。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>8:优化装备对比及穿戴提升标记的读取速度，修复商人界面装备属性对比异常的问题。</P>";
BigFaceChangelog_at("2026.12.28.02");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:统一所有场景的装备对比及穿戴判断机制。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:完善装备不可穿戴识别，修复不可穿戴装备错误显示提升标记的问题。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:修复任务通告因特殊字符可能导致掉线的问题。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>4:修复自动交接任务及状态同步问题，默认开启单个任务模式。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>5:统一所有聊天频道的未满级玩家等级显示格式。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>6:新增WIM历史聊天对象列表，在线玩家白色置顶，离线玩家灰色置底。</P>";
BigFaceChangelog_at("2026.12.28.01");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:修复部分服务器非标准聊天链接导致聊天增强报错的问题。</P>";
BigFaceChangelog_at("2026.12.27.08");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:新增目标专业技能制作施法条。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:新增专业技能施法时间自动校对及本地记忆功能。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:统一聊天消息及输入框的冒号格式。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>4:优化玩家名称与聊天内容之间的间距。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>5:新增TAB键快速循环切换聊天频道功能。</P>";
BigFaceChangelog_at("2026.12.27.06");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:修复观察其他玩家时装备对比标记不显示的问题。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:完善装备不可穿戴判断机制。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:增加衬衣装备评分比较。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>4:售卖助手默认关闭。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>5:所有布料及布卷加入默认不卖列表。</P>";
BigFaceChangelog_at("2026.12.27.05");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:新增头像右键位置切换菜单，支持默认位置、中上、中下。</P>";
BigFaceChangelog_at("2026.12.27.04");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:修复装备对比提示框文字重叠的问题。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:大脸设置界面更新QQ群号。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:装备对比提示框增加屏幕边界限制。</P>";
BigFaceChangelog_at("2026.12.27.03");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:黑石塔副本地图默认选择上层。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:黑石塔、厄运之槌新增区域快捷切换按钮。</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:当前区域按钮灰色禁用，重新登录或刷新后恢复默认区域。</P>";
BigFaceChangelog_at("2026.12.27.02");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:厄运之槌副本地图默认选择北区，支持手动切换其他区域。</P>";
BigFaceChangelog_at("2026.12.27.01 更新如下传送坐标点");
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>1:铁炉堡－平民区</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>2:铁炉堡－秘法区</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>3:铁炉堡－荒弃的洞穴</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>4:铁炉堡－探险者大厅</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>5:铁炉堡－工匠区</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>6:铁炉堡－军事区</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>7:铁炉堡－大锻炉</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>8:铁炉堡－铁炉堡大门</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>9:铁炉堡－附魔师(1-150)</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>10:艾尔文森林－西泉要塞</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>11:塔纳利斯－加基森</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>12:塔纳利斯－热影废墟</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>13:塔纳利斯－热砂港</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>14:塔纳利斯－萨拉辛之穴</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>15:塔纳利斯－清泉平原</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>16:塔纳利斯－时光之穴</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>17:塔纳利斯－破浪海滩</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>18:塔纳利斯－落帆海湾</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>19:塔纳利斯－塔纳利斯南海</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>20:塔纳利斯－大裂口</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>21:塔纳利斯－天涯海滩</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>22:塔纳利斯－守卫之谷</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>23:塔纳利斯－南月废墟</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>24:塔纳利斯－灌木谷</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>25:塔纳利斯－东月废墟</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>26:塔纳利斯－砂槌营地</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>27:塔纳利斯－腐化之巢</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>28:塔纳利斯－深沙平原</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>29:塔纳利斯－破碎石柱</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>30:塔纳利斯－流沙岗哨</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>31:塔纳利斯－祖尔法拉克</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>32:塔纳利斯－安戈洛环形山</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>33:达纳苏斯－达纳苏斯</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>34:达纳苏斯－工匠区</P>";
BIGFACE_CHANGELOG1 = BIGFACE_CHANGELOG1 .. "<P>35:达纳苏斯－塞纳里奥区</P>";
BigFaceChangelog_at("2026.12.25");
BigFaceChangelog_at("大脸插件圣诞新版回归");
BigFaceChangelog_at("一切脱库 一切无命令 一切菜单化 一切本地化");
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
