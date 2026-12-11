local current, selected, mode = nil, nil, "damage"
local roster, pets = {}, {}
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
local function greedScrollTheme(frame)
 local bar=frame.ScrollBar or (frame.GetName and frame:GetName() and _G[frame:GetName().."ScrollBar"])
 if not bar then return end
 local thumb=bar.GetThumbTexture and bar:GetThumbTexture()
 if thumb then thumb:SetColorTexture(.79,.64,.39,.85) end
 for _,key in ipairs({"ScrollUpButton","ScrollDownButton","Back","Forward"}) do
  local b=bar[key]
  if b and b.GetNormalTexture then local tex=b:GetNormalTexture(); if tex then tex:SetVertexColor(.79,.64,.39) end end
 end
end
local function button(txt,x,y,w,fn)
 local b=CreateFrame("Button",nil,f,"BackdropTemplate"); b:SetSize(w,30); b:SetPoint("TOPLEFT",x,y)
 b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 local function paint(hover) local active=b.mode and b.mode==mode; b:SetBackdropColor(active and .25 or .13,active and .21 or .14,active and .14 or .17,1); b:SetBackdropBorderColor((hover or active) and .82 or .40,(hover or active) and .65 or .34,(hover or active) and .36 or .24,1) end
 local text=b:CreateFontString(nil,"OVERLAY","GameFontHighlight"); b.caption=text; text:SetPoint("CENTER"); text:SetText(txt); text:SetTextColor(.92,.78,.52)
 b.paint=paint; b:SetScript("OnEnter",function() paint(true) end); b:SetScript("OnLeave",function() paint(false) end); b:SetScript("OnClick",fn); paint(false); return b
end
label(f,"GREED / WOW FOREVER",16,-12):SetTextColor(.79,.64,.39)
local title=label(f,"Raid Statistics",16,-34); local font=title:GetFont(); if font then title:SetFont(font,22,"OUTLINE"); title:SetTextColor(.92,.78,.52) end
local exitButton=button("X",638,-12,30,function() f:Hide() end); exitButton:ClearAllPoints(); exitButton:SetPoint("TOPRIGHT",-12,-12)
local summary=label(f,"",16,-104); summary:SetTextColor(.92,.78,.52)
local encounter=label(f,"",16,-76); encounter:Hide()
local picker, menu
local scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate"); greedScrollTheme(scroll); scroll:SetPoint("TOPLEFT",16,-180); scroll:SetPoint("BOTTOMRIGHT",-32,45)
local content=CreateFrame("Frame",nil,scroll); content:SetSize(620,1); scroll:SetScrollChild(content)
local rows={}
local damageTab,healingTab
local empty=label(f,"No recorded boss encounters",0,0); empty:ClearAllPoints(); empty:SetPoint("CENTER",f,"CENTER",0,-35); empty:SetTextColor(.65,.66,.69)
local footer=label(f,"Developed by Mr Nippy",16,-493); footer:ClearAllPoints(); footer:SetPoint("BOTTOMLEFT",16,14); footer:SetTextColor(.55,.56,.59)
local header=label(f,"PLAYER",24,-153); header:SetTextColor(.72,.65,.49)
local metric=label(f,"TOTAL  /  PER SECOND",480,-153); metric:ClearAllPoints(); metric:SetPoint("TOPRIGHT",-32,-153); metric:SetTextColor(.72,.65,.49)

local function plain(v) return not (issecretvalue and issecretvalue(v)) end
local function field(t,k) if plain(t) and type(t)=="table" then local v=t[k]; if plain(v) then return v end end end
local function number(t,k) local v=field(t,k); if type(v)=="number" then return v end end
local function allowed() return not InCombatLockdown() and not UnitAffectingCombat("player") and C_DamageMeter end
local sessions={}
local bossSessions, knownSessions, pending = {}, {}, {}
local activeBoss
local function bossKey(name) return type(name)=="string" and name:lower():gsub("%s+", " "):match("^%s*(.-)%s*$") or nil end
local function compact(n)
 local divisor,suffix=1,""
 if n>=1e9 then divisor,suffix=1e9,"B" elseif n>=1e6 then divisor,suffix=1e6,"M" elseif n>=1000 then divisor,suffix=1000,"K" end
 local digits=divisor==1 and 0 or (n/divisor>=100 and 1 or 2)
 local value=string.format("%."..digits.."f",n/divisor)
 if digits>0 then value=value:gsub("0+$",""):gsub("%.$","") end
 return value..suffix
