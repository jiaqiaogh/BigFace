-- Standalone zone metadata extracted from the supplied zone data and translations.
local Tourist = {}
local _,race = UnitRace("player")
local isHorde = race == "Orc" or race == "Troll" or race == "Tauren" or race == "Scourge"
local isWestern = GetLocale() == "enUS" or GetLocale() == "zhCN" or GetLocale() == "deDE" or GetLocale() == "frFR" or GetLocale() == "esES"
local expansion = false
local Z = setmetatable({}, {__index=function(t,k) return k end})
if GetLocale() == "zhCN" then
    Z["Ahn'Qiraj"]="安其拉"
    Z["Alterac Mountains"]="奥特兰克山脉"
    Z["Alterac Valley"]="奥特兰克山谷"
    Z["Arathi Basin"]="阿拉希盆地"
    Z["Arathi Highlands"]="阿拉希高地"
    Z["Ashenvale"]="灰谷"
    Z["Azshara"]="艾萨拉"
    Z["Badlands"]="荒芜之地"
    Z["Blackfathom Deeps"]="黑暗深渊"
    Z["Blackrock Depths"]="黑石深渊"
    Z["Blackrock Mountain"]="黑石山"
    Z["Blackrock Spire"]="黑石塔"
    Z["Blackwing Lair"]="黑翼之巢"
    Z["Blasted Lands"]="诅咒之地"
    Z["Burning Steppes"]="燃烧平原"
    Z["Caverns of Time"]="时光之穴"
    Z["Darkshore"]="黑海岸"
    Z["Darnassus"]="达纳苏斯"
    Z["Deadwind Pass"]="逆风小径"
    Z["Deeprun Tram"]="矿道地铁"
    Z["Desolace"]="凄凉之地"
    Z["Dire Maul"]="厄运之槌"
    Z["Dun Morogh"]="丹莫罗"
    Z["Durotar"]="杜隆塔尔"
    Z["Duskwood"]="暮色森林"
    Z["Dustwallow Marsh"]="尘泥沼泽"
    Z["Eastern Plaguelands"]="东瘟疫之地"
    Z["Elwynn Forest"]="艾尔文森林"
    Z["Felwood"]="费伍德森林"
    Z["Feralas"]="菲拉斯"
    Z["Gnomeregan"]="诺莫瑞根"
    Z["Hillsbrad Foothills"]="希尔斯布莱德丘陵"
    Z["Hyjal"]="海加尔"
    Z["Ironforge"]="铁炉堡"
    Z["Loch Modan"]="洛克莫丹"
    Z["Maraudon"]="玛拉顿"
    Z["Molten Core"]="熔火之心"
    Z["Moonglade"]="月光林地"
    Z["Mulgore"]="莫高雷"
    Z["Naxxramas"]="纳克萨玛斯"
    Z["Onyxia's Lair"]="奥妮克希亚的巢穴"
    Z["Orgrimmar"]="奥格瑞玛"
    Z["Ragefire Chasm"]="怒焰裂谷"
    Z["Razorfen Downs"]="剃刀高地"
    Z["Razorfen Kraul"]="剃刀沼泽"
    Z["Redridge Mountains"]="赤脊山"
    Z["Ruins of Ahn'Qiraj"]="安其拉废墟"
    Z["Scarlet Monastery"]="血色修道院"
    Z["Scholomance"]="通灵学院"
    Z["Searing Gorge"]="灼热峡谷"
    Z["Shadowfang Keep"]="影牙城堡"
    Z["Silithus"]="希利苏斯"
    Z["Silverpine Forest"]="银松森林"
    Z["Stonetalon Mountains"]="石爪山脉"
    Z["Stormwind City"]="暴风城"
    Z["Stranglethorn Vale"]="荆棘谷"
    Z["Stratholme"]="斯坦索姆"
    Z["Swamp of Sorrows"]="悲伤沼泽"
    Z["Tanaris"]="塔纳利斯"
    Z["Teldrassil"]="泰达希尔"
    Z["The Barrens"]="贫瘠之地"
    Z["The Deadmines"]="死亡矿井"
    Z["The Hinterlands"]="辛特兰"
    Z["The Stockade"]="暴风城监狱"
    Z["The Temple of Atal'Hakkar"]="阿塔哈卡神庙"
    Z["Thousand Needles"]="千针石林"
    Z["Thunder Bluff"]="雷霆崖"
    Z["Tirisfal Glades"]="提瑞斯法林地"
    Z["Uldaman"]="奥达曼"
    Z["Un'Goro Crater"]="安戈洛环形山"
    Z["Undercity"]="幽暗城"
    Z["Wailing Caverns"]="哀嚎洞穴"
    Z["Warsong Gulch"]="战歌峡谷"
    Z["Western Plaguelands"]="西瘟疫之地"
    Z["Westfall"]="西部荒野"
    Z["Wetlands"]="湿地"
    Z["Winterspring"]="冬泉谷"
    Z["Zul'Farrak"]="祖尔法拉克"
    Z["Zul'Gurub"]="祖尔格拉布"
