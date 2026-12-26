-- Atlas map markers, migrated from WorldMap's MapPins interaction.
local data={
 RagefireChasm={{380,14,"入口","0.232543","-19.1114","-19.2518"},{400,268,"玛尔·恐怖图腾","-217.649","-17.5357","-48.0281"},{212,295,"饥饿者塔拉加曼","-252.977","127.1453","-20.0765"},{158,432,"祈求者耶戈什","-366.733","230.9895","-17.1607"},{224,455,"巴扎兰","-393.2779","175.1227","16.83261"}},
 TheDeadmines={{63,99,"入口","-15.2531","-385.9763","62.65745"},{504,206,"出口"},{112,283,"拉克佐","-203.071","-429.943","54.45141"},{209,232,"矿工约翰森 (稀有)","-154.7291","-515.6732","52.51346"},{192,378,"斯尼德","-295.6353","-484.654","58.23411"},{253,292,"基尔尼格","-107.692","-999.522","34.17921"},{281,180,"迪菲亚火药"},{406,172,"绿皮队长"}},
 TheStockade={{258,348,"入口","53.38873","0.299509","-18.0311"},{258,162,"可怕的塔格尔 (多个位置)","159.4301","0.399883","-25.6062"},{149,224,"可怕的塔格尔 (多个位置)","105.5541","75.09801","-34.8561"},{218,244,"可怕的塔格尔 (多个位置)","107.3581","28.36721","-26.5229"},{296,277,"可怕的塔格尔 (多个位置)","166.9103","1.179166","-25.6062"},{369,180,"卡姆·深怒","139.1141","-69.9743","-34.8561"},{421,246,"哈姆霍克","104.4721","-104.311","-35.1895"},{470,273,"巴吉尔·特雷德","90.84871","-132.627","-33.9396"},{94,173,"迪克斯特·瓦德","167.3951","135.0421","-33.9396"},{130,234,"Bruegal Ironknuckle (稀有)","105.5541","75.09801","-34.8561"}},
 BlackwingLair={{259,330,"狂野的拉佐格尔"},{164,336,"堕落的瓦拉斯塔兹"},{383,209,"勒什雷尔","-7509.80","-1097.51","476.5551"},{66,237,"费尔默"},{58,153,"埃博诺克"},{101,154,"弗莱格尔"},{176,207,"克洛玛古斯"},{276,57,"奈法利安"},{34,207,"大元素师克里希克"},{342,360,"入口"},{336,327,"通道 B"},{204,482,"通道 B"},{240,252,"通道 C"},{94,274,"通道 C"}},
 WailingCaverns={{220,298,"入口","-161.841","133.2701","-73.8661"},{236,274,"纳拉雷克斯的信徒","-161.841","133.2701","-73.8661"},{83,291,"考布莱恩","-105.684","424.6661","-74.0493"},{197,192,"安娜科德拉","-47.5016","296.3281","-90.7917"},{226,220,"克雷什","-18.3302","212.9381","-101.276"},{433,190,"皮萨斯","24.63521","-225.186","-80.6238"},{468,358,"斯卡姆","-243.331","-279.505","-64.4066"},{312,271,"瑟芬迪斯 (上层)","-135.036","27.75101","-28.2167"},{287,254,"永生者沃尔丹 (上层)","-135.036","27.75101","-28.2167"},{166,143,"吞噬者穆坦努斯、纳拉雷克斯","108.6251","242.9111","-96.1012"},{316,225,"变异精灵龙 (稀有)","-3.11543","-95.0016","-61.7711"}},
 BlackfathomDeeps={{170,60,"入口"},{117,219,"加摩拉"},{119,156,"潮湿的便笺"},{13,156,"萨利维丝"},{56,265,"银月守卫塞尔瑞德"},{219,207,"格里哈斯特"},{255,228,"洛古斯·杰特 (多个位置)"},{287,240,"洛古斯·杰特 (多个位置)"},{235,318,"洛古斯·杰特 (多个位置)"},{219,391,"洛古斯·杰特 (多个位置)"},{265,396,"阿奎尼斯男爵、深渊之核"},{321,423,"梦游者克尔里斯"},{324,381,"瑟拉吉斯"},{480,439,"阿库迈尔"}},
 RazorfenKraul={{360,362,"入口"},{354,230,"鲁古格"},{441,254,"阿格姆"},{471,215,"亡语者贾格巴"},{308,160,"主宰拉姆塔斯"},{67,325,"暴怒的阿迦赛罗斯"},{53,162,"盲眼猎手 (稀有)"},{140,173,"卡尔加·刺肋"},{207,170,"进口商威利克斯、赫尔拉斯·静水"},{263,230,"唤地者哈穆加 (稀有)"}},
 RazorfenDowns={{26,123,"入口"},{271,188,"图特卡什"},{397,141,"亨利·斯特恩、奔尼斯特拉兹"},{447,244,"火眼莫德雷斯"},{102,338,"暴食者"},{210,353,"拉戈斯诺特 (稀有)"},{172,309,"寒冰之王亚门纳尔"}},
 ZulFarrak={{400,452,"入口"},{465,155,"安图苏尔"},{387,161,"殉教者塞卡"},{317,119,"巫医祖穆拉恩、祖尔法拉克阵亡英雄"},{229,121,"耐克鲁姆、暗影祭司塞瑟斯"},{178,119,"布莱中士"},{231,227,"水占师维蕾萨、加兹瑞拉、灰尘怨灵"},{319,202,"乌克兹·沙顶、卢兹鲁"},{368,229,"泽雷利斯 (稀有, 巡逻)"},{322,286,"杉达尔·沙掠者 (稀有)"}},
 Maraudon={{379,62,"入口 (橙色)"},{447,162,"入口 (紫色)"},{203,286,"入口 (传送)"},{318,37,"温格 (第五可汗)"},{286,24,"诺克赛恩"},{205,72,"锐刺鞭笞者"},{341,143,"玛劳杜斯 (第四可汗)"},{299,163,"维利塔恩"},{241,159,"收割者麦什洛克 (稀有)"},{185,183,"被诅咒的塞雷布拉斯"},{284,306,"兰斯利德"},{329,376,"工匠吉兹洛克"},{252,418,"洛特格里普"},{190,432,"瑟莱德丝公主"}},
 DireMaulEast={{44,281,"入口 A"},{70,434,"入口 B"},{463,320,"入口 C"},{90,198,"出口"},{68,270,"开始追捕普希林"},{359,292,"结束追捕普希林"},{202,316,"瑟雷姆·刺蹄"},{119,347,"埃隆巴克"},{212,154,"奥兹恩"}},
 DireMaulNorth={{391,353,"入口"},{383,282,"卫兵摩尔达"},{340,243,"践踏者克雷格"},{257,289,"卫兵芬古斯"},{114,200,"诺特·希姆加可"},{144,179,"克罗卡斯"},{144,76,"戈多克大王"},{54,460,"厄运之槌 (西区)"},{110,420,"图书馆"}},
 DireMaulWest={{486,242,"入口"},{148,216,"水晶塔"},{145,350,"水晶塔"},{317,198,"水晶塔"},{317,313,"水晶塔"},{418,278,"水晶塔"},{350,256,"辛德拉古灵"},{303,255,"特迪斯·扭木"},{254,313,"伊琳娜·暗木"},{254,255,"卡雷迪斯镇长"},{254,195,"苏斯 (稀有)"},{110,281,"伊莫塔尔"},{224,185,"托塞德林王子"},{336,115,"厄运之槌 (北区)"},{267,163,"图书馆"}},
 OnyxiasLair={{50,67,"入口"},{134,211,"奥妮克希亚守卫"},{149,284,"奥妮克希亚守卫"},{200,343,"奥妮克希亚守卫"},{254,407,"奥妮克希亚守卫"},{244,207,"雏龙蛋"},{430,212,"雏龙蛋"},{278,284,"雏龙蛋"},{398,284,"雏龙蛋"},{338,147,"奥妮克希亚"}},
 TheTempleofAhnQiraj={{128,193,"入口"},{142,220,"预言者斯克拉姆 (室外)"},{124,274,"维姆 (可跳过)"},{249,161,"沙尔图拉"},{385,79,"顽强的范克瑞斯"},{464,39,"维希度斯 (可跳过)"},{252,255,"哈霍兰公主"},{411,346,"维克尼拉斯大帝"},{161,448,"奥罗 (可跳过)"},{167,263,"克苏恩"},{180,229,"安多葛斯、温瑟拉、坎多斯特拉兹"},{155,296,"亚雷戈斯、凯雷斯特拉兹、梦境之龙麦琳瑟拉"}},
 TheRuinsofAhnQiraj={{320,36,"入口"},{284,160,"库林纳克斯"},{306,229,"拉贾克斯将军"},{91,167,"莫阿姆 (可跳过)"},{412,278,"吞咽者布鲁 (可跳过)"},{331,441,"狩猎者阿亚米斯 (可跳过)"},{158,365,"无疤者奥斯里安"},{334,353,"安全房间"}},
 BlackrockDepths={{126,420,"入口","456.9301","34.93001","-69.3901"},{249,365,"洛考尔","598.1421","-280.879","-82.9316"},{267,414,"卡兰·巨锤","420.1781","-213.123","-65.0726"},{275,446,"指挥官哥沙克","370.4421","-172.943","-70.1081"},{275,477,"温德索尔元帅","314.6441","-229.672","-77.8091"},{198,486,"审讯官格斯塔恩","330.0631","-141.684","-64.9491"},{212,365,"法律之环，塞尔德林","595.0631","-188.588","-54.1351"},{241,391,"弗兰克罗恩·铸铁的雕像","521.8021","-235.755","-34.2624"},{283,279,"黑色宝库","810.2886","-350.458","-50.5780"},{288,223,"弗诺斯·达克维尔","981.4423","-368.303","-66.2877"},{245,247,"黑铁砧","881.4161","-260.0883","-71.8288"},{50,319,"贝尔加","690.3336","187.0654","-39.7541"},{165,367,"暗炉之锁","591.9656","-59.5173","-52.0793"},{127,333,"安格弗将军","677.7451","20.43553","-52.0792"},{118,257,"傀儡统帅阿格曼奇","816.3337","22.42526","-53.6699"},{210,262,"黑铁酒吧","863.9418","-214.7591","-43.7024"},{232,200,"弗莱拉斯大使","990.1431","-219.003","-61.7891"},{203,149,"无敌的潘佐尔 (稀有)","1089.214","-159.759","-65.3085"},{230,98,"召唤者之墓","1244.001","-223.907","-85.6735"},{305,53,"讲学厅","1307.141","-338.462","-92.0363"},{388,53,"玛格姆斯","1380.562","-801.206","-92.7231"},{453,53,"达格兰·索瑞森大帝","1380.562","-801.206","-92.7231"},{319,110,"黑熔炉","1126.682","-469.576","-104.928"},{341,165,"熔火之心 (团队副本)","1126.682","-469.576","-104.928"}},
 BlackrockSpireLower={{175,81,"入口"},{69,228,"入口"},{361,82,"瓦罗什"},{443,167,"尖锐长矛"},{229,162,"欧莫克大王"},{362,217,"暗影猎手沃什加斯"},{348,136,"指挥官沃恩"},{310,380,"烟网蛛后"},{189,372,"水晶之牙 (稀有)"},{178,339,"乌洛克"},{262,433,"军需官兹格雷斯"},{129,436,"奴役者基兹鲁尔"},{275,308,"维姆萨拉克"},{214,290,"班诺克·巨斧 (稀有)"},{300,170,"尖石屠夫 (稀有)"}},
 BlackrockSpireUpper={{40,341,"入口"},{45,256,"烈焰卫士艾博希尔"},{172,341,"索拉卡·火冠"},{152,247,"杰德 (稀有)"},{75,247,"古拉鲁克"},{287,247,"大酋长雷德·黑手"},{287,342,"奥比"},{462,290,"比斯巨兽"},{119,395,"达基萨斯将军"},{355,95,"黑翼之巢 (团队副本)"}},
 Gnomeregan={{405,73,"入口 (正门)"},{443,296,"入口 (后门)"},{370,172,"粘性辐射尘 (下层)"},{493,214,"格鲁比斯"},{361,236,"矩阵式打孔计算机 3005-B"},{327,219,"清洗区"},{164,231,"电刑器6000型"},{55,218,"麦克尼尔·瑟玛普拉格"},{39,285,"黑铁大师 (稀有)"},{242,383,"群体打击者9-60"}},
 MoltenCore={{19,113,"入口"},{322,179,"鲁西弗隆"},{357,91,"玛格曼达"},{70,240,"基赫纳斯"},{46,364,"加尔"},{229,411,"沙斯拉尔"},{264,361,"迦顿男爵"},{341,302,"焚化者古雷曼格"},{451,416,"萨弗隆先驱者"},{455,319,"管理者埃克索图斯"},{241,272,"拉格纳罗斯"}},
 ScarletMonastery={{289,360,"入口 (图书馆)"},{257,339,"入口 (军械库)"},{213,345,"入口 (大教堂)"},{323,494,"入口 (墓地)"},{339,466,"驯犬者洛克希"},{487,449,"奥法师杜安"},{360,33,"赫洛德"},{178,60,"大检察官法尔班克斯"},{143,30,"血色十字军指挥官莫格莱尼"},{107,441,"铁脊死灵 (稀有)"},{28,443,"永醒的艾希尔 (稀有)"},{35,405,"死灵勇士 (稀有)"},{24,394,"血法师萨尔诺斯"}},
 Scholomance={{125,174,"入口"},{35,174,"楼梯 B"},{287,114,"楼梯 B"},{206,238,"楼梯 C"},{180,370,"楼梯 C"},{256,159,"基尔图诺斯的卫士"},{146,65,"传令官基尔图诺斯"},{420,78,"詹迪斯·巴罗夫"},{69,197,"塔伦米尔地契"},{73,226,"血骨傀儡 (下层)"},{133,232,"马杜克·布莱克波尔"},{98,391,"莱斯·霜语"},{234,443,"讲师玛丽希亚"},{303,363,"瑟尔林·卡斯迪诺夫教授"},{231,290,"博学者普克尔特"},{386,429,"拉文尼亚"},{466,363,"阿雷克斯·巴罗夫"},{389,270,"伊露希亚·巴罗夫"},{395,363,"黑暗院长加丁"},{400,129,"火炬"},{146,207,"旧宝藏箱"},{80,356,"炼金实验室"}},
 ShadowfangKeep={{373,324,"入口"},{198,334,"通道 B"},{279,431,"通道 B"},{200,181,"通道 C"},{340,393,"通道 C"},{346,345,"亡灵哨兵阿达曼特"},{151,285,"屠夫拉佐克劳"},{93,398,"席瓦莱恩男爵"},{154,324,"指挥官斯普林瓦尔"},{290,398,"盲眼守卫奥杜"},{277,178,"吞噬者芬鲁斯"},{390,167,"狼王南杜斯"},{414,82,"大法师阿鲁高"}},
 Stratholme={{267,458,"入口 (正门)"},{402,381,"入口 (旁门)"},{230,414,"斯库尔 (稀有)"},{243,312,"弗雷斯特恩 (多个位置)"},{258,294,"弗雷斯特恩 (多个位置)"},{334,297,"弗雷斯特恩 (多个位置)"},{335,331,"弗雷斯特恩 (多个位置)"},{294,288,"不可宽恕者"},{155,314,"悲惨的提米"},{17,363,"炮手威利"},{117,431,"档案管理员加尔福特"},{80,454,"巴纳扎尔"},{417,310,"奥里克斯"},{407,226,"石脊 (稀有)"},{474,214,"安娜丝塔丽男爵夫人"},{331,218,"奈鲁布恩坎"},{429,92,"苍白的玛勒基"},{355,85,"巴瑟拉斯镇长 (多个位置)"},{388,311,"巴瑟拉斯镇长 (多个位置)"},{296,105,"吞咽者拉姆斯登"},{248,107,"瑞文戴尔男爵"},{147,333,"十字军广场邮箱"},{273,308,"市场邮箱"},{317,314,"节日小道的邮箱"},{405,326,"长者广场邮箱"},{251,373,"国王广场邮箱"},{215,422,"弗拉斯·希亚比的邮箱"}},
 TheSunkenTemple={{307,10,"入口"},{284,40,"楼梯"},{78,221,"楼梯"},{287,102,"巨魔小首领 (上层)"},{343,102,"巨魔小首领 (上层)"},{258,151,"巨魔小首领 (上层)"},{373,151,"巨魔小首领 (上层)"},{287,201,"巨魔小首领 (上层)"},{344,200,"巨魔小首领 (上层)"},{117,356,"哈卡祭坛"},{317,151,"德姆赛卡尔"},{172,151,"哈卡的化身"},{459,153,"预言者迦玛兰"},{316,303,"摩弗拉斯"},{409,306,"伊兰尼库斯的阴影"},{118,401,"雕像激活顺序"},{118,307,"雕像激活顺序"},{78,377,"雕像激活顺序"},{159,377,"雕像激活顺序"},{78,330,"雕像激活顺序"},{159,330,"雕像激活顺序"}},
 Uldaman={{459,379,"入口 (前门)"},{145,365,"入口 (后门)"},{374,474,"巴尔洛戈"},{319,325,"圣骑士的遗体"},{326,377,"鲁维罗什"},{194,383,"艾隆纳亚"},{127,322,"黑曜石哨兵"},{288,315,"安诺拉 (大师级附魔师)"},{280,225,"古代的石头看守者"},{112,165,"加加恩·火锤"},{89,103,"格瑞姆洛克"},{233,75,"阿扎达斯 (下层)"},{212,30,"诺甘农圆盘 (下层)"}},
 ZulGurub={{39,258,"入口"},{169,411,"高阶祭司耶克里克 (蝙蝠)"},{280,297,"高阶祭司温诺西斯 (毒蛇)"},{258,438,"高阶祭司玛尔里 (蜘蛛)"},{387,388,"血领主曼多基尔 (迅猛龙, 可跳过)"},{367,242,"疯狂之源 (可跳过)"},{332,166,"加兹兰卡 (可跳过)"},{380,166,"高阶祭司塞卡尔 (猛虎)"},{247,82,"高阶祭司娅尔罗 (猎豹)"},{92,107,"妖术师金度 (亡灵, 可跳过)"},{257,202,"哈卡"},{152,205,"混浊的水"},{187,235,"混浊的水"},{293,243,"混浊的水"},{262,146,"混浊的水"},{315,163,"混浊的水"}},
 Naxxramas={{107,180,"帕奇维克"},{163,147,"格罗布鲁斯"},{101,104,"格拉斯"},{23,26,"塔迪乌斯"},{88,297,"阿努布雷坎"},{185,326,"黑女巫法琳娜"},{34,387,"迈克斯纳"},{224,115,"教官拉苏维奥斯"},{275,87,"收割者戈提克"},{376,33,"天启四骑士"},{235,329,"瘟疫使者诺斯"},{301,297,"肮脏的希尔盖"},{416,245,"洛欧塞布"},{449,457,"萨菲隆"},{397,389,"克尔苏加德"}},
 AlteracValleyNorth={{376,30,"入口"},{180,68,"丹巴达尔 (联盟)"},{177,99,"雷矛急救站"},{297,87,"雷矛墓地"},{333,331,"石炉墓地"},{210,460,"落雪墓地"},{225,79,"丹巴达尔北部碉堡"},{205,129,"丹巴达尔南部碉堡"},{320,272,"冰翼碉堡"},{290,371,"石炉哨站 (巴琳达)"},{354,424,"石炉碉堡"},{298,22,"深铁矿洞"},{180,227,"冰翼洞穴"},{387,153,"蒸汽锯 (部落)"},{386,232,"空军指挥官杰斯托 (部落)"},{306,440,"森林之王伊弗斯 (召唤区域)"}},
 AlteracValleySouth={{372,211,"入口"},{225,430,"霜狼要塞 (部落)"},{271,461,"霜狼急救站"},{273,307,"霜狼墓地"},{299,107,"冰血墓地"},{242,398,"西部霜狼哨塔"},{268,406,"东部霜狼哨塔"},{290,167,"哨塔高地"},{245,90,"冰血哨塔"},{202,70,"冰血要塞 (加尔范)"},{332,465,"蛮爪洞穴"},{417,390,"霜狼骑兵指挥官"},{273,354,"空军指挥官维波里 (联盟)"},{202,253,"冷齿矿洞"},{300,42,"蒸汽锯 (联盟)"},{185,10,"冰雪之王洛克霍拉 (召唤区域)"}},
 ArathiBasin={{126,134,"托尔贝恩大厅"},{365,372,"污染者之穴"},{179,189,"兽栏"},{316,180,"金矿"},{244,257,"铁匠铺"},{175,327,"伐木场"},{311,321,"农场"}},
 WarsongGulch={{256,103,"银翼要塞"},{273,397,"战歌伐木场"}},
}
local surface,key,focus,editor,fields
local pins,pending={},{}
local drag,lastTime,lastX,lastY,lastKey
local function db()
 AtlasPinsDB=AtlasPinsDB or {fixed={},custom={}}
 return AtlasPinsDB
