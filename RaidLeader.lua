-- GREED raid preparation: observed auras only, no damage meters.
local function allowed() return GREEDRaidLeaderAllowed and GREEDRaidLeaderAllowed() end
local f=CreateFrame("Frame","GREEDRaidLeaderFrame",UIParent,"BackdropTemplate")
f:Hide(); f:SetSize(1040,650); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true)
local function skin(b) b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1}); b:SetBackdropColor(.13,.14,.17,1); b:SetBackdropBorderColor(.40,.34,.24,1) end
skin(f); f:SetBackdropColor(.08,.09,.11,1); f:SetBackdropBorderColor(.79,.64,.39,1)
f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag("LeftButton"); f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing)
table.insert(UISpecialFrames,"GREEDRaidLeaderFrame")
local function label(p,t,x,y,w) local a=p:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); a:SetPoint("TOPLEFT",x,y); a:SetWidth(w); a:SetJustifyH("LEFT"); a:SetText(t); return a end
local function button(t,x,y,w,fn) local b=CreateFrame("Button",nil,f,"BackdropTemplate"); b:SetSize(w,30); b:SetPoint("TOPLEFT",x,y); skin(b); local a=b:CreateFontString(nil,"OVERLAY","GameFontHighlight"); a:SetPoint("CENTER"); a:SetTextColor(.92,.78,.52); b:SetFontString(a); b:SetText(t); b:SetScript("OnClick",fn); return b end
label(f,"GREED / WOW FOREVER   |   RAID LEADER",20,-18,850):SetTextColor(.92,.78,.52)
button("X",990,-10,30,function() f:Hide() end)
local groups={"Fortitude","Mark","Intellect","Spirit","Shadow","Flask","Food"}
local patterns={{"power word: fortitude","prayer of fortitude"},{"mark of the wild","gift of the wild"},{"arcane intellect","arcane brilliance"},{"divine spirit","prayer of spirit"},{"shadow protection","prayer of shadow protection"},{"flask of","supreme power","distilled wisdom","titans","chromatic resistance"},{"well fed"}}
local function category(name)
 name=(name or ""):lower()
 for i,p in ipairs(patterns) do for _,v in ipairs(p) do if name:find(v,1,true) then return i end end end
end
local function aura(unit,i)
 if C_UnitAuras and C_UnitAuras.GetAuraDataByIndex then local a=C_UnitAuras.GetAuraDataByIndex(unit,i,"HELPFUL"); if a then return a.name,a.sourceUnit,a.expirationTime end
 elseif UnitBuff then local n,_,_,_,_,e,s=UnitBuff(unit,i); return n,s,e end