end
local zones = {
    [Z["Alterac Valley"]] = {groupSize=40, type="Battleground"},
    [Z["Arathi Basin"]] = {groupSize=15, type="Battleground"},
    [Z["Warsong Gulch"]] = {groupSize=10, type="Battleground"},
    [Z["Deeprun Tram"]] = {faction="Alliance"},
    [Z["Ironforge"]] = {faction="Alliance", type="City", instances=Z["Gnomeregan"]},
    [Z["Stormwind City"]] = {faction="Alliance", type="City", instances=Z["The Stockade"]},
    [Z["Undercity"]] = {faction="Horde", type="City", instances=Z["Scarlet Monastery"]},
    [Z["Dun Morogh"]] = {low=1, high=10, faction="Alliance", instances=Z["Gnomeregan"]},
    [Z["Elwynn Forest"]] = {low=1, high=10, faction="Alliance", instances=Z["The Stockade"]},
    [Z["Tirisfal Glades"]] = {low=1, high=10, faction="Horde", instances=Z["Scarlet Monastery"]},
    [Z["Loch Modan"]] = {low=10, high=20, faction="Alliance"},
    [Z["Silverpine Forest"]] = {low=10, high=20, faction="Horde", instances=Z["Shadowfang Keep"]},
    [Z["Westfall"]] = {low=10, high=20, faction="Alliance", instances=Z["The Deadmines"]},
    [Z["Redridge Mountains"]] = {low=15, high=25},
    [Z["Duskwood"]] = {low=18, high=30},
    [Z["Hillsbrad Foothills"]] = {low=20, high=30},
    [Z["Wetlands"]] = {low=20, high=30},
    [Z["Alterac Mountains"]] = {low=30, high=40, instances=Z["Alterac Valley"]},
    [Z["Arathi Highlands"]] = {low=30, high=40, instances=Z["Arathi Basin"]},
    [Z["Stranglethorn Vale"]] = {low=30, high=45, instances=Z["Zul'Gurub"]},
    [Z["Badlands"]] = {low=35, high=45, instances=Z["Uldaman"]},
    [Z["Swamp of Sorrows"]] = {low=35, high=45, instances=Z["The Temple of Atal'Hakkar"]},
    [Z["The Hinterlands"]] = {low=40, high=50},
    [Z["Searing Gorge"]] = {low=43, high=50, instances={
			[Z["Blackrock Depths"]] = true,
			[Z["Blackwing Lair"]] = true,
			[Z["Molten Core"]] = true,
			[Z["Blackrock Spire"]] = true,
		}},
    [Z["Blackrock Mountain"]] = {low=42, high=54, instances={
			[Z["Blackrock Depths"]] = true,
			[Z["Blackwing Lair"]] = true,
			[Z["Molten Core"]] = true,
			[Z["Blackrock Spire"]] = true,
		}},
    [Z["Deadwind Pass"]] = {low=55, high=60},
    [Z["Blasted Lands"]] = {low=45, high=55},
    [Z["Burning Steppes"]] = {low=50, high=58, instances={
			[Z["Blackrock Depths"]] = true,
			[Z["Blackwing Lair"]] = true,
			[Z["Molten Core"]] = true,
			[Z["Blackrock Spire"]] = true,
		}},
    [Z["Western Plaguelands"]] = {low=51, high=58, instances=Z["Scholomance"]},
    [Z["Eastern Plaguelands"]] = {low=53, high=60, instances={
			[Z["Stratholme"]] = true,
			[Z["Naxxramas"]] = true,
		}},
    [Z["The Deadmines"]] = {low=isWestern and 17 or 15, high=isWestern and 26 or 20, groupSize=5, faction="Alliance", type="Instance"},
    [Z["Shadowfang Keep"]] = {low=isWestern and 22 or 18, high=isWestern and 30 or 25, groupSize=5, faction="Horde", type="Instance"},
    [Z["The Stockade"]] = {low=isWestern and 24 or 23, high=isWestern and 32 or 26, groupSize=5, faction="Alliance", type="Instance"},
    [Z["Gnomeregan"]] = {low=isWestern and 29 or 24, high=isWestern and 38 or 33, groupSize=5, faction="Alliance", type="Instance"},
    [Z["Scarlet Monastery"]] = {low=isWestern and 34 or 30, high=isWestern and 45 or 40, groupSize=5, faction="Horde", type="Instance"},
    [Z["Uldaman"]] = {low=isWestern and 41 or 35, high=isWestern and 51 or 45, groupSize=5, type="Instance"},
    [Z["The Temple of Atal'Hakkar"]] = {low=isWestern and 50 or 44, high=isWestern and 60 or 50, groupSize=5, type="Instance"},
    [Z["Blackrock Depths"]] = {low=isWestern and 52 or 48, high=isWestern and 60 or 56, groupSize=5, type="Instance"},
    [Z["Blackrock Spire"]] = {low=isWestern and 55 or 53, high=60, groupSize=10, type="Instance"},
    [Z["Scholomance"]] = {low=58, high=60, groupSize=5, type="Instance"},
    [Z["Stratholme"]] = {low=isWestern and 58 or 55, high=60, groupSize=5, type="Instance"},
    [Z["Blackwing Lair"]] = {low=60, high=62, groupSize=40, type="Instance"},
    [Z["Molten Core"]] = {low=60, high=62, groupSize=40, type="Instance"},
    [Z["Zul'Gurub"]] = {low=60, high=62, groupSize=20, type="Instance"},
    [Z["Naxxramas"]] = {low=60, high=70, groupSize=40, type="Instance"},
    [Z["Darnassus"]] = {faction="Alliance", type="City"},
    [Z["Hyjal"]] = {},
    [Z["Moonglade"]] = {},
    [Z["Orgrimmar"]] = {faction="Horde", type="City", instances=Z["Ragefire Chasm"]},
    [Z["Thunder Bluff"]] = {faction="Horde", type="City"},
    [Z["Durotar"]] = {low=1, high=10, faction="Horde", instances=Z["Ragefire Chasm"]},
    [Z["Mulgore"]] = {low=1, high=10, faction="Horde"},
    [Z["Teldrassil"]] = {low=1, high=10, faction="Alliance"},
    [Z["Darkshore"]] = {low=10, high=20, faction="Alliance"},
    [Z["The Barrens"]] = {low=10, high=25, faction="Horde", instances={
			[Z["Razorfen Kraul"]] = true,
			[Z["Wailing Caverns"]] = true,
			[Z["Razorfen Downs"]] = true,
			[Z["Warsong Gulch"]] = isHorde and true or nil,
		}},
    [Z["Stonetalon Mountains"]] = {low=15, high=27},
    [Z["Ashenvale"]] = {low=18, high=30, instances={
			[Z["Blackfathom Deeps"]] = true,
			[Z["Warsong Gulch"]] = not isHorde and true or nil,
		}},
    [Z["Thousand Needles"]] = {low=25, high=35},
    [Z["Desolace"]] = {low=30, high=40, instances=Z["Maraudon"]},
    [Z["Dustwallow Marsh"]] = {low=35, high=45, instances=Z["Onyxia's Lair"]},
    [Z["Feralas"]] = {low=40, high=50, instances=Z["Dire Maul"]},
    [Z["Tanaris"]] = {low=40, high=50, instances={
			[Z["Zul'Farrak"]] = true,
			[Z["Caverns of Time"]] = expansion and true or nil,
		}},
    [Z["Azshara"]] = {low=45, high=55},
    [Z["Felwood"]] = {low=48, high=55},
    [Z["Un'Goro Crater"]] = {low=48, high=55},
    [Z["Silithus"]] = {low=55, high=60, instances={
			[Z["Ahn'Qiraj"]] = true,
			[Z["Ruins of Ahn'Qiraj"]] = true,
		}},
    [Z["Winterspring"]] = {low=55, high=60},
    [Z["Ragefire Chasm"]] = {low=13, high=isWestern and 18 or 15, groupSize=5, faction="Horde", type="Instance"},
    [Z["Wailing Caverns"]] = {low=isWestern and 17 or 15, high=isWestern and 24 or 21, groupSize=5, faction="Horde", type="Instance"},
    [Z["Blackfathom Deeps"]] = {low=isWestern and 24 or 20, high=isWestern and 32 or 27, groupSize=5, type="Instance"},
    [Z["Razorfen Kraul"]] = {low=isWestern and 29 or 25, high=isWestern and 38 or 35, groupSize=5, type="Instance"},
    [Z["Razorfen Downs"]] = {low=isWestern and 37 or 35, high=isWestern and 46 or 40, groupSize=5, type="Instance"},
    [Z["Zul'Farrak"]] = {low=isWestern and 44 or 43, high=isWestern and 54 or 47, groupSize=5, type="Instance"},
    [Z["Maraudon"]] = {low=isWestern and 46 or 40, high=isWestern and 55 or 49, groupSize=5, type="Instance"},
    [Z["Dire Maul"]] = {low=56, high=60, groupSize=5, type="Instance"},
    [Z["Onyxia's Lair"]] = {low=60, high=62, groupSize=40, type="Instance"},
    [Z["Ahn'Qiraj"]] = {low=60, high=65, groupSize=40, type="Instance"},
    [Z["Ruins of Ahn'Qiraj"]] = {low=60, high=65, groupSize=20, type="Instance"},
}
local lows,highs,types,instances,groupSizes,factions = {},{},{},{},{},{}
for k,v in pairs(zones) do
    lows[k],highs[k],types[k],instances[k],groupSizes[k],factions[k] = v.low or 0,v.high or 0,v.type or "Zone",v.instances,v.groupSize,v.faction