end
local function position()
 local x,y=GetCursorPosition() local s=surface:GetEffectiveScale()
 return (x/s-surface:GetLeft())/surface:GetWidth(),(surface:GetTop()-y/s)/surface:GetHeight()
end
local function teleport(record)
 local x,y,z=record[2],record[3],record[4]
 if not tonumber(x) or not tonumber(y) or not tonumber(z) then return end
 local body="/run 传送:"..x..","..y..","..z
 local index=GetMacroIndexByName("传送")
 if not index or index==0 then CreateMacro("传送",234,body,nil) else EditMacro(index,"传送",234,body,nil) end
 index=GetMacroIndexByName("传送")
 if not index or index==0 then return end
 local name,icon,savedBody=GetMacroInfo(index)
 if savedBody~=body then return end
 PickupMacro(index) PlaceAction(36) ClearCursor() MultiBarRightButton12:Click()
end
local function open(record)
 focus=record
 for i=1,4 do fields[i]:SetText(record[i] or '') end
 editor:Show()
 if record.fixed then fields[2]:SetFocus() else fields[1]:SetFocus() end
end
local function place(p)
 p:ClearAllPoints() p:SetPoint('CENTER',surface,'TOPLEFT',p.record.x*512,-p.record.y*512)
end
local function create(i)
 local p=CreateFrame('Button','AtlasMapPin'..i,surface)
 p:SetWidth(32) p:SetHeight(32) p:SetFrameLevel(surface:GetFrameLevel()+1)
 p:RegisterForClicks('LeftButtonUp','RightButtonUp')
 local t=p:CreateTexture(nil,'ARTWORK') t:SetAllPoints(p) p.icon=t
 p:SetScript('OnEnter',function() if p.record then GameTooltip:SetOwner(p,'ANCHOR_RIGHT') GameTooltip:SetText(p.record[1]) GameTooltip:Show() end end)
 p:SetScript('OnLeave',function() GameTooltip:Hide() end)
 p:SetScript('OnMouseDown',function() if arg1=='LeftButton' then local x,y=position() drag={pin=p,x=x,y=y,dx=p.record.x-x,dy=p.record.y-y} p.suppress=nil t:SetVertexColor(.75,.75,.75) end end)
 p:SetScript('OnMouseUp',function() t:SetVertexColor(1,1,1) if drag and drag.pin==p then p.suppress=drag.moved drag=nil end end)
 p:SetScript('OnClick',function()
  if p.suppress then p.suppress=nil return end
  local r=p.record if not r then return end
  if arg1=='RightButton' then
   pending[p]=nil if r.fixed then return end
   local list=db().custom[key] or {} for j,v in ipairs(list) do if v==r then table.remove(list,j) break end end
   AtlasPins_Refresh(key) return
  end
  local now=GetTime()
  if pending[p] and now-pending[p]<=.35 then pending[p]=nil open(r) else pending[p]=now end
 end)
 return p
