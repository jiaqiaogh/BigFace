-- Original Atlas textures; no external library.
local maps = {}
local entry = {"RagefireChasm"}
maps["怒焰裂谷"] = entry
maps["Ragefire Chasm"] = entry
local entry = {"TheDeadmines"}
maps["死亡矿井"] = entry
maps["The Deadmines"] = entry
local entry = {"WailingCaverns"}
maps["哀嚎洞穴"] = entry
maps["Wailing Caverns"] = entry
local entry = {"ShadowfangKeep"}
maps["影牙城堡"] = entry
maps["Shadowfang Keep"] = entry
local entry = {"BlackfathomDeeps"}
maps["黑暗深渊"] = entry
maps["Blackfathom Deeps"] = entry
local entry = {"TheStockade"}
maps["暴风城监狱"] = entry
maps["The Stockade"] = entry
local entry = {"Gnomeregan"}
maps["诺莫瑞根"] = entry
maps["Gnomeregan"] = entry
local entry = {"RazorfenKraul"}
maps["剃刀沼泽"] = entry
maps["Razorfen Kraul"] = entry
local entry = {"RazorfenDowns"}
maps["剃刀高地"] = entry
maps["Razorfen Downs"] = entry
local entry = {"ScarletMonastery"}
maps["血色修道院"] = entry
maps["Scarlet Monastery"] = entry
local entry = {"Uldaman"}
maps["奥达曼"] = entry
maps["Uldaman"] = entry
local entry = {"ZulFarrak"}
maps["祖尔法拉克"] = entry
maps["Zul'Farrak"] = entry
local entry = {"Maraudon"}
maps["玛拉顿"] = entry
maps["Maraudon"] = entry
local entry = {"TheSunkenTemple"}
maps["阿塔哈卡神庙"] = entry
maps["The Temple of Atal'Hakkar"] = entry
local entry = {"BlackrockDepths"}
maps["黑石深渊"] = entry
maps["Blackrock Depths"] = entry
local entry = {"BlackrockSpireLower","BlackrockSpireUpper"}
maps["黑石塔"] = entry
maps["Blackrock Spire"] = entry
local entry = {"DireMaulEast","DireMaulWest","DireMaulNorth"}
maps["厄运之槌"] = entry
maps["Dire Maul"] = entry
local entry = {"Scholomance"}
maps["通灵学院"] = entry
maps["Scholomance"] = entry
local entry = {"Stratholme"}
maps["斯坦索姆"] = entry
maps["Stratholme"] = entry
local entry = {"MoltenCore"}
maps["熔火之心"] = entry
maps["Molten Core"] = entry
local entry = {"BlackwingLair"}
maps["黑翼之巢"] = entry
maps["Blackwing Lair"] = entry
local entry = {"OnyxiasLair"}
maps["奥妮克希亚的巢穴"] = entry
maps["Onyxia's Lair"] = entry
local entry = {"ZulGurub"}
maps["祖尔格拉布"] = entry
maps["Zul'Gurub"] = entry
local entry = {"TheRuinsofAhnQiraj"}
maps["安其拉废墟"] = entry
maps["Ruins of Ahn'Qiraj"] = entry
local entry = {"TheTempleofAhnQiraj"}
maps["安其拉"] = entry
maps["Ahn'Qiraj"] = entry
local entry = {"Naxxramas"}
maps["纳克萨玛斯"] = entry
maps["Naxxramas"] = entry
maps["沉没的神庙"] = maps["阿塔哈卡神庙"]
maps["Sunken Temple"] = maps["阿塔哈卡神庙"]
maps["安其拉神殿"] = maps["安其拉"]

