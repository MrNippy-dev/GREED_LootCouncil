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
local footer=label(f,"Developed by Mr Nippy",16,-493); footer:ClearAllPoints(); footer:SetPoint("BOTTOMLEFT",16,14); footer:SetTextColor(.55,.56,.59)
local header=label(f,"PLAYER",24,-153); header:SetTextColor(.72,.65,.49)
local metric=label(f,"TOTAL  /  PER SECOND",480,-153); metric:ClearAllPoints(); metric:SetPoint("TOPRIGHT",-32,-153); metric:SetTextColor(.72,.65,.49)

local function plain(v) return not (issecretvalue and issecretvalue(v)) end
local function field(t,k) if plain(t) and type(t)=="table" then local v=t[k]; if plain(v) then return v end end end
local function number(t,k) local v=field(t,k); if type(v)=="number" then return v end end
local function allowed() return not InCombatLockdown() and not UnitAffectingCombat("player") and C_DamageMeter end
local sessions={}
local function refreshNative()
 if not allowed() then current=nil; return end
 local ok,list=pcall(C_DamageMeter.GetAvailableCombatSessions)
 if not ok or not plain(list) or type(list)~="table" then current=nil; return end
 sessions={}
 for _,v in ipairs(list) do local id=number(v,"sessionID"); if id then sessions[#sessions+1]={id=id,name=field(v,"name") or ("Session "..id)} end end
 local item=sessions[#sessions-selected]
 if not item then current=nil; return end
 local e={name=item.name,result="Blizzard session",duration=1,players={},native=true,id=item.id}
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
 if not e.native then
  local pools={
   WARRIOR={{"Mortal Strike",12294},{"Bloodthirst",23881},{"Heroic Strike",78},{"Execute",5308},{"Melee",6603}},
   ROGUE={{"Sinister Strike",1752},{"Eviscerate",2098},{"Instant Poison",8680},{"Rupture",1943},{"Melee",6603}},
   MAGE={{"Frostbolt",116},{"Fire Blast",2136},{"Arcane Explosion",1449},{"Fireball",133}},
   HUNTER={{"Auto Shot",75},{"Aimed Shot",19434},{"Multi-Shot",2643},{"Serpent Sting",1978},{"Bite",17253}},
   WARLOCK={{"Shadow Bolt",686},{"Corruption",172},{"Immolate",348},{"Curse of Agony",980}},
   PRIEST={{"Mind Blast",8092},{"Shadow Word: Pain",589},{"Smite",585},{"Wand",5019}},
   SHAMAN={{"Lightning Bolt",403},{"Earth Shock",8042},{"Flame Shock",8050},{"Melee",6603}},
   DRUID={{"Shred",5221},{"Rip",1079},{"Ferocious Bite",22568},{"Melee",6603}},
   PALADIN={{"Judgement",20271},{"Consecration",26573},{"Holy Shock",20473},{"Melee",6603}}
  }
  local heals={
   PRIEST={{"Flash Heal",2061},{"Greater Heal",2060},{"Renew",139},{"Prayer of Healing",596},{"Heal",2054}},
   SHAMAN={{"Chain Heal",1064},{"Healing Wave",331},{"Lesser Healing Wave",8004}},
   DRUID={{"Healing Touch",5185},{"Rejuvenation",774},{"Regrowth",8936}},
   PALADIN={{"Flash of Light",19750},{"Holy Light",635},{"Holy Shock",20473}}
  }
  local pool=(kind=="healing" and heals[v.class] or pools[v.class]) or {}
  v.demoWeights=v.demoWeights or {}; local weights=v.demoWeights[kind]
  if not weights then weights={}; local sum=0; for i=1,#pool do weights[i]=math.random(10,100); sum=sum+weights[i] end; for i=1,#pool do weights[i]=weights[i]/sum end; v.demoWeights[kind]=weights end
  local remaining=math.floor(v[kind])
  for i,sp in ipairs(pool) do
   local info=C_Spell and C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(sp[2])
   local amount=i==#pool and remaining or math.floor(v[kind]*weights[i]); remaining=remaining-amount
   out[i]={name=sp[1],icon=number(info,"iconID"),amount=amount}
  end
  table.sort(out,function(a,b) return a.amount>b.amount end)
  return out
 end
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
local ds=CreateFrame("ScrollFrame",nil,detail,"UIPanelScrollFrameTemplate"); ds:SetPoint("TOPLEFT",16,-48); ds:SetPoint("BOTTOMRIGHT",-30,16)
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
   line:SetText(string.format("%s%s  |  %.0f  |  %.1f%%",sp.icon and ("|T"..sp.icon..":16|t ") or "",sp.name,sp.amount,100*sp.amount/math.max(1,v[k]))); line:Show()
  end
  if #list==0 then local line=detailRows[1] or label(dc,"",0,0); detailRows[1]=line; line:SetText("Spell data unavailable"); line:Show() end
  dc:SetHeight(math.max(24,#list*24)); detail:Show()
 else
  GameTooltip:SetOwner(r,"ANCHOR_RIGHT"); GameTooltip:AddLine(v.name,.92,.78,.52)
  for i=1,math.min(10,#list) do local sp=list[i]; GameTooltip:AddDoubleLine((sp.icon and ("|T"..sp.icon..":16|t ") or "")..sp.name,string.format("%.0f (%.1f%%)",sp.amount,100*sp.amount/math.max(1,v[k])),1,1,1,.92,.78,.52) end
  if #list==0 then GameTooltip:AddLine("Spell data unavailable",.7,.7,.7) end
  GameTooltip:AddLine("Click for full breakdown",.7,.7,.7); GameTooltip:Show()
 end
end
local function render()
 local e=demo or current
 if not e then encounter:SetText("No active encounter"); summary:SetText("Native meter data available outside combat only."); else
 encounter:SetText(e.name.." - "..(e.result or "In progress"))
 local duration=math.max(1,e.duration or (GetTime()-e.started))
 local d,h=0,0; for _,v in pairs(e.players) do d=d+v.damage; h=h+v.healing end
 summary:SetText(string.format("%ds    Damage: %s    Healing: %s",duration,d,h))
 end
 if damageTab then damageTab.paint(false); healingTab.paint(false) end
 if demoButton then demoButton:SetShown(true); end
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
  r.value:SetText(string.format("%d   |   %.1f /s",v[mode],(v.rates and v.rates[mode]) or v[mode]/math.max(1,e.duration or GetTime()-e.started))); r:Show()
 end
 content:SetHeight(math.max(1,#data*29)); empty:SetShown(#data==0); empty:SetText(e and "No recorded activity for this category" or "No encounter data yet"); if scroll.ScrollBar then scroll.ScrollBar:SetShown(#data*29>scroll:GetHeight()) end
end
button("Older",16,-70,90,function() demo=nil; selected=math.min(math.max(0,#sessions-1),selected+1); refreshNative(); render() end)
button("Newer / Live",550,-70,110,function() demo=nil; selected=math.max(0,selected-1); refreshNative(); render() end)
damageTab=button("Damage done",16,-120,145,function() mode="damage"; render() end)
healingTab=button("Healing done",168,-120,145,function() mode="healing"; render() end)
damageTab.mode="damage"; healingTab.mode="healing"
demoButton=button("Simulate Raid",480,-120,180,function()
 if demo then demo=nil; render(); return end
 if InCombatLockdown() then return end
 demo={name="TEST - Magmadar",started=GetTime(),players={}}
 local classes={"WARRIOR","ROGUE","MAGE","HUNTER","WARLOCK","PRIEST","SHAMAN","DRUID","PALADIN"}
 for i=1,40 do
  local class=classes[(i-1)%#classes+1]
  local healer=class=="PRIEST" or class=="SHAMAN" or class=="DRUID" or class=="PALADIN"
  demo.players[i]={name=class:sub(1,1)..class:sub(2):lower().." "..i,class=class,damage=0,healing=0,dps=healer and math.random(30,180) or math.random(350,950),hps=healer and math.random(180,650) or 0}
 end
 render()
end)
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
local gt=grip:CreateTexture(nil,"ARTWORK"); gt:SetAllPoints(); gt:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
grip:SetScript("OnMouseDown",function(_,key) if key=="LeftButton" then f:StartSizing("BOTTOMRIGHT") end end)
grip:SetScript("OnMouseUp",function() f:StopMovingOrSizing() end)
f:SetScript("OnSizeChanged",function(self,w,h) content:SetWidth(math.max(1,w-60)); render() end)
local guard=CreateFrame("Frame"); guard:RegisterEvent("PLAYER_REGEN_DISABLED"); guard:SetScript("OnEvent",function() current=nil; demo=nil; detail:Hide(); GameTooltip:Hide(); if f:IsShown() then render() end end)
local elapsed=0
f:SetScript("OnUpdate",function(_,dt) elapsed=elapsed+dt; if elapsed>=.25 then elapsed=0; if not demo then refreshNative() end; if demo and not demo.duration then local seconds=math.min(20,GetTime()-demo.started); for _,v in pairs(demo.players) do v.damage=math.floor(v.dps*seconds); v.healing=math.floor(v.hps*seconds) end; if seconds>=20 then demo.duration=20; demo.result="Simulated kill" end end; render() end end)