end
local function setup()
 surface=CreateFrame('Button','AtlasPinSurface',AtlasFrame)
 surface:SetWidth(512) surface:SetHeight(512) surface:SetPoint('TOPLEFT',AtlasFrame,'TOPLEFT',18,-84)
 surface:SetFrameLevel(AtlasFrame:GetFrameLevel()+2) surface:RegisterForClicks('LeftButtonUp','RightButtonUp')
 surface:SetScript('OnClick',function()
  if arg1=='RightButton' then Atlas_OnClick() return end
  local x,y=position() local now=GetTime()
  if lastTime and now-lastTime<=.35 and key==lastKey and math.abs(x-lastX)<.012 and math.abs(y-lastY)<.012 then lastTime=nil open({x=x,y=y,zone=key}) else lastTime,lastX,lastY,lastKey=now,x,y,key end
 end)
 surface:SetScript('OnUpdate',function()
  if drag then local x,y=position() if drag.moved or math.abs(x-drag.x)+math.abs(y-drag.y)>.01 then drag.moved=true pending[drag.pin]=nil local r=drag.pin.record r.x=math.max(0,math.min(1,x+drag.dx)) r.y=math.max(0,math.min(1,y+drag.dy)) place(drag.pin) end end
  for p,when in pairs(pending) do if GetTime()-when>.35 and (not drag or drag.pin~=p) then pending[p]=nil if p:IsVisible() then teleport(p.record) end end end
 end)
 surface:SetScript('OnHide',function() pending={} drag=nil lastTime=nil if editor then editor:Hide() end end)
 editor=CreateFrame('Frame','AtlasPinEditor',AtlasFrame) editor:SetWidth(250) editor:SetHeight(190) editor:SetPoint('CENTER',AtlasFrame,'CENTER',0,0) editor:SetFrameStrata('DIALOG') editor:EnableMouse(true)
 editor:SetBackdrop({bgFile='Interface\\DialogFrame\\UI-DialogBox-Background',edgeFile='Interface\\DialogFrame\\UI-DialogBox-Border',tile=true,tileSize=32,edgeSize=24,insets={left=6,right=6,top=6,bottom=6}})
 fields={}
 for i,label in ipairs({'名称','坐标1','坐标2','坐标3'}) do local t=editor:CreateFontString(nil,'OVERLAY','GameFontNormal') t:SetPoint('TOPLEFT',editor,'TOPLEFT',18,-20-(i-1)*29) t:SetText(label) local e=CreateFrame('EditBox','AtlasPinField'..i,editor,'InputBoxTemplate') e:SetWidth(155) e:SetHeight(23) e:SetPoint('LEFT',t,'RIGHT',12,0) e:SetAutoFocus(false) e:SetScript('OnEscapePressed',function() editor:Hide() end) fields[i]=e end
 local function button(name,label,x,fn) local b=CreateFrame('Button',name,editor,'UIPanelButtonTemplate') b:SetWidth(85) b:SetHeight(24) b:SetPoint('BOTTOM',editor,'BOTTOM',x,12) b:SetText(label) b:SetScript('OnClick',fn) end
 button('AtlasPinSave','保存',-48,function() if not focus or fields[1]:GetText()=='' then return end for i=1,4 do if i~=1 or not focus.fixed then focus[i]=fields[i]:GetText() end end if not focus.saved then local d=db() d.custom[key]=d.custom[key] or {} table.insert(d.custom[key],focus) focus.saved=true end editor:Hide() AtlasPins_Refresh(key) if AtlasPins_UpdateListIcons then AtlasPins_UpdateListIcons() end end)
 button('AtlasPinCancel','取消',48,function() editor:Hide() end) editor:Hide()
