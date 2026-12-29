-- Shared coordinate status and display color.
function MapMaster_HasCoordinates(r)
 return r and tonumber(r[2]) and tonumber(r[3]) and tonumber(r[4])
end
function MapMaster_CoordinateColor(r,list,highlight)
 if highlight then return 1,1,0 end
 if not MapMaster_HasCoordinates(r) then return .45,.45,.45 end
 for _,v in ipairs(list or {}) do
  if v~=r and v.zone==r.zone and MapMaster_HasCoordinates(v) and tonumber(v[2])==tonumber(r[2]) and tonumber(v[3])==tonumber(r[3]) and tonumber(v[4])==tonumber(r[4]) then return 0,1,0 end
 end
 return 1,1,1
end

-- Shared eight-character coordinate format for map marker saves.
function MapMaster_FormatCoordinate(value)
 if not tonumber(value) or not string.find(value,"^%-?%d+%.?%d*$") then return value end
 if string.len(value)>=8 then return string.sub(value,1,8) end
 if not string.find(value,"%.") then value=value.."." end
 if string.len(value)>=8 then return string.sub(value,1,8) end
 return value..string.rep("0",7-string.len(value)).."1"
end

-- Normalize existing saved coordinate records before any map or list reads them.
for _,groups in ipairs({MapMasterDB.world,MapMasterDB.atlas.fixed,MapMasterDB.atlas.custom}) do
 for _,records in pairs(groups) do
  if type(records)=="table" then
   for _,record in pairs(records) do
    if type(record)=="table" then
     for i=2,4 do
      if tonumber(record[i]) then record[i]=MapMaster_FormatCoordinate(tostring(record[i])) end
     end
    end
   end
  end
 end
end

-- Shared live formatting for pasted coordinates; normal typing remains editable.
function MapMaster_BindCoordinateInput(box)
 local previous=box:GetText() or ""
 local busy=false
 box:SetScript("OnTextChanged",function()
  local value=box:GetText() or ""
  if busy then previous=value return end
  local pasted=IsControlKeyDown() and value~=previous
  local multi=string.len(value)-string.len(previous)>1
  previous=value
  if not pasted and not multi then return end
  local formatted=MapMaster_FormatCoordinate(value)
  if formatted~=value then
   busy=true
   box:SetText(formatted)
   busy=false
   previous=formatted
  end
 end)
end

-- Shared XYZ paste box for both map editors.
function MapMaster_CreateCoordinatePaste(editor,fields,name,y)
 local label=editor:CreateFontString(nil,"OVERLAY","GameFontNormal")
 label:SetPoint("TOPLEFT",editor,"TOPLEFT",18,y)
 label:SetText("粘贴")
 local box=CreateFrame("EditBox",name,editor,"InputBoxTemplate")
 box:SetWidth(155) box:SetHeight(23)
 box:SetPoint("LEFT",label,"RIGHT",12,0)
 box:SetAutoFocus(false) box:SetMaxLetters(128)
 box:SetScript("OnEscapePressed",function() editor:Hide() end)
 box:SetScript("OnTextChanged",function()
  local value=string.gsub(box:GetText() or "","，",",")
  local _,_,x,y,z=string.find(value,"^%s*(%-?%d+%.?%d*)%s*,%s*(%-?%d+%.?%d*)%s*,%s*(%-?%d+%.?%d*)%s*$")
  if not x or not tonumber(x) or not tonumber(y) or not tonumber(z) then return end
  fields[2]:SetText(MapMaster_FormatCoordinate(x))
  fields[3]:SetText(MapMaster_FormatCoordinate(y))
  fields[4]:SetText(MapMaster_FormatCoordinate(z))
 end)
 return box
end

local function MapMaster_PreferSubZone(mapName)
 if mapName and mapName~="" and mapName==GetRealZoneText() then
  local sub=GetSubZoneText()
  if sub and sub~="" then return sub end
 end
 return mapName or ""
end

function MapMaster_GetMarkerMapName(atlasZone)
 if atlasZone then
  for _,source in ipairs({AtlasEK or {},AtlasKalimdor or {},AtlasBG or {},AtlasFP or {},AtlasDL or {},AtlasRE or {}}) do
   if source[atlasZone] then return MapMaster_PreferSubZone(source[atlasZone].ZoneName) end
  end
  return ""
 end
 local c,z=GetCurrentMapContinent(),GetCurrentMapZone()
 if c and c>0 and z and z>0 then
  local zones={GetMapZones(c)}
  return MapMaster_PreferSubZone(zones[z])
 end
 if c and c>0 then local continents={GetMapContinents()} return continents[c] or "" end
 return ""
end

-- Enter uses the existing save button action in either marker editor.
function MapMaster_BindMarkerEnter(fields,pasteBox,saveButton)
 local function submit() saveButton:Click() end
 for i=1,4 do fields[i]:SetScript("OnEnterPressed",submit) end
 pasteBox:SetScript("OnEnterPressed",submit)
end

-- Shared teleport execution used by WorldMap, Atlas and BossTeleport.
local lastClickTime = 0
local clickInterval = 1
function MapMaster_Teleport(record)
 local x,y,z=record[2],record[3],record[4]
 if not tonumber(x) or not tonumber(y) or not tonumber(z) then return end
 if type(x)~="string" or type(y)~="string" or type(z)~="string" or string.len(x)~=8 or string.len(y)~=8 or string.len(z)~=8 then
  DEFAULT_CHAT_FRAME:AddMessage("地图大师：坐标长度异常，请重新保存坐标。")
  return
 end
    local currentTime=GetTime()
    if currentTime-lastClickTime<clickInterval then
        DEFAULT_CHAT_FRAME:AddMessage("|cFFFF8000操作太快了|r")
        return
    end
    lastClickTime=currentTime
 local body='/run local f2=UIErrorsFrame;local p="X:'..x..',Y:'..y..',Z:'..z..'";f2:AddMessage("传送到>>"..p,1,.82,.2);ChatFrame1:AddMessage("传送到>>"..p,.5,.88,1)'
 local index=GetMacroIndexByName("传送")
 if not index or index==0 then CreateMacro("传送",234,body,nil) else EditMacro(index,"传送",234,body,nil) end
 index=GetMacroIndexByName("传送")
 if not index or index==0 then return end
 local name,icon,savedBody=GetMacroInfo(index)
 if savedBody~=body then return end
 PickupMacro(index) PlaceAction(36) ClearCursor() MultiBarRightButton12:Click()
end
