-- Standalone adapters for the original SpellTimer call contracts.
local pending={}
local scheduler=CreateFrame("Frame")
scheduler:Hide()
function SpellTimer_DelayCall(fn,delay,...)
 table.insert(pending,{fn=fn,at=GetTime()+delay,args=arg})
 scheduler:Show()
end
scheduler:SetScript("OnUpdate",function()
 local now=GetTime()
 for i=table.getn(pending),1,-1 do
  local job=pending[i]
  if now>=job.at then
   table.remove(pending,i)
   local fn=job.fn
   if type(fn)=="string" then fn=getglobal(fn) end
   fn(unpack(job.args))
  end
 end
 if table.getn(pending)==0 then scheduler:Hide() end
end)
local tooltip=CreateFrame("GameTooltip","SpellTimerStandaloneTooltip",UIParent,"GameTooltipTemplate")
tooltip:Hide()
local cache={}
local events=CreateFrame("Frame")
events:RegisterEvent("LEARNED_SPELL_IN_TAB")
events:RegisterEvent("SPELLS_CHANGED")
events:SetScript("OnEvent",function() cache={} end)
function SpellTimer_GetSpellInfoFromName(name,rank)
 local key=name..":"..tostring(rank)
 if cache[key] then local v=cache[key]; return v[1],v[2],v[3],v[4],v[5],v[6],v[7] end
 local best,bestRank,sub
 local pattern="Rank (%d+)"
 if GetLocale()=="zhCN" then pattern="等级 (%d+)" elseif GetLocale()=="zhTW" then pattern="等級 (%d+)" end
 for tab=1,GetNumSpellTabs() do
  local _,_,offset,count=GetSpellTabInfo(tab)
  for i=offset+1,offset+count do
   local n,s=GetSpellName(i,BOOKTYPE_SPELL)
   if n==name then
    local _,_,r=string.find(s or "",pattern)
    r=tonumber(r)
    if not best or (r and r>(bestRank or 0)) then best,bestRank,sub=i,r,s end
    if r==rank or not r then best,bestRank,sub=i,r,s; break end
   end
  end
  if best and (bestRank==rank or not bestRank) then break end
 end
 if not best then return end
 tooltip:SetOwner(UIParent,"ANCHOR_NONE")
 tooltip:ClearAllPoints()
 tooltip:SetPoint("TOPLEFT",UIParent,"BOTTOMRIGHT",5,-5)
 tooltip:ClearLines()
 tooltip:SetSpell(best,BOOKTYPE_SPELL)
 tooltip:Show()
 local desc=""
 for i=1,tooltip:NumLines() do
  local l=getglobal("SpellTimerStandaloneTooltipTextLeft"..i)
  local r=getglobal("SpellTimerStandaloneTooltipTextRight"..i)
  local a=l and l:GetText() or ""
  local b=r and r:GetText() or ""
  if b~="" then a=a.."<t>"..b end
  if a~="" then desc=desc..a.."<n>" end
 end
 tooltip:Hide()
 local instant=string.find(desc,"<n>瞬发") and 1 or nil
 local texture=GetSpellTexture(best,BOOKTYPE_SPELL)
 cache[key]={best,BOOKTYPE_SPELL,sub,bestRank,texture,desc,instant}
 return best,BOOKTYPE_SPELL,sub,bestRank,texture,desc,instant
end
function SpellTimer_EnableControl(b)
 b:Enable()
 getglobal(b:GetName().."Text"):SetTextColor(1,0.82,0)
 b.disabled=nil
end
function SpellTimer_DisableControl(b)
 b:Disable()
 getglobal(b:GetName().."Text"):SetTextColor(0.5,0.5,0.5)
 b.disabled=1
end
function SpellTimer_RegisterSettings()
 local init=CreateFrame("Frame")
 init:RegisterEvent("PLAYER_LOGIN")
 init:SetScript("OnEvent",function()
  local texture="Interface\\Icons\\INV_Misc_PocketWatch_01"
  if ModManagement_RegisterMod then
   SpellTimerOptionFrame:SetParent(ModManagementFrame)
   SpellTimerOptionFrame:ClearAllPoints()
   SpellTimerOptionFrame:SetFrameStrata(ModManagementFrame:GetFrameStrata())
   SpellTimerOptionFrame:SetFrameLevel(ModManagementFrameLogoFrame:GetFrameLevel()+1)
   ModManagement_RegisterMod("SpellTimer",texture,"法术计时","",nil,{frame="SpellTimerOptionFrame",offsetx=285,offsety=-70})
  else
   local panel=CreateFrame("Frame","SpellTimerStandaloneSettings",UIParent)
   panel:SetWidth(300); panel:SetHeight(310)
   panel:SetPoint("CENTER",UIParent,"CENTER",0,0)
   panel:SetFrameStrata("DIALOG"); panel:EnableMouse(1)
   panel:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",tile=true,tileSize=32,edgeSize=32,insets={left=8,right=8,top=8,bottom=8}})
   local close=CreateFrame("Button","SpellTimerStandaloneClose",panel,"UIPanelCloseButton")
   close:SetPoint("TOPRIGHT",panel,"TOPRIGHT",-5,-5)
   close:SetScript("OnClick",function() panel:Hide() end)
   SpellTimerOptionFrame:SetParent(panel)
   SpellTimerOptionFrame:ClearAllPoints()
   SpellTimerOptionFrame:SetPoint("TOPLEFT",panel,"TOPLEFT",15,-25)
   SpellTimerOptionFrame:Show()
   panel:Hide()
   local icon=LittleFeature_CreateMapButton("SpellTimer",texture,"法术计时")
   LittleFeature_EnableMapPosition(icon,SpellTimer_Config,225)
   icon:SetScript("OnClick",function() if panel:IsShown() then panel:Hide() else panel:Show() end end)
  end
 end)
end
