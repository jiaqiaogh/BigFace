-- Zone data extracted from Tourist-2.0 rev 15758 (ckknight) and Babble-Zone-2.2.
-- Source: BigFace dependency snapshot 58394907f836a387bb99b1144ac5b9549962022a.
-- Vanilla only; no library runtime or registration.
if Cartographer then return end
local rows={
 {"Alterac Valley","奥特兰克山谷",0,0,"",40,"B",{}},
 {"Arathi Basin","阿拉希盆地",0,0,"",15,"B",{}},
 {"Warsong Gulch","战歌峡谷",0,0,"",10,"B",{}},
 {"Deeprun Tram","矿道地铁",0,0,"A",0,"",{}},
 {"Ironforge","铁炉堡",0,0,"A",0,"",{"Gnomeregan"}},
 {"Stormwind City","暴风城",0,0,"A",0,"",{"The Stockade"}},
 {"Undercity","幽暗城",0,0,"H",0,"",{"Scarlet Monastery"}},
 {"Dun Morogh","丹莫罗",1,10,"A",0,"",{"Gnomeregan"}},
 {"Elwynn Forest","艾尔文森林",1,10,"A",0,"",{"The Stockade"}},
 {"Tirisfal Glades","提瑞斯法林地",1,10,"H",0,"",{"Scarlet Monastery"}},
 {"Loch Modan","洛克莫丹",10,20,"A",0,"",{}},
 {"Silverpine Forest","银松森林",10,20,"H",0,"",{"Shadowfang Keep"}},
 {"Westfall","西部荒野",10,20,"A",0,"",{"The Deadmines"}},
 {"Redridge Mountains","赤脊山",15,25,"",0,"",{}},
 {"Duskwood","暮色森林",18,30,"",0,"",{}},
 {"Hillsbrad Foothills","希尔斯布莱德丘陵",20,30,"",0,"",{}},
 {"Wetlands","湿地",20,30,"",0,"",{}},
 {"Alterac Mountains","奥特兰克山脉",30,40,"",0,"",{"Alterac Valley"}},
 {"Arathi Highlands","阿拉希高地",30,40,"",0,"",{"Arathi Basin"}},
 {"Stranglethorn Vale","荆棘谷",30,45,"",0,"",{"Zul'Gurub"}},
 {"Badlands","荒芜之地",35,45,"",0,"",{"Uldaman"}},
 {"Swamp of Sorrows","悲伤沼泽",35,45,"",0,"",{"The Temple of Atal'Hakkar"}},
 {"The Hinterlands","辛特兰",40,50,"",0,"",{}},
 {"Searing Gorge","灼热峡谷",43,50,"",0,"",{"Blackrock Depths","Blackwing Lair","Molten Core","Blackrock Spire"}},
 {"Blackrock Mountain","黑石山",42,54,"",0,"",{"Blackrock Depths","Blackwing Lair","Molten Core","Blackrock Spire"}},
 {"Deadwind Pass","逆风小径",55,60,"",0,"",{}},
 {"Blasted Lands","诅咒之地",45,55,"",0,"",{}},
 {"Burning Steppes","燃烧平原",50,58,"",0,"",{"Blackrock Depths","Blackwing Lair","Molten Core","Blackrock Spire"}},
 {"Western Plaguelands","西瘟疫之地",51,58,"",0,"",{"Scholomance"}},
 {"Eastern Plaguelands","东瘟疫之地",53,60,"",0,"",{"Stratholme","Naxxramas"}},
 {"The Deadmines","死亡矿井",17,26,"A",5,"",{}},
 {"Shadowfang Keep","影牙城堡",22,30,"H",5,"",{}},
 {"The Stockade","暴风城监狱",24,32,"A",5,"",{}},
 {"Gnomeregan","诺莫瑞根",29,38,"A",5,"",{}},
 {"Scarlet Monastery","血色修道院",34,45,"H",5,"",{}},
 {"Uldaman","奥达曼",41,51,"",5,"",{}},
 {"The Temple of Atal'Hakkar","阿塔哈卡神庙",50,60,"",5,"",{}},
 {"Blackrock Depths","黑石深渊",52,60,"",5,"",{}},
 {"Blackrock Spire","黑石塔",55,60,"",10,"",{}},
 {"Scholomance","通灵学院",58,60,"",5,"",{}},
 {"Stratholme","斯坦索姆",58,60,"",5,"",{}},
 {"Blackwing Lair","黑翼之巢",60,62,"",40,"",{}},
 {"Molten Core","熔火之心",60,62,"",40,"",{}},
 {"Zul'Gurub","祖尔格拉布",60,62,"",20,"",{}},
 {"Naxxramas","纳克萨玛斯",60,70,"",40,"",{}},
 {"Darnassus","达纳苏斯",0,0,"A",0,"",{}},
 {"Hyjal","海加尔",0,0,"",0,"",{}},
 {"Moonglade","月光林地",0,0,"",0,"",{}},
 {"Orgrimmar","奥格瑞玛",0,0,"H",0,"",{"Ragefire Chasm"}},
 {"Thunder Bluff","雷霆崖",0,0,"H",0,"",{}},
 {"Durotar","杜隆塔尔",1,10,"H",0,"",{"Ragefire Chasm"}},
 {"Mulgore","莫高雷",1,10,"H",0,"",{}},
 {"Teldrassil","泰达希尔",1,10,"A",0,"",{}},
 {"Darkshore","黑海岸",10,20,"A",0,"",{}},
 {"The Barrens","贫瘠之地",10,25,"H",0,"",{"Razorfen Kraul","Wailing Caverns","Razorfen Downs","Warsong Gulch"}},
 {"Stonetalon Mountains","石爪山脉",15,27,"",0,"",{}},
 {"Ashenvale","灰谷",18,30,"",0,"",{"Blackfathom Deeps","Warsong Gulch"}},
 {"Thousand Needles","千针石林",25,35,"",0,"",{}},
 {"Desolace","凄凉之地",30,40,"",0,"",{"Maraudon"}},
 {"Dustwallow Marsh","尘泥沼泽",35,45,"",0,"",{"Onyxia's Lair"}},
 {"Feralas","菲拉斯",40,50,"",0,"",{"Dire Maul"}},
 {"Tanaris","塔纳利斯",40,50,"",0,"",{"Zul'Farrak"}},
 {"Azshara","艾萨拉",45,55,"",0,"",{}},
 {"Felwood","费伍德森林",48,55,"",0,"",{}},
 {"Un'Goro Crater","安戈洛环形山",48,55,"",0,"",{}},
 {"Silithus","希利苏斯",55,60,"",0,"",{"Ahn'Qiraj","Ruins of Ahn'Qiraj"}},
 {"Winterspring","冬泉谷",55,60,"",0,"",{}},
 {"Ragefire Chasm","怒焰裂谷",13,18,"H",5,"",{}},
 {"Wailing Caverns","哀嚎洞穴",17,24,"H",5,"",{}},
 {"Blackfathom Deeps","黑暗深渊",24,32,"",5,"",{}},
 {"Razorfen Kraul","剃刀沼泽",29,38,"",5,"",{}},
 {"Razorfen Downs","剃刀高地",37,46,"",5,"",{}},
 {"Zul'Farrak","祖尔法拉克",44,54,"",5,"",{}},
 {"Maraudon","玛拉顿",46,55,"",5,"",{}},
 {"Dire Maul","厄运之槌",56,60,"",5,"",{}},
 {"Onyxia's Lair","奥妮克希亚的巢穴",60,62,"",40,"",{}},
 {"Ahn'Qiraj","安其拉",60,65,"",40,"",{}},
 {"Ruins of Ahn'Qiraj","安其拉废墟",60,65,"",20,"",{}},
}
local byName={}
local chinese=GetLocale()=="zhCN"
for _,r in ipairs(rows) do byName[r[1]]=r; byName[r[2]]=r end
local function display(r) return chinese and r[2] or r[1] end
local Tourist={}
function Tourist:IsZoneOrInstance(z) return byName[z]~=nil end
function Tourist:DoesZoneHaveInstances(z) return byName[z] and table.getn(byName[z][8])>0 end
function Tourist:IterateZoneInstances(z)
 local r=byName[z]; local i=0
 return function() i=i+1; local n=r and r[8][i]; if n and byName[n] then return display(byName[n]) end end
