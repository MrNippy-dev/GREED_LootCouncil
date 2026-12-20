local addon = ...
local f = CreateFrame("Frame", "GREEDLootCouncilFrame", UIParent, "BackdropTemplate")
if type(UISpecialFrames)=="table" then
 local registered=false
 for _,name in ipairs(UISpecialFrames) do if name=="GREEDLootCouncilFrame" then registered=true; break end end
 if not registered then table.insert(UISpecialFrames,"GREEDLootCouncilFrame") end
end
f:SetSize(1140, 610)
f:SetClampedToScreen(true)
f:SetFrameStrata("FULLSCREEN_DIALOG"); f:SetToplevel(true)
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
local heading=label(f,"GREED Loot Council",16,-14,"GameFontNormalLarge"); heading:SetTextColor(.92,.78,.52); do local font=heading:GetFont(); if font then heading:SetFont(font,22,"OUTLINE") end end
local adminNames={["nippy cleric"]=true,["nippy slippy"]=true,["singorn nugtusk"]=true,["nippy"]=true,["singorn"]=true}
local function readable(value)
 if type(issecretvalue)=="function" and issecretvalue(value) then return false end
 if type(canaccessvalue)=="function" and not canaccessvalue(value) then return false end
 return true
end
local function readableString(value)
 return readable(value) and type(value)=="string"
end
local function nameKey(name)
 if readableString(name) then local base=name:match("^[^-]+"); if base then return base:lower():gsub("^%s+",""):gsub("%s+$","") end end
end
local function unitCharacterName(unit)
 local first,last
 if UnitFullName then first,last=UnitFullName(unit) end
 if not readable(first) or not first then first,last=UnitName(unit) end
 if not readableString(first) then return nil end
 local interface=GetBuildInfo and select(4,GetBuildInfo())
 if type(interface)=="number" and interface<20000 and readableString(last) and last~="" and not first:find(" ",1,true) and not last:find(" ",1,true) then
  return first.." "..last
 end
 return first
end
local function ownerName(name)
 local k=nameKey(name); return k=="nippy" or k=="nippy cleric" or k=="nippy slippy"
end
local function isAdminName(name)
 if not readableString(name) then return false end
 local k=nameKey(name)
 return k and (adminNames[k] or (GREEDLootDB and GREEDLootDB.admins and GREEDLootDB.admins[k])) == true or false
end
local function isMaster()
 local name=UnitName("player")
 local full=unitCharacterName("player")
 return isAdminName(name) or isAdminName(full)
end
function GREEDRaidLeaderAllowed() return isMaster() end
local workspace={rolls={},rollAsked=false,batch={awarded=0,skipped=0,started=false},usedBags={}}
local body=CreateFrame("Frame",nil,f)
body:SetPoint("TOPLEFT",12,-88); body:SetPoint("BOTTOMRIGHT",-12,12)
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
 if f.extra then f.extra:SetShown(not mini and f.page~="Loot Council" and f.page~="Loot Queue" and f.page~="Council Members") end
 body:SetShown(not mini and f.page=="Loot Council")
 if workspace.view then workspace.view.queuePage:SetShown(not mini and f.page=="Loot Queue" and isMaster()); workspace.view.policyPage:SetShown(not mini and f.page=="Council Members" and isMaster()); workspace.view:Refresh() end
end)
minimize:ClearAllPoints(); minimize:SetPoint("RIGHT",close,"LEFT",-6,0)
local function safeItemInfo(query)
 local fn=(C_Item and C_Item.GetItemInfo) or GetItemInfo
 if type(fn)=="function" then
  local ok,a,b,c,d,e,g,h,i,j=pcall(fn,query)
  if ok then return a,b,c,d,e,g,h,i,j end
 end
end
local function lootIcon(link)
 local id=readableString(link) and tonumber(link:match("item:(%d+)"))
 if not id then return end
 if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(id) end
 if GetItemIcon then return GetItemIcon(id) end
