-- Current-raid attendance, independent of loot history. A retained report is
-- replaced when the next raid begins; saved state survives /reload.
local A={}
GREEDAttendance=A
local function allowed() return GREEDRaidLeaderAllowed and GREEDRaidLeaderAllowed() end
local function db() return GREEDLootDB end
local function stamp() return time() end
local function raid()
 if not IsInRaid() or not IsInInstance then return end
 local inside,kind=IsInInstance()
 if not inside or kind~="raid" then return end
 local name,_,difficulty,_,_,_,_,id
 if GetInstanceInfo then name,_,difficulty,_,_,_,_,id=GetInstanceInfo() end
 return tostring(id or name or "raid")..":"..tostring(difficulty or 0),name or "Raid"
end
local function roster()
 local list={}
 for i=1,GetNumGroupMembers() do
  local n=GetRaidRosterInfo(i)
  local unit="raid"..i
  if n and (not UnitIsConnected or UnitIsConnected(unit)) then list[n]=true end
 end
 return list
end
local function ordered(record)
 local rows={}
 for name,p in pairs(record and record.players or {}) do rows[#rows+1]={name=name,pulls=p.pulls or 0,kills=p.kills or 0} end
 table.sort(rows,function(a,b) if a.pulls~=b.pulls then return a.pulls>b.pulls end; if a.kills~=b.kills then return a.kills>b.kills end; return a.name:lower()<b.name:lower() end)
 return rows
end
function A.enabled() return db() and db().recordAttendance~=false end
function A.setEnabled(v)
 if allowed() and db() then db().recordAttendance=not not v; if not v and db().attendance then db().attendance.pending=nil end; if A.refresh then A.refresh() end end
end
function A.record()
 return db() and db().attendance
end
function A.clear()
 if allowed() and db() then db().attendance=nil; if A.refresh then A.refresh() end end
end
function A.start(id,boss)
 if not allowed() or not A.enabled() or not id then return end
 local key,name=raid(); if not key then return end
 local current=A.record()
 if not current or current.key~=key or current.closed or stamp()-(current.updated or 0)>21600 then
  current={key=key,name=name,started=stamp(),updated=stamp(),players={},pulls=0,kills=0}
  db().attendance=current
 end
 if current.pending and current.pending.id==id and stamp()-(current.pending.at or 0)<1800 then return end
 local names=roster()
 if not next(names) then return end
 current.pulls=current.pulls+1; current.updated=stamp()
 current.pending={id=id,boss=boss,at=stamp(),names=names}
 for n in pairs(names) do local p=current.players[n] or {pulls=0,kills=0}; current.players[n]=p; p.pulls=p.pulls+1 end
 if A.refresh then A.refresh() end
end
function A.finish(id,success)
 local current=A.record()
 if not allowed() or not current or not current.pending or current.pending.id~=id then return end
 local pending=current.pending; current.pending=nil; current.updated=stamp()
 if success==1 or success==true then
  current.kills=current.kills+1
  for n in pairs(pending.names) do local p=current.players[n]; if p then p.kills=p.kills+1 end end
 end
 if A.refresh then A.refresh() end
end
function A.rosterChanged()
 local current=A.record()
 if current and not IsInRaid() then current.closed=true; current.pending=nil; if A.refresh then A.refresh() end end
end
local function csv(value)
 local s=tostring(value or "")
 if s:match("^[=+%-@]") then s="'"..s end
 return '"'..s:gsub('"','""')..'"'
end
function A.export()
 local current=A.record()
 local out={"Raid,Started,Player,Pulls,Kills"}
 for _,p in ipairs(ordered(current)) do out[#out+1]=table.concat({csv(current.name),csv(date("%Y-%m-%d %H:%M",current.started)),csv(p.name),p.pulls,p.kills},",") end
 return table.concat(out,"\n")
end
local function skin(f,r,g,b)
 f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 f:SetBackdropColor(r,g,b,1); f:SetBackdropBorderColor(.69,.55,.31,1)
end
local function label(parent,text,size)
 local t=parent:CreateFontString(nil,"OVERLAY",size and "GameFontNormalLarge" or "GameFontHighlight")
 t:SetText(text); t:SetTextColor(.92,.78,.52); t:SetJustifyH("LEFT"); return t
end
local function button(parent,text,w,fn,primary)
 local b=CreateFrame("Button",nil,parent,"BackdropTemplate"); b:SetSize(w,30); skin(b,primary and .70 or .13,primary and .50 or .14,primary and .23 or .17)
 local t=label(b,text); t:SetPoint("CENTER"); if primary then t:SetTextColor(.08,.06,.04) end; b:SetFontString(t); b:SetText(text); b:SetScript("OnClick",fn); return b
end
local f=CreateFrame("Frame","GREEDAttendanceFrame",UIParent,"BackdropTemplate"); f:SetSize(610,590); f:SetPoint("CENTER"); f:SetFrameStrata("FULLSCREEN_DIALOG"); f:SetToplevel(true); f:SetClampedToScreen(true); skin(f,.08,.09,.11); f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
f:SetScript("OnDragStart",f.StartMoving); f:SetScript("OnDragStop",f.StopMovingOrSizing)
local title=label(f,"GREED Attendance",true); title:SetPoint("TOPLEFT",16,-13)
local close=button(f,"X",30,function() f:Hide() end); close:SetPoint("TOPRIGHT",-10,-10)
local summary=label(f,""); summary:SetPoint("TOPLEFT",16,-49); summary:SetWidth(575)
local headings=label(f,"PLAYER"); headings:SetPoint("TOPLEFT",23,-82)
local pullHeading=label(f,"PULLS"); pullHeading:SetPoint("TOPLEFT",419,-82)
local killHeading=label(f,"KILLS"); killHeading:SetPoint("TOPLEFT",496,-82)
local scroll=CreateFrame("ScrollFrame",nil,f,"UIPanelScrollFrameTemplate"); scroll:SetPoint("TOPLEFT",14,-110); scroll:SetPoint("BOTTOMRIGHT",-30,61)
local content=CreateFrame("Frame",nil,scroll); content:SetSize(550,1); scroll:SetScrollChild(content)
scroll:EnableMouseWheel(true); scroll:SetScript("OnMouseWheel",function(self,d) self:SetVerticalScroll(math.max(0,math.min(self:GetVerticalScrollRange(),self:GetVerticalScroll()-d*42))) end)
local rows={}
local confirm=false
local clear
clear=button(f,"Clear attendance",145,function()
 if not allowed() then return end
 if not confirm then confirm=true; clear:SetText("Confirm clear"); return end
 confirm=false; clear:SetText("Clear attendance"); A.clear()
end); clear:SetPoint("BOTTOMRIGHT",-155,12)
local export=CreateFrame("Frame","GREEDAttendanceExport",f,"BackdropTemplate"); export:SetSize(560,420); export:SetPoint("CENTER"); skin(export,.08,.09,.11); export:SetFrameStrata("FULLSCREEN_DIALOG"); export:SetFrameLevel(f:GetFrameLevel()+25); export:EnableMouse(true)
local expTitle=label(export,"Attendance CSV — Ctrl+A, Ctrl+C"); expTitle:SetPoint("TOPLEFT",14,-14)
local expClose=button(export,"X",30,function() export:Hide() end); expClose:SetPoint("TOPRIGHT",-10,-10)
local expScroll=CreateFrame("ScrollFrame",nil,export,"UIPanelScrollFrameTemplate"); expScroll:SetPoint("TOPLEFT",14,-54); expScroll:SetPoint("BOTTOMRIGHT",-30,14)
local field=CreateFrame("EditBox",nil,expScroll); field:SetMultiLine(true); field:SetAutoFocus(false); field:SetFontObject("ChatFontNormal"); field:SetWidth(494); field:SetHeight(300); expScroll:SetScrollChild(field)
field:SetScript("OnEscapePressed",function() export:Hide() end)
local exp=button(f,"Export CSV",130,function() if not allowed() then return end; field:SetText(A.export()); field:SetHeight(math.max(300,(#ordered(A.record())+2)*18)); export:Show(); export:Raise(); field:SetFocus(); field:HighlightText() end,true); exp:SetPoint("BOTTOMRIGHT",-14,12)
export:Hide()
local empty=label(content,"No raid encounters recorded yet."); empty:SetPoint("TOPLEFT",10,-6); empty:SetTextColor(.65,.68,.73)
function A.refresh()
 if not f:IsShown() then return end
 local current=A.record(); local data=ordered(current)
 summary:SetText(current and (current.name.."  •  "..(current.closed and "Raid ended" or "Current raid").."  •  "..current.pulls.." pulls / "..current.kills.." kills") or "Attendance begins on the first boss pull.")
 for i,p in ipairs(data) do
  local row=rows[i]
  if not row then
   row=CreateFrame("Frame",nil,content,"BackdropTemplate"); skin(row,.11,.12,.14); row:SetSize(550,32); row:SetPoint("TOPLEFT",0,-(i-1)*33)
   row.name=label(row,""); row.name:SetPoint("LEFT",9,0); row.name:SetWidth(365)
   row.pulls=label(row,""); row.pulls:SetPoint("LEFT",405,0); row.pulls:SetWidth(55)
   row.kills=label(row,""); row.kills:SetPoint("LEFT",482,0); row.kills:SetWidth(55); rows[i]=row
  end
  row.name:SetText(p.name); row.pulls:SetText(tostring(p.pulls)); row.kills:SetText(tostring(p.kills)); row:Show()
 end
 for i=#data+1,#rows do rows[i]:Hide() end
 empty:SetShown(#data==0); content:SetHeight(math.max(30,#data*33)); scroll:UpdateScrollChildRect()
end
f:HookScript("OnShow",function() confirm=false; clear:SetText("Clear attendance"); A.refresh(); f:Raise() end)
f:HookScript("OnHide",function() export:Hide() end)
f:Hide(); if UISpecialFrames then table.insert(UISpecialFrames,"GREEDAttendanceFrame") end
function A.toggle() if allowed() then f:SetShown(not f:IsShown()) end end
SLASH_GREEDATTENDANCE1="/greedattendance"; SlashCmdList.GREEDATTENDANCE=A.toggle
local ev=CreateFrame("Frame")
for _,event in ipairs({"ENCOUNTER_START","ENCOUNTER_END","GROUP_ROSTER_UPDATE","PLAYER_ENTERING_WORLD"}) do pcall(ev.RegisterEvent,ev,event) end
ev:SetScript("OnEvent",function(_,event,id,name,difficulty,size,success)
 if event=="ENCOUNTER_START" then A.start(id,name)
 elseif event=="ENCOUNTER_END" then A.finish(id,success)
 else A.rosterChanged() end
end)