end
local math_mod = math.fmod or math.mod
local MAX_PLAYER_LEVEL = 60
function Tourist:GetLevel(zone)
    local playerLevel = UnitLevel("player")

	if types[zone] == "Battleground" then
		if zone == Z["Alterac Valley"] then
			if playerLevel <= 60 then
				return 51, 60
			else
				return 61, 70
			end
		elseif playerLevel >= MAX_PLAYER_LEVEL then
			return MAX_PLAYER_LEVEL, MAX_PLAYER_LEVEL
		elseif playerLevel >= 60 then
			return 60, 69
		elseif playerLevel >= 50 then
			return 50, 59
		elseif playerLevel >= 40 then
			return 40, 49
		elseif playerLevel >= 30 then
			return 30, 39
		elseif playerLevel >= 20 or zone == Z["Arathi Basin"] then
			return 20, 29
		else
			return 10, 19
		end
	end
	return lows[zone], highs[zone]
end
function Tourist:GetLevelColor(zone)
    local playerLevel = UnitLevel("player")

	if types[zone] == "Battleground" then
		if (playerLevel < 51 and zone == Z["Alterac Valley"]) or (playerLevel < 20 and zone == Z["Arathi Basin"]) or (playerLevel < 10 and zone == Z["Warsong Gulch"]) then
			return 1, 0, 0
		end
		local playerLevel = playerLevel
		if zone == Z["Alterac Valley"] then
			playerLevel = playerLevel - 1
		end
		if playerLevel == MAX_PLAYER_LEVEL then
			return 1, 1, 0
		end
		playerLevel = math_mod(playerLevel, 10)
		if playerLevel <= 5 then
			return 1, playerLevel / 10, 0
		elseif playerLevel <= 7 then
			return 1, (playerLevel - 3) / 4, 0
		else
			return (9 - playerLevel) / 2, 1, 0
		end
	end
	local low, high = lows[zone], highs[zone]
	
	if low <= 0 and high <= 0 then
		-- City
		return 1, 1, 1
	elseif playerLevel == low and playerLevel == high then
		return 1, 1, 0
	elseif playerLevel <= low - 3 then
		return 1, 0, 0
	elseif playerLevel <= low then
		return 1, (playerLevel - low - 3) / -6, 0
	elseif playerLevel <= (low + high) / 2 then
		return 1, (playerLevel - low) / (high - low) + 0.5, 0
	elseif playerLevel <= high then
		return 2 * (playerLevel - high) / (low - high), 1, 0
	elseif playerLevel <= high + 3 then
		local num = (playerLevel - high) / 6
		return num, 1 - num, num
	else
		return 0.5, 0.5, 0.5
	end
