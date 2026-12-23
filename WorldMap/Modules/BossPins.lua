-- Fixed Atlas boss markers. Coordinates measured on the original 512x512 BLP.
local data = {
 ["Instance:BlackwingLair"] = {
  {259,330,"狂野的拉佐格尔"},
  {164,336,"堕落的瓦拉斯塔兹"},
  {383,209,"勒什雷尔"},
  {66,237,"费尔默"},
  {58,153,"埃博诺克"},
  {101,154,"弗莱格尔"},
  {176,207,"克洛玛古斯"},
  {276,57,"奈法利安"},
 },
}
local pins={}
local function create(i,surface)
 local name="WorldMapBossPin"..i
 local p=CreateFrame("Button",name,surface)
 p.worldMapBossPin=true
 p:SetWidth(24) p:SetHeight(24)
 p:EnableMouse(true)
 local icon=p:CreateTexture(name.."Icon","ARTWORK")
 icon:SetTexture("Interface\\TutorialFrame\\TutorialFrame-QuestionMark")
 icon:SetAllPoints(p)
 return p
end
local function refresh()
 local surface,key=WorldMap_GetInstancePinSurface()
 local rows=surface and data[key]
 local count=rows and table.getn(rows) or 0
 for i=1,count do
  local row=rows[i]
  local p=pins[i]
  if not p then p=create(i,surface) pins[i]=p end
  if p:GetParent()~=surface then p:SetParent(surface) end
  p.record={row[3]}
  p:SetFrameLevel(surface:GetFrameLevel()+4)
  p:ClearAllPoints()
  p:SetPoint("CENTER",surface,"TOPLEFT",row[1]/512*surface:GetWidth(),-row[2]/512*surface:GetHeight())
  p:Show()
 end
 for i=count+1,table.getn(pins) do pins[i]:Hide() end
end
local watcher=CreateFrame("Frame",nil,WorldMapFrame)
watcher:SetScript("OnUpdate",refresh)
watcher:SetScript("OnHide",function()
 for _,p in ipairs(pins) do p:Hide() end
end)