end
local lootQueue={}
local captureLink
local refresh
local function insertLootLink(link,source,bagKey)
 if not isMaster() then return false end
 if not readableString(link) or not link:find("|Hitem:",1,true) then return false end
 if #lootQueue>=40 then print("GREED: Loot queue full (40 items)."); return false end
 if bagKey then
  if workspace.usedBags[bagKey] then return false end
  for _,entry in ipairs(lootQueue) do if entry.bagKey==bagKey then return false end end
 end
 lootQueue[#lootQueue+1]={link=link,source=source or "Manual",bagKey=bagKey}
 if refresh then refresh() end
 return true
end
function workspace.choices()
 return GREEDResponses.choices(workspace.responseRows)
end
function workspace.response(id)
 return GREEDResponses.find(workspace.responseRows,id)
end
function workspace.beginResponses(rows,waiting)
 workspace.responseRows=rows or GREEDResponses.defaults()
 workspace.waitingResponses=waiting==true
 workspace.autoRolled={}
end
local function groupChannel()
 if IsInRaid() then return "RAID" elseif IsInGroup() then return "PARTY" end
end
-- Exact matching for rank and individual permissions. Bare-name compatibility
-- is restricted to non-permission lookup when the match is unambiguous.
local function raidUnitExact(name)
 local key=nameKey(name); if not key or key=="" then return end
 local found,ambiguous
 local function consider(u,roster)
  if not UnitExists(u) then return end
  if nameKey(unitCharacterName(u))==key or nameKey(roster)==key then
   if found and not UnitIsUnit(found,u) then ambiguous=true else found=u end
  end
 end
 consider("player")
 if IsInRaid() then
  for i=1,GetNumGroupMembers() do consider("raid"..i,GetRaidRosterInfo(i)) end
 else
  for i=1,GetNumSubgroupMembers() do consider("party"..i) end
 end
 return not ambiguous and found or nil
end
local function raidUnit(name)
 local exact=raidUnitExact(name); if exact then return exact end
 local key=nameKey(name)
 if not key or key:find(" ",1,true) then return end
 local found,ambiguous
 local function consider(unit)
  if not UnitExists(unit) then return end
  local full=unitCharacterName(unit)
  if type(full)=="string" and nameKey(full:match("^%S+"))==key then
   if found and not UnitIsUnit(found,unit) then ambiguous=true else found=unit end
  end
 end
 consider("player")
 if IsInRaid() then for i=1,GetNumGroupMembers() do consider("raid"..i) end
 else for i=1,GetNumSubgroupMembers() do consider("party"..i) end end
 return not ambiguous and found or nil
end
local function classFor(name)
 if not name then return end
 if name=="Example Priest" then return "PRIEST" elseif name=="Example Warrior" then return "WARRIOR" elseif name=="Example Mage" then return "MAGE" end
 local u=raidUnit(name); if u then local _,c=UnitClass(u); return c end
end
local gear={}
local votes={}
local selected
local sessionLink
local incoming
local host
local sessionID
local ballots={}
local liveCouncil={}
local prefix="GREEDLC"
local function send(payload, destination)
 if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then return false end
 local dest=destination or groupChannel()
 local fn=(C_ChatInfo and C_ChatInfo.SendAddonMessage) or SendAddonMessage
 if fn and dest and readableString(payload) and #payload<=240 then
  local ok,result=pcall(fn,prefix,payload,dest)
  if not ok or not readable(result) or result==false then return false end
  local enum=Enum and Enum.SendAddonMessageResult
  if enum and type(result)=="number" and enum.Success~=nil then return result==enum.Success end
  return true
 end
 return false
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
local function short(n) return nameKey(n) end
local function mine() return unitCharacterName("player") end
local function isMe(name)
 local key=nameKey(name); if not key then return false end
 if key==nameKey(mine()) then return true end
 local unit=raidUnit(name); return unit~=nil and UnitIsUnit(unit,"player")
end
local function council(n) return n and (liveCouncil[short(n)] or (host and short(n)==short(host))) end
function workspace.owner()
 return ownerName(mine()) or (UnitFullName and ownerName(UnitFullName("player")))
end
function workspace.guild()
 return GetGuildInfo and GetGuildInfo("player")
end
function workspace.policy()
 local guild=workspace.guild()
 if not guild or not GREEDLootDB then return nil end
 GREEDLootDB.councilPolicies=GREEDLootDB.councilPolicies or {}
 local p=GREEDLootDB.councilPolicies[guild]
 if not p then
  p={names={},ranks={}}
  -- Import the existing local council only once, without changing admin overrides.
  for n,enabled in pairs(GREEDLootDB.council or {}) do if enabled then p.names[n]=true end end
  GREEDLootDB.councilPolicies[guild]=p
 end
 p.names=p.names or {}; p.ranks=p.ranks or {}
 return p
end
function workspace.guildRoster()
 local members,ranks,seen={}, {}, {}
 local function addRank(r)
  if readableString(r) and r~="" and not seen[r] then seen[r]=true; ranks[#ranks+1]=r end
 end
 if GuildControlGetNumRanks and GuildControlGetRankName then
  for i=1,(GuildControlGetNumRanks() or 0) do addRank(GuildControlGetRankName(i)) end
 end
 if GetNumGuildMembers and GetGuildRosterInfo then
  -- Older clients accept includeOffline. Modern clients return total membership.
  local ok,total=pcall(GetNumGuildMembers,true)
  if not ok or type(total)~="number" then total=GetNumGuildMembers() or 0 end
  for i=1,total do
   local name,rank=GetGuildRosterInfo(i)
   if readableString(name) and readableString(rank) and nameKey(name) then
    members[nameKey(name)]={name=name,rank=rank}; addRank(rank)
   end
  end
 end
 return members,ranks
end
function workspace.requestRoster()
 if not workspace.guild() then return end
 local fn=(C_GuildInfo and C_GuildInfo.GuildRoster) or GuildRoster
 if fn then pcall(fn) end
end
function workspace.eligibleCouncil()
 local out={}
 local p=workspace.policy()
 if not p then
  for name,v in pairs(GREEDLootDB and GREEDLootDB.council or {}) do if v and raidUnitExact(name) then out[short(name)]=true end end
  return out
 end
 local members=workspace.guildRoster()
 for _,r in pairs(members) do if p.ranks[r.rank] and raidUnitExact(r.name) then out[short(r.name)]=true end end
 for name,v in pairs(p.names) do if v and short(name) and raidUnitExact(name) then out[short(name)]=true end end
 return out
end
function workspace.adminSend(dest)
 if not workspace.owner() or not GREEDLootDB or not dest then return false end
 local names={}
 for name,enabled in pairs(GREEDLootDB.admins or {}) do
  local k=nameKey(name)
  if enabled and k and k~="" and #k<=100 and not k:find("[%c|]") and not adminNames[k] then names[#names+1]=k end
 end
 table.sort(names)
 if #names>100 then return false end
 workspace.adminSerial=(workspace.adminSerial or 0)+1
 local id=tostring(time()).."-"..workspace.adminSerial
 if not send("ADSTART\t"..id.."\t"..#names,dest) then return false end
 local packet=""
 for _,name in ipairs(names) do
  if #packet+#name+1>175 then if not send("ADROWS\t"..id.."\t"..packet,dest) then return false end; packet="" end
  packet=packet..(packet~="" and "\t" or "")..name
 end
 if packet~="" and not send("ADROWS\t"..id.."\t"..packet,dest) then return false end
 return send("ADEND\t"..id.."\t0",dest)
end
function workspace.adminRequest(force)
 if not GREEDLootDB then return end
 local now=GetTime()
 if not force and workspace.lastAdminRequest and now-workspace.lastAdminRequest<5 then return end
 workspace.lastAdminRequest=now
 if workspace.owner() then
  if IsInGuild() then workspace.adminSend("GUILD") end
  if groupChannel() then workspace.adminSend(groupChannel()) end
 else
  if IsInGuild() then send("ADREQ\t0\t0","GUILD") end
  if groupChannel() then send("ADREQ\t0\t0") end
 end
end
function workspace.adminMessage(op,id,data,author,channel)
 if op~="ADREQ" and op~="ADSTART" and op~="ADROWS" and op~="ADEND" and op~="ADMIN" then return false end
 local inContext=channel=="GUILD" and IsInGuild() or channel~="GUILD" and raidUnit(author)
 if not inContext then return true end
 if op=="ADREQ" then
  if workspace.owner() and not isMe(author) then
   workspace.adminLastSent=workspace.adminLastSent or {}
   local now=GetTime()
   if not workspace.adminLastSent[channel] or now-workspace.adminLastSent[channel]>=2 then
    workspace.adminLastSent[channel]=now; workspace.adminSend(channel)
   end
  end
  return true
 end
 if not ownerName(author) or workspace.owner() or not GREEDLootDB then return true end
 if op=="ADMIN" then
  local action,n=data:match("^(%a+)\t(.+)$"); local k=nameKey(n)
  if k and k~="" and not adminNames[k] and #k<=100 and not k:find("[%c|]") then
   if action=="add" then GREEDLootDB.admins[k]=true elseif action=="remove" then GREEDLootDB.admins[k]=nil else return true end
   workspace.incomingAdmins={}; if workspace.adminChanged then workspace.adminChanged() end
  end
  return true
 end
 workspace.incomingAdmins=workspace.incomingAdmins or {}
 local key=channel..":"..nameKey(author)
 if op=="ADSTART" then
  local count=tonumber(data)
  if count and count>=0 and count<=100 and count%1==0 then workspace.incomingAdmins[key]={id=id,count=count,names={},received=0,at=GetTime()}
  else workspace.incomingAdmins[key]=nil end
 else
  local p=workspace.incomingAdmins[key]
  if not p or p.id~=id or GetTime()-p.at>30 then return true end
  if op=="ADROWS" then
   for name in data:gmatch("[^\t]+") do
    local k=nameKey(name)
    if not k or k=="" or #name>100 or name:find("[%c|]") or adminNames[k] or p.names[k] then workspace.incomingAdmins[key]=nil; return true end
    p.names[k]=true; p.received=p.received+1
    if p.received>p.count then workspace.incomingAdmins[key]=nil; return true end
   end
  else
   workspace.incomingAdmins[key]=nil
   if p.received==p.count then GREEDLootDB.admins=p.names; if workspace.adminChanged then workspace.adminChanged() end end
  end
 end
 return true
end
function workspace.policySend()
 if not workspace.owner() or not workspace.guild() or not IsInGuild() then return end
 local p=workspace.policy(); if not p then return end
 local entries={}
 for kind,set in pairs({N=p.names,R=p.ranks}) do
  for val,enabled in pairs(set) do if enabled and type(val)=="string" and #val<=120 and not val:find("[%c|]") then entries[#entries+1]=kind.."\t"..val end end
 end
 table.sort(entries)
 if #entries>100 then print("GREED: Council policy exceeds sync limit."); return end
 workspace.policySerial=(workspace.policySerial or 0)+1
 local id=tostring(time()).."-"..workspace.policySerial
 if not send("POLSTART\t"..id.."\t"..#entries,"GUILD") then return end
 -- Send a small number of entries per packet to limit addon-channel traffic.
 local packet=""
 for _,entry in ipairs(entries) do
  if #packet+#entry+1>175 then if not send("POLROWS\t"..id.."\t"..packet,"GUILD") then return end; packet="" end
  packet=packet..(packet~="" and "\t" or "")..entry
 end
 if packet~="" and not send("POLROWS\t"..id.."\t"..packet,"GUILD") then return end
 return send("POLEND\t"..id.."\t0","GUILD")
end
function workspace.policyMessage(op,id,data,author)
 if op=="POLREQ" then
  if workspace.owner() and not isMe(author) and (not workspace.lastPolicySend or GetTime()-workspace.lastPolicySend>5) then workspace.lastPolicySend=GetTime(); workspace.policySend() end
  return true
 end
 if op~="POLSTART" and op~="POLROWS" and op~="POLEND" then return false end
 if not ownerName(author) or isMe(author) or not workspace.guild() then return true end
 if op=="POLSTART" then
  local n=tonumber(data); if n and n>=0 and n<=100 and n%1==0 then workspace.incomingPolicy={id=id,guild=workspace.guild(),count=n,received=0,names={},ranks={},at=GetTime()} end
 else
  local p=workspace.incomingPolicy
  if not p or p.id~=id or p.guild~=workspace.guild() or GetTime()-p.at>30 then return true end
  if op=="POLROWS" then
   for kind,value in data:gmatch("([NR])\t([^\t]+)") do
    if not value or #value>120 or value:find("[%c|]") then workspace.incomingPolicy=nil; return true end
    local set=kind=="N" and p.names or p.ranks
    if not set[value] then set[value]=true; p.received=p.received+1 end
   end
  elseif op=="POLEND" then
   workspace.incomingPolicy=nil
   if p.received==p.count and GREEDLootDB then
    GREEDLootDB.councilPolicies=GREEDLootDB.councilPolicies or {}
    GREEDLootDB.councilPolicies[p.guild]={names=p.names,ranks=p.ranks}
    if refresh then refresh() end
   end
  end
 end
 return true
end
function workspace.changePolicy(kind,value,enabled)
 if not workspace.owner() or type(value)~="string" then print("GREED: Only the owner can change council access."); return false end
 value=value:match("^%s*(.-)%s*$")
 if value=="" or #value>120 or value:find("[%c|]") or (kind=="name" and not nameKey(value)) then print("GREED: Enter a valid character name or guild rank."); return false end
 local p=workspace.policy(); if not p then print("GREED: Guild roster not available."); return false end
 local set=kind=="rank" and p.ranks or p.names
 if enabled and kind=="name" then
  for n in pairs(set) do if nameKey(n)==nameKey(value) then print("GREED: "..value.." already has manual council access."); return false end end
 end
 if enabled then
  local count=0; for _ in pairs(p.names) do count=count+1 end; for _ in pairs(p.ranks) do count=count+1 end
  if count>=100 then print("GREED: Council selection limit reached."); return false end
 end
 set[value]=enabled and true or nil
 -- Persist locally immediately; publish only the completed snapshot.
 workspace.policySend()
 if refresh then refresh() end
 return true
end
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
 for _,slot in ipairs(slots) do local link=GetInventoryItemLink(unit or "player",slot); out[#out+1]=readableString(link) and link or (unit and "Not returned" or "Empty") end
 return #out>0 and table.concat(out," / ") or "Unavailable"
end
local function leader() return isMaster() end
local responses={}
local notes={}
local versions={}
local version="1.5.3"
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
local updateRollUI
function workspace.applyConfig(id,author,rows)
 if active and sessionID==id and short(host)==short(author) then
  if not workspace.waitingResponses and workspace.responseRows and GREEDResponses.pack(workspace.responseRows)==GREEDResponses.pack(rows) then return end
  workspace.responseRows=rows; workspace.waitingResponses=false
  if refresh then refresh() end
 else
  workspace.pendingConfigs=workspace.pendingConfigs or {}
  for k,p in pairs(workspace.pendingConfigs) do if GetTime()-p.at>60 then workspace.pendingConfigs[k]=nil end end
  for k in pairs(workspace.pendingConfigs) do if k:sub(1,#short(author)+1)==short(author)..":" then workspace.pendingConfigs[k]=nil end end
  workspace.pendingConfigs[short(author)..":"..id]={rows=rows,at=GetTime()}
 end
end
function workspace.takeConfig(id,author)
 local key=short(author)..":"..id
 local p=workspace.pendingConfigs and workspace.pendingConfigs[key]
 if p and GetTime()-p.at<60 then workspace.pendingConfigs[key]=nil; return p.rows end
end
function workspace.requestResponseConfig()
 if workspace.waitingResponses and sessionID then send("RCREQ\t"..sessionID.."\t0") end
end
local function links(value)
 local out={}; if not readableString(value) then return out end; for link in value:gmatch("(|Hitem:[^|]+|h.-|h)") do out[#out+1]=link end; return out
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
local lastCaptured,lastCaptureTime,lastCaptureEntry
function workspace.candidateName(name)
 local unit=raidUnit(name)
 return unit and unitCharacterName(unit) or name
end
function workspace.names()
 local all,seen={},{}
 local function add(name)
  if not name then return end
  local key=short(name)
  if key and not seen[key] then seen[key]=true; all[#all+1]=name end
 end
 if active and not test then
  if IsInRaid() then for i=1,GetNumGroupMembers() do local n=GetRaidRosterInfo(i); if not readableString(n) then n=unitCharacterName("raid"..i) end; add(n) end
  else add(mine()); for i=1,GetNumSubgroupMembers() do add(unitCharacterName("party"..i)) end end
 end
 for name in pairs(responses) do add(workspace.candidateName(name)) end
 return all
end
function workspace.canHost()
 return isMaster() and active and (test or (host and isMe(host)))
end
function workspace.canVote()
 return active and ((test and isMaster()) or (not test and council(mine())))
end
function workspace.voteCount(name)
 local n=0
 for _,candidate in pairs(ballots) do if candidate==short(name) then n=n+1 end end
 return n
end
captureLink=function(link,bagKey)
 if not isMaster() then return false end
 if not readableString(link) or not link:find("|Hitem:",1,true) then return false end
 local identity=link:match("|H(item:[^|]+)|h") or link
 if identity==lastCaptured and lastCaptureTime and GetTime()-lastCaptureTime<.20 and lastCaptureEntry==lootQueue[#lootQueue] then
  if not bagKey or lastCaptureEntry.bagKey==bagKey then return true end
  if not lastCaptureEntry.bagKey then
   -- A second secure hook can identify the physical bag item after the link hook.
   if workspace.usedBags[bagKey] then table.remove(lootQueue); if refresh then refresh() end; return false end
   for i=1,#lootQueue-1 do if lootQueue[i].bagKey==bagKey then table.remove(lootQueue); if refresh then refresh() end; return false end end
   lastCaptureEntry.bagKey=bagKey; if refresh then refresh() end; return true
  end
 end
 if not insertLootLink(link,"Shift-click",bagKey) then return false end
 lastCaptured=identity; lastCaptureTime=GetTime(); lastCaptureEntry=lootQueue[#lootQueue]
 return true
end
local queue,pending={},nil
local function enqueue(name)
 if not isMaster() or not active or test or not responses[name] or responses[name]=="-" then return end
 if gear[name] and gear[name]:find("|Hitem:",1,true) then return end
 if isMe(name) then gear[name]=equipped(sessionLink or incoming,"player"); return end
 if pending and pending.name==name and pending.store==gear then return end
 for _,q in ipairs(queue) do if q.name==name then return end end
 queue[#queue+1]={name=name,link=sessionLink,session=sessionID,store=gear}; gear[name]="Queued"
end
refresh=function()
 if updateRollUI then updateRollUI() end
 if workspace.view then workspace.view:Refresh() end
end
function workspace.sendStart(id,link)
 if #("START\t"..id.."\t"..link)<=240 then return send("START\t"..id.."\t"..link) end
 if #link>640 then return false end
 local chunks,pos={},1
 while pos<=#link do
  local stop=math.min(#link,pos+159)
  while stop<#link and link:byte(stop+1)>=128 and link:byte(stop+1)<192 do stop=stop-1 end
  if stop<pos then return false end
  chunks[#chunks+1]=link:sub(pos,stop); pos=stop+1
 end
 if #chunks>5 then return false end
 for i,chunk in ipairs(chunks) do if not send("STPART\t"..id.."\t"..i.."\t"..#chunks.."\t"..chunk) then return false end end
 return true
end
function workspace.sendCouncil()
 local packet=""
 for n in pairs(liveCouncil) do
  if #packet+#n+1>175 then send("COUNCILSET\t"..sessionID.."\t"..packet); packet="" end
  packet=packet..(packet~="" and "\t" or "")..n
 end
 if packet~="" then send("COUNCILSET\t"..sessionID.."\t"..packet) end
end
function workspace.rebroadcast()
 if not workspace.canHost() or test or not sessionID or not sessionLink then return false end
 if sessionID:match("^r%d+%-%d+$") then send("RCONFIG\t"..sessionID.."\t"..GREEDResponses.pack(workspace.responseRows)) end
 local sent=workspace.sendStart(sessionID,sessionLink)
 workspace.sendCouncil()
 return sent
end
local function announce()
 if not isMaster() then return false end
 if active and not test then print("GREED: Finish the current item first."); return false end
 if not groupChannel() then print("GREED: Join a party or raid first."); return false end
 if InCombatLockdown() or (C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()) then print("GREED: Chat is unavailable right now."); return false end
 local entry=lootQueue[1]
 if not entry then print("GREED: Add an item to the Loot Queue first."); return false end
 local link=entry.link
 local stamp=math.max(time(),workspace.lastStartTime or 0)
 if stamp==workspace.lastStartTime then workspace.startSerial=(workspace.startSerial or 0)+1 else workspace.startSerial=math.random(100000,900000) end
 workspace.lastStartTime=stamp
 local id="r"..tostring(stamp).."-"..tostring(workspace.startSerial)
 local configured=GREEDResponses.saved()
 local cfg=GREEDResponses.pack(configured)
 if not send("RCONFIG\t"..id.."\t"..cfg) then
  if cfg~=GREEDResponses.pack(GREEDResponses.defaults()) then print("GREED: Could not send custom responses. Try again before starting."); return false end
  id=id:sub(2)
 end
 local isCustom=cfg~=GREEDResponses.pack(GREEDResponses.defaults())
 local message="[GREED] "..link..(isCustom and " - Choose a response in GREED" or " - + Upgrade / ++ BiS / - Pass")
 if id:match("^r%d+%-%d+$") then message=message.." ["..id.."]" end
 local startSent=workspace.sendStart(id,link)
 local chatSent=false
 if #message<=255 and SendChatMessage then local ok,result=pcall(SendChatMessage,message,groupChannel()); chatSent=ok and result~=false end
 if not startSent and not chatSent then print("GREED: Unable to send the new loot roll. The item is still queued; try again."); return false end
 if not startSent then print("GREED: New roll announced in chat; retrying addon delivery.") end
 table.remove(lootQueue,1)
 if entry.bagKey then workspace.usedBags[entry.bagKey]=true end
 if not workspace.batch.started then workspace.batch={awarded=0,skipped=0,started=true} end
 responses={}; notes={}; gear={}; votes={}; ballots={}; selected=nil; sessionLink=link; incoming=link; host=mine(); sessionID=id; liveCouncil={}; queue={}; workspace.rolls={}; workspace.rollAsked=false; workspace.rollTargets=nil
 liveCouncil=workspace.eligibleCouncil()
 workspace.beginResponses(configured,false)
 workspace.popupAcks={}; workspace.noticeReady=false; workspace.ackAt=nil; workspace.ackCount=0
 workspace.lastBroadcast=GetTime(); workspace.broadcastRetries=2
 active=true; test=false
 workspace.sendCouncil()
 if workspace.page then workspace.page("Loot Council") end
 refresh()
 return true
end
function workspace.rememberEnded()
 if sessionID and host then
  workspace.ended=workspace.ended or {}; workspace.ended[short(host)..":"..sessionID]=GetTime()
  for k,t in pairs(workspace.ended) do if GetTime()-t>1800 then workspace.ended[k]=nil end end
 end
end
local function clearLoot()
 workspace.rememberEnded()
 workspace.popupAcks={}; workspace.noticeReady=false; workspace.ackAt=nil; workspace.ackCount=0
 active=false; test=false; incoming=nil; sessionLink=nil; sessionID=nil; host=nil
 responses={}; notes={}; gear={}; votes={}; ballots={}; liveCouncil={}; queue={}; selected=nil
 workspace.rolls={}; workspace.rollAsked=false; workspace.rollTargets=nil; workspace.beginResponses(nil,false)
 hideTips(); refresh()
end
function workspace.endSession()
 if not workspace.canHost() then return end
 if not test and sessionID and not send("END\t"..sessionID) then print("GREED: Unable to end the roll while messaging is restricted. Try again."); return end
 if not test then workspace.batch.skipped=workspace.batch.skipped+1 end
 workspace.batch.started=false; clearLoot()
end
local function recordAward(custom)
 if not workspace.canHost() then print("GREED: Only the admin who started this roll can reward it."); return end
 if not selected or not responses[selected] or responses[selected]=="-" then print("GREED: Select an eligible candidate first."); return end
 local advance=not test
 if advance then
  if not groupChannel() or not sessionLink then print("GREED: Missing group or loot item."); return end
  if InCombatLockdown() or (C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown()) then print("GREED: Chat is unavailable right now."); return end
  local announcement="[GREED] Award recorded: "..sessionLink.." -> "..selected
  if custom and custom~="" then announcement=announcement.." - "..custom end
  if #announcement>255 then print("GREED: Winner message too long."); return end
  if not pcall(SendChatMessage,announcement,groupChannel()) then print("GREED: Could not announce reward."); return end
  GREEDLootDB.history=GREEDLootDB.history or {}
  table.insert(GREEDLootDB.history,{item=sessionLink,recipient=selected,response=responses[selected],responseLabel=(workspace.response(responses[selected]) or {}).label,time=time(),message=custom})
  if sessionID then send("END\t"..sessionID) end
  workspace.batch.awarded=workspace.batch.awarded+1
 end
 clearLoot()
 if advance then
  if #lootQueue>0 then announce() else workspace.batch.started=false; refresh() end
 end
end
function workspace.select(name)
 selected=name
 if name and responses[name] and responses[name]~="-" and not gear[name] then enqueue(name) end
 refresh()
end
function workspace.reward(name)
 if not workspace.canHost() then return end
 if name then selected=name end
 recordAward()
end
local awardDialog=CreateFrame("Frame",nil,f,"BackdropTemplate")
awardDialog:SetSize(490,165); awardDialog:SetPoint("CENTER"); awardDialog:SetFrameStrata("FULLSCREEN_DIALOG"); awardDialog:SetFrameLevel(f:GetFrameLevel()+50); awardDialog:EnableMouse(true)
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
function workspace.rewardMessage(name)
 if not workspace.canHost() then return end
 if name then selected=name end
 if not isMaster() then return end
 if not active then print("GREED: No active loot session."); return end
 if not selected or not responses[selected] or responses[selected]=="-" then print("GREED: Select an eligible candidate first."); return end
 if not test and (not leader() or not isMe(host)) then print("GREED: Only the admin who started this roll can award it."); return end
 awardSession=sessionID; awardWinner=selected; awardStore=responses; awardTitle:SetText("Winner: "..selected.."\nAdd a custom raid announcement:"); awardInput:SetText("Congratulations!"); awardDialog:SetFrameLevel(f:GetFrameLevel()+50); awardDialog:Show(); awardDialog:Raise(); awardInput:SetFocus(); awardInput:HighlightText()
end
-- Secure post-hooks preserve Blizzard's click handlers and normal chat linking.
function workspace.wantsLink()
 if not isMaster() or not f:IsShown() or mini or (f.page~="Loot Council" and f.page~="Loot Queue") then return false end
 if workspace.view and workspace.view:HasLinkFocus() then return true end
 if ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow() then return false end
 return true
end
function workspace.shiftLink(link,bagKey)
 if not workspace.wantsLink() or not IsShiftKeyDown() then return false end
 if not readableString(link) then return false end
 if not link:find("|Hitem:",1,true) then
  if not link:match("^item:") then return false end
  link=select(2,safeItemInfo(link))
 end
 if not captureLink(link,type(bagKey)=="string" and bagKey or nil) then return false end
 if workspace.view then workspace.view:ClearCapturedInput(link) end
 if not active and workspace.page and f.page~="Loot Queue" then workspace.page("Loot Queue") end
 return true
end
local function bagShiftClick(self)
 if not workspace.wantsLink() or not IsShiftKeyDown() or not self then return end
 local bag=self.GetBagID and self:GetBagID()
 if bag==nil and self.GetParent and self:GetParent() and self:GetParent().GetID then bag=self:GetParent():GetID() end
 local slot=self.GetID and self:GetID()
 if bag==nil or not slot then return end
 local getter=(C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
 if getter then
  local ok,link=pcall(getter,bag,slot)
  if ok and readableString(link) then
   local key=bag..":"..slot..":"..link
   if C_Item and C_Item.GetItemGUID and ItemLocation and ItemLocation.CreateFromBagAndSlot then
    local found,guid=pcall(function() return C_Item.GetItemGUID(ItemLocation:CreateFromBagAndSlot(bag,slot)) end)
    if found and guid then key=guid end
   end
   workspace.shiftLink(link,key)
  end
 end
end
if hooksecurefunc then
 if ContainerFrameItemButton_OnModifiedClick then pcall(hooksecurefunc,"ContainerFrameItemButton_OnModifiedClick",bagShiftClick) end
 if ContainerFrameItemButtonMixin and type(ContainerFrameItemButtonMixin.OnModifiedClick)=="function" then pcall(hooksecurefunc,ContainerFrameItemButtonMixin,"OnModifiedClick",bagShiftClick) end
 if HandleModifiedItemClick then pcall(hooksecurefunc,"HandleModifiedItemClick",function(link) workspace.shiftLink(link) end) end
 if ChatEdit_InsertLink then pcall(hooksecurefunc,"ChatEdit_InsertLink",function(link) workspace.shiftLink(link) end) end
 if SetItemRef then pcall(hooksecurefunc,"SetItemRef",function(link,text)
  if readableString(link) and link:match("^item:") then
   workspace.shiftLink(type(text)=="string" and text:find("|Hitem:",1,true) and text or link)
  end
 end) end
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
 local panel=CreateFrame("Frame",nil,UIParent,"BackdropTemplate"); panel:SetSize(490,170); panel:SetPoint("CENTER"); panel:SetFrameStrata("FULLSCREEN_DIALOG"); panel:SetToplevel(true); panel:EnableMouse(true)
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
 local launch=button(f,"Announcement",0,0,145,function() if not isMaster() then return end; input:SetText(""); panel:Show(); panel:Raise(); input:SetFocus() end)
 launch:ClearAllPoints(); launch:SetPoint("TOPRIGHT",f,"TOPRIGHT",-85,-10); launch:Hide()
 function raidAnnouncement.toggle() if not isMaster() then return end; GREEDLootDB.broadcastUnlocked=GREEDLootDB.broadcastUnlocked or {}; GREEDLootDB.broadcastUnlocked[nameKey(UnitName("player"))]=true; f:Show(); launch:Show() end
 function raidAnnouncement.permissions() local allowed=isMaster() and GREEDLootDB and GREEDLootDB.broadcastUnlocked and GREEDLootDB.broadcastUnlocked[nameKey(UnitName("player"))]; launch:SetShown(not not allowed); if not allowed then panel:Hide() end end
end
local function authorized(sender)
 return isAdminName(sender)
end
function workspace.lootAuthorized(sender)
 local unit=raidUnit(sender)
 if not unit then return false end
 if authorized(sender) or isAdminName(unitCharacterName(unit)) then return true end
 -- The game's designated master looter can be trusted for the current loot
 -- session only; this does not grant them other GREED administration rights.
 if GetLootMethod then
  local ok,method,partyIndex,raidIndex=pcall(GetLootMethod)
  if ok and readableString(method) and method=="master" then
   local ml
   if IsInRaid() and readable(raidIndex) and type(raidIndex)=="number" and raidIndex>0 then ml="raid"..raidIndex
   elseif readable(partyIndex) and type(partyIndex)=="number" then ml=partyIndex==0 and "player" or "party"..partyIndex end
   if ml and UnitExists(ml) and UnitIsUnit(ml,unit) then return true end
  end
 end
 return false
end
local function permissions()
 local allowed=isMaster()
 raidLeaderButton:SetShown(allowed)
 raidAnnouncement.permissions()
 if not allowed then awardDialog:Hide() end
 if workspace.view then workspace.view:Permissions(allowed) end
 if f.tabs then f.tabs:SetShown(allowed and not mini) end
 if not allowed and not mini then f.page="Loot Council"; if f.extra then f.extra:Hide() end; if workspace.view then workspace.view.queuePage:Hide(); workspace.view.policyPage:Hide() end; body:Show() end
end
function workspace.receiveStart(author,id,link)
 if not readableString(author) or not readableString(link) or #link>640 or not link:find("|Hitem:",1,true) or not raidUnit(author) then return end
 author=workspace.candidateName(author)
 if isMe(author) then return end
 local key=short(author); if not key then return end
 if id and (not readableString(id) or #id>48 or id:find("[%c|]")) then return end
 if id and workspace.ended and workspace.ended[key..":"..id] then return end
 if not workspace.lootAuthorized(author) then
  workspace.pendingStart={author=author,id=id,link=link,at=GetTime()}
  workspace.adminRequest()
  return
 end
 if active and not test then
  local same=short(host)==key
  if same and sessionID==id and (id or sessionLink==link) then
   return
  end
  if same and sessionLink==link and not sessionID and id then
   sessionID=id; local configured=workspace.takeConfig(id,author)
   if configured or id:match("^r%d+%-%d+$") then workspace.beginResponses(configured,not configured); workspace.requestResponseConfig() end
   if workspace.upgradeNoticeSession then workspace.upgradeNoticeSession() end
   refresh(); return
  end
  if same and sessionID and not id and sessionLink==link then return end
  local before=sessionID and tonumber(sessionID:match("^r?(%d+)%-"))
  local after=id and tonumber(id:match("^r?(%d+)%-"))
  if before and after then
   local beforeSerial=tonumber(sessionID:match("%-(%d+)$")) or 0
   local afterSerial=tonumber(id:match("%-(%d+)$")) or 0
   if after<before or (after==before and (afterSerial<beforeSerial or (afterSerial==beforeSerial and key<=short(host)))) then return end
  elseif not same and workspace.lootAuthorized(host) and raidUnit(host) then return end
  workspace.rememberEnded()
 end
 workspace.pendingStart=nil
 host=author; sessionID=id; incoming=link; sessionLink=link
 responses={}; notes={}; gear={}; ballots={}; votes={}; liveCouncil={}; selected=nil; active=true; test=false; workspace.rolls={}; workspace.rollAsked=false; workspace.rollTargets=nil
 workspace.popupAcks={}; workspace.noticeReady=false; workspace.ackAt=nil; workspace.ackCount=0
 local configured=id and workspace.takeConfig(id,author)
 workspace.beginResponses(configured,not configured and id~=nil and id:match("^r%d+%-%d+$")~=nil)
 workspace.requestResponseConfig()
 refresh()
 if not GREEDLootDB.quiet and not InCombatLockdown() and isMaster() then
  if workspace.page then workspace.page("Loot Council") end; f:Show()
 end
end
function workspace.adminChanged()
 permissions()
 local p=workspace.pendingStart
 if p and GetTime()-p.at<45 and workspace.lootAuthorized(p.author) then workspace.pendingStart=nil; workspace.receiveStart(p.author,p.id,p.link) end
 refresh()
end
function workspace.receivePart(author,id,data)
 local i,total,chunk=data:match("^(%d+)\t(%d+)\t(.*)$"); i,total=tonumber(i),tonumber(total)
 if not i or not total or total<2 or total>5 or i<1 or i>total or #chunk>160 or #id>48 then return end
 local k=short(author)..":"..id
 workspace.startParts=workspace.startParts or {}
 for key,p in pairs(workspace.startParts) do if GetTime()-p.at>30 or (key~=k and key:sub(1,#short(author)+1)==short(author)..":") then workspace.startParts[key]=nil end end
 local p=workspace.startParts[k]
 if not p or p.total~=total then p={parts={},total=total,at=GetTime()}; workspace.startParts[k]=p end
 p.parts[i]=chunk
 for j=1,total do if not p.parts[j] then return end end
 workspace.startParts[k]=nil; workspace.receiveStart(author,id,table.concat(p.parts))
end
function workspace.setResponse(name,req,note,offerAuto)
 if not name or not workspace.response(req) then return end
 responses[name]=req; notes[name]=note or ""
 if req=="-" then
  for voter,candidate in pairs(ballots) do if candidate==short(name) then ballots[voter]=nil end end
 else if isMaster() then enqueue(name) end; if isMe(name) then gear[name]=equipped(sessionLink); if sessionID then send("GEAR\t"..sessionID.."\t"..gear[name]) end end end
 if offerAuto and workspace.canHost() and not test and workspace.response(req).auto and not workspace.autoRolled[short(name)] then
  workspace.autoRolled[short(name)]=true
  if not workspace.rolls[name] then
   local value=math.random(1,100); workspace.rolls[name]={value=value,generated=true}
   if sessionID then send("ROLLVAL\t"..sessionID.."\t"..name.."\t"..value.."\tG") end
  end
 end
 refresh()
end
function workspace.override(name,req)
 if not workspace.canHost() or not name or (not test and not raidUnit(name)) or not workspace.response(req) then return end
 workspace.setResponse(name,req,notes[name])
 if not test and sessionID then send("RESPSET\t"..sessionID.."\t"..name.."\t"..req) end
end
function workspace.vote(name)
 if not name or not workspace.canVote() or not responses[name] or responses[name]=="-" then return end
 local voter=short(mine()); local candidate=short(name)
 local value=ballots[voter]==candidate and "-" or candidate
 if not test and (not sessionID or not send("VOTE\t"..sessionID.."\t"..value)) then print("GREED: Vote could not be sent."); return end
 ballots[voter]=value~="-" and value or nil; refresh()
end
function workspace.rollAction(kind,name)
 if not workspace.canHost() then return end
 if not test and (not groupChannel() or InCombatLockdown() or (C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown())) then print("GREED: Roll controls unavailable right now."); return end
 if kind=="clear" or kind=="generate" or kind=="all" then
  workspace.rolls={}; workspace.rollAsked=false; workspace.rollTargets=nil
  if not test and sessionID then send("ROLLCLEAR\t"..sessionID.."\t0") end
 end
 if kind=="one" or kind=="all" then
  if not test and not groupChannel() then return end
  if kind=="all" then workspace.rollAsked=true; workspace.rollTargets=nil
  else
   if not name then return end
   if not workspace.rollAsked then workspace.rollTargets={} end
   workspace.rollAsked=true
   if workspace.rollTargets then workspace.rollTargets[short(name)]=true end
   workspace.rolls[name]=nil
   if not test and sessionID then send("ROLLRESET\t"..sessionID.."\t"..name) end
  end
  if not test then pcall(SendChatMessage,"[GREED] "..(name and (name..", please /roll 1-100") or "Everyone please /roll 1-100").." for "..sessionLink,groupChannel()) end
 elseif kind=="generate" then
  for _,n in ipairs(workspace.names()) do
   if responses[n] and responses[n]~="-" then
    local value=math.random(1,100); workspace.rolls[n]={value=value,generated=true}
    if not test and sessionID then send("ROLLVAL\t"..sessionID.."\t"..n.."\t"..value.."\tG") end
   end
  end
 end
 refresh()
end
function workspace.systemRoll(message)
 if not workspace.canHost() or not workspace.rollAsked or test or not readableString(message) then return end
 local plain=message:gsub("|Hplayer:[^|]+|h%[(.-)%]|h","%1"):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
 local name,value,lo,hi=plain:match("^(.+) rolls (%d+) %((%d+)%-(%d+)%)$")
 if not name or tonumber(lo)~=1 or tonumber(hi)~=100 then return end
 value=tonumber(value); if not value or value<1 or value>100 or not raidUnit(name) then return end
 name=workspace.candidateName(name)
 if workspace.rollTargets and not workspace.rollTargets[short(name)] then return end
 if workspace.rolls[name] then return end
 workspace.rolls[name]={value=value}
 if sessionID then send("ROLLVAL\t"..sessionID.."\t"..name.."\t"..value.."\tP") end
 refresh()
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
function workspace.networkTick()
 local now=GetTime()
 if workspace.networkAt and now-workspace.networkAt<1 then return end
 workspace.networkAt=now
 if workspace.pendingStart and now-workspace.pendingStart.at<45 then workspace.adminRequest() elseif workspace.pendingStart then workspace.pendingStart=nil end
 if active and not test and workspace.canHost() and sessionID then
  local every=(workspace.broadcastRetries or 0)>0 and 2 or 12
  if not workspace.lastBroadcast or now-workspace.lastBroadcast>=every then
   workspace.lastBroadcast=now
   if workspace.rebroadcast() then workspace.broadcastRetries=math.max(0,(workspace.broadcastRetries or 0)-1) end
  end
 end
 if active and not test and workspace.waitingResponses and sessionID and (not workspace.configRequestAt or now-workspace.configRequestAt>=3) then
  workspace.configRequestAt=now; workspace.requestResponseConfig()
 end
 if workspace.tryPopupAck then workspace.tryPopupAck() end
end
events:SetScript("OnUpdate",function()
 workspace.networkTick()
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
events:RegisterEvent("CHAT_MSG_SYSTEM")
pcall(events.RegisterEvent,events,"GUILD_ROSTER_UPDATE")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:RegisterEvent("PARTY_LOOT_METHOD_CHANGED")
local function responseToken(message)
 if not readableString(message) then return end
 local trimmed=message:match("^%s*(.-)%s*$")
 if trimmed:sub(1,2)=="++" then return "++" end
 if trimmed:sub(1,1)=="+" then return "+" end
 if trimmed=="-" or trimmed=="OS" or trimmed:match("^R[1-6]$") then return trimmed end
end
events:SetScript("OnEvent",function(_,event,msg,sender,channel,author)
 local request
 if event=="CHAT_MSG_ADDON" then
  if not readableString(msg) or not readableString(sender) or not readableString(channel) or not readableString(author) then return end
 elseif event=="CHAT_MSG_SYSTEM" then
  if not readableString(msg) then return end
 elseif event=="CHAT_MSG_PARTY" or event=="CHAT_MSG_PARTY_LEADER" or event=="CHAT_MSG_RAID" or event=="CHAT_MSG_RAID_LEADER" then
  if not readableString(msg) or not readableString(sender) then return end
  if active and not test then request=responseToken(msg) end
 end
 if event=="GUILD_ROSTER_UPDATE" then if workspace.view and f.page=="Council Members" then refresh() end; return
 elseif event=="CHAT_MSG_SYSTEM" then workspace.systemRoll(msg); return
 elseif event=="INSPECT_READY" then
  if pending and readable(msg) and msg==pending.guid then
   local u=raidUnit(pending.name); local value="Unavailable"
   if u and UnitGUID(u)==pending.guid then local ok,result=pcall(equipped,pending.link,u); if ok then value=result else value="Equipment API error" end end
   finishInspect(value)
  end
  return
 elseif event=="GET_ITEM_INFO_RECEIVED" then
  if active and not test then for n,req in pairs(responses) do if req~="-" and isMe(n) then local g=equipped(sessionLink or incoming); if g~="Unavailable" and g~="Item slot unavailable" and g~=gear[n] then gear[n]=g; if sessionID then send("GEAR\t"..sessionID.."\t"..g) end end end end; refresh() end; return
 elseif event=="PLAYER_LOGIN" then
  if C_Timer and C_Timer.After then C_Timer.After(8,function() guildVersionCheck(); workspace.requestRoster(); workspace.adminRequest(true); if groupChannel() then send("SYNCREQ\t0\t0") end; if IsInGuild() and not workspace.owner() then send("POLREQ\t0\t0","GUILD") end end) else guildVersionCheck(); workspace.requestRoster(); workspace.adminRequest(true); if groupChannel() then send("SYNCREQ\t0\t0") end end
  return
 elseif event=="ADDON_LOADED" then
  if not readableString(msg) or msg~=addon then return end
  GREEDLootDB=GREEDLootDB or {council={}}
  GREEDLootDB.council=GREEDLootDB.council or {}
  GREEDLootDB.admins=GREEDLootDB.admins or {}
  f:SetScale(GREEDLootDB.scale or 1)
  f:SetSize(math.max(1140,math.min(1600,tonumber(GREEDLootDB.width) or 1140)),math.max(610,math.min(1100,tonumber(GREEDLootDB.height) or 610)))
  local register=(C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix) or RegisterAddonMessagePrefix; if register then pcall(register,prefix) end
  raidAnnouncement.permissions(); permissions(); refresh()
 elseif event=="GROUP_ROSTER_UPDATE" or event=="PARTY_LOOT_METHOD_CHANGED" then
  permissions()
  if active and not test and (not IsInGroup() or (not InCombatLockdown() and not raidUnit(host))) then workspace.batch.started=false; clearLoot() end
  if active and not test then for voter in pairs(ballots) do if not raidUnitExact(voter) then ballots[voter]=nil end end end
  workspace.adminRequest()
  if groupChannel() and (not workspace.lastSyncRequest or GetTime()-workspace.lastSyncRequest>=5) then workspace.lastSyncRequest=GetTime(); send("SYNCREQ\t0\t0") end
  refresh()
 elseif event=="CHAT_MSG_ADDON" then
  if msg~=prefix or (channel~="RAID" and channel~="PARTY" and channel~="GUILD") or type(sender)~="string" or type(author)~="string" then return end
  local op,id,data=sender:match("^([^\t]+)\t([^\t]+)\t?(.*)$")
  if not op then return end
  if channel~="GUILD" then
   if not raidUnit(author) then return end
   author=workspace.candidateName(author)
  end
  if workspace.adminMessage(op,id,data,author,channel) then return end
  if op=="ANNOUNCE" then if (channel=="GUILD" or raidUnit(author)) and authorized(author) then raidAnnouncement.show(author,id,data) end; return end
  if channel=="GUILD" then
   if workspace.policyMessage(op,id,data,author) then return end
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
  if op=="VERSION_REPLY" then if raidUnit(author) and data:match("^%d+%.%d+%.%d+$") then versions[unitCharacterName(raidUnit(author))]=data end; return end
  if op=="SYNCREQ" then
   if workspace.canHost() and not test and not isMe(author) and (not workspace.lastSyncReply or GetTime()-workspace.lastSyncReply>=2) then workspace.lastSyncReply=GetTime(); workspace.rebroadcast() end
   return
  end
  if op=="STPART" then if not isMe(author) then workspace.receivePart(author,id,data) end; return end
  if op=="RCREQ" then
   if workspace.canHost() and id==sessionID and raidUnit(author) and not isMe(author) then
    local now=GetTime(); if not workspace.lastConfigSend or now-workspace.lastConfigSend>1 then
     workspace.lastConfigSend=now; send("RCONFIG\t"..id.."\t"..GREEDResponses.pack(workspace.responseRows))
    end
   end
   return
  end
  if op=="RCONFIG" then
   if not isMe(author) and id:match("^r%d+%-%d+$") then
    local rows=GREEDResponses.unpack(data)
    if rows and (not active or sessionID~=id or workspace.lootAuthorized(author)) then workspace.applyConfig(id,author,rows) end
   end
   return
  end
  if op=="START" then
   workspace.receiveStart(author,id,data)
  elseif id==sessionID and active and not test and raidUnit(author) then
   local fromHost=workspace.lootAuthorized(author) and short(author)==short(host)
   if op=="POPACK" and workspace.canHost() and data=="ready" then
    workspace.popupAcks=workspace.popupAcks or {}
    local k=short(author); if k and not workspace.popupAcks[k] then workspace.popupAcks[k]=true; refresh() end
    return
   end
   if op=="VIEWGEAR" and fromHost then local n,g=data:match("^([^\t]+)\t(.*)$"); n=n and workspace.candidateName(n); if n and responses[n] then gear[n]=g; refresh() end
   elseif op=="GEAR" then local n=workspace.candidateName(author); if responses[n]~="-" then gear[n]=data; refresh() end
   elseif (op=="COUNCIL" or op=="COUNCILSET") and fromHost then
    local gained=false
    for n in data:gmatch("[^\t]+") do local k=short(n); if k and raidUnitExact(k) then if not liveCouncil[k] and isMe(k) then gained=true end; liveCouncil[k]=true end end
    refresh(); if gained and not GREEDLootDB.quiet and not InCombatLockdown() then f:Show() end
   elseif op=="VOTE" and council(author) and raidUnitExact(author) then
    if data=="-" then ballots[short(author)]=nil
    else for n,req in pairs(responses) do if short(n)==data and req~="-" then ballots[short(author)]=data; break end end end
    refresh()
   elseif op=="RESPONSE" and not workspace.waitingResponses and not isMe(author) then
    local req,note=data:match("^([^\t]+)\t(.*)$")
    if req and workspace.response(req) and #note<=80 and not note:find("[%c|]") then workspace.setResponse(workspace.candidateName(author),req,note,true) end
   elseif op=="RESPSET" and fromHost then
    local n,req=data:match("^([^\t]+)\t([^\t]+)$")
    if n and raidUnit(n) and workspace.response(req) then n=workspace.candidateName(n); workspace.setResponse(n,req,notes[n]) end
   elseif op=="ROLLCLEAR" and fromHost then workspace.rolls={}; refresh()
   elseif op=="ROLLRESET" and fromHost then workspace.rolls[workspace.candidateName(data)]=nil; refresh()
   elseif op=="ROLLVAL" and fromHost then
    local n,v,kind=data:match("^([^\t]+)\t(%d+)\t([GP])$"); v=tonumber(v)
    if n and raidUnit(n) and v and v>=1 and v<=100 then workspace.rolls[workspace.candidateName(n)]={value=v,generated=kind=="G"}; refresh() end
   elseif op=="END" and fromHost then clearLoot() end
  end
  return
 elseif readableString(msg) and readableString(sender) and msg:sub(1,8)=="[GREED] " and raidUnit(sender) then
  sender=workspace.candidateName(sender)
  local link=msg:match("(|c%x+|Hitem:.-|h.-|h|r)")
  if msg:find("[GREED] Award recorded:",1,true)==1 and active and workspace.lootAuthorized(sender) and short(host)==short(sender) and not isMe(sender) and not sessionID then clearLoot(); return end
  local announcedID=msg:match("%[(r%d+%-%d+)%]$")
  if link and (announcedID or msg:find("++ BiS",1,true)) then workspace.receiveStart(sender,announcedID,link) end
 elseif active and not test and request and type(sender)=="string" and raidUnit(sender) then
  local n=workspace.candidateName(sender)
  local choice=workspace.response(request); local original=GREEDResponses.find(nil,request)
  if choice and original and choice.label==original.label and not workspace.waitingResponses then
   local noteText=msg:match("^%s*%+%+?%s*(.-)%s*$") or ""
   workspace.setResponse(n,request,noteText,true)
  end
 elseif active and not test and type(msg)=="string" and type(sender)=="string" and raidUnit(sender) then
  sender=workspace.candidateName(sender); if not responses[sender] or responses[sender]=="-" then return end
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
  if not workspace.owner() then return end
  if arg=="list" then for n in pairs(adminNames) do print("GREED: Built-in admin: "..n) end; for n in pairs(GREEDLootDB.admins) do print("GREED: Admin: "..n) end; return end
  if arg~="add" and arg~="remove" then print("GREED: /greed admin add|remove|list"); return end
  if not UnitIsPlayer("target") then print("GREED: Target a player first."); return end
  local n=unitCharacterName("target"); local k=nameKey(n)
  if not k or adminNames[k] then print("GREED: Built-in admin cannot be changed."); return end
  GREEDLootDB.admins[k]=arg=="add" and true or nil
  send("ADMIN\t0\t"..arg.."\t"..n)
  if IsInGuild() then send("ADMIN\t0\t"..arg.."\t"..n,"GUILD") end
  workspace.adminRequest(true); permissions(); print("GREED: "..arg.." "..n); return
 elseif cmd=="sound" then GREEDLootDB.muteRoll=not GREEDLootDB.muteRoll; print("GREED: Roll sound "..(GREEDLootDB.muteRoll and "off" or "on")); return end
 if cmd=="popups" and workspace.canHost() then
  local total,ready=0,0
  for _,n in ipairs(workspace.names()) do if raidUnit(n) then total=total+1; if workspace.popupAcks and workspace.popupAcks[short(n)] then ready=ready+1 else print("GREED: No popup receipt from "..n) end end end
  print("GREED: Popup ready receipts: "..ready.."/"..total.." (older addon clients cannot acknowledge)."); return
 end
 if cmd=="roll" then if workspace.reopenRoll then workspace.reopenRoll() end; return end
 if not isMaster() and cmd~="" and cmd~="respond" then print("GREED: Read-only viewer."); return end
 if cmd=="quiet" then
  GREEDLootDB.quiet=not GREEDLootDB.quiet; print("GREED: automatic council window "..(GREEDLootDB.quiet and "disabled" or "enabled").."; new roll popup always shown")
 elseif cmd=="respond" then
  if active and not test and workspace.response(arg) and sessionID and sessionID:match("^r%d+%-%d+$")~=nil and workspace.submitResponse then workspace.submitResponse(arg); return end
  if incoming and groupChannel() and (arg=="+" or arg=="++" or arg=="-" or arg=="OS") then
   SendChatMessage(arg,groupChannel())
   if arg~="-" and not sessionID then SendChatMessage("[GREED GEAR] "..equipped(incoming),groupChannel()) end
  end
 elseif cmd=="history" then
  for _,entry in ipairs(GREEDLootDB.history or {}) do print(entry.time and date("%d/%m/%Y %H:%M",entry.time) or "Date unavailable",entry.item,entry.recipient,entry.response) end
 elseif cmd=="gear" then
  if IsInRaid() and (arg~="" or incoming) then SendChatMessage("[GREED GEAR] "..equipped(arg~="" and arg or incoming),groupChannel()) end
 elseif cmd=="test" then
  if active and not test then print("GREED: Finish the current roll first."); return end
  workspace.beginResponses(nil,false); active=true; test=true; incoming=nil; sessionID=nil; ballots={}; sessionLink=nil; selected=nil; votes={}; workspace.rolls={}; workspace.rollAsked=false; gear={["Example Priest"]="Example staff",["Example Warrior"]="Example sword"}
  responses={["Example Priest"]="++",["Example Warrior"]="+",["Example Mage"]="-"}
  if workspace.page then workspace.page("Loot Council") end; refresh(); f:Show()
 elseif cmd=="additem" then
  if arg~="" then captureLink(arg) end; if workspace.page then workspace.page("Loot Queue") end; f:Show()
 elseif cmd=="council" then
  if workspace.page then workspace.page("Council Members") end; f:Show()
 else f:SetShown(not f:IsShown()) end
end
local tabs=CreateFrame("Frame",nil,f); tabs:SetPoint("TOPLEFT",12,-47); tabs:SetSize(920,34); f.tabs=tabs
local extra=CreateFrame("Frame",nil,f); extra:SetPoint("TOPLEFT",12,-88); extra:SetPoint("BOTTOMRIGHT",-12,12); f.extra=extra; extra:Hide()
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
   local request=e.responseLabel or ({["++"]="BiS",["+"]="Upgrade",["OS"]="Off spec",["-"]="Pass"})[e.response] or e.response or ""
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
  if not b then b=button(lootPicker,"",0,-(i-1)*34,650,function(self) if insertLootLink(self.link,"Detected loot") then workspace.page("Loot Queue") end end); lootButtons[i]=b; b:HookScript("OnEnter",function(self) showGearTip(self,self.link) end); b:HookScript("OnLeave",hideTips) end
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
 local lines={}; for i=1,GetNumGroupMembers() do local u=IsInRaid() and "raid"..i or (i==GetNumGroupMembers() and "player" or "party"..i); local n=unitCharacterName(u); if n then local v=UnitIsUnit(u,"player") and version or versions[n]; lines[#lines+1]=n.."  -  "..(v and (v..(v==version and " (matching)" or " (different version)")) or "No response") end end; table.sort(lines); versionText:SetText(table.concat(lines,"\n"))
end
local versionButton=button(extra,"Check versions",12,-50,160,function() versions={}; send("VERSION_QUERY\t0"); renderVersions() end)
versionText:Hide(); versionButton:Hide(); lootPicker:Hide()
extra:HookScript("OnUpdate",function(self,elapsed) if f.page~="Versions" then return end; self.elapsed=(self.elapsed or 0)+elapsed; if self.elapsed>1 then self.elapsed=0; renderVersions() end end)
f.chimeCheck=CreateFrame("CheckButton",nil,extra,"UICheckButtonTemplate")
f.chimeCheck:SetPoint("TOPLEFT",12,-105)
f.chimeCheck.text=label(f.chimeCheck,"Enable loot chime",32,-7)
f.chimeCheck:SetScript("OnClick",function(self) GREEDLootDB.muteRoll=not self:GetChecked() end)
f.chimeCheck:Hide()
workspace.responseSettings=GREEDResponses.createSettings(extra,isMaster)
workspace.attendanceCheck=CreateFrame("CheckButton",nil,extra,"UICheckButtonTemplate"); workspace.attendanceCheck:SetPoint("TOPLEFT",250,-105)
workspace.attendanceCheck.text=label(workspace.attendanceCheck,"Record raid attendance",32,-7)
workspace.attendanceCheck:SetScript("OnClick",function(self) if GREEDAttendance then GREEDAttendance.setEnabled(self:GetChecked()) end end); workspace.attendanceCheck:Hide()
local function page(name)
 if not isMaster() then return end
 for n,b in pairs(f.tabButtons or {}) do b.greedActive=n==name; b:SetBackdropColor(n==name and .25 or .13,n==name and .21 or .14,n==name and .14 or .17,1); b:SetBackdropBorderColor(n==name and .82 or .40,n==name and .65 or .34,n==name and .36 or .24,1) end
 f.page=name; body:SetShown(name=="Loot Council" and not mini); extra:SetShown(name~="Loot Council" and name~="Loot Queue" and name~="Council Members" and not mini); if workspace.view then workspace.view.queuePage:SetShown(name=="Loot Queue" and not mini); workspace.view.policyPage:SetShown(name=="Council Members" and not mini) end
 historyScroll:Hide(); lootPicker:Hide(); versionText:Hide(); versionButton:Hide(); f.chimeCheck:Hide()
 entry:Hide(); workspace.responseSettings:Hide(); workspace.attendanceCheck:Hide()
 for _,b in ipairs(f.extraButtons or {}) do b:Hide() end
 if name=="Loot Council" or name=="Loot Queue" then
  if workspace.view then workspace.view:Refresh(name=="Loot Queue") end
 elseif name=="Council Members" then
  workspace.requestRoster(); if workspace.view then workspace.view:Refresh() end
 elseif name=="Detected loot" then
  info:SetText("Detected rare and epic loot - select an item to prepare its announcement."); lootPicker:Show(); renderLoot()
 elseif name=="Versions" then
  info:SetText("GREED addon versions - no response does not prove the addon is absent."); versionText:Show(); versionButton:Show(); versions={}; send("VERSION_QUERY\t0"); renderVersions()
 elseif name=="History" then
  historyScroll:Show(); renderHistory(true)
 elseif name=="Settings" then
  f.chimeCheck:SetChecked(not GREEDLootDB.muteRoll); f.chimeCheck:Show()
  info:SetText("Interface scale: "..math.floor(f:GetScale()*100+.5).."%   /   Automatic council window: "..(GREEDLootDB.quiet and "Off" or "On"))
  local loaded=(C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
  if loaded and loaded("ForeverLevelingBiS") then info:SetText(info:GetText().."\nForeverLevelingBiS detected. Automatic spec scoring not connected.") end
  for i=2,6 do f.extraButtons[i]:Show() end
  workspace.responseSettings:Open()
  workspace.attendanceCheck:SetChecked(not GREEDAttendance or GREEDAttendance.enabled()); workspace.attendanceCheck:Show()
 end
end
f.extraButtons={
 button(extra,"Council permissions",330,-52,140,function() page("Council Members") end),
 button(extra,"Scale -",12,-60,100,function() f:SetScale(math.max(.65,f:GetScale()-.1)); GREEDLootDB.scale=f:GetScale(); page("Settings") end),
 button(extra,"Scale +",122,-60,100,function() f:SetScale(math.min(1.5,f:GetScale()+.1)); GREEDLootDB.scale=f:GetScale(); page("Settings") end),
 button(extra,"Toggle auto-open",232,-60,140,function() GREEDLootDB.quiet=not GREEDLootDB.quiet; page("Settings") end),
 button(extra,"Council members",382,-60,150,function() page("Council Members") end),
 button(extra,"Attendance",542,-60,140,function() if GREEDAttendance then GREEDAttendance.toggle() end end)
}
workspace.page=page
f.tabButtons={}
for i,name in ipairs({"Loot Council","Loot Queue","History","Settings","Council Members","Detected loot","Versions"}) do
 local tabName=name
 f.tabButtons[name]=button(tabs,tabName,(i-1)*130,0,122,function() page(tabName) end)
end
f.page="Loot Council"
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
 info:SetWidth(w-60); if workspace.view then workspace.view:Layout() end; refresh()
end)
f:Hide()

f:HookScript("OnShow",function() f:Raise(); permissions() end)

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
local notice=rollCard(UIParent,350,146); notice:SetFrameStrata("TOOLTIP"); notice:SetToplevel(true); launcher.notice=notice
notice.pic:ClearAllPoints(); notice.pic:SetPoint("TOPLEFT",10,-10); notice.pic:SetSize(40,40)
notice.title:ClearAllPoints(); notice.title:SetPoint("TOPLEFT",60,-9)
notice.name:ClearAllPoints(); notice.name:SetPoint("TOPLEFT",60,-30); notice.name:SetWidth(280)
local note=CreateFrame("EditBox",nil,notice,"InputBoxTemplate"); note:SetSize(310,24); note:SetPoint("TOPLEFT",20,-60); note:SetAutoFocus(false); note:SetMaxLetters(80)
local noteHint=note:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); noteHint:SetPoint("LEFT",note,"LEFT",5,0); noteHint:SetText("Optional note..."); noteHint:SetTextColor(.55,.56,.59)
local function updateNoteHint() noteHint:SetShown(note:GetText()=="" and not note:HasFocus()) end
note:HookScript("OnTextChanged",updateNoteHint); note:HookScript("OnEditFocusGained",updateNoteHint); note:HookScript("OnEditFocusLost",updateNoteHint); note:HookScript("OnShow",updateNoteHint); updateNoteHint()
local feedback=label(notice,"",10,-125); feedback:SetTextColor(.65,.68,.73)
workspace.noticeButtons={}
function workspace.submitResponse(token)
 if not active or test or workspace.waitingResponses or notice.link~=sessionLink or not host or not workspace.response(token) then feedback:SetText("Roll no longer active or loading"); return end
 if not groupChannel() then feedback:SetText("Join the loot group first"); return end
 if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then feedback:SetText("Chat unavailable right now; try after combat."); return end
 local extra=note:GetText():gsub("[%c|]"," ")
 if #extra>80 then feedback:SetText("Note is too long (80 bytes maximum)."); return end
 local configured=sessionID and sessionID:match("^r%d+%-%d+$")~=nil
 if configured then
  if not send("RESPONSE\t"..sessionID.."\t"..token.."\t"..extra) then feedback:SetText("Unable to send response. Try again."); return end
  workspace.setResponse(mine(),token,extra,true)
 else
  local msg=token
  if (token=="+" or token=="++") and extra~="" then msg=msg.." "..extra end
  if not pcall(SendChatMessage,msg,groupChannel()) then feedback:SetText("Unable to send response"); return end
  if token~="-" and not sessionID then pcall(function() SendChatMessage("[GREED GEAR] "..equipped(sessionLink),groupChannel()) end) end
 end
 note:ClearFocus(); notice:Hide()
end
function workspace.renderNotice()
 local choices=workspace.waitingResponses and {} or workspace.choices()
 local width=500; local perRow=math.min(4,math.max(1,#choices))
 for _,choice in ipairs(choices) do if #choice.label>12 then perRow=math.min(perRow,3); break end end
 local cell=math.floor((width-20-(perRow-1)*5)/perRow)
 notice:SetWidth(width); notice.name:SetWidth(width-70); note:SetWidth(width-40)
 notice:SetHeight(125+math.max(1,math.ceil(#choices/perRow))*35)
 for i,choice in ipairs(choices) do
  local b=workspace.noticeButtons[i]
  if not b then
   b=button(notice,"",0,0,90,function(self) workspace.submitResponse(self.responseID) end)
   b:SetScript("OnEnter",function(self) local r,g,bl=GREEDResponses.rgb(self.responseColor); self:SetBackdropBorderColor(r,g,bl,1); self:SetBackdropColor(r*.35,g*.35,bl*.35,1) end)
   b:SetScript("OnLeave",function(self) local r,g,bl=GREEDResponses.rgb(self.responseColor); self:SetBackdropBorderColor(r,g,bl,1); self:SetBackdropColor(r*.20,g*.20,bl*.20,1) end)
   workspace.noticeButtons[i]=b
  end
  b.responseColor=choice.color; b.responseID=choice.id; b:SetText(choice.label); b:SetWidth(cell); b:ClearAllPoints(); b:SetPoint("TOPLEFT",10+((i-1)%perRow)*(cell+5),-90-math.floor((i-1)/perRow)*35)
  local r,g,bl=GREEDResponses.rgb(choice.color)
  b:SetBackdropColor(r*.20,g*.20,bl*.20,1); b:SetBackdropBorderColor(r,g,bl,1); b:GetFontString():SetTextColor(r,g,bl); b:GetFontString():SetWidth(cell-8); b:GetFontString():SetWordWrap(false); b:Show()
 end
 for i=#choices+1,#workspace.noticeButtons do workspace.noticeButtons[i]:Hide() end
 feedback:ClearAllPoints(); feedback:SetPoint("BOTTOMLEFT",10,10)
 if workspace.waitingResponses then feedback:SetText("Waiting for loot master's response settings…") else feedback:SetText("") end
end
notice:SetScript("OnHide",function(self) note:ClearFocus(); self.pinned=false; if gearTip:GetOwner()==self then hideTips() end end)
local lastRoll
workspace.noticeConfig=nil
local sounded={}
function workspace.upgradeNoticeSession()
 if sessionID and sessionLink then lastRoll=sessionID..sessionLink; sounded[short(host)..":"..sessionID]=true; workspace.ackAt=nil end
end
local function fillCard(b,link,title)
 b.link=link; b.title:SetText(title); b.name:SetText(link); b.pic:SetTexture(lootIcon(link) or "Interface\\Icons\\INV_Misc_QuestionMark")
end
local function anchorNotice()
 notice:ClearAllPoints()
 if not launcher:IsShown() then notice:SetPoint("TOP",UIParent,"TOP",0,-180); return end
 local x=launcher:GetCenter(); local width=UIParent:GetWidth()
 if x and x>width/2 then notice:SetPoint("RIGHT",launcher,"LEFT",-8,0) else notice:SetPoint("LEFT",launcher,"RIGHT",8,0) end
end
notice:SetClampedToScreen(true)
notice:SetScript("OnUpdate",function() anchorNotice() end)
function workspace.tryPopupAck()
 if not active or test or not sessionID or workspace.waitingResponses or not workspace.noticeReady then return end
 local now=GetTime()
 if (workspace.ackCount or 0)>=3 or (workspace.ackAt and now-workspace.ackAt<5+(workspace.ackCount or 0)*3) then return end
 if workspace.canHost() then
  local k=short(mine()); if k then workspace.popupAcks=workspace.popupAcks or {}; workspace.popupAcks[k]=true end
  workspace.ackAt=now; workspace.ackCount=3
 elseif send("POPACK\t"..sessionID.."\tready") then workspace.ackAt=now; workspace.ackCount=(workspace.ackCount or 0)+1 end
end
function workspace.reopenRoll()
 if not active or test or not notice.link then
  if groupChannel() then workspace.adminRequest(); send("SYNCREQ\t0\t0"); print("GREED: Requested the current roll from your raid.") else print("GREED: No active roll to show.") end
  return
 end
 anchorNotice(); notice:Show(); notice:Raise()
 workspace.noticeReady=not workspace.waitingResponses and notice:IsShown(); workspace.ackCount=0; workspace.ackAt=nil; workspace.tryPopupAck()
end
updateRollUI=function()
 local link=active and not test and sessionLink
 if not link then lastRoll=nil; sounded.fallback=nil; notice:Hide(); return end
 local key=(sessionID or tostring(host))..link
 if key~=lastRoll then
  lastRoll=key; note:SetText(""); feedback:SetText(""); fillCard(notice,link,"New Roll!")
  workspace.noticeConfig=nil; workspace.renderNotice(); workspace.noticeConfig=workspace.responseRows; workspace.noticeWaiting=workspace.waitingResponses
  anchorNotice(); notice:Show(); notice:Raise(); workspace.noticeReady=not workspace.waitingResponses and notice:IsShown(); workspace.tryPopupAck()
  local soundKey=sessionID and (short(host)..":"..sessionID) or nil
  local fallback=short(host)..":"..link
  local already=(soundKey and sounded[soundKey]) or (sounded.fallback==fallback)
  if soundKey then sounded[soundKey]=true; sounded.fallback=nil else sounded.fallback=fallback end
  if not already and not GREEDLootDB.muteRoll and PlaySoundFile then pcall(PlaySoundFile,"Interface\\AddOns\\GREED_LootCouncil\\Sounds\\LootChime.wav","Master") end
 elseif workspace.noticeConfig~=workspace.responseRows or workspace.noticeWaiting~=workspace.waitingResponses then
  workspace.renderNotice(); workspace.noticeConfig=workspace.responseRows; workspace.noticeWaiting=workspace.waitingResponses
  if notice:IsShown() and not workspace.waitingResponses then workspace.noticeReady=true; workspace.tryPopupAck() end
 end
end


-- GREED's council workspace uses the original saved variables and transport.
workspace.view=GREEDCreateCouncilWorkspace(f,body,{
 isMaster=isMaster, canHost=workspace.canHost, canVote=workspace.canVote, responseChoices=workspace.choices,
 policy=function() local p=workspace.policy(); local members,ranks=workspace.guildRoster(); return p,ranks,workspace.guild(),workspace.owner(),members end,
 changePolicy=workspace.changePolicy, syncPolicy=function()
  workspace.requestRoster()
  local sent=workspace.policySend(); workspace.adminRequest(true)
  if sent then print("GREED: Council settings sent to the guild.") else print("GREED: Council settings saved locally. Guild sync unavailable.") end
  refresh()
 end, requestRoster=workspace.requestRoster, backSettings=function() page("Settings") end,
 capture=workspace.shiftLink,
 select=workspace.select, reward=workspace.reward, rewardMessage=workspace.rewardMessage,
 start=announce, finish=workspace.endSession, vote=workspace.vote, override=workspace.override, roll=workspace.rollAction,
 add=function(link,source,key) return insertLootLink(link,source,key) end,
 remove=function(i) if isMaster() and lootQueue[i] then table.remove(lootQueue,i); refresh() end end,
 move=function(i,delta) if isMaster() and lootQueue[i] and lootQueue[i+delta] then lootQueue[i],lootQueue[i+delta]=lootQueue[i+delta],lootQueue[i]; refresh() end end,
 clear=function() if isMaster() then for i=#lootQueue,1,-1 do lootQueue[i]=nil end; refresh() end end,
 openQueue=function() page("Loot Queue") end,
 info=safeItemInfo, icon=lootIcon, class=classFor, tooltip=showGearTip, hideTooltip=hideTips,
 snapshot=function()
  local members={}
  for _,name in ipairs(workspace.names()) do
   members[#members+1]={name=name,response=responses[name],gear=gear[name],note=notes[name],votes=workspace.voteCount(name),roll=workspace.rolls[name],voted=ballots[short(mine())]==short(name),duplicate=duplicate(name)}
  end
  local councilNames={}
  if active and not test then for n in pairs(liveCouncil) do councilNames[#councilNames+1]=n end
  elseif GREEDLootDB then local p=workspace.policy(); for n in pairs(p and p.names or GREEDLootDB.council or {}) do councilNames[#councilNames+1]=n end; for n in pairs(p and p.ranks or {}) do councilNames[#councilNames+1]="Rank: "..n end end
  table.sort(councilNames)
  local ready,popupTotal=0,0
  for _,m in ipairs(members) do if raidUnit(m.name) then popupTotal=popupTotal+1; if workspace.popupAcks and workspace.popupAcks[short(m.name)] then ready=ready+1 end end end
  return {id=sessionID,active=active,test=test,link=sessionLink,selected=selected,host=host or mine(),members=members,queue=lootQueue,batch=workspace.batch,council=table.concat(councilNames,", "),usedBags=workspace.usedBags,popupReady=ready,popupTotal=popupTotal}
 end
})
permissions()
if isMaster() then page("Loot Council") end
refresh()
