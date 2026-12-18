-- GREED Potential Loot browser
local db=GREEDPotentialLootData
local f=CreateFrame("Frame","GREEDPotentialLootFrame",UIParent,"BackdropTemplate")
f:Hide()
f:SetSize(960,610); f:SetPoint("CENTER"); f:SetFrameStrata("FULLSCREEN_DIALOG"); f:SetClampedToScreen(true); f:SetToplevel(true); f:HookScript("OnShow",function() f:Raise() end)
f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
f:SetBackdropColor(.08,.09,.11,1); f:SetBackdropBorderColor(.79,.64,.39,1)
f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing)
if UISpecialFrames then table.insert(UISpecialFrames,"GREEDPotentialLootFrame") end
local function label(parent,text,x,y,template)
 local t=parent:CreateFontString(nil,"OVERLAY",template or "GameFontHighlight"); t:SetPoint("TOPLEFT",x,y); t:SetText(text); return t
end
local function button(text,x,y,w,fn)
 local b=CreateFrame("Button",nil,f,"BackdropTemplate"); b:SetSize(w,30); b:SetPoint("TOPLEFT",x,y)
 b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 b:SetBackdropColor(.13,.14,.17,1); b:SetBackdropBorderColor(.40,.34,.24,1)
 local t=b:CreateFontString(nil,"OVERLAY","GameFontHighlight"); t:SetPoint("CENTER"); t:SetTextColor(.92,.78,.52); b:SetFontString(t); b:SetText(text); b:SetScript("OnClick",fn)
 b:SetScript("OnEnter",function(self) self:SetBackdropBorderColor(.82,.65,.36,1) end)
 b:SetScript("OnLeave",function(self) self:SetBackdropBorderColor(.40,.34,.24,1) end)
 return b
