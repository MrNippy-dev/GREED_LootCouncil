local current, selected, mode = nil, 0, "damage"
local roster, pets = {}, {}
local demo, demoButton
local function history()
 GREEDLootDB=GREEDLootDB or {}
 GREEDLootDB.raidStats=GREEDLootDB.raidStats or {}
 return GREEDLootDB.raidStats
end
local function scan()
 wipe(roster); wipe(pets)
 local function add(u,p)
  local g=UnitGUID(u)
  if g then local _,class=UnitClass(u); roster[g]={name=UnitName(u),class=class}; local pg=UnitGUID(p); if pg then pets[pg]=g end end
 end
 add("player","pet")
 if IsInRaid() then for i=1,GetNumGroupMembers() do add("raid"..i,"raidpet"..i) end
 else for i=1,GetNumGroupMembers() do add("party"..i,"partypet"..i) end end
end
local f=CreateFrame("Frame","GREEDRaidStatisticsFrame",UIParent,"BackdropTemplate")
f:SetSize(680,520); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing)
f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1}); f:SetBackdropColor(.08,.09,.11,1); f:SetBackdropBorderColor(.79,.64,.39,1)
if UISpecialFrames then table.insert(UISpecialFrames,"GREEDRaidStatisticsFrame") end
local function label(parent,txt,x,y)
 local t=parent:CreateFontString(nil,"OVERLAY","GameFontNormal"); t:SetPoint("TOPLEFT",x,y); t:SetText(txt); return t
end
local function button(txt,x,y,w,fn)
 local b=CreateFrame("Button",nil,f,"BackdropTemplate"); b:SetSize(w,28); b:SetPoint("TOPLEFT",x,y)
 b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 local function paint(hover) local active=b.mode and b.mode==mode; b:SetBackdropColor(active and .23 or .12,active and .19 or .13,active and .12 or .16,1); b:SetBackdropBorderColor(.79,.64,.39,(hover or active) and 1 or .45) end
 local text=b:CreateFontString(nil,"OVERLAY","GameFontNormal"); text:SetPoint("CENTER"); text:SetText(txt); text:SetTextColor(.92,.78,.52)
 b.paint=paint; b:SetScript("OnEnter",function() paint(true) end); b:SetScript("OnLeave",function() paint(false) end); b:SetScript("OnClick",fn); paint(false); return b
