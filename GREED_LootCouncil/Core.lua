local addon = ...
local f = CreateFrame("Frame", "GREEDLootCouncilFrame", UIParent, "BackdropTemplate")
f:SetSize(680, 420)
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
 f:SetHeight(mini and 65 or 420)
 body:SetShown(not mini)
end)
local item=CreateFrame("EditBox",nil,body,"InputBoxTemplate")
item:SetSize(450,28); item:SetPoint("TOPLEFT",8,-8); item:SetAutoFocus(false)
local status=label(body,"No active loot session",8,-48)
local rows={}
local responses={}
local active=false
local test=false
local function refresh()
 local names={}
 for name in pairs(responses) do names[#names+1]=name end
 table.sort(names)
 for i=1,10 do
  if not rows[i] then rows[i]=label(body,"",8,-82-(i-1)*20,"GameFontHighlight") end
  local name=names[i]
  rows[i]:SetText(name and (name.."    "..responses[name].."    |cff999999Equipment pending|r") or "")
 end
 status:SetText((test and "TEST SESSION" or active and "Loot session active" or "No active loot session").."  /  "..#names.." responses")
end
button(body,"Announce",470,-10,130,function()
 if not IsInRaid() then print("GREED: Join a raid first."); return end
 local link=item:GetText()
 if not link:find("|Hitem:",1,true) then print("GREED: Paste an item link first."); return end
 responses={}; active=true; test=false; refresh()
 SendChatMessage("[GREED] "..link.." - + Upgrade / ++ BiS / - Pass","RAID")
end)
button(body,"End session",470,-48,130,function() active=false; test=false; refresh() end)
local events=CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("CHAT_MSG_RAID")
events:RegisterEvent("CHAT_MSG_RAID_LEADER")
events:SetScript("OnEvent",function(_,event,msg,sender)
 if event=="ADDON_LOADED" then
  if msg~=addon then return end
  GREEDLootDB=GREEDLootDB or {council={}}
  GREEDLootDB.council=GREEDLootDB.council or {}
 elseif active and not test and (msg=="+" or msg=="++" or msg=="-") and type(sender)=="string" then
  responses[sender]=msg; refresh()
 end
end)
SLASH_GREEDLOOT1="/greed"
SlashCmdList.GREEDLOOT=function(msg)
 local cmd,arg=msg:match("^(%S*)%s*(.-)$")
 if cmd=="test" then
  active=true; test=true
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
label(f,"Developed by MrNippy & Beaf",16,-398,"GameFontDisableSmall")
f:Hide()