end
function AtlasPins_Refresh(zone)
 if not zone then return end
 if not surface then setup() end
 if key~=zone then editor:Hide() end
 key=zone pending={} drag=nil lastTime=nil
 local d=db() d.fixed[key]=d.fixed[key] or {} local list={}
 for i,row in ipairs(data[key] or {}) do local r=d.fixed[key][i] if not r then r={row[3],row[4],row[5],row[6],x=(row[1]+10)/512,y=(row[2]-12)/512,fixed=true,saved=true,zone=key} d.fixed[key][i]=r end if not r[2] and not r[3] and not r[4] and row[4] then r[2],r[3],r[4]=row[4],row[5],row[6] end table.insert(list,r) end
 for _,r in ipairs(d.custom[key] or {}) do table.insert(list,r) end
 for i,r in ipairs(list) do local p=pins[i] or create(i) pins[i]=p p.record=r p.icon:SetTexCoord(0,1,0,1) if r.fixed then p.icon:SetTexture('Interface\\TutorialFrame\\TutorialFrame-QuestionMark') else p.icon:SetTexture('Interface\\TutorialFrame\\TutorialFrameAlert') p.icon:SetTexCoord(0,.5,0,1) end place(p) p:Show() end
 for i=table.getn(list)+1,table.getn(pins) do pins[i]:Hide() pins[i].record=nil end