end
local function refreshNative()
 if not allowed() then current=nil; return end
 local ok,list=pcall(C_DamageMeter.GetAvailableCombatSessions)
 if not ok or not plain(list) or type(list)~="table" then current=nil; return end
 sessions={}
 local available={}
 for _,v in ipairs(list) do
  local id,name=number(v,"sessionID"),field(v,"name")
  if id and type(name)=="string" then available[#available+1]={id=id,name=name} end
 end
 for i=#pending,1,-1 do
  local fight=pending[i]
  for j=#available,1,-1 do
   local v=available[j]
   if not fight.before[v.id] and not bossSessions[v.id] and bossKey(v.name)==bossKey(fight.name) then
    bossSessions[v.id]={name=v.name,result=fight.result}; table.remove(pending,i); break
   end
  end
  if pending[i]==fight and GetTime()-fight.ended>30 then table.remove(pending,i) end
 end
 knownSessions={}
 local retained={}
 for _,v in ipairs(available) do
  knownSessions[v.id]=true
  local boss=bossSessions[v.id]
  if boss and boss.name==v.name then retained[v.id]=boss; sessions[#sessions+1]=v end
 end
 bossSessions=retained
 local item
 for _,v in ipairs(sessions) do if v.id==selected then item=v; break end end
 if not item then item=sessions[#sessions]; selected=item and item.id or nil end
 if not item then current=nil; return end
 local e={name=item.name,result=bossSessions[item.id].result,duration=1,players={},native=true,id=item.id}
 for _,kind in ipairs({"damage","healing"}) do
  local ok,session=pcall(C_DamageMeter.GetCombatSessionFromID,item.id,kind=="damage" and 0 or 2)
  local sources=ok and field(session,"combatSources")
  if type(sources)=="table" then
   e.duration=math.max(e.duration,number(session,"durationSeconds") or 1)
   for _,v in ipairs(sources) do
    local name=field(v,"name"); local amount=number(v,"totalAmount"); local guid=field(v,"sourceGUID"); local creature=number(v,"sourceCreatureID")
    if type(name)=="string" and amount and (type(guid)=="string" or creature) then
     local key=guid or ("creature:"..creature)
     local row=e.players[key] or {name=name,class=field(v,"classFilename"),guid=guid,creature=creature,damage=0,healing=0,rates={}}
     row[kind]=amount; row.rates[kind]=number(v,"amountPerSecond"); e.players[key]=row
    end
   end
  end
 end
 current=e
end
local function spells(e,v,kind)
 local out={}
 if not e or not v then return out end
 if not e.native then return out end
 if not allowed() then return out end
 local ok,src=pcall(C_DamageMeter.GetCombatSessionSourceFromID,e.id,kind=="damage" and 0 or 2,v.guid,v.creature)
 local list=ok and field(src,"combatSpells")
 if type(list)~="table" then return out end
 for _,sp in ipairs(list) do
  local id=number(sp,"spellID"); local amount=number(sp,"totalAmount")
  if id and amount then
   local info=C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(id)
   out[#out+1]={name=field(info,"name") or ("Spell "..id),icon=number(info,"iconID"),amount=amount,rate=number(sp,"amountPerSecond")}
  end
 end
 table.sort(out,function(a,b) return a.amount>b.amount end)
 return out
end

local detail=CreateFrame("Frame","GREEDRaidSpellDetails",UIParent,"BackdropTemplate")
detail:SetSize(480,420); detail:SetPoint("CENTER"); detail:SetFrameStrata("DIALOG"); detail:EnableMouse(true); detail:SetClampedToScreen(true)
detail:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1}); detail:SetBackdropColor(.08,.09,.11,1); detail:SetBackdropBorderColor(.79,.64,.39,1)
local detailTitle=label(detail,"",16,-16)
local close=CreateFrame("Button",nil,detail,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT")
local ds=CreateFrame("ScrollFrame",nil,detail,"UIPanelScrollFrameTemplate"); greedScrollTheme(ds); ds:SetPoint("TOPLEFT",16,-48); ds:SetPoint("BOTTOMRIGHT",-30,16)
local dc=CreateFrame("Frame",nil,ds); dc:SetSize(430,1); ds:SetScrollChild(dc)
local detailRows={}
detail:Hide(); if UISpecialFrames then table.insert(UISpecialFrames,"GREEDRaidSpellDetails") end
local function showSpells(r,expanded)
 if not r.entry then return end
 local v,e,k=r.entry,r.encounter,r.kind
 local list=spells(e,v,k)
 if expanded then
  detailTitle:SetText(v.name.." - "..k)
  for _,line in ipairs(detailRows) do line:Hide() end
  for i,sp in ipairs(list) do
   local line=detailRows[i]; if not line then line=label(dc,"",0,-(i-1)*24); detailRows[i]=line end
   line:SetText(string.format("%s%s  |  %s  |  %.1f%%",sp.icon and ("|T"..sp.icon..":16|t ") or "",sp.name,compact(sp.amount),100*sp.amount/math.max(1,v[k]))); line:Show()
  end
  if #list==0 then local line=detailRows[1] or label(dc,"",0,0); detailRows[1]=line; line:SetText("Spell data unavailable"); line:Show() end
  dc:SetHeight(math.max(24,#list*24)); detail:Show()
 else
  GameTooltip:SetOwner(r,"ANCHOR_RIGHT"); GameTooltip:AddLine(v.name,.92,.78,.52)
  for i=1,math.min(10,#list) do local sp=list[i]; GameTooltip:AddDoubleLine((sp.icon and ("|T"..sp.icon..":16|t ") or "")..sp.name,string.format("%s (%.1f%%)",compact(sp.amount),100*sp.amount/math.max(1,v[k])),1,1,1,.92,.78,.52) end
  if #list==0 then GameTooltip:AddLine("Spell data unavailable",.7,.7,.7) end
  GameTooltip:AddLine("Click for full breakdown",.7,.7,.7); GameTooltip:Show()
 end
end
local function render()
 local e=current
 if not e then encounter:SetText("No active encounter"); summary:SetText("Select a recorded encounter after combat."); else
 encounter:SetText(e.name.." - "..(e.result or "In progress"))
 local duration=math.max(1,e.duration or (GetTime()-e.started))
 local d,h=0,0; for _,v in pairs(e.players) do d=d+v.damage; h=h+v.healing end
 summary:SetText(string.format("%ds    Damage: %s    Healing: %s",duration,compact(d),compact(h)))
 end
 if picker then picker.caption:SetText((e and e.name or "Select encounter").."  v") end
 if damageTab then damageTab.paint(false); healingTab.paint(false) end
 local data={}; if e then for _,v in pairs(e.players) do if v[mode]>0 then data[#data+1]=v end end end
 table.sort(data,function(a,b) return a[mode]>b[mode] end)
 for _,r in ipairs(rows) do r:Hide(); r.entry=nil end
 for i,v in ipairs(data) do
  local r=rows[i]
  if not r then
   r=CreateFrame("StatusBar",nil,content); r:SetSize(content:GetWidth(),26); r:SetPoint("TOPLEFT",0,-(i-1)*29); r:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
   r.bg=r:CreateTexture(nil,"BACKGROUND"); r.bg:SetAllPoints(); r.bg:SetColorTexture(.13,.14,.17,1)
   r.name=label(r,"",8,-6); r.name:SetTextColor(1,1,1)
   r.value=r:CreateFontString(nil,"OVERLAY","GameFontHighlight"); r.value:SetPoint("RIGHT",-8,0); rows[i]=r; r:EnableMouse(true); r:SetScript("OnEnter",function(self) showSpells(self,false) end); r:SetScript("OnLeave",function() GameTooltip:Hide() end); r:SetScript("OnMouseUp",function(self,key) if key=="LeftButton" then showSpells(self,true) end end)
  end
  r.entry=v; r.encounter=e; r.kind=mode; r:SetWidth(content:GetWidth()); local c=RAID_CLASS_COLORS and RAID_CLASS_COLORS[v.class]; r:SetStatusBarColor(c and c.r or .79,c and c.g or .64,c and c.b or .39,.65)
  r:SetMinMaxValues(0,data[1][mode]); r:SetValue(v[mode]); r.name:SetText(i..". "..v.name)
  r.value:SetText(string.format("%s   |   %s /s",compact(v[mode]),compact((v.rates and v.rates[mode]) or v[mode]/math.max(1,e.duration or GetTime()-e.started)))); r:Show()
 end
 content:SetHeight(math.max(1,#data*29)); empty:SetShown(#data==0); empty:SetText(e and "No recorded activity for this category" or "No encounter data yet"); if scroll.ScrollBar then scroll.ScrollBar:SetShown(#data*29>scroll:GetHeight()) end
end
menu=CreateFrame("Frame",nil,f,"BackdropTemplate"); menu:SetPoint("TOPLEFT",16,-98); menu:SetSize(440,250); menu:SetFrameStrata("TOOLTIP"); menu:EnableMouse(true); menu:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1}); menu:SetBackdropColor(.08,.09,.11,1); menu:SetBackdropBorderColor(.79,.64,.39,1); menu:Hide()
local ms=CreateFrame("ScrollFrame",nil,menu,"UIPanelScrollFrameTemplate"); greedScrollTheme(ms); ms:SetPoint("TOPLEFT",6,-6); ms:SetPoint("BOTTOMRIGHT",-28,6)
local mc=CreateFrame("Frame",nil,ms); mc:SetSize(400,1); ms:SetScrollChild(mc)
local choices={}
picker=button("Select encounter",16,-70,440,function()
 if menu:IsShown() then menu:Hide(); return end
 refreshNative(); render()
 for _,r in ipairs(choices) do r:Hide() end
 for i=#sessions,1,-1 do
  local item=sessions[i]; local index=#sessions-i+1; local r=choices[index]
  if not r then r=button("",0,0,400,function(self) selected=self.sessionID; menu:Hide(); detail:Hide(); GameTooltip:Hide(); refreshNative(); scroll:SetVerticalScroll(0); render() end); r:SetParent(mc); r:ClearAllPoints(); r:SetPoint("TOPLEFT",0,-(index-1)*30); choices[index]=r end
  r.sessionID=item.id; r.caption:SetText(item.name.." - "..bossSessions[item.id].result.."  (#"..item.id..")"); r:Show()
 end
 mc:SetHeight(math.max(1,#sessions*30)); menu:SetHeight(math.min(250,math.max(42,#sessions*30+12))); ms:SetVerticalScroll(0)
 if #sessions>0 and allowed() then menu:Show() end
end)
f:HookScript("OnHide",function() menu:Hide() end)
damageTab=button("Damage done",16,-120,145,function() mode="damage"; render() end)
healingTab=button("Healing done",168,-120,145,function() mode="healing"; render() end)
damageTab.mode="damage"; healingTab.mode="healing"
f:SetScript("OnShow",function() refreshNative(); render() end)
f:Hide()
function GREEDRaidStatsToggle() f:SetShown(not f:IsShown()) end
local function finish(result)
 if not current then return end
 current.duration=math.max(1,GetTime()-current.started); current.result=result; current.started=nil
 local h=history(); h[#h+1]=current; while #h>100 do table.remove(h,1) end
 current=nil; selected=#h; if f:IsShown() then render() end
end
f:SetResizable(true)
if f.SetResizeBounds then f:SetResizeBounds(680,360,1200,900) else f:SetMinResize(680,360); f:SetMaxResize(1200,900) end
local grip=CreateFrame("Button",nil,f); grip:SetSize(22,22); grip:SetPoint("BOTTOMRIGHT",-3,3)
for i=1,3 do local gt=grip:CreateTexture(nil,"OVERLAY"); gt:SetColorTexture(.79,.64,.39,.85); gt:SetSize(5+i*4,2); gt:SetPoint("BOTTOMRIGHT",-3,3+(3-i)*5) end
grip:SetScript("OnMouseDown",function(_,key) if key=="LeftButton" then f:StartSizing("BOTTOMRIGHT") end end)
grip:SetScript("OnMouseUp",function() f:StopMovingOrSizing() end); grip:SetScript("OnHide",function() f:StopMovingOrSizing() end)
f:SetScript("OnSizeChanged",function(self,w,h) content:SetWidth(math.max(1,w-60)); render() end)
local guard=CreateFrame("Frame")
for _,event in ipairs({"PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","PLAYER_ENTERING_WORLD","ENCOUNTER_START","ENCOUNTER_END"}) do guard:RegisterEvent(event) end
guard:SetScript("OnEvent",function(_,event,id,name,difficulty,size,success)
 if event=="ENCOUNTER_START" then
  local before={}; for k in pairs(knownSessions) do before[k]=true end
  activeBoss={id=id,name=name,before=before}
 elseif event=="ENCOUNTER_END" then
  if activeBoss and activeBoss.id==id then
   activeBoss.result=success==1 and "Kill" or "Wipe"; activeBoss.ended=GetTime()
   pending[#pending+1]=activeBoss; activeBoss=nil
  end
 elseif event=="PLAYER_REGEN_DISABLED" then
  current=nil; menu:Hide(); detail:Hide(); GameTooltip:Hide(); if f:IsShown() then render() end
 else
  refreshNative(); if f:IsShown() then render() end
 end
end)
local poll=0
guard:SetScript("OnUpdate",function(_,dt)
 poll=poll+dt
 if poll>=1 then poll=0; if allowed() then refreshNative(); if f:IsShown() then render() end end end
end)
local elapsed=0

