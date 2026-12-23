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
  {34,207,"大元素师克里希克"},
  {342,360,"入口"},
  {336,327,"通道 B"},
  {204,482,"通道 B"},
  {240,252,"通道 C"},
  {94,274,"通道 C"},
 },
}
local pins={}
local lastSurface,lastKey,lastWidth,lastHeight
local function create(i,surface)
 local name="WorldMapBossPin"..i
 local p=CreateFrame("Button",name,surface)
 p.worldMapBossPin=true
 p:SetWidth(32) p:SetHeight(32)
 p:EnableMouse(true)
 local icon=p:CreateTexture(name.."Icon","ARTWORK")
 icon:SetTexture("Interface\\TutorialFrame\\TutorialFrame-QuestionMark")
 icon:SetWidth(32) icon:SetHeight(32)
 icon:SetPoint("CENTER",p,"CENTER",0,0)
 WorldMap_BindFixedPin(p,icon)
 return p
end
local function refresh()
 local surface,key=WorldMap_GetInstancePinSurface()
 local width=surface and surface:GetWidth()
 local height=surface and surface:GetHeight()
 if surface==lastSurface and key==lastKey and width==lastWidth and height==lastHeight then return end
 lastSurface,lastKey,lastWidth,lastHeight=surface,key,width,height
 local rows=surface and data[key]
 local count=rows and table.getn(rows) or 0
 for i=1,count do
  local row=rows[i]
  local p=pins[i]
  if not p then p=create(i,surface) pins[i]=p end
  if p:GetParent()~=surface then p:SetParent(surface) end
  local record=WorldMap_GetFixedPinRecord(key,i,row[3])
  if p.record~=record then p.last=nil end
  p.record=record
  p:SetFrameLevel(surface:GetFrameLevel()+4)
  p:ClearAllPoints()
  p:SetPoint("CENTER",surface,"TOPLEFT",record.x and record.x*width or row[1]/512*width+10,record.y and -record.y*height or -row[2]/512*height+12)
  p:Show()
 end
 for i=count+1,table.getn(pins) do pins[i]:Hide() end
end
local watcher=CreateFrame("Frame",nil,WorldMapFrame)
watcher:SetScript("OnUpdate",refresh)
watcher:SetScript("OnHide",function()
 lastSurface,lastKey,lastWidth,lastHeight=nil,nil,nil,nil
 for _,p in ipairs(pins) do p:Hide() end
end)