end
label(f,"GREED / WOW FOREVER",16,-12):SetTextColor(.79,.64,.39)
label(f,"Potential Loot",16,-34,"GameFontNormalLarge"):SetTextColor(.92,.78,.52)
button("X",914,-12,30,function() f:Hide() end)
local instances={}
for _,v in ipairs(db and db.instances or {}) do if v.raid then instances[#instances+1]=v end end
local items=db and db.items or {}
local instance,boss,slot=1,0,"All slots"
local results,offset={},0
local refresh,render
local wishlistOnly=false
local function wishlist()
 GREEDLootDB=GREEDLootDB or {}; GREEDLootDB.wishlists=GREEDLootDB.wishlists or {}
 local key=UnitGUID('player') or ((UnitName('player') or 'Unknown')..'-'..(GetRealmName() or ''))
 GREEDLootDB.wishlists[key]=GREEDLootDB.wishlists[key] or {}; return GREEDLootDB.wishlists[key]
end
function GREEDPotentialLootIsWished(id)
 return wishlist()[tonumber(id)] ~= nil
end
local wishButton
local function updateWishButton() local count=0; for _ in pairs(wishlist()) do count=count+1 end; wishButton:SetText((wishlistOnly and 'Raid loot' or 'My wishlist')..' ('..count..')') end
local openMenu
local function dropdown(x,y,w,choices,choose)
 local d=button("",x,y,w,function(self)
  if openMenu==self.menu and self.menu:IsShown() then self.menu:Hide(); openMenu=nil; return end
  if openMenu then openMenu:Hide() end
  self.entries=choices(); self.offset=0; self.render(); self.menu:Show(); openMenu=self.menu
 end)
 d.menu=CreateFrame("Frame",nil,f,"BackdropTemplate"); local m=d.menu
 m:SetPoint("TOPLEFT",d,"BOTTOMLEFT",0,-3); m:SetWidth(w); m:SetFrameLevel(f:GetFrameLevel()+20)
 m:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 m:SetBackdropColor(.08,.09,.11,1); m:SetBackdropBorderColor(.79,.64,.39,1); m:EnableMouse(true); m:Hide()
 local options={}
 for i=1,10 do
  local b=CreateFrame("Button",nil,m,"BackdropTemplate"); b:SetPoint("TOPLEFT",3,-3-(i-1)*25); b:SetSize(w-6,25)
  b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"}); b:SetBackdropColor(.13,.14,.17,1)
  local t=b:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); t:SetPoint("LEFT",8,0); t:SetWidth(w-22); t:SetJustifyH("LEFT"); t:SetTextColor(.92,.78,.52); b:SetFontString(t)
  b:SetScript("OnEnter",function(self) self:SetBackdropColor(.28,.23,.15,1) end)
  b:SetScript("OnLeave",function(self) self:SetBackdropColor(.13,.14,.17,1) end)
  b:SetScript("OnClick",function(self) if self.entry then choose(self.entry[1]); d:SetText(self.entry[2].."  v"); m:Hide(); openMenu=nil; refresh() end end)
  options[i]=b
 end
 local footer=label(m,"",8,-255,"GameFontHighlightSmall"); footer:SetTextColor(.79,.64,.39)
 d.render=function()
  local count=math.min(10,#d.entries); m:SetHeight(count*25+26); footer:ClearAllPoints(); footer:SetPoint("BOTTOMLEFT",8,6)
  footer:SetText(#d.entries>10 and ("Scroll: "..(d.offset+1).."-"..math.min(d.offset+10,#d.entries).." / "..#d.entries) or "")
  for i,b in ipairs(options) do b.entry=d.entries[d.offset+i]; b:SetShown(b.entry~=nil); if b.entry then b:SetText(b.entry[2]) end end
 end
 m:EnableMouseWheel(true); m:SetScript("OnMouseWheel",function(_,delta) d.offset=math.max(0,math.min(math.max(0,#d.entries-10),d.offset-delta*3)); d.render() end)
 f:HookScript("OnHide",function() m:Hide(); if openMenu==m then openMenu=nil end end)
 return d
end
local function setDropdown(d,title) d:SetText(title.."  v") end
local instDrop,slotDrop
local resetBossSidebar
instDrop=dropdown(20,-65,270,function()
 local a={}; for i,v in ipairs(instances) do a[#a+1]={i,v.name} end; table.sort(a,function(x,y)return x[2]<y[2] end); return a
end,function(v) wishlistOnly=false; instance=v; boss=0; if resetBossSidebar then resetBossSidebar() end end)
local bossOffset=0
local bossButtons={}
local function setBoss(v) wishlistOnly=false; boss=v; refresh() end
label(f,"BOSSES",20,-150):SetTextColor(.79,.64,.39)
for i=1,10 do
 local b=button("",20,-178-(i-1)*35,250,function(self) if self.bossIndex~=nil then setBoss(self.bossIndex) end end)
 bossButtons[i]=b
end
local function renderBosses()
 local list={{name="All bosses",index=0}}
 for i,v in ipairs((instances[instance] or {}).bosses or {}) do list[#list+1]={name=v.name,index=i} end
 bossOffset=math.max(0,math.min(bossOffset,math.max(0,#list-10)))
 for i,b in ipairs(bossButtons) do
  local v=list[bossOffset+i]; b:SetShown(v~=nil)
  if v then b.bossIndex=v.index; b:SetText(v.name); b:SetBackdropColor(v.index==boss and .28 or .13,v.index==boss and .23 or .14,v.index==boss and .15 or .17,1) end
 end
end
button("Up",20,-530,120,function() bossOffset=math.max(0,bossOffset-5); renderBosses() end)
button("Down",150,-530,120,function() bossOffset=bossOffset+5; renderBosses() end)
resetBossSidebar=function() bossOffset=0 end
slotDrop=dropdown(300,-65,180,function()
 local a={{"All slots","All slots"},{"Other","Other"}}; local seen={}
 for _,v in pairs(items) do local s=(v.slot or ""):match("^[^,]+"); if s and not seen[s] then seen[s]=true; a[#a+1]={s,s} end end
 table.sort(a,function(x,y)return x[2]<y[2] end); return a
end,function(v) slot=v end)
setDropdown(slotDrop,slot)
local search=CreateFrame("EditBox",nil,f,"InputBoxTemplate"); search:SetSize(300,28); search:SetPoint("TOPLEFT",20,-112); search:SetAutoFocus(false)
label(f,"Search item name or ID",330,-119)
local journalOnly=true
local toggle=button("Journal loot",590,-110,150,function(self) journalOnly=not journalOnly; self:SetText(journalOnly and "Journal loot" or "All known drops"); refresh() end)
wishButton=button("My wishlist",760,-65,180,function() wishlistOnly=not wishlistOnly; refresh() end)
local status=label(f,"",500,-75,"GameFontHighlightSmall")
local lootTitle=label(f,"RAID LOOT",290,-150); lootTitle:SetTextColor(.79,.64,.39)
local function itemIcon(id,item)
 local icon
 if C_Item and C_Item.GetItemIconByID then icon=C_Item.GetItemIconByID(id) end
 if not icon and GetItemIcon then icon=GetItemIcon(id) end
 if not icon and GetItemInfoInstant then icon=select(5,GetItemInfoInstant(id)) end
 if not icon and C_Item and C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(id) end
 if not icon and GetItemInfo then GetItemInfo(id) end
 return icon or (item.icon~=0 and item.icon) or 134400
end
local rows={}
for i=1,10 do
 local b=CreateFrame("Button",nil,f,"BackdropTemplate"); b:SetSize(320,64); b:SetPoint("TOPLEFT",290+((i-1)%2)*330,-178-math.floor((i-1)/2)*70)
 b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"}); b:SetBackdropColor(.13,.14,.17,1)
 b.icon=b:CreateTexture(nil,"ARTWORK"); b.icon:SetSize(40,40); b.icon:SetPoint("LEFT",8,0)
 b.itemName=label(b,"",56,-8); b.itemName:SetWidth(255); b.itemName:SetJustifyH("LEFT")
 b.source=label(b,"",56,-26,"GameFontHighlightSmall"); b.source:SetWidth(255); b.source:SetJustifyH("LEFT")
 b.slot=label(b,"",56,-44,"GameFontHighlightSmall"); b.slot:SetWidth(135); b.slot:SetJustifyH("LEFT")
 b.wish=CreateFrame("Button",nil,b,"BackdropTemplate"); b.wish:SetSize(118,23); b.wish:SetPoint("BOTTOMRIGHT",-6,5)
 b.wish:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 local wt=b.wish:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); wt:SetPoint("CENTER"); b.wish:SetFontString(wt)
 b.wish:SetScript("OnClick",function() if b.id then local list=wishlist(); if list[b.id] then list[b.id]=nil else list[b.id]={added=time()} end; GameTooltip:Hide(); if wishlistOnly then refresh() else updateWishButton(); render() end end end)
 b.wish:SetScript("OnEnter",function(self) GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetText(b.id and wishlist()[b.id] and "Remove from wishlist" or "Add to wishlist"); GameTooltip:Show() end)
 b.wish:SetScript("OnLeave",function() GameTooltip:Hide() end)
 b:SetScript("OnEnter",function(self) if not self.id then return end; self:SetBackdropColor(.23,.20,.15,1); GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetHyperlink("item:"..self.id); GameTooltip:AddLine("Shift-click to link",.92,.78,.52); GameTooltip:Show() end)
 b:SetScript("OnLeave",function(self) self:SetBackdropColor(.13,.14,.17,1); GameTooltip:Hide() end)
 b:SetScript("OnClick",function(self) if not self.id then return end; if IsShiftKeyDown() then local get=(C_Item and C_Item.GetItemInfo) or GetItemInfo; if get then local _,link=get(self.id); if link then if not ChatEdit_InsertLink or not ChatEdit_InsertLink(link) then if ChatFrame_OpenChat then ChatFrame_OpenChat(link) end end end end; return end end)
 rows[i]=b
end
local pager=label(f,"",600,-566)
render=function()
 for i,b in ipairs(rows) do
  local v=results[offset+i]; b:SetShown(v~=nil)
  if v then
   b.id=v.id; local saved=wishlist()[v.id]; b.wish:SetText(saved and "Remove wish" or "+ Add to wishlist"); b.wish:SetBackdropColor(saved and .30 or .13,saved and .24 or .14,saved and .15 or .17,1); b.wish:SetBackdropBorderColor(.65,.52,.30,1); b.wish:GetFontString():SetTextColor(.92,.78,.52); b.icon:SetTexture(itemIcon(v.id,v.item)); if not b.icon:GetTexture() then b.icon:SetTexture(134400) end; b.itemName:SetText(v.item.name or ("Item "..v.id))
   local q=ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[v.item.quality or 1]; b.itemName:SetTextColor(q and q.r or 1,q and q.g or 1,q and q.b or 1)
   b.source:SetText(v.source); b.slot:SetText(v.item.slot or "")
  else b.id=nil end
 end
 pager:SetText(string.format("%d / %d",math.floor(offset/10)+1,math.max(1,math.ceil(#results/10))))
end
refresh=function()
 results={}; offset=0
 local inst=instances[instance]; local query=search:GetText():lower(); local incomplete=false
 local seen={}
 local scope=wishlistOnly and instances or {inst}
 for _,raid in ipairs(scope) do
 for i,b in ipairs(raid.bosses or {}) do
  if wishlistOnly or boss==0 or boss==i then
   incomplete=incomplete or b.incomplete
   for _,v in ipairs(b.loot or {}) do
    local item=items[v.itemID] or {}; local s=(item.slot or ""):match("^[^,]+") or "Other"
    if (wishlistOnly and wishlist()[v.itemID] and not seen[v.itemID] or not wishlistOnly and (not journalOnly or v.journal) and (slot=="All slots" or slot==s)) and ((item.name or ""):lower():find(query,1,true) or tostring(v.itemID):find(query,1,true)) then
     seen[v.itemID]=true; results[#results+1]={id=v.itemID,item=item,source=wishlistOnly and (raid.name.." / "..b.name) or b.name,chance=v.chance}
    end
   end
  end
 end
 end
 table.sort(results,function(a,b) if a.source~=b.source then return a.source<b.source end; if (a.item.quality or 0)~=(b.item.quality or 0) then return (a.item.quality or 0)>(b.item.quality or 0) end; return (a.item.name or "")<(b.item.name or "") end)
 lootTitle:SetText(wishlistOnly and "MY WISHLIST" or "RAID LOOT"); updateWishButton()
 status:SetText(#results.." items | Shift-click to link")
 renderBosses(); render()
end
local function detect()
 wishlistOnly=false
 local name=GetInstanceInfo and GetInstanceInfo()
 if name then
  name=name:lower()
  for i,v in ipairs(instances) do
   local match=v.name:lower()==name
   for _,alias in ipairs(v.aliases or {}) do if alias:lower()==name then match=true end end
   if match then instance=i; boss=0; break end
  end
 end
 setDropdown(instDrop,(instances[instance] or {}).name or "No data")
 refresh()
end
button("Current raid",760,-110,180,detect)
button("Previous",290,-558,120,function() offset=math.max(0,offset-10); render() end)
button("Next",820,-558,120,function() if offset+10<#results then offset=offset+10; render() end end)
f:EnableMouseWheel(true); f:SetScript("OnMouseWheel",function(_,delta) if delta>0 then offset=math.max(0,offset-10) elseif offset+10<#results then offset=offset+10 end; render() end)
search:SetScript("OnTextChanged",refresh); search:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
local iconEvents=CreateFrame("Frame")
iconEvents:RegisterEvent("GET_ITEM_INFO_RECEIVED")
iconEvents:SetScript("OnEvent",function(_,_,id,success) if success and f:IsShown() then for _,b in ipairs(rows) do if b.id==id then b.icon:SetTexture(itemIcon(id,items[id] or {})) end end end end)
f:SetScript("OnShow",detect); f:Hide()
function GREEDPotentialLootToggle() f:SetShown(not f:IsShown()) end
SLASH_GREEDPOTENTIALLOOT1="/greedlootbrowser"
SlashCmdList.GREEDPOTENTIALLOOT=GREEDPotentialLootToggle