end
label(f,"GREED / WOW FOREVER",16,-12):SetTextColor(.79,.64,.39)
local title=label(f,"Raid Statistics",16,-32); local font=title:GetFont(); if font then title:SetFont(font,22,"OUTLINE"); title:SetTextColor(.92,.78,.52) end
button("X",638,-12,30,function() f:Hide() end)
local summary=label(f,"",16,-102)
local encounter=label(f,"",120,-76); encounter:SetWidth(430); encounter:SetJustifyH("CENTER")
local scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate"); scroll:SetPoint("TOPLEFT",16,-180); scroll:SetPoint("BOTTOMRIGHT",-32,45)
local content=CreateFrame("Frame",nil,scroll); content:SetSize(620,1); scroll:SetScrollChild(content)
local rows={}
local damageTab,healingTab
local empty=label(f,"No encounter data yet",0,0); empty:ClearAllPoints(); empty:SetPoint("CENTER",f,"CENTER",0,-35); empty:SetTextColor(.65,.66,.69)
local footer=label(f,"Developed by Mr Nippy",16,-493); footer:SetTextColor(.55,.56,.59)
local header=label(f,"PLAYER",24,-153); header:SetTextColor(.72,.65,.49)
local metric=label(f,"TOTAL  /  PER SECOND",480,-153); metric:SetTextColor(.72,.65,.49)
local function render()
 local hist=history(); local e=demo or (selected==0 and current or hist[selected])
 if not e then encounter:SetText("No active encounter"); summary:SetText("Waiting for boss encounter events."); else
 encounter:SetText(e.name.." - "..(e.result or "In progress"))
 local duration=math.max(1,e.duration or (GetTime()-e.started))
 local d,h=0,0; for _,v in pairs(e.players) do d=d+v.damage; h=h+v.healing end
 summary:SetText(string.format("%ds    Damage: %s    Healing: %s",duration,d,h))
 end
 if damageTab then damageTab.paint(false); healingTab.paint(false) end
 if demoButton then demoButton:SetShown(not current); end
 local data={}; if e then for _,v in pairs(e.players) do if v[mode]>0 then data[#data+1]=v end end end
 table.sort(data,function(a,b) return a[mode]>b[mode] end)
 for _,r in ipairs(rows) do r:Hide() end
 for i,v in ipairs(data) do
  local r=rows[i]
  if not r then
   r=CreateFrame("StatusBar",nil,content); r:SetSize(620,26); r:SetPoint("TOPLEFT",0,-(i-1)*29); r:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
   r.bg=r:CreateTexture(nil,"BACKGROUND"); r.bg:SetAllPoints(); r.bg:SetColorTexture(.13,.14,.17,1)
   r.name=label(r,"",8,-6); r.name:SetTextColor(1,1,1)
   r.value=r:CreateFontString(nil,"OVERLAY","GameFontHighlight"); r.value:SetPoint("RIGHT",-8,0); rows[i]=r
  end
  local c=RAID_CLASS_COLORS and RAID_CLASS_COLORS[v.class]; r:SetStatusBarColor(c and c.r or .79,c and c.g or .64,c and c.b or .39,.65)
  r:SetMinMaxValues(0,data[1][mode]); r:SetValue(v[mode]); r.name:SetText(i..". "..v.name)
  r.value:SetText(string.format("%d   |   %.1f /s",v[mode],v[mode]/math.max(1,e.duration or GetTime()-e.started))); r:Show()
 end
 content:SetHeight(math.max(1,#data*29)); empty:SetShown(#data==0); empty:SetText(e and "No recorded activity for this category" or "No encounter data yet"); if scroll.ScrollBar then scroll.ScrollBar:SetShown(#data*29>scroll:GetHeight()) end
end
button("Older",16,-70,90,function() local h=history(); demo=nil; if selected==0 then selected=#h else selected=math.max(1,selected-1) end; render() end)
button("Newer / Live",550,-70,110,function() demo=nil; if selected>0 then selected=selected+1; if selected>#history() then selected=0 end end; render() end)
damageTab=button("Damage done",16,-120,145,function() mode="damage"; render() end)
healingTab=button("Healing done",168,-120,145,function() mode="healing"; render() end)
damageTab.mode="damage"; healingTab.mode="healing"
demoButton=button("Simulate Raid",480,-120,180,function()
 if demo then demo=nil; render(); return end
 if current then return end
 demo={name="TEST - Magmadar",started=GetTime(),players={}}
 local classes={"WARRIOR","ROGUE","MAGE","HUNTER","WARLOCK","PRIEST","SHAMAN","DRUID","PALADIN"}
 for i=1,40 do
  local class=classes[(i-1)%#classes+1]
  local healer=class=="PRIEST" or class=="SHAMAN" or class=="DRUID" or class=="PALADIN"
  demo.players[i]={name=class:sub(1,1)..class:sub(2):lower().." "..i,class=class,damage=0,healing=0,dps=healer and math.random(30,180) or math.random(350,950),hps=healer and math.random(180,650) or 0}
 end
 render()
end)
f:SetScript("OnShow",function() render() end)
f:Hide()
function GREEDRaidStatsToggle() f:SetShown(not f:IsShown()) end
local function finish(result)
 if not current then return end
 current.duration=math.max(1,GetTime()-current.started); current.result=result; current.started=nil
 local h=history(); h[#h+1]=current; while #h>100 do table.remove(h,1) end
 current=nil; selected=#h; if f:IsShown() then render() end
end
local ev=CreateFrame("Frame")
for _,e in ipairs({"ENCOUNTER_START","ENCOUNTER_END","COMBAT_LOG_EVENT_UNFILTERED","GROUP_ROSTER_UPDATE","UNIT_PET","PLAYER_ENTERING_WORLD","PLAYER_LOGOUT"}) do pcall(ev.RegisterEvent,ev,e) end
local function combat(...)
 local _,sub,_,sg,_,_,_,dg,_,_,_,a,b,c,d,e=...
 if not current then return end
 if sub=="SPELL_SUMMON" and roster[sg] then pets[dg]=sg; return end
 local owner=pets[sg] or sg; local member=roster[owner]; if not member then return end
 local amount,kind
 if sub=="SWING_DAMAGE" then amount=math.max(0,(tonumber(a) or 0)-math.max(0,tonumber(b) or 0)); kind="damage"
 elseif sub=="SPELL_DAMAGE" or sub=="SPELL_PERIODIC_DAMAGE" or sub=="RANGE_DAMAGE" then amount=math.max(0,(tonumber(d) or 0)-math.max(0,tonumber(e) or 0)); kind="damage"
 elseif sub=="SPELL_HEAL" or sub=="SPELL_PERIODIC_HEAL" then amount=math.max(0,(tonumber(d) or 0)-math.max(0,tonumber(e) or 0)); kind="healing" end
 if not kind or amount<=0 then return end
 if kind=="damage" and (roster[dg] or pets[dg]) then return end
 if kind=="healing" and not (roster[dg] or pets[dg]) then return end
 local v=current.players[owner]; if not v then v={name=member.name,class=member.class,damage=0,healing=0}; current.players[owner]=v end
 v[kind]=v[kind]+amount
end
ev:SetScript("OnEvent",function(_,event,...)
 if event=="ENCOUNTER_START" then demo=nil; local id,name=...; if current then finish("Interrupted") end; scan(); current={id=id,name=name or "Boss",started=GetTime(),date=time(),players={}}; selected=0
 elseif event=="ENCOUNTER_END" then local id,_,_,_,success=...; if current and current.id==id then finish(success==1 and "Defeated" or "Wipe") end
 elseif event=="COMBAT_LOG_EVENT_UNFILTERED" then if current then if CombatLogGetCurrentEventInfo then combat(CombatLogGetCurrentEventInfo()) else combat(...) end end
 elseif event=="PLAYER_LOGOUT" then if current then finish("Interrupted") end
 else scan() end
end)
local elapsed=0
f:SetScript("OnUpdate",function(_,dt) elapsed=elapsed+dt; if elapsed>=.25 then elapsed=0; if demo and not demo.duration then local seconds=math.min(20,GetTime()-demo.started); for _,v in pairs(demo.players) do v.damage=math.floor(v.dps*seconds); v.healing=math.floor(v.hps*seconds) end; if seconds>=20 then demo.duration=20; demo.result="Simulated kill" end end; render() end end)
