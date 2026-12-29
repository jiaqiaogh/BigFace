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

-- Shared eight-character coordinate format for the XYZ paste box.
function MapMaster_FormatCoordinate(value)
 if not tonumber(value) or not string.find(value,"^%-?%d+%.?%d*$") then return value end
 if string.len(value)>=8 then return string.sub(value,1,8) end
 if not string.find(value,"%.") then value=value.."." end
 if string.len(value)>=8 then return string.sub(value,1,8) end
 return value..string.rep("0",7-string.len(value)).."1"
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

-- Shared existing-coordinate picker for both marker editors.
function MapMaster_CreateExistingCoordinatePicker(editor,fields,name,scope,existingButton,nativeDropdown)
 local button=existingButton
 if not button then
  button=CreateFrame("Button",name,editor,"UIPanelButtonTemplate")
  button:SetWidth(108) button:SetHeight(24)
  button:SetPoint("BOTTOM",editor,"BOTTOM",57,43)
  button:SetText("使用其它坐标")
 end
 local function panel(width)
  local f=CreateFrame("Frame",nil,editor)
  f:SetWidth(width) f:SetHeight(32)
  f:SetFrameStrata("TOOLTIP") f:SetFrameLevel(editor:GetFrameLevel()+20)
  f:SetClampedToScreen(true) f:EnableMouse(true) f:EnableMouseWheel(true)
  f:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=16,edgeSize=12,insets={left=3,right=3,top=3,bottom=3}})
  f:SetBackdropColor(0,0,0,1)
  f.rows={} f.offset=0
  local bar=CreateFrame("Slider",nil,f)
  bar:SetOrientation("VERTICAL")
  bar:EnableMouse(true)
  bar:SetWidth(6)
  bar:SetPoint("TOPRIGHT",f,"TOPRIGHT",-4,-5)
  bar:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-4,5)
  bar:SetMinMaxValues(0,1) bar:SetValueStep(1)
  bar:SetFrameStrata("TOOLTIP")
  bar:SetFrameLevel(f:GetFrameLevel()+5)
  local track=bar:CreateTexture(nil,"BACKGROUND")
  track:SetAllPoints(bar) track:SetTexture(.22,.17,.08,.45)
  local thumb=bar:CreateTexture(nil,"ARTWORK")
  thumb:SetTexture(.68,.53,.25,.85) thumb:SetWidth(6) thumb:SetHeight(24)
  bar:SetThumbTexture(thumb)
  f.scrollbar=bar f.scrollthumb=thumb
  bar:Hide() f:Hide()
  return f
 end
 local first,second=panel(180),panel(420)
 local limit=16
 local outside=CreateFrame("Frame",nil,editor)
 outside:SetAllPoints(UIParent)
 outside:SetFrameStrata("TOOLTIP")
 outside:SetFrameLevel(first:GetFrameLevel()-1)
 outside:EnableMouse(true)
 outside:EnableKeyboard(true)
 outside:Hide()
 local function close()
  first:Hide() second:Hide() outside:Hide()
 end
 outside:SetScript("OnMouseDown",close)
 outside:SetScript("OnKeyDown",function() if arg1=="ESCAPE" then close() end end)
 outside:SetScript("OnHide",function() first:Hide() second:Hide() end)
 local function render(f,items,action)
  f.items=items f.action=action
  local n=table.getn(items)
  f.offset=math.max(0,math.min(f.offset,math.max(0,n-limit)))
  f:SetHeight(math.max(1,math.min(n,limit))*22+10)
  f.syncScroll=true
  if n>limit then
   f.scrollbar:SetMinMaxValues(0,n-limit)
   f.scrollthumb:SetHeight(math.max(18,(f:GetHeight()-10)*limit/n))
   f.scrollbar:SetValue(f.offset)
   f.scrollbar:Show()
  else f.scrollbar:Hide() end
  f.syncScroll=nil
  for i=1,limit do
   local row=f.rows[i]
   if not row then
    row=CreateFrame("Button",nil,f)
    row:SetHeight(22) row:SetWidth(f:GetWidth()-10)
    row:SetPoint("TOPLEFT",f,"TOPLEFT",5,-5-(i-1)*22)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    row.label=row:CreateFontString(nil,"OVERLAY","GameFontNormal")
    row.label:SetPoint("LEFT",row,"LEFT",4,0)
    row.label:SetJustifyH("LEFT")
    f.rows[i]=row
   end
   row:SetWidth(f:GetWidth()-(n>limit and 18 or 10))
   local item=items[f.offset+i]
   if item then
    row.label:SetText(item.label)
    row:SetScript("OnEnter",function() if f==first then action(item,row) end end)
    row:SetScript("OnClick",function() action(item,row) end)
    row:Show()
   else row:Hide() end
  end
 end
 for _,f in ipairs({first,second}) do
  f.scrollbar:SetScript("OnValueChanged",function()
   local menu=this:GetParent()
   if menu.syncScroll or not menu.items then return end
   local offset=math.floor(this:GetValue()+.5)
   if offset==menu.offset then return end
   if menu==first then second:Hide() end
   menu.offset=offset
   render(menu,menu.items,menu.action)
  end)
  f:SetScript("OnMouseWheel",function()
   if this==first then second:Hide() end
   this.offset=this.offset-arg1*3
   render(this,this.items,this.action)
  end)
 end
 local worldNames={Elwynn="艾尔文森林",Stormwind="暴风城",Ironforge="铁炉堡",Tanaris="塔纳利斯",Darnassis="达纳苏斯",Darnassus="达纳苏斯",DunMorogh="丹莫罗",Westfall="西部荒野",Redridge="赤脊山",Duskwood="暮色森林",LochModan="洛克莫丹",Wetlands="湿地",Tirisfal="提瑞斯法林地",Silverpine="银松森林",Hillsbrad="希尔斯布莱德丘陵",Alterac="奥特兰克山脉",Arathi="阿拉希高地",Stranglethorn="荆棘谷",SwampOfSorrows="悲伤沼泽",BlastedLands="诅咒之地",Badlands="荒芜之地",SearingGorge="灼热峡谷",BurningSteppes="燃烧平原",EasternPlaguelands="东瘟疫之地",WesternPlaguelands="西瘟疫之地",Hinterlands="辛特兰",DeadwindPass="逆风小径",Durotar="杜隆塔尔",Mulgore="莫高雷",Barrens="贫瘠之地",Ashenvale="灰谷",Darkshore="黑海岸",Teldrassil="泰达希尔",StonetalonMountains="石爪山脉",Desolace="凄凉之地",Feralas="菲拉斯",ThousandNeedles="千针石林",Dustwallow="尘泥沼泽",UnGoroCrater="安戈洛环形山",Silithus="希利苏斯",Felwood="费伍德森林",Winterspring="冬泉谷",Azshara="艾萨拉",Moonglade="月光林地",Orgrimmar="奥格瑞玛",ThunderBluff="雷霆崖",Undercity="幽暗城"}
 local function groups()
  local result={}
  local function add(label,records)
   local children={}
   for _,r in ipairs(records) do
    if MapMaster_HasCoordinates(r) then
     table.insert(children,{label=(r[1] or "")..":"..r[2]..","..r[3]..","..r[4],record=r})
    end
   end
   if table.getn(children)>0 then table.insert(result,{label=label.."  >",children=children}) end
  end
  local mode,selected=scope()
  local continents={GetMapContinents()}
  local function continentFor(label)
   for i=1,table.getn(continents) do
    for _,zoneName in ipairs({GetMapZones(i)}) do
     if zoneName==label then return i end
    end
   end
  end
  if mode=="player" then
   local current=(Atlas_GetFixedZoneText and Atlas_GetFixedZoneText()) or GetRealZoneText()
   selected=continentFor(GetRealZoneText())
   if selected then mode="world" else mode="instanceName" selected=current end
  end
  if mode=="world" then
   for zone,records in pairs(MapMasterDB.world) do
    if type(records)=="table" and continentFor(worldNames[zone] or zone)==selected then
     add(worldNames[zone] or zone,records)
    end
   end
   table.sort(result,function(a,b) return a.label<b.label end)
   return result
  end
  local used={}
  for _,source in ipairs({AtlasEK or {},AtlasKalimdor or {},AtlasBG or {},AtlasFP or {},AtlasDL or {},AtlasRE or {}}) do
   for zone,info in pairs(source) do
    if not used[zone] and ((mode=="atlas" and zone==selected) or (mode=="instanceName" and info.ZoneName==selected)) and (MapMaster_AtlasData[zone] or MapMasterDB.atlas.custom[zone]) then
     used[zone]=true
     local records={}
     local fixed=MapMasterDB.atlas.fixed[zone] or {}
     for i,row in ipairs(MapMaster_AtlasData[zone] or {}) do
      local r=fixed[i]
      if not r or (not r[2] and not r[3] and not r[4]) then r={row[3],row[4],row[5],row[6]} end
      table.insert(records,r)
     end
     for _,r in ipairs(MapMasterDB.atlas.custom[zone] or {}) do table.insert(records,r) end
     add(info.ZoneName or zone,records)
    end
   end
  end
  table.sort(result,function(a,b) return a.label<b.label end)
  return result
 end
 if nativeDropdown then
  local watcher=CreateFrame("Frame",nil,editor)
  local activeRow
  local function childrenFor(label)
   local children={}
   for zone,records in pairs(MapMasterDB.world) do
    if (worldNames[zone] or zone)==label and type(records)=="table" then
     for _,r in ipairs(records) do
      if MapMaster_HasCoordinates(r) then
       table.insert(children,{label=(r[1] or "")..":"..r[2]..","..r[3]..","..r[4],record=r})
      end
     end
    end
   end
   return children
  end
  local function clear()
   second:Hide() activeRow=nil
  end
  watcher:SetScript("OnUpdate",function()
   local list=DropDownList1
   local owner=UIDROPDOWNMENU_OPEN_MENU
   local open=list and list:IsVisible() and (owner==nativeDropdown or owner==nativeDropdown:GetName())
   if list and list:IsVisible() and not open then
    local _,anchor=list:GetPoint(1)
    open=anchor==nativeDropdown or anchor==getglobal(nativeDropdown:GetName().."Button")
   end
   local hovered
   for i=1,(UIDROPDOWNMENU_MAXBUTTONS or 32) do
    local row=getglobal("DropDownList1Button"..i)
    if row then
     if open and row:IsVisible() then
      local normalText=getglobal(row:GetName().."NormalText")
      local label=(normalText and normalText:GetText()) or row:GetText()
      local children=childrenFor(label)
      if not row.mapMasterArrow then
       local arrow=row:CreateTexture(nil,"OVERLAY")
       arrow:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
       arrow:SetWidth(12) arrow:SetHeight(12)
       arrow:SetPoint("RIGHT",row,"RIGHT",-4,0)
       row.mapMasterArrow=arrow
      end
      if table.getn(children)>0 then row.mapMasterArrow:SetVertexColor(1,.82,0) else row.mapMasterArrow:SetVertexColor(.45,.45,.45) end
      row.mapMasterArrow:Show()
      if MouseIsOver(row) then
       hovered=row
       if activeRow~=row then
        clear() activeRow=row
        if table.getn(children)>0 then
         second.offset=0
         second:ClearAllPoints()
         local right=row:GetRight()
         if right and right*row:GetEffectiveScale()+second:GetWidth()*second:GetEffectiveScale()>UIParent:GetWidth()*UIParent:GetEffectiveScale() then
          second:SetPoint("TOPRIGHT",row,"TOPLEFT",0,4)
         else second:SetPoint("TOPLEFT",row,"TOPRIGHT",0,4) end
         second:SetFrameLevel(list:GetFrameLevel()+20)
         second.scrollbar:SetFrameLevel(second:GetFrameLevel()+5)
         render(second,children,function(child)
          clear() CloseDropDownMenus() MapMaster_Teleport(child.record)
         end)
         second:Show()
        end
       end
      end
     elseif row.mapMasterArrow then row.mapMasterArrow:Hide() end
    end
   end
   if not open then clear()
   elseif second:IsShown() and (hovered or MouseIsOver(second)) then
    if UIDropDownMenu_StopCounting then UIDropDownMenu_StopCounting(list) end
   end
  end)
  return button
 end
 button:SetScript("OnClick",function()
  if first:IsShown() then close() return end
  first.offset=0
  first:ClearAllPoints() first:SetPoint("TOPLEFT",button,"BOTTOMLEFT",0,0)
  render(first,groups(),function(item,row)
   second.offset=0
   second:ClearAllPoints()
   local right=first:GetRight()
   if right and right+second:GetWidth()>UIParent:GetWidth()*UIParent:GetEffectiveScale()/second:GetEffectiveScale() then
    second:SetPoint("TOPRIGHT",row,"TOPLEFT",-5,5)
   else second:SetPoint("TOPLEFT",row,"TOPRIGHT",5,5) end
   render(second,item.children,function(child)
    local r=child.record
    close()
    if fields then
     fields[2]:SetText(r[2]) fields[3]:SetText(r[3]) fields[4]:SetText(r[4])
    else MapMaster_Teleport(r) end
   end)
   second:Show()
  end)
  outside:Show()
  first:Show()
 end)
 return button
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