end
local function units()
 local a={}; if IsInRaid() then for i=1,GetNumGroupMembers() do a[#a+1]="raid"..i end
 else a[1]="player"; for i=1,GetNumSubgroupMembers() do a[#a+1]="party"..i end end; return a
end
local data,providers,events={}, {}, {}
local potions={}
local function potion(name,id)
 local n=(name or ""):lower(); return n:find("potion",1,true) or ({[17534]=true,[17531]=true,[17528]=true,[17530]=true,[11359]=true,[11348]=true,[17543]=true,[17544]=true,[17545]=true,[17546]=true,[17547]=true})[id]
end
local mode="Overview"; local offset=0; local render
local status=label(f,"",20,-90,1000)
local rows={}
for i=1,14 do
 local b=CreateFrame("Frame",nil,f,"BackdropTemplate"); b:SetSize(1000,32); b:SetPoint("TOPLEFT",20,-145-(i-1)*33); skin(b)
 b.cells={}; for j=1,8 do b.cells[j]=label(b,"",8+(j-1)*125,-9,120) end; rows[i]=b
end
local headers={}; for j=1,8 do headers[j]=label(f,"",28+(j-1)*125,-122,120); headers[j]:SetTextColor(.92,.78,.52) end
local function scan()
 if not allowed() then f:Hide(); return end
 data={}; providers={}
 for _,u in ipairs(units()) do
  local name=UnitName(u); if name then
   local _,class=UnitClass(u); local known=UnitIsConnected(u) and (UnitIsUnit(u,"player") or (UnitIsVisible and UnitIsVisible(u)))
   local row={name=name,class=class,known=known,buffs={},oil="Unknown"}
   if UnitIsUnit(u,"player") and GetWeaponEnchantInfo then local mh,mt,_,mi,oh,ot,_,oi=GetWeaponEnchantInfo(); row.oil=(mh and ("MH enchant "..tostring(mi or "").." "..math.ceil((mt or 0)/60000).."m") or "MH none").." / "..(oh and ("OH enchant "..tostring(oi or "").." "..math.ceil((ot or 0)/60000).."m") or "OH none") end
   if known then for i=1,80 do local n,s,e=aura(u,i); if not n then break end; local k=category(n); if k then row.buffs[k]={name=n,source=s,expires=e}; if s and UnitName(s) then local key=UnitName(s).." / "..groups[k]; providers[key]=(providers[key] or 0)+1 end end end end
   data[#data+1]=row
  end
 end
end
local function snapshot()
 GREEDLootDB=GREEDLootDB or {}; GREEDLootDB.raidPreparation=GREEDLootDB.raidPreparation or {}
 local report={time=time(),members={}}
 for _,v in ipairs(data) do local a={name=v.name,known=v.known and true or false,buffs={}}; for k,b in pairs(v.buffs) do a.buffs[k]=b.name end; report.members[#report.members+1]=a end
 local h=GREEDLootDB.raidPreparation; h[#h+1]=report; while #h>30 do table.remove(h,1) end
end
render=function()
 if not allowed() then f:Hide(); return end
 local list={}; local titles={"Player",unpack(groups)}
 local known,flasks=0,0
 for _,v in ipairs(data) do if v.known then known=known+1; if v.buffs[6] then flasks=flasks+1 end end end
 status:SetText(#data.." members | "..known.." observable | "..flasks.." observed flasks | -- = unknown; missing = not observed")
 if mode=="Providers" then titles={"Provider / buff","Recipients"}; for k,v in pairs(providers) do list[#list+1]={k,tostring(v)} end; table.sort(list,function(a,b)return a[1]<b[1] end)
 elseif mode=="Applications" then titles={"Caster","Buff","Applications"}; for _,v in pairs(events) do list[#list+1]={v.name,v.buff,tostring(v.count)} end; table.sort(list,function(a,b)return a[1]<b[1] end)
 elseif mode=="Consumables" then titles={"Player","Potion casts","Main hand / off hand"}; for _,v in ipairs(data) do local count=0; for _,p in pairs(potions) do if p.name==v.name then count=count+p.count end end; list[#list+1]={v.name,tostring(count),v.oil,class=v.class} end
 elseif mode=="Potions" then titles={"Player","Potion / effect","Observed casts"}; for _,v in pairs(potions) do list[#list+1]={v.name,v.spell,tostring(v.count)} end; table.sort(list,function(a,b)return a[1]<b[1] end)
 elseif mode=="History" then titles={"Snapshot","Members","Observable","Flasks"}; for i=#((GREEDLootDB or {}).raidPreparation or {}),1,-1 do local v=GREEDLootDB.raidPreparation[i]; local k,n=0,0; for _,m in ipairs(v.members) do if m.known then k=k+1; if m.buffs[6] then n=n+1 end end end; list[#list+1]={date("%d %b %H:%M",v.time),tostring(#v.members),tostring(k),tostring(n)} end
 else for _,v in ipairs(data) do local a={v.name,class=v.class}; for i=1,7 do local b=v.buffs[i]; a[i+1]=not v.known and "--" or b and (b.expires and b.expires>0 and tostring(math.max(0,math.ceil((b.expires-GetTime())/60))).."m" or "Active") or "Missing" end; list[#list+1]=a end end
 offset=math.max(0,math.min(offset,math.max(0,#list-14)))
 for j,h in ipairs(headers) do h:SetWidth(mode=="Consumables" and j==3 and 700 or 120); h:SetText(titles[j] or "") end
 for i,b in ipairs(rows) do local v=list[offset+i]; b:SetShown(v~=nil); if v then for j,c in ipairs(b.cells) do local t=v[j] or ""; c:SetWidth(mode=="Consumables" and j==3 and 700 or 120); c:SetText(t); local q=j==1 and v.class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[v.class]; if q then c:SetTextColor(q.r,q.g,q.b) elseif t=="Missing" then c:SetTextColor(1,.45,.45) elseif t=="--" then c:SetTextColor(.6,.6,.6) else c:SetTextColor(.9,.9,.9) end end end end
end
for i,m in ipairs({"Overview","Providers","Applications","History","Consumables","Potions"}) do local tab=m; button(tab,20+(i-1)*105,-48,100,function() mode=tab; offset=0; scan(); render() end) end
button("Save snapshot",660,-48,150,function() if allowed() then scan(); snapshot(); render() end end)
button("Refresh",820,-48,110,function() scan(); render() end)
button("Previous",20,-615,120,function() offset=offset-14; render() end)
button("Next",900,-615,120,function() offset=offset+14; render() end)
f:EnableMouseWheel(true); f:SetScript("OnMouseWheel",function(_,d) offset=offset-d*3; render() end)
local e=CreateFrame("Frame"); for _,v in ipairs({"READY_CHECK","COMBAT_LOG_EVENT_UNFILTERED","GROUP_ROSTER_UPDATE","ENCOUNTER_START"}) do e:RegisterEvent(v) end
e:SetScript("OnEvent",function(_,event)
 if not allowed() then f:Hide(); return end
 if event=="COMBAT_LOG_EVENT_UNFILTERED" then
  if not CombatLogGetCurrentEventInfo then return end
  local _,sub,_,sg,sn,_,_,dg,_,_,_,spellID,spell=CombatLogGetCurrentEventInfo()
  if sub=="SPELL_CAST_SUCCESS" and sg and potion(spell,spellID) then
   for _,u in ipairs(units()) do if UnitGUID(u)==sg then local key=sg..":"..tostring(spellID); local v=potions[key] or {name=UnitName(u) or sn or "Unknown",spell=spell or tostring(spellID),count=0}; v.count=v.count+1; potions[key]=v; break end end
  end
  if sub~="SPELL_AURA_APPLIED" and sub~="SPELL_AURA_REFRESH" then return end
  if not category(spell) or not sg or not dg then return end
  local roster={}; for _,u in ipairs(units()) do local g=UnitGUID(u); if g then roster[g]=true end end
  if not roster[sg] or not roster[dg] then return end
  local key=sg..":"..spell; local v=events[key] or {name=sn or "Unknown",buff=spell,count=0}; v.count=v.count+1; events[key]=v
 elseif event=="READY_CHECK" or event=="ENCOUNTER_START" then scan(); snapshot(); if f:IsShown() then render() end
 elseif f:IsShown() then scan(); render() end
end)
local elapsed=0; f:SetScript("OnUpdate",function(_,dt) elapsed=elapsed+dt; if elapsed>=2 then elapsed=0; scan(); render() end end)
function GREEDRaidLeaderToggle() if not allowed() then return end; if f:IsShown() then f:Hide() else f:Show(); scan(); render() end end
