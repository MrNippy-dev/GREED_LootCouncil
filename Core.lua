local addon = ...
local f = CreateFrame("Frame", "GREEDLootCouncilFrame", UIParent, "BackdropTemplate")
if type(UISpecialFrames)=="table" then
 local registered=false
 for _,name in ipairs(UISpecialFrames) do if name=="GREEDLootCouncilFrame" then registered=true; break end end
 if not registered then table.insert(UISpecialFrames,"GREEDLootCouncilFrame") end
end
f:SetSize(1140, 610)
f:SetClampedToScreen(true)
f:SetPoint("CENTER")
f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
f:SetBackdropColor(.08,.09,.11,1)
f:SetBackdropBorderColor(.79,.64,.39,1)
f:SetMovable(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", function(self) self:StartMoving() end)
f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
local function label(parent, text, x,y, template)
 local s=parent:CreateFontString(nil,"OVERLAY",template or "GameFontNormal")
 s:SetPoint("TOPLEFT",x,y); s:SetText(text); s:SetTextColor(.86,.88,.92); local font,sz,flags=s:GetFont(); if font then s:SetFont(font,math.max(sz or 12,14),flags) end; return s
end
label(f,"GREED / WOW FOREVER",16,-12):SetTextColor(.79,.64,.39)
local heading=label(f,"GREED Loot Council",16,-34,"GameFontNormalLarge"); heading:SetTextColor(.92,.78,.52); do local font=heading:GetFont(); if font then heading:SetFont(font,22,"OUTLINE") end end
local adminNames={["nippy cleric"]=true,["singorn nugtusk"]=true,["nippy"]=true,["singorn"]=true}
local function nameKey(name)
 if type(name)=="string" then local base=name:match("^[^-]+"); if base then return base:lower():gsub("^%s+",""):gsub("%s+$","") end end
end
local function ownerName(name)
 local k=nameKey(name); return k=="nippy" or k=="nippy cleric"
end
local function isAdminName(name)
 if type(name)~="string" then return false end
 local k=nameKey(name)
 return k and (adminNames[k] or (GREEDLootDB and GREEDLootDB.admins and GREEDLootDB.admins[k])) == true or false
end
local function isMaster()
 local name=UnitName("player")
 local full=UnitFullName and UnitFullName("player")
 return isAdminName(name) or isAdminName(full)
end
function GREEDRaidLeaderAllowed() return isMaster() end
local controls={}
local body=CreateFrame("Frame",nil,f)
body:SetPoint("TOPLEFT",12,-108); body:SetPoint("BOTTOMRIGHT",-12,12)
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
local function button(parent,text,x,y,w,fn)
 local b=CreateFrame("Button",nil,parent,"BackdropTemplate")
 b:SetSize(w,30); if parent==body and y==-425 then b:SetPoint("BOTTOMLEFT",parent,"BOTTOMLEFT",x,38) else b:SetPoint("TOPLEFT",x,y) end
 b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 b:SetBackdropColor(.13,.14,.17,1); b:SetBackdropBorderColor(.40,.34,.24,1)
 local t=b:CreateFontString(nil,"OVERLAY","GameFontHighlight"); t:SetPoint("CENTER"); t:SetTextColor(.92,.78,.52); b:SetFontString(t)
 b:SetText(text); b:SetScript("OnClick",fn)
 b:SetScript("OnEnter",function(self) self:SetBackdropBorderColor(.82,.65,.36,1) end)
 b:SetScript("OnLeave",function(self) self:SetBackdropBorderColor(self.greedActive and .82 or .40,self.greedActive and .65 or .34,self.greedActive and .36 or .24,1) end)
 return b
end
local close=button(f,"X",858,-10,28,function() f:Hide() end)
close:ClearAllPoints(); close:SetPoint("TOPRIGHT",-14,-10)
local potentialButton=button(f,"Potential Loot",0,-10,140,function() if GREEDPotentialLootToggle then GREEDPotentialLootToggle() end end)
potentialButton:ClearAllPoints(); potentialButton:SetPoint("TOPRIGHT",f,"TOPRIGHT",-240,-10)
local raidLeaderButton=button(f,"Raid Leader",0,-10,130,function() if GREEDRaidLeaderToggle then GREEDRaidLeaderToggle() end end)
raidLeaderButton:ClearAllPoints(); raidLeaderButton:SetPoint("TOPRIGHT",f,"TOPRIGHT",-390,-10); raidLeaderButton:Hide()
local mini=false
local expandedHeight=610
local grip
local minimize=button(f,"_",824,-10,28,function()
 mini=not mini
 if mini then expandedHeight=f:GetHeight() end
 if f.SetResizeBounds then f:SetResizeBounds(1140,mini and 65 or 610,1600,1100) elseif f.SetMinResize then f:SetMinResize(1140,mini and 65 or 610) end
 f:SetHeight(mini and 65 or expandedHeight)
 if grip then grip:SetShown(not mini) end
 body:SetShown(not mini)
 if f.tabs then f.tabs:SetShown(isMaster() and not mini) end
 if f.extra then f.extra:SetShown(not mini and f.page~="Loot Council") end
 if not mini and f.page and f.page~="Loot Council" then body:Hide() end
end)
minimize:ClearAllPoints(); minimize:SetPoint("RIGHT",close,"LEFT",-6,0)
local item=CreateFrame("EditBox",nil,body,"InputBoxTemplate")
item:SetSize(540,28); item:SetPoint("TOPLEFT",8,-8); item:SetAutoFocus(false)
local status=label(body,"No active loot session",8,-48)
local rows={}
local comparison=label(body,"Select a candidate to compare equipment",12,-358)
comparison:ClearAllPoints(); comparison:SetPoint("BOTTOMLEFT",body,"BOTTOMLEFT",12,80); comparison:SetWidth(850); comparison:SetJustifyH("LEFT")
local icon=body:CreateTexture(nil,"ARTWORK"); icon:SetSize(32,32); icon:SetPoint("TOPLEFT",570,-6); icon:Hide()
local itemHover=CreateFrame("Button",nil,body); itemHover:SetAllPoints(icon)
itemHover:SetScript("OnEnter",function(self) local link=item:GetText(); if link:find("|Hitem:",1,true) then GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetHyperlink(link); GameTooltip:Show() end end)
itemHover:SetScript("OnLeave",function() GameTooltip:Hide() end)
local function safeItemInfo(query)
 local fn=(C_Item and C_Item.GetItemInfo) or GetItemInfo
 if type(fn)=="function" then
  local ok,a,b,c,d,e,g,h,i,j=pcall(fn,query)
  if ok then return a,b,c,d,e,g,h,i,j end
 end
end
local function lootIcon(link)
 local id=type(link)=="string" and tonumber(link:match("item:(%d+)"))
 if not id then return end
 if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(id) end
 if GetItemIcon then return GetItemIcon(id) end
end
local lootQueue={}
local captureLink
local function insertLootLink(link)
 if not isMaster() then return false end
 if type(link)~="string" or not link:find("|Hitem:",1,true) then return false end
 item:SetText(link)
 icon:SetTexture(lootIcon(link) or "Interface\\Icons\\INV_Misc_QuestionMark")
 item:ClearFocus()
 return true
end
item:SetScript("OnReceiveDrag",function()
 local kind,id,link=GetCursorInfo()
 if kind=="item" and (captureLink or insertLootLink)(link or select(2,safeItemInfo(id))) then ClearCursor() end
end)
itemHover:RegisterForClicks("LeftButtonUp")
itemHover:SetScript("OnReceiveDrag",function()
 local kind,id,link=GetCursorInfo()
 if kind=="item" and insertLootLink(link or select(2,safeItemInfo(id))) then ClearCursor() end
end)
itemHover:SetScript("OnClick",function()
 local kind,id,link=GetCursorInfo()
 if kind=="item" and insertLootLink(link or select(2,safeItemInfo(id))) then ClearCursor() else item:SetFocus() end
end)
-- Do not replace Blizzard global item-click or chat-link handlers; use the dedicated loot input and drag/drop.
item:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
item:SetScript("OnEnterPressed",function(self) insertLootLink(self:GetText()); self:ClearFocus() end)
item:SetScript("OnTextChanged",function(self)
 local link=self:GetText()
 if link:find("|Hitem:",1,true) then icon:SetTexture(lootIcon(link) or "Interface\\Icons\\INV_Misc_QuestionMark") end
end)
do
 local itemHint=item:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
 itemHint:SetPoint("LEFT",item,"LEFT",5,0)
 itemHint:SetPoint("RIGHT",item,"RIGHT",-5,0)
 itemHint:SetJustifyH("LEFT")
 itemHint:SetTextColor(.65,.68,.73)
 itemHint:SetText('Awaiting item to roll "Shift Click an item"')
 local function updateItemHint()
  itemHint:SetShown(item:GetText()=="" and not item:HasFocus())
 end
 item:HookScript("OnTextChanged",updateItemHint)
 item:HookScript("OnEditFocusGained",updateItemHint)
 item:HookScript("OnEditFocusLost",updateItemHint)
 item:HookScript("OnShow",updateItemHint)
 updateItemHint()
end
local headers={{"Character",12},{"Request",265},{"Equipped gear",390}}
local headerLabels={}
for i,h in ipairs(headers) do headerLabels[i]=label(body,h[1],h[2],-78); headerLabels[i]:SetTextColor(.79,.64,.39) end
local function groupChannel()
 if IsInRaid() then return "RAID" elseif IsInGroup() then return "PARTY" end
end
local function identityKey(name)
 local k=nameKey(name)
 if k=="nippy cleric" then return "nippy" end
 if k=="singorn nugtusk" then return "singorn" end
 return k
end
local function raidUnit(name)
 local key=identityKey(name); if not key then return end
 local function matches(u,roster)
  if not UnitExists(u) then return false end
  return identityKey(UnitName(u))==key or (UnitFullName and identityKey(UnitFullName(u))==key) or identityKey(roster)==key
 end
 if matches("player") then return "player" end
 if IsInRaid() then
  for i=1,GetNumGroupMembers() do local u="raid"..i; if matches(u,GetRaidRosterInfo(i)) then return u end end
 else
  for i=1,GetNumSubgroupMembers() do local u="party"..i; if matches(u) then return u end end
 end
end
local function classFor(name)
 if not name then return end
 if name=="Example Priest" then return "PRIEST" elseif name=="Example Warrior" then return "WARRIOR" elseif name=="Example Mage" then return "MAGE" end
 local u=raidUnit(name); if u then local _,c=UnitClass(u); return c end
end
local gear={}
local votes={}
local selected
local offset=0
local function pageSize() return math.max(1,math.floor((f:GetHeight()-300)/30)) end
local sessionLink
local incoming
local host
local sessionID
local ballots={}
local liveCouncil={}
local prefix="GREEDLC"
local function send(payload, destination)
 if InCombatLockdown() or (C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()) then return end
 local dest=destination or groupChannel()
 if C_ChatInfo and C_ChatInfo.SendAddonMessage and dest and #payload<=240 then local ok,result=pcall(C_ChatInfo.SendAddonMessage,prefix,payload,dest); return ok and result~=false end
end
local wishAlerts={seen={},queries={},links={},replies={}}
function wishAlerts.notify(id,link,player)
 local key=tostring(id)..":"..tostring(player)
 local now=GetTime()
 if wishAlerts.seen[key] and now-wishAlerts.seen[key]<60 then return end
 wishAlerts.seen[key]=now
 print("|cffffcc66GREED: Wishlisted item dropped!|r "..(link or ("item:"..id)).." - "..player)
end
function wishAlerts.check(id,link)
 if GREEDPotentialLootIsWished and GREEDPotentialLootIsWished(id) then wishAlerts.notify(id,link,UnitName("player") or "You"); return true end
end
local function short(n) return identityKey(n) end
local function mine() return UnitName("player") end
local function isMe(name) local key=identityKey(name); return key~=nil and key==identityKey(mine()) end
local function council(n) return n and (liveCouncil[short(n)] or (host and short(n)==short(host))) end
local slotMap={INVTYPE_HEAD={1},INVTYPE_NECK={2},INVTYPE_SHOULDER={3},INVTYPE_CLOAK={15},INVTYPE_CHEST={5},INVTYPE_ROBE={5},INVTYPE_WRIST={9},INVTYPE_HAND={10},INVTYPE_WAIST={6},INVTYPE_LEGS={7},INVTYPE_FEET={8},INVTYPE_FINGER={11,12},INVTYPE_TRINKET={13,14},INVTYPE_WEAPON={16,17},INVTYPE_2HWEAPON={16,17},INVTYPE_WEAPONMAINHAND={16},INVTYPE_WEAPONOFFHAND={17},INVTYPE_SHIELD={17},INVTYPE_HOLDABLE={17},INVTYPE_RANGED={18},INVTYPE_RANGEDRIGHT={18},INVTYPE_THROWN={18},INVTYPE_RELIC={18},INVTYPE_BODY={4},INVTYPE_TABARD={19}}
local function slotsFor(link)
 if not link then return end
 local id=tonumber(link:match("item:(%d+)"))
 local query=id or link
 local loc
 local instant=(C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
 if type(instant)=="function" then local ok,_,_,_,l=pcall(instant,query); if ok then loc=l end end
 if not slotMap[loc] then local _,_,_,_,_,_,_,_,l=safeItemInfo(query); loc=l end
 return slotMap[loc]
end
local function equipped(link,unit)
 local slots=slotsFor(link); if not slots then return "Item slot unavailable" end
 local out={}
 for _,slot in ipairs(slots) do out[#out+1]=GetInventoryItemLink(unit or "player",slot) or (unit and "Not returned" or "Empty") end
 return #out>0 and table.concat(out," / ") or "Unavailable"
end
local function leader() return isMaster() end
local responses={}
local notes={}
local versions={}
local version="1.4.2"
local updateSeen={}
local function newerVersion(a,b)
 local x,y,z=a:match("^(%d+)%.(%d+)%.(%d+)$")
 local i,j,k=b:match("^(%d+)%.(%d+)%.(%d+)$")
 if not x or not i then return false end
 x,y,z,i,j,k=tonumber(x),tonumber(y),tonumber(z),tonumber(i),tonumber(j),tonumber(k)
 return x>i or (x==i and (y>j or (y==j and z>k)))
end
local function noticeVersion(v)
 if newerVersion(v,version) and not updateSeen[v] then
  updateSeen[v]=true
  print("|cffffcc66[GREED] Guild addon update available!|r Installed: "..version.." | Newer version detected: "..v..". Please check CurseForge for GREED Loot Council.")
 end
end
local function guildVersionCheck()
 if IsInGuild() then send("UPDATE_QUERY\t0\t"..version,"GUILD") end
end
local active=false
local test=false
local refresh
local updateRollUI
local function links(value)
 local out={}; for link in (value or ""):gmatch("(|Hitem:[^|]+|h.-|h)") do out[#out+1]=link end; return out
end
local function duplicate(name)
 local id=sessionLink and sessionLink:match("item:(%d+)"); if not id then return false end
 for _,link in ipairs(links(gear[name])) do if link:match("item:(%d+)")==id then return true end end
 return false
end
local pinnedLink
local gearTip=CreateFrame("GameTooltip","GREEDLootEquipmentTooltip",UIParent,"GameTooltipTemplate")
gearTip:SetFrameStrata("TOOLTIP")
local function hideTips()
 pinnedLink=nil
 gearTip:Hide()
end
local function showGearTip(owner,link)
 if not link then return end
 gearTip:SetOwner(owner,"ANCHOR_RIGHT")
 gearTip:ClearLines()
 local ok=pcall(gearTip.SetHyperlink,gearTip,link)
 if not ok then
  local payload=link:match("|H([^|]+)|h")
  if payload then ok=pcall(gearTip.SetHyperlink,gearTip,payload) end
 end
 if ok then gearTip:Show() else gearTip:Hide() end
end
body:HookScript("OnHide",hideTips)
f:HookScript("OnHide",hideTips)
local lastCaptured,lastCaptureTime
captureLink=function(link)
 if not isMaster() then return false end
 if type(link)~="string" or not link:find("|Hitem:",1,true) then return false end
 if link==lastCaptured and lastCaptureTime and GetTime()-lastCaptureTime<.15 then return true end
 lastCaptured=link; lastCaptureTime=GetTime()
 if active and not test then if #lootQueue>=40 then print("GREED: Loot queue full."); return true end; lootQueue[#lootQueue+1]=link; if refresh then refresh() end; return true end
 return insertLootLink(link)
end
local queue,pending={},nil
local function enqueue(name)
 if not isMaster() or not active or test or responses[name]=="-" then return end
 if isMe(name) then gear[name]=equipped(sessionLink or incoming,"player"); return end
 if pending and pending.name==name then return end
 for _,q in ipairs(queue) do if q.name==name then return end end
 queue[#queue+1]={name=name,link=sessionLink,session=sessionID,store=gear}; gear[name]="Queued"
end
local function scrollResponses(self,delta)
 offset=offset-delta*3; refresh()
end
body:EnableMouseWheel(true); body:SetScript("OnMouseWheel",scrollResponses)
refresh=function()
 local names={}
 for name in pairs(responses) do names[#names+1]=name end
 table.sort(names,function(a,b) local rank={["++"]=1,["+"]=2,["OS"]=3,["-"]=4}; local x,y=rank[responses[a]] or 5,rank[responses[b]] or 5; if x==y then return a<b end return x<y end)
 local count=pageSize()
 offset=math.max(0,math.min(offset,math.max(0,#names-count)))
 for i=count+1,#rows do rows[i]:Hide() end
 for i=1,count do
  if not rows[i] then
   local b=button(body,"",8,-100-(i-1)*30,860,function(self) selected=self.candidate; if not test and selected and (not gear[selected] or not gear[selected]:find("|Hitem:",1,true)) then enqueue(selected) end; refresh() end)
   b.cols={}
   for j,x in ipairs({32,257,382}) do local t=label(b,"",x,-6); t:SetWidth(({215,115,370,90})[j]); t:SetJustifyH("LEFT"); t:SetWordWrap(false); b.cols[j]=t end
   b.classIcon=b:CreateTexture(nil,"ARTWORK"); b.classIcon:SetSize(20,20); b.classIcon:SetPoint("LEFT",6,0)
   b.requestHover=CreateFrame("Button",nil,b); b.requestHover:SetPoint("TOPLEFT",250,0); b.requestHover:SetSize(125,30)
   b.requestHover:SetScript("OnEnter",function(self) local n=notes[b.candidate]; if n and n~="" then GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:AddLine("Response note",.92,.74,.43); GameTooltip:AddLine(n,1,1,1,true); GameTooltip:Show() end end)
   b.requestHover:SetScript("OnLeave",function(self) if GameTooltip:GetOwner()==self then GameTooltip:Hide() end end)
   b.requestHover:SetScript("OnClick",function() selected=b.candidate; refresh() end)
   b.gearParts={}
   for k=1,2 do
    local part=CreateFrame("Button",nil,b)
    part:SetHeight(28); part:SetFrameLevel(b:GetFrameLevel()+5); part:EnableMouse(true)
    part.text=label(part,"",0,-5); part.text:SetJustifyH("LEFT"); part.text:SetWordWrap(false)
    part:RegisterForClicks("LeftButtonUp")
    part:SetScript("OnEnter",function(self)
     if not pinnedLink then showGearTip(self,self.link) end
    end)
    part:SetScript("OnLeave",function() if not pinnedLink then gearTip:Hide() end end)
    part:SetScript("OnHide",function(self) if gearTip:GetOwner()==self then hideTips() end end)
    part:SetScript("OnClick",function(self)
     if not self.link then return end
     if pinnedLink==self.link and gearTip:GetOwner()==self then hideTips(); return end
     pinnedLink=self.link
     showGearTip(self,self.link)
    end)
    b.gearParts[k]=part
   end
   b:EnableMouseWheel(true); b:SetScript("OnMouseWheel",scrollResponses)
   b.requestHover:EnableMouseWheel(true); b.requestHover:SetScript("OnMouseWheel",scrollResponses)
   for _,part in ipairs(b.gearParts) do part:EnableMouseWheel(true); part:SetScript("OnMouseWheel",scrollResponses) end
   rows[i]=b
   b:SetWidth(f:GetWidth()-270)
   b.cols[3]:SetWidth(f:GetWidth()-760)
  end
  local name=names[i+offset]
  rows[i].candidate=name
  rows[i]:SetShown(name~=nil)
  local b=rows[i]
  b:SetBackdropColor(selected==name and .25 or .10,selected==name and .21 or .11,selected==name and .14 or .14,1)
  if name then
   local class=classFor(name); local c=class and RAID_CLASS_COLORS[class]
   b.cols[1]:SetText(name); b.cols[1]:SetTextColor(c and c.r or .9,c and c.g or .9,c and c.b or .9)
   local coords=class and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
   if coords then b.classIcon:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"); b.classIcon:SetTexCoord(unpack(coords)); b.classIcon:Show() else b.classIcon:Hide() end
   local req=responses[name]; b.cols[2]:SetText((req=="++" and "++ BiS" or req=="+" and "+ Upgrade" or req=="-" and "Pass" or req)..(notes[name] and notes[name]~="" and " *" or ""))
   if req=="++" then b.cols[2]:SetTextColor(.48,.86,.61) elseif req=="+" then b.cols[2]:SetTextColor(.9,.7,.36) else b.cols[2]:SetTextColor(.65,.68,.73) end
   local value=gear[name] or "Unavailable"
   local first,second=value:match("^(.-) / (.+)$")
   local parts=first and {first,second} or {value}
   b.cols[3]:SetText("")
   local width=math.max(40,b:GetWidth()-400)
   local x=382
   local gap=12
   for k,part in ipairs(b.gearParts) do
    local v=parts[k]
    local newLink=links(v)[1]; if part.link~=newLink and gearTip:GetOwner()==part then hideTips() end
    part.link=newLink; part.text:SetText(v or "")
    part.text:SetWidth(0)
    local natural=math.ceil(part.text:GetStringWidth())+6
    local available=math.max(1,382+width-x)
    local limit=(k==1 and #parts==2) and math.max(1,(width-gap)/2) or available
    local actual=math.max(1,math.min(natural,limit,available))
    part:ClearAllPoints(); part:SetPoint("TOPLEFT",b,"TOPLEFT",x,0)
    part:SetWidth(actual); part.text:SetWidth(math.max(1,actual-4))
    part:SetShown(v~=nil)
    x=x+actual+gap
   end
  end
 end
 comparison:SetText(selected and ("Selected: "..selected.."\nEquipped: "..(gear[selected] or "Unavailable").."\nRequested: "..(sessionLink or item:GetText())..(duplicate(selected) and "\nAlready equipped" or "")) or "Select a candidate to compare equipment")
 local texture=lootIcon(item:GetText()); icon:SetTexture(texture or "Interface\\Icons\\INV_Misc_QuestionMark")
 if updateRollUI then updateRollUI() end
 status:SetText((test and "TEST SESSION" or active and "Loot session active" or "No active loot session").."  /  "..#names.." responses"..(#names>count and ("  |  "..(offset+1).."-"..math.min(offset+count,#names).." / "..#names) or ""))
end
local function announce()
 if active and not test then print("GREED: Finish the current item first."); return end
 if not groupChannel() then print("GREED: Join a party or raid first."); return end
 if not leader() then print("GREED: Raid leader or assistant required."); return end
 local link=item:GetText()
 if not link:find("|Hitem:",1,true) then print("GREED: Paste an item link first."); return end
 responses={}; notes={}; gear={}; votes={}; ballots={}; selected=nil; offset=0; sessionLink=link; incoming=link; host=mine(); sessionID=tostring(time()).."-"..tostring(math.random(1000,9999)); liveCouncil={}; for n in pairs(GREEDLootDB.council) do liveCouncil[short(n)]=true end; active=true; test=false; refresh()
 send("START\t"..sessionID.."\t"..link)
 for n in pairs(liveCouncil) do send("COUNCIL\t"..sessionID.."\t"..n) end
 SendChatMessage("[GREED] "..link.." - + Upgrade / ++ BiS / - Pass",groupChannel())
end
controls[#controls+1]=button(body,"Announce",630,-6,110,announce)
controls[#controls+1]=button(body,"End session",750,-6,110,function() if not isMaster() then return end; if not test and active and sessionID and isMe(host) then send("END\t"..sessionID) end; active=false; test=false; incoming=nil; refresh() end)
button(body,"Previous",8,-425,85,function() offset=offset-pageSize(); refresh() end)
button(body,"Next",98,-425,85,function() offset=offset+pageSize(); refresh() end)
local function clearLoot()
 active=false; test=false; incoming=nil; sessionLink=nil; sessionID=nil; host=nil
 responses={}; notes={}; gear={}; votes={}; ballots={}; liveCouncil={}; queue={}; selected=nil; offset=0
 item:SetText(""); if #lootQueue>0 then insertLootLink(table.remove(lootQueue,1)) end; hideTips(); refresh()
end
local function recordAward(custom)
 if not isMaster() then return end
 if not active then print("GREED: No active loot session."); return end
 if not selected or not responses[selected] or responses[selected]=="-" then print("GREED: Select an eligible candidate first."); return end
 if not test and (not leader() or not isMe(host)) then print("GREED: Only the admin who started this roll can award it."); return end
 if not test then
  if not groupChannel() or not sessionLink then print("GREED: Missing group or loot item."); return end
  GREEDLootDB.history=GREEDLootDB.history or {}
  table.insert(GREEDLootDB.history,{item=sessionLink,recipient=selected,response=responses[selected],time=time(),message=custom})
  local announcement="[GREED] Award recorded: "..sessionLink.." -> "..selected
  if custom and custom~="" then announcement=announcement.." - "..custom end
  if #announcement>255 then print("GREED: Winner message too long."); table.remove(GREEDLootDB.history); return end
  SendChatMessage(announcement,groupChannel())
  send("END\t"..sessionID)
 end
 clearLoot()
end
do
 local reward=button(body,"Reward Item",290,-425,180,function() recordAward() end)
 reward:ClearAllPoints(); reward:SetPoint("BOTTOMLEFT",body,"BOTTOMLEFT",290,34)
 reward:SetHeight(38)
 reward:SetBackdropColor(.70,.50,.22,1)
 reward:SetBackdropBorderColor(.95,.78,.44,1)
 reward.greedActive=true
 local t=reward:GetFontString()
 local font,_,flags=t:GetFont()
 if font then t:SetFont(font,16,flags) end
 t:SetTextColor(.09,.07,.04)
 reward:SetScript("OnEnter",function(self) self:SetBackdropColor(.86,.66,.32,1); self:SetBackdropBorderColor(1,.86,.55,1) end)
 reward:SetScript("OnLeave",function(self) self:SetBackdropColor(.70,.50,.22,1); self:SetBackdropBorderColor(.95,.78,.44,1) end)
 controls[#controls+1]=reward
end
local awardDialog=CreateFrame("Frame",nil,f,"BackdropTemplate")
awardDialog:SetSize(490,165); awardDialog:SetPoint("CENTER"); awardDialog:SetFrameStrata("DIALOG"); awardDialog:EnableMouse(true)
awardDialog:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1}); awardDialog:SetBackdropColor(.08,.09,.11,1); awardDialog:SetBackdropBorderColor(.79,.64,.39,1)
local awardTitle=label(awardDialog,"Winner message",14,-12); awardTitle:SetWidth(460); awardTitle:SetJustifyH("LEFT")
local awardInput=CreateFrame("EditBox",nil,awardDialog,"InputBoxTemplate"); awardInput:SetSize(450,30); awardInput:SetPoint("TOPLEFT",18,-65); awardInput:SetAutoFocus(false); awardInput:SetMaxLetters(100)
local awardSession,awardWinner,awardStore
local function confirmAward()
 if not isMaster() then awardDialog:Hide(); return end
 if not active or selected~=awardWinner or sessionID~=awardSession or responses~=awardStore then awardDialog:Hide(); print("GREED: Loot selection changed."); return end
 local message=awardInput:GetText():gsub("[%c|]"," "):match("^%s*(.-)%s*$")
 if not test and #( "[GREED] Award recorded: "..sessionLink.." -> "..selected.." - "..message)>255 then print("GREED: Shorten the winner message."); return end
 awardDialog:Hide(); recordAward(message)
end
button(awardDialog,"Confirm award",14,-115,150,confirmAward)
button(awardDialog,"Cancel",175,-115,100,function() awardDialog:Hide() end)
awardInput:SetScript("OnEscapePressed",function() awardDialog:Hide() end); awardInput:SetScript("OnEnterPressed",confirmAward)
awardDialog:Hide()
controls[#controls+1]=button(body,"Award + message",480,-425,195,function()
 if not isMaster() then return end
 if not active then print("GREED: No active loot session."); return end
 if not selected or not responses[selected] or responses[selected]=="-" then print("GREED: Select an eligible candidate first."); return end
 if not test and (not leader() or not isMe(host)) then print("GREED: Only the admin who started this roll can award it."); return end
 awardSession=sessionID; awardWinner=selected; awardStore=responses; awardTitle:SetText("Winner: "..selected.."\nAdd a custom raid announcement:"); awardInput:SetText("Congratulations!"); awardDialog:Show(); awardInput:SetFocus(); awardInput:HighlightText()
end)
controls[#controls+1]=button(body,"Clear",188,-425,90,function()
 if not isMaster() then return end
 if active and not test and isMe(host) and sessionID then send("END\t"..sessionID) end
 clearLoot()
end)
-- Fallback for bag implementations that do not call either link handler.
local function bagShiftClick(self)
 if not wantsLink() or not IsShiftKeyDown() then return end
 local bag=self.GetBagID and self:GetBagID()
 if bag==nil and self:GetParent() and self:GetParent().GetID then bag=self:GetParent():GetID() end
 local slot=self.GetID and self:GetID()
 if bag==nil or not slot then return end
 local getter=(C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
 if getter then local ok,link=pcall(getter,bag,slot); if ok and link then captureLink(link) end end
end
if hooksecurefunc and ContainerFrameItemButton_OnModifiedClick then
 hooksecurefunc("ContainerFrameItemButton_OnModifiedClick",bagShiftClick)
end
local raidAnnouncement={}
do
 local banner=CreateFrame("Frame",nil,UIParent,"BackdropTemplate")
 banner:SetSize(650,110); banner:SetPoint("TOP",UIParent,"TOP",0,-95); banner:SetFrameStrata("TOOLTIP"); banner:EnableMouse(false)
 banner:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 banner:SetBackdropColor(.06,.06,.07,.88); banner:SetBackdropBorderColor(.79,.64,.39,1)
 local title=banner:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); title:SetPoint("TOP",0,-12); title:SetText("GREED ANNOUNCEMENT"); title:SetTextColor(.79,.64,.39)
 local message=banner:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); message:SetPoint("TOPLEFT",18,-36); message:SetPoint("BOTTOMRIGHT",-18,10); message:SetJustifyH("CENTER"); message:SetJustifyV("MIDDLE"); message:SetWordWrap(true)
 local font=message:GetFont(); if font then message:SetFont(font,26,"OUTLINE") end; message:SetTextColor(1,.82,.43)
 banner:Hide()
 local seen,last={},{}
 local function clean(v) return (v:gsub("[%c|]"," "):match("^%s*(.-)%s*$")) end
 function raidAnnouncement.show(author,id,value)
  if not isAdminName(author) or type(value)~="string" or #value>180 or #id>40 then return end
  value=clean(value); if value=="" then return end
  local now=GetTime(); local key=nameKey(author); if not key then return end
  for k,t in pairs(seen) do if now-t>120 then seen[k]=nil end end
  local token=key..":"..id
  if seen[token] or (last[key] and now-last[key]<3) then return end
  seen[token]=now; last[key]=now
  message:SetText(value); banner:SetHeight( math.max(110, message:GetStringHeight()+56) ); banner:SetAlpha(0); banner.startTime=now; banner.untilTime=now+6.5; banner:Show()
  if not GREEDLootDB.muteRoll and PlaySoundFile then pcall(PlaySoundFile,"Interface\\AddOns\\GREED_LootCouncil\\Sounds\\LootChime.wav","Master") end
 end
 banner:SetScript("OnUpdate",function(self) local remaining=self.untilTime-GetTime(); if remaining<=0 then self:Hide() else local a=math.max(0,math.min(1,(GetTime()-self.startTime)/1,remaining/1.5)); self:SetAlpha(a*a*(3-2*a)) end end)
 local panel=CreateFrame("Frame",nil,UIParent,"BackdropTemplate"); panel:SetSize(490,170); panel:SetPoint("CENTER"); panel:SetFrameStrata("DIALOG"); panel:EnableMouse(true)
 panel:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1}); panel:SetBackdropColor(.08,.09,.11,1); panel:SetBackdropBorderColor(.79,.64,.39,1)
 label(panel,"GREED Guild Announcement",16,-14):SetTextColor(.92,.74,.43)
 local input=CreateFrame("EditBox",nil,panel,"InputBoxTemplate"); input:SetSize(450,30); input:SetPoint("TOPLEFT",20,-62); input:SetAutoFocus(false); input:SetMaxLetters(180)
 local lastSent=-10; local serial=0
 local function broadcast()
  if not isMaster() then panel:Hide(); return end
  local value=clean(input:GetText()); if value=="" or #value>180 then print("GREED: Enter a message of up to 180 bytes."); return end
  if not IsInGuild() then print("GREED: Join a guild first."); return end
  if GetTime()-lastSent<3 then print("GREED: Wait before sending another announcement."); return end
  lastSent=GetTime(); serial=serial+1; local id=tostring(time()).."-"..serial
  if not send("ANNOUNCE\t"..id.."\t"..value,"GUILD") then print("GREED: Announcement unavailable right now."); return end; raidAnnouncement.show(UnitName("player"),id,value); panel:Hide()
 end
 button(panel,"Broadcast",16,-116,145,broadcast); button(panel,"Cancel",174,-116,100,function() panel:Hide() end)
 input:SetScript("OnEscapePressed",function() panel:Hide() end); input:SetScript("OnEnterPressed",broadcast); panel:Hide()
 local launch=button(f,"Announcement",0,0,145,function() if not isMaster() then return end; input:SetText(""); panel:Show(); input:SetFocus() end)
 launch:ClearAllPoints(); launch:SetPoint("TOPRIGHT",f,"TOPRIGHT",-85,-10); launch:Hide()
 function raidAnnouncement.toggle() if not isMaster() then return end; GREEDLootDB.broadcastUnlocked=GREEDLootDB.broadcastUnlocked or {}; GREEDLootDB.broadcastUnlocked[nameKey(UnitName("player"))]=true; f:Show(); launch:Show() end
 function raidAnnouncement.permissions() local allowed=isMaster() and GREEDLootDB and GREEDLootDB.broadcastUnlocked and GREEDLootDB.broadcastUnlocked[nameKey(UnitName("player"))]; launch:SetShown(not not allowed); if not allowed then panel:Hide() end end
end
local function authorized(sender)
 return isAdminName(sender)
end
local function permissions()
 local allowed=isMaster()
 raidLeaderButton:SetShown(allowed)
 raidAnnouncement.permissions()
 for _,control in ipairs(controls) do control:SetShown(allowed) end
 item:EnableMouse(allowed)
 if allowed then item:Enable() else item:ClearFocus(); item:Disable(); awardDialog:Hide() end
 if f.tabs then f.tabs:SetShown(allowed and not mini) end
 if not allowed and not mini then f.page="Loot Council"; if f.extra then f.extra:Hide() end; body:Show() end
end
local events=CreateFrame("Frame")
local nextInspect=0
local function finishInspect(value)
 local q=pending; pending=nil; nextInspect=GetTime()+2
 if q and q.store==gear and active and not test and responses[q.name]~="-" then
  if not (gear[q.name] and gear[q.name]:find("|Hitem:",1,true)) or (q.retried and value:find("|Hitem:",1,true) and not value:find("Not returned",1,true)) then gear[q.name]=value end
  if value:find("Not returned",1,true) and not q.retried then q.retried=true; queue[#queue+1]=q end
  if sessionID then send("VIEWGEAR\t"..sessionID.."\t"..q.name.."\t"..gear[q.name]) end
  refresh()
 end
end
events:SetScript("OnUpdate",function()
 if not isMaster() then pending=nil; queue={}; return end
 if pending then if GetTime()>pending.deadline then finishInspect("Inspect timed out") end; return end
 if #queue==0 or GetTime()<nextInspect or InCombatLockdown() or (InspectFrame and InspectFrame:IsShown()) then return end
 local q=table.remove(queue,1)
 if not active or test or q.store~=gear or responses[q.name]=="-" then return end
 if gear[q.name] and gear[q.name]:find("|Hitem:",1,true) and not (q.retried and gear[q.name]:find("Not returned",1,true)) then return end
 local u=raidUnit(q.name)
 if not u or not UnitExists(u) then gear[q.name]="Player not found"; refresh(); return end
 if UnitIsUnit(u,"player") then gear[q.name]=equipped(sessionLink); refresh(); return end
 if not CanInspect or not NotifyInspect then gear[q.name]="Inspect unavailable"; refresh(); return end
 local canOK,can=pcall(CanInspect,u)
 if not canOK or not can then gear[q.name]="Client denied inspect"; refresh(); return end
 q.guid=UnitGUID(u); q.deadline=GetTime()+5; pending=q; if not q.retried then gear[q.name]="Inspecting..." end; refresh()
 local ok=pcall(NotifyInspect,u); if not ok then finishInspect("Inspect request failed") end
end)
events:RegisterEvent("INSPECT_READY")
events:RegisterEvent("GET_ITEM_INFO_RECEIVED")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("CHAT_MSG_PARTY")
events:RegisterEvent("CHAT_MSG_PARTY_LEADER")
events:RegisterEvent("CHAT_MSG_RAID")
events:RegisterEvent("CHAT_MSG_RAID_LEADER")
events:RegisterEvent("CHAT_MSG_ADDON")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:RegisterEvent("PARTY_LOOT_METHOD_CHANGED")
local function responseToken(message)
 if type(message)~="string" then return end
 local trimmed=message:match("^%s*(.-)%s*$")
 if trimmed:sub(1,2)=="++" then return "++" end
 if trimmed:sub(1,1)=="+" then return "+" end
 if trimmed=="-" or trimmed=="OS" then return trimmed end
end
events:SetScript("OnEvent",function(_,event,msg,sender,channel,author)
 local request=responseToken(msg)
 if event=="INSPECT_READY" then
  if pending and msg==pending.guid then
   local u=raidUnit(pending.name); local value="Unavailable"
   if u and UnitGUID(u)==pending.guid then local ok,result=pcall(equipped,pending.link,u); if ok then value=result else value="Equipment API error" end end
   finishInspect(value)
  end
  return
 elseif event=="GET_ITEM_INFO_RECEIVED" then
  local texture=lootIcon(item:GetText()); if texture then icon:SetTexture(texture) end
  if active and not test then for n,req in pairs(responses) do if req~="-" and isMe(n) then local g=equipped(sessionLink or incoming); if g~="Unavailable" and g~="Item slot unavailable" and g~=gear[n] then gear[n]=g; if sessionID then send("GEAR\t"..sessionID.."\t"..g) end end end end; refresh() end; return
 elseif event=="PLAYER_LOGIN" then
  if C_Timer and C_Timer.After then C_Timer.After(8,guildVersionCheck) else guildVersionCheck() end
  return
 elseif event=="ADDON_LOADED" then
  if msg~=addon then return end
  GREEDLootDB=GREEDLootDB or {council={}}
  GREEDLootDB.council=GREEDLootDB.council or {}
  GREEDLootDB.admins=GREEDLootDB.admins or {}
  f:SetScale(GREEDLootDB.scale or 1)
  f:SetSize(math.max(1140,math.min(1600,tonumber(GREEDLootDB.width) or 1140)),math.max(610,math.min(1100,tonumber(GREEDLootDB.height) or 610)))
  if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then C_ChatInfo.RegisterAddonMessagePrefix(prefix) end
  raidAnnouncement.permissions()
 elseif event=="GROUP_ROSTER_UPDATE" or event=="PARTY_LOOT_METHOD_CHANGED" then
  permissions()
  if active and not test and not authorized(host) then clearLoot() end
  if not IsInGroup() and not test and active then clearLoot() end
 elseif event=="CHAT_MSG_ADDON" then
  if msg~=prefix or (channel~="RAID" and channel~="PARTY" and channel~="GUILD") or type(sender)~="string" or type(author)~="string" then return end
  local op,id,data=sender:match("^([^\t]+)\t([^\t]+)\t?(.*)$")
  if not op then return end
  if op=="ANNOUNCE" then if (channel=="GUILD" or raidUnit(author)) and authorized(author) then raidAnnouncement.show(author,id,data) end; return end
  if channel=="GUILD" then
   if not isMe(author) and data:match("^%d+%.%d+%.%d+$") then
    if op=="UPDATE_QUERY" then noticeVersion(data); if newerVersion(version,data) then send("UPDATE_REPLY\t0\t"..version,"GUILD") end
    elseif op=="UPDATE_REPLY" then noticeVersion(data) end
   end
   return
  end
  if op=="WISH_QUERY" then
   if not authorized(author) or not raidUnit(author) or isMe(author) then return end
   local itemID=tonumber(id)
   if not itemID or itemID<1 or itemID%1~=0 then return end
   local link=data:match("(|c%x+|Hitem:.-|h.-|h|r)")
   if not link or tonumber(link:match("item:(%d+)"))~=itemID then return end
   wishAlerts.queries[itemID]=GetTime(); wishAlerts.links[itemID]=link
   if wishAlerts.check(itemID,link) then
    local key=author..":"..id; local now=GetTime()
    if not wishAlerts.replies[key] or now-wishAlerts.replies[key]>=60 then
     if send("WISH_MATCH\t"..id.."\t0") then wishAlerts.replies[key]=now end
    end
   end
   return
  end
  if op=="WISH_MATCH" then
   local itemID=tonumber(id)
   if raidUnit(author) and itemID and wishAlerts.queries[itemID] and GetTime()-wishAlerts.queries[itemID]<60 then
    wishAlerts.notify(itemID,wishAlerts.links[itemID],author)
   end
   return
  end
  if op=="VERSION_QUERY" then if raidUnit(author) and not isMe(author) then send("VERSION_REPLY\t0\t"..version) end; return end
  if op=="VERSION_REPLY" then if raidUnit(author) and data:match("^%d+%.%d+%.%d+$") then versions[UnitName(raidUnit(author))]=data end; return end
  if op=="ADMIN" and ownerName(author) then
   local action,n=data:match("^(%a+)\t(.+)$")
   local k=nameKey(n)
   if k and not adminNames[k] then
    if action=="add" then GREEDLootDB.admins[k]=true elseif action=="remove" then GREEDLootDB.admins[k]=nil end
    permissions()
   end
   return
  end
  if op=="START" and authorized(author) and not isMe(author) and data:find("|Hitem:",1,true) then
   sessionID=id; host=author; incoming=data; sessionLink=data; item:SetText(data); responses={}; notes={}; gear={}; ballots={}; votes={}; liveCouncil={}; selected=nil; offset=0; active=true; test=false; permissions(); refresh(); if not GREEDLootDB.quiet and not InCombatLockdown() and isMaster() then f:Show() end
  elseif id==sessionID and active and not test then
   if op=="VIEWGEAR" and authorized(author) and short(author)==short(host) then local n,g=data:match("^([^\t]+)\t(.*)$"); if n and responses[n] then gear[n]=g; refresh() end
   elseif op=="GEAR" then for n in pairs(responses) do if short(n)==short(author) then gear[n]=data end end; refresh()
   elseif op=="END" and short(author)==short(host) then clearLoot() end
  end
  return
 elseif type(msg)=="string" and type(sender)=="string" and msg:sub(1,8)=="[GREED] " and authorized(sender) then
  local link=msg:match("(|c%x+|Hitem:.-|h.-|h|r)")
  if link and msg:find("++ BiS",1,true) then
   if sessionID and active and sessionLink==link and short(host)==short(sender) then return end
   incoming=link; host=sender; sessionID=nil; ballots={}; liveCouncil={}
   if true then
    sessionLink=link; item:SetText(link); responses={}; notes={}; gear={}; votes={}; selected=nil; offset=0; active=true; test=false; refresh()
    if not GREEDLootDB.quiet and not InCombatLockdown() and isMaster() then f:Show() end
   end
  end
 elseif (active or incoming) and not test and request and type(sender)=="string" then
   notes[sender]=msg:match("^%s*%+%+?%s*(.-)%s*$") or ""
   msg=request
  responses[sender]=msg; if msg~="-" and not isMe(sender) and active then enqueue(sender) end; if isMe(sender) and msg~="-" then gear[sender]=equipped(incoming or sessionLink); if sessionID then send("GEAR\t"..sessionID.."\t"..gear[sender]) end end; if msg=="-" then for voter,candidate in pairs(ballots) do if candidate==short(sender) then ballots[voter]=nil end end end; refresh()
 elseif active and not test and type(msg)=="string" and type(sender)=="string" and responses[sender] and responses[sender]~="-" then
  local supplied=links(msg); if #supplied>0 then
   local expected=slotsFor(sessionLink); local valid={}; for _,link in ipairs(supplied) do local actual=slotsFor(link); if expected and actual then for _,a in ipairs(actual) do for _,b in ipairs(expected) do if a==b then valid[#valid+1]=link; break end end end end end
   if #valid>0 then gear[sender]=table.concat(valid," / "); refresh() end
  end
 end
end)
SLASH_GREEDLOOT1="/greed"
SlashCmdList.GREEDLOOT=function(msg)
 if (msg or ""):lower():match("^%s*version%s*$") then print("|cffffcc66[GREED]|r Installed version: "..version); guildVersionCheck(); return end
 local cmd,arg=msg:match("^(%S*)%s*(.-)$")
 if cmd=="broadcast" then if isMaster() then raidAnnouncement.toggle() end; return end
 if cmd=="admin" then
  if not (ownerName(UnitName("player")) or (UnitFullName and ownerName(UnitFullName("player")))) then return end
  if arg=="list" then for n in pairs(adminNames) do print("GREED: Built-in admin: "..n) end; for n in pairs(GREEDLootDB.admins) do print("GREED: Admin: "..n) end; return end
  if arg~="add" and arg~="remove" then print("GREED: /greed admin add|remove|list"); return end
  if not UnitIsPlayer("target") then print("GREED: Target a player first."); return end
  local n=UnitName("target"); local k=nameKey(n)
  if not k or adminNames[k] then print("GREED: Built-in admin cannot be changed."); return end
  GREEDLootDB.admins[k]=arg=="add" and true or nil
  send("ADMIN\t0\t"..arg.."\t"..n); permissions(); print("GREED: "..arg.." "..n); return
 elseif cmd=="sound" then GREEDLootDB.muteRoll=not GREEDLootDB.muteRoll; print("GREED: Roll sound "..(GREEDLootDB.muteRoll and "off" or "on")); return end
 if not isMaster() and cmd~="" then print("GREED: Read-only viewer."); return end
 if cmd=="quiet" then
  GREEDLootDB.quiet=not GREEDLootDB.quiet; print("GREED: automatic popup "..(GREEDLootDB.quiet and "disabled" or "enabled"))
 elseif cmd=="respond" then
  if incoming and IsInRaid() and (arg=="+" or arg=="++" or arg=="-" or arg=="OS") then
   SendChatMessage(arg,groupChannel())
   if arg~="-" and not sessionID then SendChatMessage("[GREED GEAR] "..equipped(incoming),groupChannel()) end
  end
 elseif cmd=="history" then
  for _,entry in ipairs(GREEDLootDB.history or {}) do print(entry.time and date("%d/%m/%Y %H:%M",entry.time) or "Date unavailable",entry.item,entry.recipient,entry.response) end
 elseif cmd=="gear" then
  if IsInRaid() and (arg~="" or incoming) then SendChatMessage("[GREED GEAR] "..equipped(arg~="" and arg or incoming),groupChannel()) end
 elseif cmd=="test" then
  active=true; test=true; incoming=nil; sessionID=nil; ballots={}; sessionLink=nil; selected=nil; offset=0; votes={}; gear={["Example Priest"]="Example staff",["Example Warrior"]="Example sword"}
  item:SetText("Example raid item")
  responses={["Example Priest"]="++",["Example Warrior"]="+",["Example Mage"]="-"}
  refresh(); f:Show()
 elseif cmd=="council" then
  if arg~="" then GREEDLootDB.council[arg]=not GREEDLootDB.council[arg] or nil end
  print("GREED: Local council list (not synchronized):")
  for name in pairs(GREEDLootDB.council) do print(name) end
  print("Use /greed council CharacterName to toggle membership.")
 else f:SetShown(not f:IsShown()) end
end
local tabs=CreateFrame("Frame",nil,f); tabs:SetPoint("TOPLEFT",12,-70); tabs:SetSize(876,34); f.tabs=tabs
local extra=CreateFrame("Frame",nil,f); extra:SetPoint("TOPLEFT",12,-108); extra:SetPoint("BOTTOMRIGHT",-12,12); f.extra=extra; extra:Hide()
local info=label(extra,"",12,-12); info:SetWidth(840); info:SetJustifyH("LEFT")
local entry=CreateFrame("EditBox",nil,extra,"InputBoxTemplate"); entry:SetSize(300,30); entry:SetPoint("TOPLEFT",12,-52); entry:SetAutoFocus(false)
-- Daily history uses local client calendar dates; older awards remain saved.
local historyScroll=CreateFrame("ScrollFrame",nil,extra,"UIPanelScrollFrameTemplate")
greedScrollTheme(historyScroll)
historyScroll:SetPoint("TOPLEFT",12,-44); historyScroll:SetPoint("BOTTOMRIGHT",-32,16)
local historyContent=CreateFrame("Frame",nil,historyScroll)
historyContent:SetSize(1,1); historyScroll:SetScrollChild(historyContent)
local historyRows={}
local historyDay,historyCount
local function renderHistory(reset)
 local today=date("%Y-%m-%d")
 local h=GREEDLootDB.history or {}
 local previous=reset and 0 or historyScroll:GetVerticalScroll()
 local width=math.max(100,historyScroll:GetWidth())
 historyContent:SetWidth(width)
 local y,n=0,0
 for i=#h,1,-1 do
  local e=h[i]
  if e.time and date("%Y-%m-%d",e.time)==today then
   n=n+1
   local row=historyRows[n]
   if not row then
    row=CreateFrame("Frame",nil,historyContent,"BackdropTemplate")
    row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"})
    row.text=label(row,"",10,-8); row.text:SetJustifyH("LEFT"); row.text:SetJustifyV("TOP"); row.text:SetWordWrap(true)
    historyRows[n]=row
   end
   row:SetBackdropColor(.13,.14,.17,n%2==0 and .65 or 1)
   row:ClearAllPoints(); row:SetPoint("TOPLEFT",historyContent,"TOPLEFT",0,-y)
   row:SetWidth(width); row.text:SetWidth(width-20)
   local request=({["++"]="BiS",["+"]="Upgrade",["OS"]="Off spec",["-"]="Pass"})[e.response] or e.response or ""
   row.text:SetText(date("%H:%M:%S",e.time).."  |  "..(e.item or "?").."  ->  "..(e.recipient or "?").."  ("..request..")"..(e.message and e.message~="" and ("\n"..e.message) or ""))
   local height=math.max(34,row.text:GetStringHeight()+16)
   row:SetHeight(height); row:Show(); y=y+height+3
  end
 end
 for i=n+1,#historyRows do historyRows[i]:Hide() end
 historyContent:SetHeight(math.max(1,y))
 info:SetText("Today's loot history  |  "..date("%d/%m/%Y").."  |  "..n.." awards"..(n==0 and "  -  No awards recorded today." or ""))
 historyScroll:UpdateScrollChildRect()
 historyScroll:SetVerticalScroll(math.min(previous,historyScroll:GetVerticalScrollRange()))
 historyDay=today; historyCount=#h
end
historyScroll:Hide()
historyScroll:EnableMouseWheel(true)
historyScroll:SetScript("OnMouseWheel",function(self,delta)
 self:SetVerticalScroll(math.max(0,math.min(self:GetVerticalScrollRange(),self:GetVerticalScroll()-delta*45)))
end)
historyScroll:SetScript("OnSizeChanged",function(self) if self:IsShown() and GREEDLootDB then renderHistory(false) end end)
local historyElapsed=0
historyScroll:SetScript("OnUpdate",function(_,elapsed)
 historyElapsed=historyElapsed+elapsed
 if historyElapsed<1 then return end
 historyElapsed=0
 if historyDay~=date("%Y-%m-%d") or historyCount~=#(GREEDLootDB.history or {}) then renderHistory(historyDay~=date("%Y-%m-%d")) end
end)
local lootPicker=CreateFrame("Frame",nil,extra)
lootPicker:SetPoint("TOPLEFT",12,-90); lootPicker:SetPoint("BOTTOMRIGHT",-12,12)
local lootButtons={}
local detected={}
local function scanLoot()
 detected={}
 if not isMaster() or not GetNumLootItems or not GetLootSlotLink then return end
 for i=1,GetNumLootItems() do local link=GetLootSlotLink(i); local _,_,_,_,quality=GetLootSlotInfo(i); if link and quality and quality>=3 then detected[#detected+1]=link end end
end
local function renderLoot()
 for i,b in ipairs(lootButtons) do b:Hide() end
 for i,link in ipairs(detected) do
  local b=lootButtons[i]
  if not b then b=button(lootPicker,"",0,-(i-1)*34,650,function(self) if not isMaster() or active then print("GREED: Finish the current roll first."); return end; insertLootLink(self.link); f.page="Loot Council"; extra:Hide(); body:Show() end); lootButtons[i]=b; b:HookScript("OnEnter",function(self) showGearTip(self,self.link) end); b:HookScript("OnLeave",hideTips) end
  b.link=link; b:SetText(link); b:Show()
 end
end
local lootEvents=CreateFrame("Frame"); lootEvents:RegisterEvent("LOOT_OPENED"); lootEvents:SetScript("OnEvent",function() scanLoot(); if GetNumLootItems and GetLootSlotLink then
 for i=1,GetNumLootItems() do
  local link=GetLootSlotLink(i); local id=link and tonumber(link:match("item:(%d+)"))
  if id then
   wishAlerts.check(id,link)
   if isMaster() and IsInGroup() then
    local now=GetTime()
    if not wishAlerts.queries[id] or now-wishAlerts.queries[id]>=60 then
     wishAlerts.links[id]=link; wishAlerts.queries[id]=now
     if not send("WISH_QUERY\t"..id.."\t"..link) then wishAlerts.queries[id]=nil elseif GREEDPotentialLootIsWished and GREEDPotentialLootIsWished(id) then send("WISH_MATCH\t"..id.."\t0") end
    end
   end
  end
 end
 end; if isMaster() and #detected>0 then print("GREED: "..#detected.." rare/epic loot items detected. Open the Detected loot tab.") end; if f.page=="Detected loot" then renderLoot() end end)
local versionText=label(extra,"",12,-95); versionText:SetWidth(1000); versionText:SetJustifyH("LEFT")
local function renderVersions()
 local lines={}; for i=1,GetNumGroupMembers() do local u=IsInRaid() and "raid"..i or (i==GetNumGroupMembers() and "player" or "party"..i); local n=UnitName(u); if n then local v=UnitIsUnit(u,"player") and version or versions[n]; lines[#lines+1]=n.."  -  "..(v and (v..(v==version and " (matching)" or " (different version)")) or "No response") end end; table.sort(lines); versionText:SetText(table.concat(lines,"\n"))
end
local versionButton=button(extra,"Check versions",12,-50,160,function() versions={}; send("VERSION_QUERY\t0"); renderVersions() end)
versionText:Hide(); versionButton:Hide(); lootPicker:Hide()
extra:HookScript("OnUpdate",function(self,elapsed) if f.page~="Versions" then return end; self.elapsed=(self.elapsed or 0)+elapsed; if self.elapsed>1 then self.elapsed=0; renderVersions() end end)
f.chimeCheck=CreateFrame("CheckButton",nil,extra,"UICheckButtonTemplate")
f.chimeCheck:SetPoint("TOPLEFT",12,-105)
f.chimeCheck.text=label(f.chimeCheck,"Enable loot chime",32,-7)
f.chimeCheck:SetScript("OnClick",function(self) GREEDLootDB.muteRoll=not self:GetChecked() end)
f.chimeCheck:Hide()
local function page(name)
 if not isMaster() then return end
 for n,b in pairs(f.tabButtons or {}) do b.greedActive=n==name; b:SetBackdropColor(n==name and .25 or .13,n==name and .21 or .14,n==name and .14 or .17,1); b:SetBackdropBorderColor(n==name and .82 or .40,n==name and .65 or .34,n==name and .36 or .24,1) end
 f.page=name; body:SetShown(name=="Loot Council" and not mini); extra:SetShown(name~="Loot Council" and not mini)
 historyScroll:Hide(); lootPicker:Hide(); versionText:Hide(); versionButton:Hide(); f.chimeCheck:Hide()
 entry:SetShown(name=="Council Members")
 for _,b in ipairs(f.extraButtons or {}) do b:Hide() end
 if name=="Council Members" then
  local names={}; for n in pairs(GREEDLootDB.council or {}) do names[#names+1]=n end; table.sort(names)
  info:SetText("Local council members: "..table.concat(names,", ").."\nEnter a character name to toggle membership.")
  f.extraButtons[1]:Show()
 elseif name=="Detected loot" then
  info:SetText("Detected rare and epic loot - select an item to prepare its announcement."); lootPicker:Show(); renderLoot()
 elseif name=="Versions" then
  info:SetText("GREED addon versions - no response does not prove the addon is absent."); versionText:Show(); versionButton:Show(); versions={}; send("VERSION_QUERY\t0"); renderVersions()
 elseif name=="History" then
  historyScroll:Show(); renderHistory(true)
 elseif name=="Settings" then
  f.chimeCheck:SetChecked(not GREEDLootDB.muteRoll); f.chimeCheck:Show()
  info:SetText("Interface scale: "..math.floor(f:GetScale()*100+.5).."%   /   Automatic popup: "..(GREEDLootDB.quiet and "Off" or "On"))
  local loaded=(C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
  if loaded and loaded("ForeverLevelingBiS") then info:SetText(info:GetText().."\nForeverLevelingBiS detected. Automatic spec scoring not connected.") end
  for i=2,4 do f.extraButtons[i]:Show() end
 end
end
f.extraButtons={
 button(extra,"Toggle member",330,-52,140,function() local n=entry:GetText():match("^%s*(.-)%s*$"); if n~="" then GREEDLootDB.council[n]=not GREEDLootDB.council[n] or nil; entry:SetText(""); page("Council Members") end end),
 button(extra,"Scale -",12,-60,100,function() f:SetScale(math.max(.65,f:GetScale()-.1)); GREEDLootDB.scale=f:GetScale(); page("Settings") end),
 button(extra,"Scale +",122,-60,100,function() f:SetScale(math.min(1.5,f:GetScale()+.1)); GREEDLootDB.scale=f:GetScale(); page("Settings") end),
 button(extra,"Toggle popup",232,-60,140,function() GREEDLootDB.quiet=not GREEDLootDB.quiet; page("Settings") end)
}
for i,name in ipairs({"Loot Council","History","Settings","Detected loot","Versions"}) do local tabName=name; button(tabs,tabName,(i-1)*170,0,160,function() page(tabName) end) end
f.page="Loot Council"
local footer=label(body,"Developed by Mr Nippy",16,-460,"GameFontDisableSmall")
footer:ClearAllPoints(); footer:SetPoint("BOTTOMLEFT",16,14); footer:SetTextColor(.55,.56,.59)
f:SetResizable(true)
if f.SetResizeBounds then f:SetResizeBounds(1140,610,1600,1100) elseif f.SetMinResize then f:SetMinResize(1140,610); if f.SetMaxResize then f:SetMaxResize(1600,1100) end end
grip=CreateFrame("Button",nil,f)
grip:SetSize(24,24); grip:SetPoint("BOTTOMRIGHT",-3,3); grip:SetFrameLevel(f:GetFrameLevel()+10)
for i=1,3 do
 local t=grip:CreateTexture(nil,"OVERLAY"); t:SetColorTexture(.79,.64,.39,.85); t:SetSize(5+i*4,2); t:SetPoint("BOTTOMRIGHT",-3,3+(3-i)*5)
end
grip:SetScript("OnMouseDown",function(_,key) if key=="LeftButton" and not mini then f:StartSizing("BOTTOMRIGHT") end end)
local function stopResize()
 f:StopMovingOrSizing()
 if GREEDLootDB and not mini then GREEDLootDB.width=f:GetWidth(); GREEDLootDB.height=f:GetHeight() end
end
grip:SetScript("OnMouseUp",stopResize)
grip:SetScript("OnHide",stopResize)
f:SetScript("OnSizeChanged",function(_,w,h)
 if mini then return end
 comparison:SetWidth(w-270); info:SetWidth(w-60)
 for _,b in ipairs(rows) do b:SetWidth(w-270); b.cols[3]:SetWidth(w-760) end; refresh()
end)
f:Hide()

f:HookScript("OnShow",permissions)

-- Independent, movable launcher available to every addon user.
local launcher=CreateFrame("Button","GREEDLootCouncilLauncher",UIParent,"BackdropTemplate")
launcher:SetSize(42,42)
launcher:SetPoint("CENTER",UIParent,"CENTER",300,-160)
launcher:SetFrameStrata("MEDIUM")
launcher:SetClampedToScreen(true)
launcher:SetMovable(true)
launcher:EnableMouse(true)
launcher:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=2})
launcher:SetBackdropColor(.067,.071,.08,1)
launcher:SetBackdropBorderColor(.79,.64,.39,1)
local mark=launcher:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
mark:SetPoint("CENTER"); mark:SetText("G"); mark:SetTextColor(.92,.74,.43)
local font,size,flags=mark:GetFont()
if font then mark:SetFont(font,26,flags) end
local moving=false
local function stopLauncher(self)
 if not moving then return end
 moving=false
 self:StopMovingOrSizing()
 local x,y=self:GetCenter()
 local px,py=UIParent:GetCenter()
 if x and y and px and py then
  GREEDLootDB=GREEDLootDB or {}
  GREEDLootDB.launcher={x=x-px,y=y-py}
  self:ClearAllPoints()
  self:SetPoint("CENTER",UIParent,"CENTER",x-px,y-py)
 end
end
launcher:SetScript("OnMouseDown",function(self,key)
 if key=="LeftButton" and IsControlKeyDown() then
  moving=true; GameTooltip:Hide(); self:StartMoving()
 end
end)
launcher:SetScript("OnMouseUp",function(self,key)
 if key=="RightButton" then if GREEDPotentialLootToggle then GREEDPotentialLootToggle() end; return end
 if key~="LeftButton" then return end
 if moving then stopLauncher(self); return end
 if not IsControlKeyDown() and self:IsMouseOver() then if self.notice then self.notice:Hide() end; f:SetShown(not f:IsShown()) end
end)
launcher:SetScript("OnHide",stopLauncher)
launcher:SetScript("OnEnter",function(self)
 self:SetBackdropBorderColor(1,.82,.46,1)
 if moving then return end
 GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
 GameTooltip:AddLine("GREED Loot Council",.92,.74,.43)
 GameTooltip:AddLine("Left-click: Open / close loot window",1,1,1)
 GameTooltip:AddLine("Ctrl + left-drag: Move icon",.8,.8,.8)
 GameTooltip:AddLine("Right-click: Potential Loot",.8,.8,.8)
 GameTooltip:Show()
end)
launcher:SetScript("OnLeave",function(self)
 self:SetBackdropBorderColor(.79,.64,.39,1)
 if GameTooltip:GetOwner()==self then GameTooltip:Hide() end
end)
local launcherEvents=CreateFrame("Frame")
launcherEvents:RegisterEvent("ADDON_LOADED")
launcherEvents:SetScript("OnEvent",function(self,event,name)
 if name~=addon then return end
 local pos=GREEDLootDB and GREEDLootDB.launcher
 if type(pos)=="table" and type(pos.x)=="number" and type(pos.y)=="number" then
  launcher:ClearAllPoints(); launcher:SetPoint("CENTER",UIParent,"CENTER",pos.x,pos.y)
 end
 self:UnregisterEvent("ADDON_LOADED")
end)
local function updateLauncherVisibility()
 local inside=IsInInstance()
 launcher:SetShown(inside==true)
 if not inside and GameTooltip:GetOwner()==launcher then GameTooltip:Hide() end
end
local visibilityEvents=CreateFrame("Frame")
visibilityEvents:RegisterEvent("PLAYER_ENTERING_WORLD")
visibilityEvents:RegisterEvent("ZONE_CHANGED_NEW_AREA")
visibilityEvents:SetScript("OnEvent",updateLauncherVisibility)
launcher:Hide()

-- Current roll preview and launcher notification.
local function rollCard(parent,w,h)
 local b=CreateFrame("Button",nil,parent,"BackdropTemplate")
 b:SetSize(w,h)
 b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 b:SetBackdropColor(.09,.10,.12,.98); b:SetBackdropBorderColor(.85,.65,.32,1)
 b.pic=b:CreateTexture(nil,"ARTWORK"); b.pic:SetSize(32,32); b.pic:SetPoint("LEFT",8,0)
 b.title=label(b,"",48,-5); b.title:SetTextColor(.94,.75,.39)
 b.name=label(b,"",48,-24); b.name:SetWidth(w-56); b.name:SetWordWrap(false); b.name:SetJustifyH("LEFT")
 b:SetScript("OnEnter",function(self) showGearTip(self,self.link) end)
 b:SetScript("OnLeave",function(self) if not self.pinned then gearTip:Hide() end end)
 b:SetScript("OnClick",function(self) self.pinned=not self.pinned; if self.pinned then showGearTip(self,self.link) else gearTip:Hide() end end)
 b:SetScript("OnHide",function(self) self.pinned=false; if gearTip:GetOwner()==self then hideTips() end end)
 b:Hide(); return b
end
local preview=rollCard(body,210,235)
preview:SetPoint("TOPRIGHT",body,"TOPRIGHT",-8,-78)
preview.title:ClearAllPoints(); preview.title:SetPoint("TOP",0,-12)
preview.name:ClearAllPoints(); preview.name:SetPoint("TOP",0,-38)
preview.name:SetWidth(186); preview.name:SetJustifyH("CENTER"); preview.name:SetWordWrap(true)
preview.pic:ClearAllPoints(); preview.pic:SetPoint("CENTER",0,-20); preview.pic:SetSize(100,100)
local hint=label(preview,"Hover to inspect",0,0)
hint:ClearAllPoints(); hint:SetPoint("BOTTOM",0,14); hint:SetTextColor(.65,.68,.73)
preview:SetScript("OnEnter",function(self) showGearTip(self,self.link) end)
preview:SetScript("OnLeave",function(self) if not self.pinned then gearTip:Hide() end end)
local notice=rollCard(UIParent,350,146); notice:SetFrameStrata("HIGH"); launcher.notice=notice
notice.pic:ClearAllPoints(); notice.pic:SetPoint("TOPLEFT",10,-10); notice.pic:SetSize(40,40)
notice.title:ClearAllPoints(); notice.title:SetPoint("TOPLEFT",60,-9)
notice.name:ClearAllPoints(); notice.name:SetPoint("TOPLEFT",60,-30); notice.name:SetWidth(280)
local note=CreateFrame("EditBox",nil,notice,"InputBoxTemplate"); note:SetSize(310,24); note:SetPoint("TOPLEFT",20,-60); note:SetAutoFocus(false); note:SetMaxLetters(80)
local noteHint=note:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); noteHint:SetPoint("LEFT",note,"LEFT",5,0); noteHint:SetText("Optional note..."); noteHint:SetTextColor(.55,.56,.59)
local function updateNoteHint() noteHint:SetShown(note:GetText()=="" and not note:HasFocus()) end
note:HookScript("OnTextChanged",updateNoteHint); note:HookScript("OnEditFocusGained",updateNoteHint); note:HookScript("OnEditFocusLost",updateNoteHint); note:HookScript("OnShow",updateNoteHint); updateNoteHint()
local feedback=label(notice,"",10,-125); feedback:SetTextColor(.65,.68,.73)
for i,choice in ipairs({{"Upgrade","+"},{"BiS","++"},{"Offspec","OS"},{"Pass","-"}}) do
 local token=choice[2]
 button(notice,choice[1],8+(i-1)*85,-90,80,function()
  if not active or test or notice.link~=sessionLink or not host then feedback:SetText("Roll no longer active"); return end
  if not groupChannel() then feedback:SetText("Join the loot group first"); return end
  if InCombatLockdown() or (C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()) then feedback:SetText("Chat unavailable right now"); return end
  local extra=note:GetText():gsub("[%c|]"," "); local msg=token
  if (token=="+" or token=="++") and extra~="" then msg=msg.." "..extra end
  local ok=pcall(SendChatMessage,msg,groupChannel()); if not ok then feedback:SetText("Unable to send response"); return end
  if token~="-" and not sessionID then pcall(function() SendChatMessage("[GREED GEAR] "..equipped(sessionLink),groupChannel()) end) end
  note:ClearFocus(); feedback:SetText("Requested: "..choice[1]); notice:Hide()
 end)
end
local lastRoll
local sounded={}
local function fillCard(b,link,title)
 b.link=link; b.title:SetText(title); b.name:SetText(link); b.pic:SetTexture(lootIcon(link) or "Interface\\Icons\\INV_Misc_QuestionMark")
end
local function anchorNotice()
 notice:ClearAllPoints()
 local x=launcher:GetCenter(); local width=UIParent:GetWidth()
 if x and x>width/2 then notice:SetPoint("RIGHT",launcher,"LEFT",-8,0) else notice:SetPoint("LEFT",launcher,"RIGHT",8,0) end
end
notice:SetClampedToScreen(true)
notice:SetScript("OnUpdate",anchorNotice)
updateRollUI=function()
 local link=active and not test and sessionLink
 if not link then lastRoll=nil; sounded.fallback=nil; preview:Hide(); notice:Hide(); return end
 fillCard(preview,link,"Currently rolling"); preview:Show()
 local key=(sessionID or tostring(host))..link
 if key~=lastRoll then
  lastRoll=key; note:SetText(""); feedback:SetText(""); fillCard(notice,link,"New Roll!"); anchorNotice(); notice:Show()
  local soundKey=sessionID and (short(host)..":"..sessionID) or nil
  local fallback=short(host)..":"..link
  local already=(soundKey and sounded[soundKey]) or (sounded.fallback==fallback)
  if soundKey then sounded[soundKey]=true; sounded.fallback=nil else sounded.fallback=fallback end
  if not already and not GREEDLootDB.muteRoll and PlaySoundFile then pcall(PlaySoundFile,"Interface\\AddOns\\GREED_LootCouncil\\Sounds\\LootChime.wav","Master") end
 end
end
