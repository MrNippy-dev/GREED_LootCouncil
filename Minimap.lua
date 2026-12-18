-- GREED minimap launcher. LibDBIcon is used when supplied by another addon.
-- The standard named minimap button is a dependency-free fallback for button collectors.
local addonName=...
local ICON="Interface\\AddOns\\GREED_LootCouncil\\Media\\GreedMinimap"
local BROKER="GREEDLootCouncil"
local fallback,registered,object
local function click(_,key)
 if key=="RightButton" then
  if GREEDPotentialLootToggle then GREEDPotentialLootToggle() end
 elseif key=="LeftButton" then
  local frame=GREEDLootCouncilFrame
  if frame then frame:SetShown(not frame:IsShown()); if frame:IsShown() then frame:Raise() end end
 end
end
local function tip(t)
 t:AddLine("GREED Loot Council",.92,.74,.43)
 t:AddLine("Left-click: Open / close Loot Council",1,1,1)
 t:AddLine("Right-click: Potential Loot",.85,.85,.85)
end
local function db()
 GREEDLootDB=GREEDLootDB or {}
 if type(GREEDLootDB.minimap)~="table" then GREEDLootDB.minimap={minimapPos=215,hide=false} end
 local d=GREEDLootDB.minimap
 if type(d.minimapPos)~="number" then d.minimapPos=215 end
 if d.hide==nil then d.hide=false end
 return d
end
local function place()
 if not fallback or not Minimap or fallback:GetParent()~=Minimap then return end
 local angle=math.rad(db().minimapPos)
 local radius=Minimap:GetWidth()/2+4
 local x,y=math.cos(angle)*radius,math.sin(angle)*radius
 if GetMinimapShape and GetMinimapShape()=="SQUARE" then
  local half=Minimap:GetWidth()/2
  x=math.max(-half,math.min(half,x*1.4142)); y=math.max(-half,math.min(half,y*1.4142))
 end
 fallback:ClearAllPoints(); fallback:SetPoint("CENTER",Minimap,"CENTER",x,y)
end
local function buildFallback()
 if fallback or not Minimap then return end
 local b=CreateFrame("Button","GREEDLootCouncilMinimapButton",Minimap)
 fallback=b
 b:SetSize(31,31); b:SetFrameStrata("MEDIUM"); b:SetFrameLevel(Minimap:GetFrameLevel()+8)
 b:SetNormalTexture(ICON); b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
 local normal=b:GetNormalTexture(); if normal then normal:SetAllPoints(b) end
 b:RegisterForClicks("LeftButtonUp","RightButtonUp"); b:RegisterForDrag("LeftButton")
 b:SetScript("OnClick",click)
 b:SetScript("OnEnter",function(self)
  GameTooltip:SetOwner(self,"ANCHOR_LEFT"); tip(GameTooltip); GameTooltip:AddLine("Drag to move around the minimap",.7,.7,.7); GameTooltip:Show()
 end)
 b:SetScript("OnLeave",function(self) if GameTooltip:GetOwner()==self then GameTooltip:Hide() end end)
 b:SetScript("OnDragStart",function(self)
  if self:GetParent()~=Minimap then return end
  self:SetScript("OnUpdate",function()
   local mx,my=Minimap:GetCenter(); local scale=Minimap:GetEffectiveScale()
   local cx,cy=GetCursorPosition()
   if mx and my and scale and scale>0 and cx and cy then
    local y,x=cy/scale-my,cx/scale-mx
    local angle=math.atan2 and math.atan2(y,x) or math.atan(y,x)
    db().minimapPos=math.deg(angle)%360; place()
   end
  end)
 end)
 b:SetScript("OnDragStop",function(self) self:SetScript("OnUpdate",nil); place() end)
 b:SetScript("OnHide",function(self) self:SetScript("OnUpdate",nil) end)
 if Minimap.HookScript then Minimap:HookScript("OnSizeChanged",place) end
 place(); b:SetShown(not db().hide)
end
local function integrate()
 if registered or not GREEDLootDB then return end
 -- Never create a second icon after a collector has adopted the fallback.
 if fallback then return end
 if LibStub then
  local ok,ldb,dbicon=pcall(function() return LibStub("LibDataBroker-1.1",true),LibStub("LibDBIcon-1.0",true) end)
  if ok and ldb and dbicon and ldb.NewDataObject and dbicon.Register then
   local success=pcall(function()
    object=object or (ldb.GetDataObjectByName and ldb:GetDataObjectByName(BROKER)) or ldb:NewDataObject(BROKER,{
     type="launcher",label="GREED Loot Council",icon=ICON,OnClick=click,OnTooltipShow=tip
    })
    if not (dbicon.IsRegistered and dbicon:IsRegistered(BROKER)) then dbicon:Register(BROKER,object,db()) end
   end)
   if success then registered=true; return end
  end
 end
 buildFallback()
end
local event=CreateFrame("Frame")
event:RegisterEvent("PLAYER_LOGIN")
event:RegisterEvent("PLAYER_ENTERING_WORLD")
event:SetScript("OnEvent",function()
 integrate()
end)
-- On-demand loading after login is supported without coupling to a particular minimap addon.
if IsLoggedIn and IsLoggedIn() then integrate() end