end
function Tourist:GetFactionColor(zone)

	if factions[zone] == (isHorde and "Alliance" or "Horde") then
		return 1, 0, 0
	elseif factions[zone] == (isHorde and "Horde" or "Alliance") then
		return 0, 1, 0
	else
		return 1, 1, 0
	end
end
local function retNil() return nil end
local function retOne(object, state)
	if state == object then
		return nil
	else
		return object
	end
end

local function retNormal(t, position)
	return (next(t, position))
end

function Tourist:IterateZoneInstances(zone)

	
	local inst = instances[zone]
	
	if not inst then
		return retNil
	elseif type(inst) == "table" then
		return retNormal, inst, nil
	else
		return retOne, inst, nil
	end
end

function Tourist:DoesZoneHaveInstances(zone)

	return instances[zone] and true or false
end
function Tourist:IsZoneOrInstance(zone)

	local t = types[zone]
	return t and t ~= "Transport"
end
function Tourist:GetInstanceGroupSize(instance)

	
	return groupSizes[instance] or 0
end

local L = {["%d-man"] = GetLocale()=="zhCN" and "%d人" or "%d-man"}
local ZoneInfo = {}
local lua51 = loadstring("return function(...) return ... end") and true or false

local table_setn = lua51 and function() end or table.setn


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
				levelText = string.format(" |cff%02x%02x%02x[%d]|r", r * 255, g * 255, b * 255, high)
			else
				levelText = string.format(" |cff%02x%02x%02x[%d-%d]|r", r * 255, g * 255, b * 255, low, high)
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
							table.insert(t, string.format("|cff%02x%02x%02x%s|r |cff%02x%02x%02x[%d]|r " .. L["%d-man"], r1 * 255, g1 * 255, b1 * 255, instance, r2 * 255, g2 * 255, b2 * 255, high, groupSize))
						else
							table.insert(t, string.format("|cff%02x%02x%02x%s|r |cff%02x%02x%02x[%d]|r", r1 * 255, g1 * 255, b1 * 255, instance, r2 * 255, g2 * 255, b2 * 255, high))
						end
					else
						if groupSize > 0 then
							table.insert(t, string.format("|cff%02x%02x%02x%s|r |cff%02x%02x%02x[%d-%d]|r " .. L["%d-man"], r1 * 255, g1 * 255, b1 * 255, instance, r2 * 255, g2 * 255, b2 * 255, low, high, groupSize))
						else
							table.insert(t, string.format("|cff%02x%02x%02x%s|r |cff%02x%02x%02x[%d-%d]|r", r1 * 255, g1 * 255, b1 * 255, instance, r2 * 255, g2 * 255, b2 * 255, low, high))
						end
					end
				end
				self.frame.text:SetText(table.concat(t, "\n"))
				for k in pairs(t) do
					t[k] = nil
				end
				table_setn(t, 0)
			end
		else
			lastZone = nil
			self.frame.text:SetText("")
		end
	elseif not zone then
		lastZone = nil
		self.frame.text:SetText("")
	end
	
	local mapFileName = GetMapInfo()
	if mapFileName == "Undercity" or mapFileName == "Ironforge" then
		self.frame.text:SetText("")
	end
end

ZoneInfo:OnEnable()
