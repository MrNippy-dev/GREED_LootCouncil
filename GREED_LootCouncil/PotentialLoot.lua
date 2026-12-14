-- GREED Potential Loot browser
local db=GREEDPotentialLootData
local f=CreateFrame("Frame","GREEDPotentialLootFrame",UIParent,"BackdropTemplate")
f:Hide()
f:SetSize(960,610); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true)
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
local instances=db and db.instances or {}
local items=db and db.items or {}
local instance,boss,slot=1,0,"All slots"
local results,offset={},0
local refresh,render
local function dropdown(x,y,w,choices,choose)
 local d=CreateFrame("Frame",nil,f,"UIDropDownMenuTemplate"); d:SetPoint("TOPLEFT",x,y); UIDropDownMenu_SetWidth(d,w)
 UIDropDownMenu_Initialize(d,function(self,level)
  for _,entry in ipairs(choices()) do
   local value,title=entry[1],entry[2]; local info=UIDropDownMenu_CreateInfo()
   info.text=title; info.notCheckable=true; info.func=function() choose(value); UIDropDownMenu_SetText(d,title); refresh() end
   UIDropDownMenu_AddButton(info,level)
  end
 end)
 return d
end
local instDrop,bossDrop,slotDrop
instDrop=dropdown(0,-65,260,function()
 local a={}; for i,v in ipairs(instances) do a[#a+1]={i,v.name} end; table.sort(a,function(x,y)return x[2]<y[2] end); return a
end,function(v) instance=v; boss=0; UIDropDownMenu_SetText(bossDrop,"All bosses") end)
bossDrop=dropdown(285,-65,260,function()
 local a={{0,"All bosses"}}; for i,v in ipairs((instances[instance] or {}).bosses or {}) do a[#a+1]={i,v.name} end; return a
end,function(v) boss=v end)
slotDrop=dropdown(570,-65,155,function()
 local a={{"All slots","All slots"},{"Other","Other"}}; local seen={}
 for _,v in pairs(items) do local s=(v.slot or ""):match("^[^,]+"); if s and not seen[s] then seen[s]=true; a[#a+1]={s,s} end end
 table.sort(a,function(x,y)return x[2]<y[2] end); return a
end,function(v) slot=v end)
UIDropDownMenu_SetText(slotDrop,slot)
local search=CreateFrame("EditBox",nil,f,"InputBoxTemplate"); search:SetSize(300,28); search:SetPoint("TOPLEFT",20,-112); search:SetAutoFocus(false)
label(f,"Search item name or ID",330,-119)
local journalOnly=true
local toggle=button("Journal loot",590,-110,150,function(self) journalOnly=not journalOnly; self:SetText(journalOnly and "Journal loot" or "All known drops"); refresh() end)
local status=label(f,"",20,-150)
label(f,"Item",58,-178); label(f,"Boss / source",470,-178); label(f,"Slot",730,-178); label(f,"Drop %",865,-178)
local rows={}
for i=1,10 do
 local b=CreateFrame("Button",nil,f,"BackdropTemplate"); b:SetSize(920,34); b:SetPoint("TOPLEFT",20,-198-(i-1)*35)
 b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"}); b:SetBackdropColor(.13,.14,.17,1)
 b.icon=b:CreateTexture(nil,"ARTWORK"); b.icon:SetSize(28,28); b.icon:SetPoint("LEFT",4,0)
 b.itemName=label(b,"",38,-9); b.itemName:SetWidth(395); b.itemName:SetJustifyH("LEFT")
 b.source=label(b,"",450,-9); b.source:SetWidth(245); b.source:SetJustifyH("LEFT")
 b.slot=label(b,"",710,-9); b.slot:SetWidth(125); b.slot:SetJustifyH("LEFT")
 b.rate=label(b,"",845,-9)
 b:SetScript("OnEnter",function(self) if not self.id then return end; self:SetBackdropColor(.23,.20,.15,1); GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetHyperlink("item:"..self.id); GameTooltip:Show() end)
 b:SetScript("OnLeave",function(self) self:SetBackdropColor(.13,.14,.17,1); GameTooltip:Hide() end)
 b:SetScript("OnClick",function(self) if self.id and IsShiftKeyDown() then local get=(C_Item and C_Item.GetItemInfo) or GetItemInfo; if get then local _,link=get(self.id); if link and ChatEdit_InsertLink then ChatEdit_InsertLink(link) end end end end)
 rows[i]=b
end
local pager=label(f,"",420,-566)
render=function()
 for i,b in ipairs(rows) do
  local v=results[offset+i]; b:SetShown(v~=nil)
  if v then
   b.id=v.id; b.icon:SetTexture(v.item.icon or 134400); b.itemName:SetText(v.item.name or ("Item "..v.id))
   local q=ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[v.item.quality or 1]; b.itemName:SetTextColor(q and q.r or 1,q and q.g or 1,q and q.b or 1)
   b.source:SetText(v.source); b.slot:SetText(v.item.slot or ""); b.rate:SetText(v.chance and string.format("%.2f%%",v.chance) or "Unknown")
  else b.id=nil end
 end
 pager:SetText(string.format("%d / %d",math.floor(offset/10)+1,math.max(1,math.ceil(#results/10))))
end
refresh=function()
 results={}; offset=0
 local inst=instances[instance]; local query=search:GetText():lower(); local incomplete=false
 for i,b in ipairs(inst and inst.bosses or {}) do
  if boss==0 or boss==i then
   incomplete=incomplete or b.incomplete
   for _,v in ipairs(b.loot or {}) do
    local item=items[v.itemID] or {}; local s=(item.slot or ""):match("^[^,]+") or "Other"
    if (not journalOnly or v.journal) and (slot=="All slots" or slot==s) and ((item.name or ""):lower():find(query,1,true) or tostring(v.itemID):find(query,1,true)) then
     results[#results+1]={id=v.itemID,item=item,source=b.name,chance=v.chance}
    end
   end
  end
 end
 table.sort(results,function(a,b) if a.source~=b.source then return a.source<b.source end; if (a.item.quality or 0)~=(b.item.quality or 0) then return (a.item.quality or 0)>(b.item.quality or 0) end; return (a.item.name or "")<(b.item.name or "") end)
 status:SetText(#results.." drops  |  Shift-click to link"..(incomplete and "  |  Incomplete loot data" or ""))
 render()
end
local function detect()
 local name=GetInstanceInfo and GetInstanceInfo()
 if name then
  name=name:lower()
  for i,v in ipairs(instances) do
   local match=v.name:lower()==name
   for _,alias in ipairs(v.aliases or {}) do if alias:lower()==name then match=true end end
   if match then instance=i; boss=0; break end
  end
 end
 UIDropDownMenu_SetText(instDrop,(instances[instance] or {}).name or "No data")
 UIDropDownMenu_SetText(bossDrop,((instances[instance] or {}).bosses or {})[boss] and instances[instance].bosses[boss].name or "All bosses")
 refresh()
end
button("Current instance",760,-110,180,detect)
button("Previous",20,-558,120,function() offset=math.max(0,offset-10); render() end)
button("Next",820,-558,120,function() if offset+10<#results then offset=offset+10; render() end end)
f:EnableMouseWheel(true); f:SetScript("OnMouseWheel",function(_,delta) if delta>0 then offset=math.max(0,offset-10) elseif offset+10<#results then offset=offset+10 end; render() end)
search:SetScript("OnTextChanged",refresh); search:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
f:SetScript("OnShow",detect); f:Hide()
function GREEDPotentialLootToggle() f:SetShown(not f:IsShown()) end
SLASH_GREEDPOTENTIALLOOT1="/greedlootbrowser"
SlashCmdList.GREEDPOTENTIALLOOT=GREEDPotentialLootToggle