end
function Tourist:GetInstanceGroupSize(z) return byName[z] and byName[z][6] or 0 end
function Tourist:GetLevel(z)
 local r=byName[z]; if not r then return 0,0 end
 if r[7]=="B" then
  local p=UnitLevel("player")
  if r[1]=="Alterac Valley" then return 51,60 end
  if p>=60 then return 60,60 end
  local low=math.max(r[1]=="Arathi Basin" and 20 or 10,math.floor(p/10)*10)
  return low,low+9
 end
 return r[3],r[4]
end
function Tourist:GetFactionColor(z)
 local r=byName[z]; local f=r and r[5]
 if f=="A" or f=="H" then
  if string.sub(UnitFactionGroup("player") or "",1,1)==f then return 0,1,0 end
  return 1,0,0
 end
 return 1,1,0
end
function Tourist:GetLevelColor(z)
 local r=byName[z]; local p=UnitLevel("player"); local low,high=self:GetLevel(z)
 if r and r[7]=="B" then
  if p<(r[1]=="Alterac Valley" and 51 or r[1]=="Arathi Basin" and 20 or 10) then return 1,0,0 end
  if r[1]=="Alterac Valley" then p=p-1 end
  if p==60 then return 1,1,0 end
  p=math.mod(p,10)
  if p<=5 then return 1,p/10,0 elseif p<=7 then return 1,(p-3)/4,0 else return (9-p)/2,1,0 end
 end
 if low<=0 and high<=0 then return 1,1,1
 elseif p==low and p==high then return 1,1,0
 elseif p<=low-3 then return 1,0,0
 elseif p<=low then return 1,(p-low-3)/-6,0
 elseif p<=(low+high)/2 then return 1,(p-low)/(high-low)+0.5,0
 elseif p<=high then return 2*(p-high)/(low-high),1,0
 elseif p<=high+3 then local n=(p-high)/6; return n,1-n,n
 else return 0.5,0.5,0.5 end