-- Reuse the native map window, button and detail frame.
local surface = CreateFrame("Frame", "WorldMapInstanceSurface", WorldMapDetailFrame)
surface:EnableMouse(false)
surface:SetPoint("CENTER",WorldMapDetailFrame,"CENTER",0,0)
surface:Hide()
local image = surface:CreateTexture("WorldMapInstanceTexture", "OVERLAY")
image:SetAllPoints(surface)
image:Hide()
local current,index,zoneName,saved
local category,manual,lastDetected
local groups = {
 {name="东部王国副本", rows={
 {"奥达曼","Uldaman"},{"影牙城堡","ShadowfangKeep"},{"斯坦索姆","Stratholme"},{"死亡矿井","TheDeadmines"},{"熔火之心","MoltenCore"},{"监狱","TheStockade"},{"祖尔格拉布","ZulGurub"},{"纳克萨玛斯","Naxxramas"},{"血色修道院","ScarletMonastery"},{"诺莫瑞根","Gnomeregan"},{"通灵学院","Scholomance"},{"阿塔哈卡神庙","TheSunkenTemple"},{"黑石塔 (上层)","BlackrockSpireUpper"},{"黑石塔 (下层)","BlackrockSpireLower"},{"黑石深渊","BlackrockDepths"},{"黑翼之巢","BlackwingLair"}}},
 {name="卡利姆多副本", rows={
 {"剃刀沼泽","RazorfenKraul"},{"剃刀高地","RazorfenDowns"},{"厄运之槌 (东区)","DireMaulEast"},{"厄运之槌 (北区)","DireMaulNorth"},{"厄运之槌 (西区)","DireMaulWest"},{"哀嚎洞穴","WailingCaverns"},{"奥妮克希亚的巢穴","OnyxiasLair"},{"安其拉废墟","TheRuinsofAhnQiraj"},{"安其拉神殿","TheTempleofAhnQiraj"},{"怒焰裂谷","RagefireChasm"},{"玛拉顿","Maraudon"},{"祖尔法拉克","ZulFarrak"},{"黑暗深渊","BlackfathomDeeps"}}},
 {name="战场地图", rows={{"奥特兰克山谷 (北部)","AlteracValleyNorth"},{"奥特兰克山谷 (南部)","AlteracValleySouth"},{"战歌峡谷","WarsongGulch"},{"阿拉希盆地","ArathiBasin"}}}
}
maps["奥特兰克山谷"]={"AlteracValleyNorth","AlteracValleySouth"}
maps["Alterac Valley"]=maps["奥特兰克山谷"]
maps["战歌峡谷"]={"WarsongGulch"}
maps["Warsong Gulch"]=maps["战歌峡谷"]
maps["阿拉希盆地"]={"ArathiBasin"}
maps["Arathi Basin"]=maps["阿拉希盆地"]
local byTexture={}
for g,group in ipairs(groups) do
 for _,row in ipairs(group.rows) do byTexture[row[2]]={g,row[1]} end
end
local continent=WorldMapContinentDropDown
local region=WorldMapZoneDropDown
local function sync()
 local info=current and byTexture[current[index]]
 if not info then return end
 category=info[1]
 UIDropDownMenu_SetText(groups[category].name,continent)
 UIDropDownMenu_SetText(info[2],region)
end
local hidden = {}
local function mute(f)
 if f and f~=image and f.GetAlpha and f.SetAlpha then
  if hidden[f]==nil then hidden[f]=f:GetAlpha() end
  f:SetAlpha(0)
 end
end
local function restore()
 if not saved then return end
 surface:Hide() image:Hide()
 for f,alpha in pairs(hidden) do f:SetAlpha(alpha) end
 hidden={} saved=nil
end
local function draw()
 local size=math.min(WorldMapDetailFrame:GetWidth(),WorldMapDetailFrame:GetHeight(),WorldMapButton:GetWidth(),WorldMapButton:GetHeight())
 if size<=0 then return end
 saved=true
 surface:SetWidth(size) surface:SetHeight(size)
 surface:SetFrameLevel(WorldMapButton:GetFrameLevel()+1)
 surface:Show()
 for _,region in ipairs({WorldMapDetailFrame:GetRegions()}) do mute(region) end
 mute(WorldMapFrameAreaFrame)
 mute(WorldMapFrame.playerModel)
 mute(WorldMapButton.coords)
 for i=1,4 do mute(getglobal("WorldMapParty"..i)) end
 for i=1,40 do mute(getglobal("WorldMapRaid"..i)) end
 image:SetTexture("Interface\\AddOns\\WorldMap\\Maps\\"..current[index])
 image:Show()
 sync()