end

-- List shortcuts use the same fixed records as the map pins.
local listButtons={}
local function hasCoordinates(r)
 return tonumber(r[2]) and tonumber(r[3]) and tonumber(r[4])
end
local function updateListIcon(b)
 local ready=false
 for _,r in ipairs(b.records or {}) do if hasCoordinates(r) then ready=true break end end
 b:SetNormalTexture("Interface\\TaxiFrame\\UI-Taxi-Icon-"..(ready and "Highlight" or "Gray"))
 local icon=b:GetNormalTexture()
 icon:ClearAllPoints() icon:SetPoint("CENTER",b,"CENTER",0,0)
 local size=ready and 24 or 16
 icon:SetWidth(size) icon:SetHeight(size)
end
function AtlasPins_UpdateListIcons()
 for _,b in pairs(listButtons) do updateListIcon(b) end
end
function AtlasPins_RefreshList(zone,rows)
 local fixed=db().fixed[zone] or {}
 for i=1,27 do
  local b=listButtons[i]
  local label=rows[i]
  local records={}
  if label and data[zone] then
   local clean=string.gsub(label,"|c%x%x%x%x%x%x%x%x","")
   clean=string.gsub(clean,"|r","")
   local _,_,number,title=string.find(clean,"^%s*([%w]+['']?)%)%s*(.+)$")
   if number and title then
    for j,row in ipairs(data[zone]) do
     local n=row[3]
     if n==title or n==title.." "..number or string.find(n,title.."、",1,true)==1 or string.find(n,title.."，",1,true)==1 then
      if fixed[j] then table.insert(records,fixed[j]) end
     end
    end
    -- East entrance labels share the same text but have distinct letters.
    if zone=="DireMaulEast" and title=="入口" then
     records={}
     for j,row in ipairs(data[zone]) do if row[3]==title.." "..number and fixed[j] then table.insert(records,fixed[j]) end end
    end
   end
  end
  if table.getn(records)>0 then
   if not b then
    b=CreateFrame("Button","AtlasListPin"..i,AtlasFrame)
    b:SetWidth(24) b:SetHeight(24)
    b:SetPoint("RIGHT",getglobal("AtlasText_"..i),"LEFT",-2,0)
    b:SetFrameLevel(AtlasFrame:GetFrameLevel()+10)
    b:SetNormalTexture("Interface\\TaxiFrame\\UI-Taxi-Icon-Highlight")
    b:RegisterForClicks("LeftButtonUp","RightButtonUp")
    b:SetScript("OnMouseDown",function() this:GetNormalTexture():SetVertexColor(.75,.75,.75) end)
    b:SetScript("OnMouseUp",function() this:GetNormalTexture():SetVertexColor(1,1,1) end)
    b:SetScript("OnClick",function()
     local r=this.records[1]
     if not r then return end
     for _,v in ipairs(this.records) do if hasCoordinates(v) then r=v break end end
     if arg1=="RightButton" or not hasCoordinates(r) then open(r) else teleport(r) end
    end)
    listButtons[i]=b
   end
   b.records=records updateListIcon(b) b:Show()
  elseif b then b.records={} b:Hide() end
 end
end