end
local L={ ["%d-man"]=chinese and "%d人" or "%d-man" }
local ZoneInfo={}
function ZoneInfo:OnEnable()
	if not self.frame then
		self.frame = CreateFrame("Frame", "ZoneInfo", WorldMapFrameAreaFrame)
		WorldMapFrameAreaFrame:SetFrameLevel(3)
		self.frame:SetScript("OnUpdate", self.OnUpdate)
		
		self.frame.text = WorldMapFrameAreaFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		local text = self.frame.text
		local font = GameFontNormal:GetFont()
		text:SetFont(font, 16.5, "OUTLINE")
		text:SetPoint("TOP", WorldMapFrameAreaDescription, "BOTTOM", 0, -5)
		text:SetWidth(1024)
	end
	self.frame:Show()
end

function ZoneInfo:OnDisable()
	self.frame:Hide()
	WorldMapFrameAreaLabel:SetTextColor(1, 1, 1)
end

local lastZone
local t = {}
function ZoneInfo.OnUpdate()
	local self = ZoneInfo
	if not WorldMapDetailFrame:IsShown() or not WorldMapFrameAreaLabel:IsShown() then
		self.frame.text:SetText("")
		lastZone = nil
		return
	end
	
	local underAttack = false
	local zone = WorldMapFrameAreaLabel:GetText()
	if zone then
		zone = string.gsub(WorldMapFrameAreaLabel:GetText(), " |cff.+$", "")
		if WorldMapFrameAreaDescription:GetText() then
			underAttack = true
			zone = string.gsub(WorldMapFrameAreaDescription:GetText(), " |cff.+$", "")
		end
	end
	if GetCurrentMapContinent() == 0 then
		local c1, c2 = GetMapContinents()
		if zone == c1 or zone == c2 then
			WorldMapFrameAreaLabel:SetTextColor(1, 1, 1)
			self.frame.text:SetText("")
			return
		end
	end
	if not zone or not Tourist:IsZoneOrInstance(zone) then
		zone = WorldMapFrame.areaName
	end
	WorldMapFrameAreaLabel:SetTextColor(1, 1, 1)
	if zone and (Tourist:IsZoneOrInstance(zone) or Tourist:DoesZoneHaveInstances(zone)) then
		if not underAttack then
			WorldMapFrameAreaLabel:SetTextColor(Tourist:GetFactionColor(zone))
			WorldMapFrameAreaDescription:SetTextColor(1, 1, 1)
		else
			WorldMapFrameAreaLabel:SetTextColor(1, 1, 1)
			WorldMapFrameAreaDescription:SetTextColor(Tourist:GetFactionColor(zone))
		end
		local low, high = Tourist:GetLevel(zone)
		if low > 0 and high > 0 then
			local r, g, b = Tourist:GetLevelColor(zone)
			local levelText
			if low == high then
				levelText = string.format(" |cff%02x%02x%02x[%d]|r", math.floor(r * 255), math.floor(g * 255), math.floor(b * 255), high)
			else
				levelText = string.format(" |cff%02x%02x%02x[%d-%d]|r", math.floor(r * 255), math.floor(g * 255), math.floor(b * 255), low, high)
			end
			local groupSize = Tourist:GetInstanceGroupSize(zone)
			local sizeText = ""
			if groupSize > 0 then
				sizeText = " " .. string.format(L["%d-man"], groupSize)
			end
			if not underAttack then
				WorldMapFrameAreaLabel:SetText(string.gsub(WorldMapFrameAreaLabel:GetText(), " |cff.+$", "") .. levelText .. sizeText)
			else
				WorldMapFrameAreaDescription:SetText(string.gsub(WorldMapFrameAreaDescription:GetText(), " |cff.+$", "") .. levelText .. sizeText)
			end
		end
		
		if Tourist:DoesZoneHaveInstances(zone) then
			if lastZone ~= zone then
				lastZone = zone
				for instance in Tourist:IterateZoneInstances(zone) do
					local low, high = Tourist:GetLevel(instance)
					local r1, g1, b1 = Tourist:GetFactionColor(instance)
					local r2, g2, b2 = Tourist:GetLevelColor(instance)
					local groupSize = Tourist:GetInstanceGroupSize(instance)
					if low == high then
						if groupSize > 0 then
							table.insert(t, string.format("|cff%02x%02x%02x%s|r |cff%02x%02x%02x[%d]|r " .. L["%d-man"], math.floor(r1 * 255), math.floor(g1 * 255), math.floor(b1 * 255), instance, math.floor(r2 * 255), math.floor(g2 * 255), math.floor(b2 * 255), high, groupSize))
						else
							table.insert(t, string.format("|cff%02x%02x%02x%s|r |cff%02x%02x%02x[%d]|r", math.floor(r1 * 255), math.floor(g1 * 255), math.floor(b1 * 255), instance, math.floor(r2 * 255), math.floor(g2 * 255), math.floor(b2 * 255), high))
						end
					else
						if groupSize > 0 then
							table.insert(t, string.format("|cff%02x%02x%02x%s|r |cff%02x%02x%02x[%d-%d]|r " .. L["%d-man"], math.floor(r1 * 255), math.floor(g1 * 255), math.floor(b1 * 255), instance, math.floor(r2 * 255), math.floor(g2 * 255), math.floor(b2 * 255), low, high, groupSize))
						else
							table.insert(t, string.format("|cff%02x%02x%02x%s|r |cff%02x%02x%02x[%d-%d]|r", math.floor(r1 * 255), math.floor(g1 * 255), math.floor(b1 * 255), instance, math.floor(r2 * 255), math.floor(g2 * 255), math.floor(b2 * 255), low, high))
						end
					end
				end
				self.frame.text:SetText(table.concat(t, "\n"))
				for k in pairs(t) do
					t[k] = nil
				end
				t = {}
			end
		else
			lastZone = nil
			self.frame.text:SetText("")
		end
	else
		lastZone = nil
		self.frame.text:SetText("")
	end
	
	local mapFileName = GetMapInfo()
	if mapFileName == "Undercity" or mapFileName == "Ironforge" then
		self.frame.text:SetText("")
	end
end

ZoneInfo:OnEnable()