end
local function choose(g,row)
 category=g manual=true current={row[2]} index=1 zoneName=row[1]
 draw()
 CloseDropDownMenus()
end
local function nativeMode()
 restore() current=nil category=nil manual=true
end
-- Preserve native 1.12.1 dropdown initialization across OnShow refreshes.
local nativeContinentInitialize=WorldMapContinentsDropDown_Initialize
local nativeZoneInitialize=WorldMapZoneDropDown_Initialize
function WorldMapContinentsDropDown_Initialize()
 local add=UIDropDownMenu_AddButton
 local selectedID,selectedName,selectedValue=continent.selectedID,continent.selectedName,continent.selectedValue
 if category then continent.selectedID=nil continent.selectedName=nil continent.selectedValue=nil end
 UIDropDownMenu_AddButton=function(info,level)
  if category then info.checked=false end
  if info.func then
   local callback=info.func
   info.func=function() nativeMode() callback() end
  end
  return add(info,level)
 end
 local ok,err=pcall(nativeContinentInitialize)
 UIDropDownMenu_AddButton=add
 if not ok then
  continent.selectedID=selectedID continent.selectedName=selectedName continent.selectedValue=selectedValue
  error(err)
 end
 for g,group in ipairs(groups) do
  local id=g
  UIDropDownMenu_AddButton({text=group.name,checked=category==id,func=function() choose(id,groups[id].rows[1]) end})
 end
 if category then continent.selectedID=selectedID continent.selectedName=selectedName continent.selectedValue=selectedValue end
end
function WorldMapZoneDropDown_Initialize()
 if not category then return nativeZoneInitialize() end
 local g=category
 local selectedID,selectedName,selectedValue=region.selectedID,region.selectedName,region.selectedValue
 region.selectedID=nil region.selectedName=nil region.selectedValue=nil
 for _,row in ipairs(groups[g].rows) do
  local item=row
  UIDropDownMenu_AddButton({text=item[1],checked=current and current[index]==item[2],func=function() choose(g,item) end})
 end
 region.selectedID=selectedID region.selectedName=selectedName region.selectedValue=selectedValue
end
-- Call the existing 1.12.1 menu toggle, without creating new controls.
local function bindArrow(frame)
 local button=getglobal(frame:GetName().."Button")
 if button then
  button:SetScript("OnClick",function()
   ToggleDropDownMenu(1,nil,frame)
   PlaySound("igMainMenuOptionCheckBoxOn")
  end)
 end
end
bindArrow(continent)
bindArrow(region)

local function refresh()
 local zone=GetRealZoneText()
 local entry=maps[zone]
 if not entry then zone=GetZoneText() entry=maps[zone] end
 if not entry then zone=GetSubZoneText() entry=maps[zone] end
 if not WorldMapFrame:IsVisible() then return end
 if entry~=lastDetected then
  lastDetected=entry manual=nil
  if not entry then restore() current=nil category=nil end
 end
 if not manual then
  if not entry then return end
  if current~=entry then current=entry index=1 zoneName=zone end
 end
 if current then draw() end
end
function WorldMap_GetInstancePinSurface()
 if saved and current and WorldMapFrame:IsVisible() then return surface,"Instance:"..current[index] end
end
local watcher=CreateFrame("Frame",nil,WorldMapFrame)
watcher:SetScript("OnShow",function() manual=nil lastDetected=nil refresh() end)
local elapsed=0
watcher:SetScript("OnUpdate",function()
 elapsed=elapsed+(arg1 or 0)
 if elapsed>=0.25 then elapsed=0 refresh() end
end)
watcher:SetScript("OnHide",function() restore() current=nil category=nil manual=nil lastDetected=nil end)
watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
watcher:RegisterEvent("ZONE_CHANGED_NEW_AREA")
watcher:RegisterEvent("ZONE_CHANGED")
watcher:RegisterEvent("ZONE_CHANGED_INDOORS")
watcher:SetScript("OnEvent",refresh)
