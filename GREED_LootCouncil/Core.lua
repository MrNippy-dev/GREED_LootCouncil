local addon = ...
local f = CreateFrame("Frame", "GREEDLootCouncilFrame", UIParent, "BackdropTemplate")
f:SetSize(680, 460)
f:SetPoint("CENTER")
f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
f:SetBackdropColor(.067,.071,.08,.98)
f:SetBackdropBorderColor(.65,.49,.25,1)
f:SetMovable(true)
f:EnableMouse(true)
f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart", function(self) self:StartMoving() end)
f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
local function label(parent, text, x,y, template)
 local s=parent:CreateFontString(nil,"OVERLAY",template or "GameFontNormal")
 s:SetPoint("TOPLEFT",x,y); s:SetText(text); return s
end
label(f,"GREED / WOW FOREVER",16,-12)
label(f,"GREED Loot Council",16,-34,"GameFontNormalLarge")
local body=CreateFrame("Frame",nil,f)
body:SetPoint("TOPLEFT",12,-70); body:SetPoint("BOTTOMRIGHT",-12,12)
local function button(parent,text,x,y,w,fn)
 local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
 b:SetSize(w,24); b:SetPoint("TOPLEFT",x,y); b:SetText(text); b:SetScript("OnClick",fn); return b
end
button(f,"X",640,-10,28,function() f:Hide() end)
local mini=false
button(f,"_",606,-10,28,function()
 mini=not mini
 f:SetHeight(mini and 65 or 460)
 body:SetShown(not mini)
end)
local item=CreateFrame("EditBox",nil,body,"InputBoxTemplate")
item:SetSize(450,28); item:SetPoint("TOPLEFT",8,-8); item:SetAutoFocus(false)
local status=label(body,"No active loot session",8,-48)
local rows={}
local gear={}
local votes={}
local selected
local offset=0
local sessionLink
local slotMap={INVTYPE_HEAD={1},INVTYPE_NECK={2},INVTYPE_SHOULDER={3},INVTYPE_CLOAK={15},INVTYPE_CHEST={5},INVTYPE_ROBE={5},INVTYPE_WRIST={9},INVTYPE_HAND={10},INVTYPE_WAIST={6},INVTYPE_LEGS={7},INVTYPE_FEET={8},INVTYPE_FINGER={11,12},INVTYPE_TRINKET={13,14},INVTYPE_WEAPON={16,17},INVTYPE_2HWEAPON={16,17},INVTYPE_WEAPONMAINHAND={16},INVTYPE_WEAPONOFFHAND={17},INVTYPE_SHIELD={17},INVTYPE_HOLDABLE={17},INVTYPE_RANGED={18},INVTYPE_RANGEDRIGHT={18}}
local function equipped(link)
 local _,_,_,_,_,_,_,_,loc=GetItemInfo(link)
 local out={}
 for _,slot in ipairs(slotMap[loc] or {}) do out[#out+1]=GetInventoryItemLink("player",slot) or "Empty" end
 return #out>0 and table.concat(out," / ") or "Unavailable"
end
local function leader() return IsInRaid() and (UnitIsGroupLeader("player") or UnitIsGroupAssistant("player")) end
local responses={}
local active=false
local test=false
local function refresh()
 local names={}
 for name in pairs(responses) do names[#names+1]=name end
 table.sort(names,function(a,b) local rank={["++"]=1,["+"]=2,["OS"]=3,["-"]=4}; local x,y=rank[responses[a]] or 5,rank[responses[b]] or 5; if x==y then return a<b end return x<y end)
 offset=math.max(0,math.min(offset,#names-10))
 for i=1,10 do
  if not rows[i] then rows[i]=button(body,"",8,-82-(i-1)*24,640,function(self) selected=self.candidate; refresh() end) end
  local name=names[i+offset]
  rows[i].candidate=name
  rows[i]:SetShown(name~=nil)
  rows[i]:SetText(name and ((selected==name and "> " or "")..name.."    "..responses[name].."    "..(votes[name] and "Voted" or "").."    "..(gear[name] or "Equipment unavailable")) or "")
 end
 status:SetText((test and "TEST SESSION" or active and "Loot session active" or "No active loot session").."  /  "..#names.." responses")
end
button(body,"Announce",470,-10,130,function()
 if not leader() then print("GREED: Raid leader or assistant required."); return end
 local link=item:GetText()
 if not link:find("|Hitem:",1,true) then print("GREED: Paste an item link first."); return end
 responses={}; gear={}; votes={}; selected=nil; offset=0; sessionLink=link; active=true; test=false; refresh()
 SendChatMessage("[GREED] "..link.." - + Upgrade / ++ BiS / - Pass","RAID")
end)
button(body,"End session",470,-48,130,function() active=false; test=false; refresh() end)
button(body,"Previous",8,-328,85,function() offset=offset-10; refresh() end)
button(body,"Next",98,-328,85,function() offset=offset+10; refresh() end)
button(body,"Vote locally",188,-328,110,function() if selected and responses[selected]~="-" then votes={ [selected]=true }; refresh() end end)
button(body,"Record award",303,-328,120,function()
 if not active or not selected or responses[selected]=="-" then return end
 if not test and not leader() then return end
 if not test then
  GREEDLootDB.history=GREEDLootDB.history or {}
  table.insert(GREEDLootDB.history,{item=sessionLink,recipient=selected,response=responses[selected],time=time()})
  SendChatMessage("[GREED] Award recorded: "..sessionLink.." -> "..selected,"RAID")
 end
 active=false; refresh()
end)
local function authorized(sender)
 for i=1,GetNumGroupMembers() do
  local unit="raid"..i
  local name,realm=UnitFullName(unit)
  if name and (sender==name or sender==name.."-"..(realm or "")) then
   return UnitIsGroupLeader(unit) or UnitIsGroupAssistant(unit)
  end
 end
 return false
end
local incoming
local events=CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("CHAT_MSG_RAID")
events:RegisterEvent("CHAT_MSG_RAID_LEADER")
events:SetScript("OnEvent",function(_,event,msg,sender)
 if event=="ADDON_LOADED" then
  if msg~=addon then return end
  GREEDLootDB=GREEDLootDB or {council={}}
  GREEDLootDB.council=GREEDLootDB.council or {}
 elseif type(msg)=="string" and type(sender)=="string" and msg:sub(1,8)=="[GREED] " and authorized(sender) then
  local link=msg:match("(|c%x+|Hitem:.-|h.-|h|r)")
  if link and msg:find("++ BiS",1,true) then
   incoming=link
   if GREEDLootDB.council[UnitName("player")] or GREEDLootDB.council[Ambiguate(UnitName("player"),"none")] then
    sessionLink=link; item:SetText(link); responses={}; gear={}; votes={}; selected=nil; offset=0; active=true; test=false; refresh()
    if not GREEDLootDB.quiet and not InCombatLockdown() then f:Show() end
   end
  end
 elseif active and not test and (msg=="+" or msg=="++" or msg=="-" or msg=="OS") and type(sender)=="string" then
  responses[sender]=msg; if Ambiguate(sender,"none")==UnitName("player") then gear[sender]=equipped(sessionLink) end; refresh()
 elseif active and not test and type(msg)=="string" and type(sender)=="string" and responses[sender] and msg:sub(1,13)=="[GREED GEAR] " then
  gear[sender]=msg:sub(14); refresh()
 end
end)
SLASH_GREEDLOOT1="/greed"
SlashCmdList.GREEDLOOT=function(msg)
 local cmd,arg=msg:match("^(%S*)%s*(.-)$")
 if cmd=="quiet" then
  GREEDLootDB.quiet=not GREEDLootDB.quiet; print("GREED: automatic popup "..(GREEDLootDB.quiet and "disabled" or "enabled"))
 elseif cmd=="respond" then
  if incoming and IsInRaid() and (arg=="+" or arg=="++" or arg=="-" or arg=="OS") then
   SendChatMessage(arg,"RAID")
   if arg~="-" then SendChatMessage("[GREED GEAR] "..equipped(incoming),"RAID") end
  end
 elseif cmd=="history" then
  for _,entry in ipairs(GREEDLootDB.history or {}) do print(entry.item,entry.recipient,entry.response) end
 elseif cmd=="gear" then
  if IsInRaid() and (arg~="" or incoming) then SendChatMessage("[GREED GEAR] "..equipped(arg~="" and arg or incoming),"RAID") end
 elseif cmd=="test" then
  active=true; test=true; selected=nil; offset=0; votes={}; gear={["Example Priest"]="Example staff",["Example Warrior"]="Example sword"}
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
label(body,"Developed by MrNippy & Beaf",16,-365,"GameFontDisableSmall")
f:Hide()
