-- GREED's standalone council workspace. Uses only client frames and the GREED transport.
function GREEDCreateCouncilWorkspace(root,body,api)
 local V={rows={},bagRows={},queueRows={},rankRows={},nameRows={},bags={},sort="response"}
 local gold={.92,.75,.43}
 local muted={.58,.60,.65}
 local text={.86,.88,.91}
 local unpack=unpack or table.unpack
 local function panel(parent,r,g,b)
  local f=CreateFrame("Frame",nil,parent,"BackdropTemplate")
  f:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
  f:SetBackdropColor(r or .07,g or .08,b or .10,1); f:SetBackdropBorderColor(.24,.22,.18,1)
  return f
 end
 local function label(parent,value,size,color)
  local f=parent:CreateFontString(nil,"OVERLAY","GameFontHighlight")
  local font,_,flags=f:GetFont(); if font then f:SetFont(font,size or 13,flags) end
  f:SetTextColor(unpack(color or text)); f:SetText(value or ""); f:SetJustifyH("LEFT"); f:SetJustifyV("MIDDLE")
  return f
 end
 local function at(f,parent,x,y,w,h)
  f:ClearAllPoints(); f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,y); f:SetSize(w,h)
 end
 local function labelAt(p,value,x,y,w,h,size,color)
  local t=label(p,value,size,color); at(t,p,x,y,w,h); return t
 end
 local function line(parent,x,y,w)
  local t=parent:CreateTexture(nil,"ARTWORK"); t:SetColorTexture(.27,.24,.19,1); at(t,parent,x,y,w,1); return t
 end
 local function makeButton(parent,name,w,fn,primary)
  local b=CreateFrame("Button",nil,parent,"BackdropTemplate")
  b:SetSize(w,30); b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
  local t=label(b,name,13,primary and {.10,.075,.035} or gold); t:SetPoint("CENTER"); b:SetFontString(t)
  local function paint(self,hover)
   if primary then self:SetBackdropColor(hover and .86 or .70,hover and .66 or .50,hover and .32 or .22,1); self:SetBackdropBorderColor(.95,.78,.44,1)
   else self:SetBackdropColor(hover and .22 or .12,hover and .19 or .13,hover and .14 or .16,1); self:SetBackdropBorderColor(hover and .78 or .36,hover and .63 or .30,hover and .34 or .22,1) end
  end
  paint(b,false); b:SetScript("OnEnter",function(self) paint(self,true) end); b:SetScript("OnLeave",function(self) paint(self,false) end)
  b:SetScript("OnClick",fn)
  return b
 end
 local function enabled(b,yes)
  b:SetEnabled(not not yes); b:SetAlpha(yes and 1 or .40)
 end
 local function scroll(parent)
  local s=CreateFrame("ScrollFrame",nil,parent,"UIPanelScrollFrameTemplate")
  local c=CreateFrame("Frame",nil,s); c:SetSize(1,1); s:SetScrollChild(c)
  s:EnableMouseWheel(true)
  s:SetScript("OnMouseWheel",function(self,d) self:SetVerticalScroll(math.max(0,math.min(self:GetVerticalScrollRange(),self:GetVerticalScroll()-d*55))) end)
  local bar=s.ScrollBar or (s.GetName and s:GetName() and _G[s:GetName().."ScrollBar"])
  if bar and bar.GetThumbTexture then local thumb=bar:GetThumbTexture(); if thumb then thumb:SetColorTexture(.72,.56,.29,1) end end
  return s,c
 end
 local function fitScroll(s,c,w,h)
  c:SetSize(math.max(1,w),math.max(1,h)); s:UpdateScrollChildRect()
  s:SetVerticalScroll(math.min(s:GetVerticalScroll(),s:GetVerticalScrollRange()))
 end
 local function icon(parent,size)
  local t=parent:CreateTexture(nil,"ARTWORK"); t:SetSize(size,size); t:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark"); return t
 end
 local function itemIcon(t,link)
  t:SetTexture((link and api.icon(link)) or "Interface\\Icons\\INV_Misc_QuestionMark")
 end
 local function hoverItem(b)
  b:SetScript("OnEnter",function(self) if self.link then api.tooltip(self,self.link) end end)
  b:SetScript("OnLeave",api.hideTooltip)
  b:HookScript("OnHide",api.hideTooltip)
 end
 local function hideExtra(rows,n) for i=n+1,#rows do rows[i]:Hide() end end
 local function itemLinks(value)
  local out={}; for link in (value or ""):gmatch("(|Hitem:[^|]+|h.-|h)") do out[#out+1]=link end; return out
 end
 local function upgrade(link,gear)
  if not link then return nil end
  local _,_,_,level=api.info(link); if type(level)~="number" or level<=0 then return nil end
  local equipped=itemLinks(gear); if #equipped==0 then return nil end
  local low
  for _,v in ipairs(equipped) do local _,_,_,n=api.info(v); if type(n)~="number" or n<=0 then return nil end; low=math.min(low or n,n) end
  return level-low
 end
 local function signed(n) return n and (n>0 and "+"..n or tostring(n)) or "—" end
 local function smallMenu(parent)
  local menu=panel(parent,.085,.09,.11); menu:SetFrameStrata("FULLSCREEN_DIALOG"); menu:SetFrameLevel(parent:GetFrameLevel()+40); menu:SetClampedToScreen(true); menu:EnableMouse(true); menu:Hide()
  menu.options={}
  function menu:Open(anchor,choices)
   self:ClearAllPoints(); self:SetPoint("TOPRIGHT",anchor,"BOTTOMRIGHT",0,-2); self:SetFrameLevel(root:GetFrameLevel()+40); self:SetSize(214,12+#choices*31)
   for i,opt in ipairs(choices) do
    local b=self.options[i]
    if not b then b=makeButton(self,"",202,function(self) menu:Hide(); if self.action then self.action() end end); self.options[i]=b end
    b:SetText(opt[1]); b.action=opt[2]; at(b,self,6,-6-(i-1)*31,202,29); enabled(b,opt[3]~=false); b:Show()
   end
   hideExtra(self.options,#choices); self:Show()
  end
  return menu
 end
 V.menu=smallMenu(root)
 root:HookScript("OnHide",function() V.menu:Hide(); api.hideTooltip() end)
 body:HookScript("OnHide",function() V.menu:Hide() end)
 local side=panel(body,.065,.072,.088); side:SetPoint("TOPLEFT",0,0); side:SetPoint("BOTTOMLEFT",0,48); side:SetWidth(286)
 local main=panel(body,.088,.095,.115); main:SetPoint("TOPLEFT",side,"TOPRIGHT",4,0); main:SetPoint("BOTTOMRIGHT",0,48)
 local title=labelAt(side,"CURRENT ITEM",16,-14,254,20,12,gold)
 local itemCount=label(root,"0 items",13,gold); itemCount:SetPoint("TOPRIGHT",root,"TOPRIGHT",-18,-54); itemCount:SetWidth(100); itemCount:SetJustifyH("RIGHT")
 local current=CreateFrame("Button",nil,side); at(current,side,16,-40,254,72)
 current.pic=icon(current,48); current.pic:SetPoint("LEFT",0,0)
 current.name=labelAt(current,"No loot session running",59,0,193,54,14,text); current.name:SetWordWrap(true)
 current.sub=labelAt(current,"",59,-54,193,16,11,muted)
 hoverItem(current)
 local answerTitle=labelAt(side,"ANSWERED",16,-125,115,18,12,gold)
 local answered=labelAt(side,"0 of 0",142,-125,128,18,13,text); answered:SetJustifyH("RIGHT")
 local bar=CreateFrame("StatusBar",nil,side); at(bar,side,16,-150,254,7); bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8"); bar:SetStatusBarColor(.76,.58,.28); bar:SetMinMaxValues(0,1)
 local barBg=bar:CreateTexture(nil,"BACKGROUND"); barBg:SetAllPoints(); barBg:SetColorTexture(.20,.19,.17,1)
 line(side,16,-172,254)
 labelAt(side,"AGAINST EQUIPPED",16,-182,254,18,12,gold)
 local compare=panel(side,.10,.11,.13); at(compare,side,16,-207,254,119)
 local compareName=labelAt(compare,"Hover or click a candidate",10,-8,234,20,13,text)
 local compareGear={}
 for i=1,2 do
  local b=CreateFrame("Button",nil,compare); at(b,compare,10,-32-(i-1)*27,234,25)
  b.pic=icon(b,22); b.pic:SetPoint("LEFT")
  b.name=labelAt(b,"",29,0,202,25,12,text); b.name:SetWordWrap(false); hoverItem(b); compareGear[i]=b
 end
 local delta=labelAt(compare,"—",10,-87,234,24,13,muted)
 line(side,16,-340,254)
 labelAt(side,"CURRENT SESSION",16,-350,118,18,12,gold)
 local progress=labelAt(side,"0 of 0 awarded",131,-350,139,18,12,text); progress:SetJustifyH("RIGHT")
 local upcoming=label(side,"",12,muted); upcoming:SetPoint("TOPLEFT",16,-378); upcoming:SetPoint("BOTTOMRIGHT",-16,12); upcoming:SetJustifyV("TOP"); upcoming:SetWordWrap(true)
 local footer=labelAt(body,"Select a candidate to compare equipment.",12,-1,280,30,12,muted); footer:ClearAllPoints(); footer:SetPoint("BOTTOMLEFT",12,4); footer:SetSize(310,30)
 local queueOpen=makeButton(body,"Loot Queue",100,function() api.openQueue() end); queueOpen:SetPoint("BOTTOMLEFT",body,"BOTTOMLEFT",326,4)
 local reward=makeButton(body,"Reward Item",142,function() api.reward() end,true); reward:SetPoint("BOTTOMRIGHT",body,"BOTTOMRIGHT",-166,4)
 local rewardMessage=makeButton(body,"Reward + Message",155,function() api.rewardMessage() end,true); rewardMessage:SetPoint("BOTTOMRIGHT",body,"BOTTOMRIGHT",-5,4)
 local rolls=makeButton(body,"Rolls",76,function(self)
  V.menu:Open(self,{{"Ask everyone to roll",function() api.roll("all") end},{"Generate rolls for this item",function() api.roll("generate") end},{"Clear rolls",function() api.roll("clear") end}})
 end); rolls:SetPoint("RIGHT",reward,"LEFT",-6,0)
 local finish=makeButton(body,"End session",100,function() api.finish() end); finish:SetPoint("RIGHT",rolls,"LEFT",-6,0)
 local list,listContent=scroll(main); list:SetPoint("TOPLEFT",10,-43); list:SetPoint("BOTTOMRIGHT",-27,9)
 local empty=label(main,"Start a session from the Loot Queue.",15,muted); empty:SetPoint("CENTER",0,25); empty:SetWidth(420); empty:SetJustifyH("CENTER")
 local quickInput=CreateFrame("EditBox",nil,main,"InputBoxTemplate"); quickInput:SetAutoFocus(false); quickInput:SetSize(340,30); quickInput:SetPoint("TOP",empty,"BOTTOM",-40,-10)
 local quickHint=label(quickInput,"Shift-click an item or paste an item link",12,muted); quickHint:SetPoint("LEFT",6,0); quickHint:SetPoint("RIGHT",-6,0)
 local function quickPlaceholder() quickHint:SetShown(quickInput:GetText()=="" and not quickInput:HasFocus()) end
 local function quickAdd()
  if api.add(quickInput:GetText(),"Manual") then quickInput:SetText(""); quickInput:ClearFocus(); api.openQueue() else print("GREED: Shift-click or paste an item link.") end
 end
 local quickButton=makeButton(main,"Add",72,quickAdd); quickButton:SetPoint("LEFT",quickInput,"RIGHT",8,0)
 quickInput:SetScript("OnEnterPressed",quickAdd); quickInput:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
 quickInput:SetScript("OnReceiveDrag",function() local kind,id,link=GetCursorInfo(); if kind=="item" and api.add(link or select(2,api.info(id)),"Drag & drop") then ClearCursor(); quickInput:SetText(""); quickInput:ClearFocus(); api.openQueue() end end)
 quickInput:HookScript("OnEditFocusGained",quickPlaceholder); quickInput:HookScript("OnEditFocusLost",quickPlaceholder)
 quickInput:HookScript("OnTextChanged",function(self,userInput)
  quickPlaceholder()
  if userInput and self:HasFocus() and IsShiftKeyDown() and self:GetText():find("|Hitem:",1,true) then api.capture(self:GetText()) end
 end)
 quickPlaceholder()
 body:HookScript("OnHide",function() quickInput:ClearFocus() end)
 local headings={}
 local colNames={"NAME","RESPONSE","UPGRADE","VOTES","ROLL","NOTE","ACTIONS"}
 local sortKeys={"name","response","upgrade","votes","roll","note"}
 for i,name in ipairs(colNames) do
  local b=CreateFrame("Button",nil,main); b.text=label(b,name,11,gold); b.text:SetAllPoints()
  if sortKeys[i] then local key=sortKeys[i]; b:SetScript("OnClick",function() if V.sort==key then V.reverse=not V.reverse else V.sort=key; V.reverse=false end; V:Refresh() end) end
  headings[i]=b
 end
 local divider=line(main,10,-37,500)
 local function columns(w)
  local fixed={0,98,66,48,57,0,60}
  local variable=math.max(220,w-329)
  fixed[1]=math.floor(variable*.57); fixed[6]=variable-fixed[1]
  local result,x={},0
  for i,width in ipairs(fixed) do result[i]={x=x,w=width}; x=x+width end
  return result
 end
 local function openRowMenu(row)
  local m=row.member
  if not m then return end
  local opts={}
  local function option(name,fn,can) opts[#opts+1]={name,fn,can} end
  local eligible=m.response and m.response~="-"
  if api.canVote() then option(m.voted and "Remove my vote" or "Vote for "..m.name,function() api.vote(m.name) end,eligible) end
  if api.canHost() then
   option("Reward Item",function() api.reward(m.name) end,eligible)
   option("Reward + Message",function() api.rewardMessage(m.name) end,eligible)
   option("Set response: BiS",function() api.override(m.name,"++") end)
   option("Set response: Upgrade",function() api.override(m.name,"+") end)
   option("Set response: Offspec",function() api.override(m.name,"OS") end)
   option("Set response: Pass",function() api.override(m.name,"-") end)
   option("Ask this player to roll",function() api.roll("one",m.name) end)
  end
  if #opts>0 then V.menu:Open(row.action,opts) end
 end
 function V:Compare(m)
  compareName:SetText(m and m.name or "Hover or click a candidate")
  local links=m and itemLinks(m.gear) or {}
  for i,b in ipairs(compareGear) do
   b.link=links[i]; b.pic:SetShown(links[i]~=nil); itemIcon(b.pic,links[i])
   b.name:SetText(links[i] or (i==1 and (m and (m.gear or "No equipment returned") or "Equipped items appear here") or ""))
   b.name:ClearAllPoints(); b.name:SetPoint("LEFT",b,"LEFT",links[i] and 29 or 0,0); b.name:SetPoint("RIGHT",b,"RIGHT",0,0)
   b:SetShown(i==1 or links[i]~=nil)
  end
  local n=m and m.delta
  delta:SetText(m and (m.duplicate and "Already equipped" or (n and ("Item level: "..signed(n)) or "Item level unavailable")) or "—")
  delta:SetTextColor(n and n>0 and .43 or .65,n and n>0 and .88 or .67,n and n>0 and .52 or .70)
 end
 function V:getRow(i)
  local row=self.rows[i]; if row then return row end
  row=CreateFrame("Button",nil,listContent,"BackdropTemplate"); row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"}); row:RegisterForClicks("LeftButtonUp","RightButtonUp")
  row.class=icon(row,19)
  row.cells={}
  for j=1,6 do row.cells[j]=label(row,"",13,text); row.cells[j]:SetWordWrap(false) end
  row.action=makeButton(row,"•••",46,function() openRowMenu(row) end)
  row.action:SetHeight(24)
  row:SetScript("OnClick",function(self,button) if self.member then if button=="RightButton" then openRowMenu(self) else api.select(self.member.name) end end end)
  row:SetScript("OnEnter",function(self) if self.member then V:Compare(self.member); self:SetBackdropColor(.23,.19,.13,1); if self.member.note and self.member.note~="" then GameTooltip:SetOwner(self,"ANCHOR_CURSOR"); GameTooltip:AddLine("Response note",.92,.75,.43); GameTooltip:AddLine(self.member.note,1,1,1,true); GameTooltip:Show() end end end)
  row:SetScript("OnLeave",function(self) self:SetBackdropColor(unpack(self.base)); V:Compare(V.selectedMember); if GameTooltip:GetOwner()==self then GameTooltip:Hide() end end)
  row:EnableMouseWheel(true); row:SetScript("OnMouseWheel",function(_,d) list:GetScript("OnMouseWheel")(list,d) end)
  row.cells[6]:SetWordWrap(false)
  self.rows[i]=row; return row
 end
 local reqText={["++"]="BiS",["+"]="Upgrade",OS="Offspec",["-"]="Pass"}
 local rank={["++"]=1,["+"]=2,OS=3,["-"]=4}
 function V:RenderCouncil(state)
  local members=state.members; local w=math.max(740,main:GetWidth()-38); local cols=columns(w)
  for i,b in ipairs(headings) do at(b,main,10+cols[i].x+4,-9,cols[i].w-5,24) end
  divider:SetWidth(w)
  local total,done=#members,0; local selectedMember
  for _,m in ipairs(members) do if m.response then done=done+1 end; m.delta=upgrade(state.link,m.gear); if m.name==state.selected then selectedMember=m end end
  self.selectedMember=selectedMember
  local function value(m)
   if self.sort=="name" then return m.name:lower()
   elseif self.sort=="votes" then return -(m.votes or 0)
   elseif self.sort=="roll" then return -(m.roll and m.roll.value or -1)
   elseif self.sort=="upgrade" then return -(m.delta or -10000)
   elseif self.sort=="note" then return (m.note or ""):lower()
   else return rank[m.response] or 5 end
  end
  table.sort(members,function(a,b) local x,y=value(a),value(b); if x==y then return a.name<b.name end; if self.reverse then return x>y else return x<y end end)
  for i,m in ipairs(members) do
   local row=self:getRow(i); row.member=m
   local isSelected=m.name==state.selected
   row.base=isSelected and {.25,.21,.14,1} or (i%2==0 and {.115,.125,.15,1} or {.095,.103,.125,1}); row:SetBackdropColor(unpack(row.base))
   at(row,listContent,0,-(i-1)*34,w,33)
   row.class:ClearAllPoints(); row.class:SetPoint("LEFT",row,"LEFT",6,0)
   local cls=api.class(m.name); local uv=cls and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[cls]; row.class:SetShown(not not uv)
   if uv then row.class:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES"); row.class:SetTexCoord(unpack(uv)) end
   local cc=cls and RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
   row.cells[1]:SetTextColor(cc and cc.r or .9,cc and cc.g or .9,cc and cc.b or .9)
   for j=1,6 do local x=cols[j].x+(j==1 and 30 or 4); at(row.cells[j],row,x,0,math.max(12,cols[j].w-(j==1 and 34 or 8)),33) end
   row.cells[1]:SetText(m.name); row.cells[2]:SetText(reqText[m.response] or "Waiting")
   if m.response=="++" then row.cells[2]:SetTextColor(.42,.85,.53) elseif m.response=="+" then row.cells[2]:SetTextColor(unpack(gold)) else row.cells[2]:SetTextColor(unpack(muted)) end
   row.cells[3]:SetText(signed(m.delta)); row.cells[3]:SetTextColor(m.delta and m.delta>0 and .45 or .68,m.delta and m.delta>0 and .86 or .70,.60)
   row.cells[4]:SetText(tostring(m.votes or 0)..(m.voted and "*" or "")); row.cells[4]:SetTextColor(unpack(m.voted and gold or text))
   row.cells[5]:SetText(m.roll and (tostring(m.roll.value)..(m.roll.generated and " G" or "")) or "—")
   row.cells[6]:SetText(m.note and m.note~="" and m.note or "—")
   row.action:ClearAllPoints(); row.action:SetPoint("RIGHT",row,"RIGHT",-5,0); row.action:SetShown(api.canHost() or api.canVote())
   row:Show()
  end
  hideExtra(self.rows,#members); fitScroll(list,listContent,w,#members*34)
  empty:SetShown(#members==0)
  local quick=not state.active and api.isMaster()
  quickInput:SetShown(quick); quickButton:SetShown(quick)
  if not quick then quickInput:ClearFocus() end
  current.link=state.link; current.pic:SetShown(not not state.link); itemIcon(current.pic,state.link)
  current.name:SetText(state.test and "Example raid item" or state.link or "No loot session running")
  current.name:ClearAllPoints(); current.name:SetPoint("LEFT",current,"LEFT",state.link and 59 or 0,6); current.name:SetWidth(state.link and 193 or 254); current.name:SetHeight(54); current.name:SetJustifyH(state.link and "LEFT" or "CENTER")
  current.sub:SetText(state.active and ("Host: "..(state.host or "Unknown")) or "")
  answered:SetText(done.." of "..total); bar:SetMinMaxValues(0,math.max(total,1)); bar:SetValue(done)
  self:Compare(selectedMember)
  local batch=state.batch or {}; local won=batch.awarded or 0; local skipped=batch.skipped or 0
  local count=won+skipped+#state.queue+(state.active and not state.test and 1 or 0)
  progress:SetText(won.." of "..count.." awarded")
  local upcomingText={}
  if skipped>0 then upcomingText[#upcomingText+1]=skipped.." ended without reward" end
  if #state.queue>0 then upcomingText[#upcomingText+1]="Up next"; for i=1,math.min(3,#state.queue) do upcomingText[#upcomingText+1]=state.queue[i].link end; if #state.queue>3 then upcomingText[#upcomingText+1]="+"..(#state.queue-3).." more" end end
  upcoming:SetText(table.concat(upcomingText,"\n"))
  local host=api.canHost(); local awardable=host and selectedMember and selectedMember.response and selectedMember.response~="-"
  reward:SetShown(host); rewardMessage:SetShown(host); enabled(reward,awardable); enabled(rewardMessage,awardable)
  rolls:SetShown(host); finish:SetShown(host); queueOpen:SetShown(api.isMaster())
  footer:SetText(host and "Right-click a candidate for actions. G = generated roll." or (api.canVote() and "Right-click a candidate to vote." or "Select a candidate to compare equipment."))
 end
 -- Loot Queue shares the same left/right composition as the council.
 V.queuePage=CreateFrame("Frame",nil,root); V.queuePage:SetPoint("TOPLEFT",body,"TOPLEFT"); V.queuePage:SetPoint("BOTTOMRIGHT",body,"BOTTOMRIGHT"); V.queuePage:Hide()
 local qp=V.queuePage
 local bags=panel(qp,.065,.072,.088); bags:SetPoint("TOPLEFT"); bags:SetPoint("BOTTOMLEFT",0,48); bags:SetWidth(286)
 local queued=panel(qp,.088,.095,.115); queued:SetPoint("TOPLEFT",bags,"TOPRIGHT",4,0); queued:SetPoint("BOTTOMRIGHT",0,48)
 labelAt(bags,"YOUR BAGS",16,-13,250,20,12,gold)
 labelAt(bags,"Click a trade-window item to queue it",16,-36,254,32,12,muted):SetWordWrap(true)
 local bagScroll,bagContent=scroll(bags); bagScroll:SetPoint("TOPLEFT",12,-76); bagScroll:SetPoint("BOTTOMRIGHT",-27,12)
 local bagEmpty=label(bags,"No tradeable items found",14,text); bagEmpty:SetPoint("CENTER",0,10); bagEmpty:SetWidth(250); bagEmpty:SetJustifyH("CENTER")
 local bagHint=label(bags,"Only items with a confirmed loot-trade window are shown. Other items can be added manually.",12,muted); bagHint:SetPoint("TOP",bagEmpty,"BOTTOM",0,-10); bagHint:SetWidth(244); bagHint:SetJustifyH("CENTER"); bagHint:SetWordWrap(true)
 local queueHost=labelAt(queued,"",16,-12,650,22,13,text)
 local queueCouncil=labelAt(queued,"",16,-34,650,34,12,muted)
 local input=CreateFrame("EditBox",nil,queued,"InputBoxTemplate"); input:SetAutoFocus(false); input:SetHeight(30); input:SetPoint("TOPLEFT",20,-78); input:SetPoint("TOPRIGHT",-109,-78)
 local placeholder=label(input,"Shift-click an item here, paste a link, or drag an item",12,muted); placeholder:SetPoint("LEFT",6,0); placeholder:SetPoint("RIGHT",-6,0)
 local function hintInput() placeholder:SetShown(input:GetText()=="" and not input:HasFocus()) end
 local function addInput()
  if api.add(input:GetText(),"Manual") then input:SetText(""); input:ClearFocus() else print("GREED: Shift-click or paste an item link.") end
 end
 function V:HasLinkFocus() return (qp:IsShown() and input:HasFocus()) or (body:IsShown() and quickInput:IsShown() and quickInput:HasFocus()) end
 function V:ClearCapturedInput(link)
  if input:GetText()==link then input:SetText(""); input:ClearFocus() end
  if quickInput:GetText()==link then quickInput:SetText(""); quickInput:ClearFocus() end
 end
 input:SetScript("OnEnterPressed",addInput); input:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
 input:SetScript("OnReceiveDrag",function() local kind,id,link=GetCursorInfo(); if kind=="item" and api.add(link or select(2,api.info(id)),"Drag & drop") then ClearCursor(); input:SetText("") end end)
 input:HookScript("OnTextChanged",function(self,userInput)
  hintInput()
  if userInput and self:HasFocus() and IsShiftKeyDown() and self:GetText():find("|Hitem:",1,true) then api.capture(self:GetText()) end
 end); input:HookScript("OnEditFocusGained",hintInput); input:HookScript("OnEditFocusLost",hintInput); hintInput()
 local addButton=makeButton(queued,"Add",82,addInput); addButton:SetPoint("TOPRIGHT",-16,-78)
 local queueTitle=labelAt(queued,"QUEUED ITEMS",16,-123,250,20,12,gold)
 local queueScroll,queueContent=scroll(queued); queueScroll:SetPoint("TOPLEFT",12,-147); queueScroll:SetPoint("BOTTOMRIGHT",-27,12)
 local queueEmpty=label(queued,"Nothing queued. Shift-click, drag in an item, or choose one from your bags.",13,muted)
 queueEmpty:SetPoint("TOPLEFT",22,-164); queueEmpty:SetPoint("TOPRIGHT",-22,-164); queueEmpty:SetWordWrap(true)
 local addAll=makeButton(qp,"Add all items from bags",190,function()
  V:ScanBags()
  for _,entry in ipairs(V.bags) do api.add(entry.link,"Bags",entry.key) end
  V:RenderQueue(api.snapshot())
 end); addAll:SetPoint("BOTTOMLEFT",5,4)
 local clear=makeButton(qp,"Clear",78,function() api.clear() end); clear:SetPoint("LEFT",addAll,"RIGHT",6,0)
 local start=makeButton(qp,"Start session",136,function()
  if input:GetText()~="" then if api.add(input:GetText(),"Manual") then input:SetText(""); input:ClearFocus() else print("GREED: Invalid item link."); return end end
  api.start()
 end,true); start:SetPoint("BOTTOMRIGHT",-5,4)
 local scanButton=makeButton(qp,"Refresh bags",112,function() V:ScanBags(); V:RenderQueue(api.snapshot()) end); scanButton:SetPoint("LEFT",clear,"RIGHT",6,0)
 -- Trade-window checks: structured tooltip data where available, then the Classic tooltip.
 -- A missing/unknown binding is not treated as permission to trade.
 local scanner
 local function tradeable(bag,slot)
  if C_TooltipInfo and C_TooltipInfo.GetBagItem and Enum and Enum.TooltipDataLineType then
   local ok,d=pcall(C_TooltipInfo.GetBagItem,bag,slot)
   if ok and d and d.lines then
    for _,l in ipairs(d.lines) do
     if l.type==Enum.TooltipDataLineType.TradeTimeRemaining and type(l.secondsLeft)=="number" and l.secondsLeft>0 then return true end
    end
   end
  end
  if InCombatLockdown() then return false end
  if not scanner then scanner=CreateFrame("GameTooltip","GREEDQueueTradeScanner",UIParent,"GameTooltipTemplate") end
  if not scanner.SetBagItem then return false end
  scanner:SetOwner(UIParent,"ANCHOR_NONE"); scanner:ClearLines()
  local ok=pcall(scanner.SetBagItem,scanner,bag,slot); local found=false
  if ok then
   local template=_G.BIND_TRADE_TIME_REMAINING or _G.ITEM_SOULBOUND_TRADE
   local prefix=type(template)=="string" and template:match("^(.-)%%") or nil
   if prefix and #prefix<12 then prefix=nil end
   for i=1,scanner:NumLines() do
    local fs=_G["GREEDQueueTradeScannerTextLeft"..i]
    local t=fs and fs:GetText()
    if type(t)=="string" and ((prefix and t:find(prefix,1,true)) or t:lower():find("you may trade this item with players",1,true)) then found=true; break end
   end
  end
  scanner:Hide(); return found
 end
 function V:ScanBags()
  if not api.isMaster() or InCombatLockdown() then return end
  local getter=(C_Container and C_Container.GetContainerItemLink) or GetContainerItemLink
  local slots=(C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
  self.bags={}; if not getter or not slots then return end
  local state=api.snapshot(); local queuedKeys={}
  for _,e in ipairs(state.queue) do if e.bagKey then queuedKeys[e.bagKey]=true end end
  for key in pairs(state.usedBags) do
   local bag,slot,old=key:match("^(%d+):(%d+):(.+)$")
   if bag and getter(tonumber(bag),tonumber(slot))~=old then state.usedBags[key]=nil end
  end
  for bag=0,NUM_BAG_SLOTS or 4 do
   for slot=1,slots(bag) or 0 do
    local link=getter(bag,slot)
    if link and tradeable(bag,slot) then
     local key=bag..":"..slot..":"..link; if C_Item and C_Item.GetItemGUID and ItemLocation and ItemLocation.CreateFromBagAndSlot then
      local ok,guid=pcall(function() return C_Item.GetItemGUID(ItemLocation:CreateFromBagAndSlot(bag,slot)) end); if ok and guid then key=guid end
     end
     if not state.usedBags[key] and not queuedKeys[key] then self.bags[#self.bags+1]={link=link,key=key} end
    end
   end
  end
 end
 function V:RenderQueue(state)
  if not qp:IsShown() then return end
  local bw=math.max(200,bags:GetWidth()-39); local qw=math.max(500,queued:GetWidth()-39)
  queueHost:SetWidth(qw); queueHost:SetText("Loot master: "..(state.host or "You"))
  queueCouncil:SetWidth(qw); queueCouncil:SetText("Council: "..(state.council~="" and state.council or "No additional members selected"))
  queueTitle:SetText("QUEUED ITEMS  •  "..#state.queue)
  local taken={}
  for _,entry in ipairs(state.queue) do if entry.bagKey then taken[entry.bagKey]=true end end
  local n=0
  for _,entry in ipairs(self.bags) do
   if not taken[entry.key] and not state.usedBags[entry.key] then
    n=n+1; local row=self.bagRows[n]
    if not row then
     row=makeButton(bagContent,"",bw,function(self) if api.add(self.entry.link,"Bags",self.entry.key) then V:RenderQueue(api.snapshot()) end end)
     row.pic=icon(row,24); row.pic:SetPoint("LEFT",4,0); row.name=label(row,"",12,text); row.name:SetPoint("LEFT",32,0); row.name:SetWordWrap(false)
     hoverItem(row); self.bagRows[n]=row
    end
    at(row,bagContent,0,-(n-1)*34,bw,32); row.entry=entry; row.link=entry.link; row.name:SetText(entry.link); row.name:SetWidth(bw-36); itemIcon(row.pic,entry.link); row:Show()
   end
  end
  hideExtra(self.bagRows,n); fitScroll(bagScroll,bagContent,bw,n*34); bagEmpty:SetShown(n==0); bagHint:SetShown(n==0)
  for i,e in ipairs(state.queue) do
   local row=self.queueRows[i]
   if not row then
    row=panel(queueContent,.11,.12,.14); row.pic=icon(row,30); row.pic:SetPoint("LEFT",36,0); row.idx=labelAt(row,"",8,0,24,40,12,muted)
    row.nameButton=CreateFrame("Button",nil,row); row.nameButton:SetPoint("LEFT",73,0); row.nameButton:SetPoint("RIGHT",-142,0); row.nameButton:SetHeight(38)
    row.name=label(row.nameButton,"",13,text); row.name:SetPoint("TOPLEFT"); row.name:SetPoint("BOTTOMRIGHT",0,12); row.name:SetWordWrap(false)
    row.source=label(row.nameButton,"",11,muted); row.source:SetPoint("BOTTOMLEFT"); row.source:SetPoint("BOTTOMRIGHT"); row.source:SetHeight(15)
    hoverItem(row.nameButton)
    row.remove=makeButton(row,"X",34,function() api.remove(row.index) end); row.remove:SetPoint("RIGHT",-6,0)
    row.down=makeButton(row,"Down",48,function() api.move(row.index,1) end); row.down:SetPoint("RIGHT",row.remove,"LEFT",-4,0)
    row.up=makeButton(row,"Up",42,function() api.move(row.index,-1) end); row.up:SetPoint("RIGHT",row.down,"LEFT",-4,0)
    self.queueRows[i]=row
   end
   at(row,queueContent,0,-(i-1)*44,qw,42); row.index=i; row.idx:SetText(i); row.nameButton.link=e.link; row.name:SetText(e.link); row.source:SetText(e.source or "Manual"); itemIcon(row.pic,e.link); enabled(row.up,i>1); enabled(row.down,i<#state.queue); row:Show()
  end
  hideExtra(self.queueRows,#state.queue); fitScroll(queueScroll,queueContent,qw,#state.queue*44)
  queueEmpty:SetShown(#state.queue==0); enabled(addAll,n>0); enabled(clear,#state.queue>0); enabled(start,not state.active and (#state.queue>0 or input:GetText()~=""))
 end
 input:HookScript("OnTextChanged",function() if qp:IsShown() then V:RenderQueue(api.snapshot()) end end)
 qp:HookScript("OnShow",function() V:ScanBags(); V:RenderQueue(api.snapshot()) end)
 qp:HookScript("OnHide",function() input:ClearFocus(); api.hideTooltip() end)
 local elapsed=0
 qp:SetScript("OnUpdate",function(_,dt) elapsed=elapsed+dt; if elapsed>=4 then elapsed=0; V:ScanBags(); V:RenderQueue(api.snapshot()) end end)
 -- Owner-managed council policy, matching the two-column guild settings workflow.
 V.policyPage=CreateFrame("Frame",nil,root); V.policyPage:SetPoint("TOPLEFT",body,"TOPLEFT"); V.policyPage:SetPoint("BOTTOMRIGHT",body,"BOTTOMRIGHT"); V.policyPage:Hide()
 local pp=V.policyPage
 local pt=labelAt(pp,"LOOT COUNCIL PERMISSIONS",12,-5,540,22,15,gold)
 local desc=labelAt(pp,"",12,-30,950,32,12,muted)
 local people=panel(pp,.075,.085,.105); people:SetPoint("TOPLEFT",8,-72); people:SetPoint("BOTTOMLEFT",8,48)
 local ranks=panel(pp,.075,.085,.105); ranks:SetPoint("TOPLEFT",people,"TOPRIGHT",8,0); ranks:SetPoint("BOTTOMRIGHT",-8,48)
 local peopleTitle=labelAt(people,"COUNCIL MEMBERS",16,-10,340,24,13,gold)
 local peopleHint=labelAt(people,"Rank grants update automatically. X removes manual access.",16,-38,430,28,12,muted); peopleHint:SetWordWrap(true)
 local nameInput=CreateFrame("EditBox",nil,people,"InputBoxTemplate"); nameInput:SetAutoFocus(false); nameInput:SetPoint("TOPLEFT",20,-68); nameInput:SetPoint("TOPRIGHT",-92,-68); nameInput:SetHeight(30); nameInput:SetMaxLetters(100)
 local function addName() if api.changePolicy("name",nameInput:GetText(),true) then nameInput:SetText(""); nameInput:ClearFocus() end end
 local nameAdd=makeButton(people,"Add",66,addName,true); nameAdd:SetPoint("TOPRIGHT",-14,-68); nameInput:SetScript("OnEnterPressed",addName); nameInput:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
 local ns,nc=scroll(people); ns:SetPoint("TOPLEFT",14,-112); ns:SetPoint("BOTTOMRIGHT",-28,12)
 local noNames=label(people,"No council members match the current selections.",13,muted); noNames:SetPoint("TOPLEFT",16,-120)
 labelAt(ranks,"GUILD RANK",16,-10,350,24,13,gold)
 local ranksDesc=labelAt(ranks,"Selected ranks join the council when they are in the raid. Selections are saved per guild.",16,-38,430,40,12,muted); ranksDesc:SetWordWrap(true)
 local rs,rc=scroll(ranks); rs:SetPoint("TOPLEFT",14,-86); rs:SetPoint("BOTTOMRIGHT",-28,12)
 local noRanks=label(ranks,"Waiting for guild roster. Use Refresh roster.",13,muted); noRanks:SetPoint("TOPLEFT",16,-94)
 local back=makeButton(pp,"Back to Settings",142,api.backSettings); back:SetPoint("BOTTOMLEFT",5,4)
 local reload=makeButton(pp,"Refresh roster",128,function() api.requestRoster(); V:RenderPolicy() end); reload:SetPoint("LEFT",back,"RIGHT",8,0)
 local sync=makeButton(pp,"Sync council",130,function() api.syncPolicy(); V:RenderPolicy() end,true); sync:SetPoint("BOTTOMRIGHT",-5,4)
 local policyHint=label(pp,"Admin / loot-master rights stay unchanged. Changes apply to the next item.",12,muted); policyHint:SetPoint("LEFT",reload,"RIGHT",12,0); policyHint:SetPoint("RIGHT",sync,"LEFT",-8,0)
 function V:RenderPolicy()
  if not pp:IsShown() then return end
  local policy,available,guild,owner,members=api.policy(); policy=policy or {names={},ranks={}}; members=members or {}
  desc:SetText((guild or "No guild detected").."  •  "..(owner and "You manage council access" or "Read-only • the GREED owner manages access"))
  enabled(nameAdd,owner and guild); if owner and guild then nameInput:Enable() else nameInput:Disable() end; enabled(sync,owner and guild)
  local pw=math.max(350,people:GetWidth()-43); local rw=math.max(350,ranks:GetWidth()-43)
  local byName,names={},{}
  local function key(name) return (name:match("^[^-]+") or name):lower() end
  for _,member in pairs(members) do
   if policy.ranks[member.rank] then
    local k=key(member.name); local entry={name=member.name,rank=member.rank}; byName[k]=entry; names[#names+1]=entry
   end
  end
  for name in pairs(policy.names) do
   local k=key(name)
   local entry=byName[k]
   if not entry then entry={name=name}; byName[k]=entry; names[#names+1]=entry end
   entry.manual=name
  end
  table.sort(names,function(a,b) return a.name:lower()<b.name:lower() end)
  peopleTitle:SetText("COUNCIL MEMBERS  •  "..#names)
  local rosterCount=0; for _ in pairs(members) do rosterCount=rosterCount+1 end
  peopleHint:SetText(rosterCount==0 and "Waiting for guild roster. Manual entries are shown." or "Rank grants update automatically. X removes manual access.")
  for i,entry in ipairs(names) do
   local row=self.nameRows[i]
   if not row then
    row=panel(nc,.11,.12,.14); row.name=label(row,"",13,text); row.name:SetJustifyH("LEFT")
    row.source=label(row,"",12,gold); row.source:SetJustifyH("RIGHT")
    row.remove=makeButton(row,"X",32,function() if row.value then api.changePolicy("name",row.value,false) end end); row.remove:SetPoint("RIGHT",-5,0); self.nameRows[i]=row
   end
   row.value=entry.manual; row.name:SetText(entry.name)
   row.source:SetText(entry.rank and (entry.rank..(entry.manual and " + manual" or "")) or "Manual")
   row.source:SetTextColor(unpack(entry.rank and gold or muted))
   at(row,nc,0,-(i-1)*35,pw,33)
   local sourceW=math.min(180,math.floor(pw*.43)); local reserve=entry.manual and 43 or 10
   at(row.name,row,9,0,pw-sourceW-reserve-16,33); row.name:SetWordWrap(false)
   row.source:ClearAllPoints(); row.source:SetPoint("RIGHT",row,"RIGHT",-reserve,0); row.source:SetSize(sourceW,33); row.source:SetWordWrap(false)
   row.remove:SetShown(entry.manual~=nil); enabled(row.remove,owner and entry.manual~=nil); row:Show()
  end
  hideExtra(self.nameRows,#names); fitScroll(ns,nc,pw,#names*35); noNames:SetShown(#names==0)
  local seen={}; for _,r in ipairs(available) do seen[r]=true end
  local stale={}; for rank in pairs(policy.ranks) do if not seen[rank] then stale[#stale+1]=rank end end; table.sort(stale)
  for _,r in ipairs(stale) do available[#available+1]=r end
  for i,rank in ipairs(available) do
   local row=self.rankRows[i]
   if not row then
    row=panel(rc,.11,.12,.14); row.check=CreateFrame("CheckButton",nil,row,"UICheckButtonTemplate"); row.check:SetPoint("LEFT",5,0)
    row.check:SetScript("OnClick",function(self) api.changePolicy("rank",row.value,not not self:GetChecked()); V:RenderPolicy() end)
    row.name=label(row,"",14,gold); row.name:SetPoint("LEFT",38,0); row.name:SetPoint("RIGHT",-10,0); self.rankRows[i]=row
   end
   at(row,rc,0,-(i-1)*36,rw,34); row.value=rank; row.name:SetText(rank..(not seen[rank] and " (rank not found)" or "")); row.check:SetChecked(not not policy.ranks[rank]); enabled(row.check,owner and guild); row:Show()
  end
  hideExtra(self.rankRows,#available); fitScroll(rs,rc,rw,#available*36); noRanks:SetShown(#available==0)
 end
 function V:Permissions(allowed)
  if not allowed then qp:Hide(); pp:Hide(); input:ClearFocus(); nameInput:ClearFocus() end
  V.menu:Hide()
 end
 function V:Layout()
  local width=math.max(1080,body:GetWidth())
  people:SetWidth(math.floor((width-24)/2)); desc:SetWidth(width-24); peopleHint:SetWidth(math.max(330,math.floor((width-24)/2)-32)); ranksDesc:SetWidth(math.max(330,math.floor((width-24)/2)-32))
 end
 function V:Refresh(scan)
  local state=api.snapshot()
  itemCount:SetText((#state.queue+(state.active and 1 or 0)).." items"); itemCount:SetShown(root:GetHeight()>100 and api.isMaster())
  if self.lastSession~=state.id or self.lastActive~=state.active or self.lastTest~=state.test then self.menu:Hide(); self.lastSession=state.id; self.lastActive=state.active; self.lastTest=state.test; list:SetVerticalScroll(0) end
  if body:IsShown() then self:RenderCouncil(state) end
  if qp:IsShown() then if scan then self:ScanBags() end; self:RenderQueue(state) end
  if pp:IsShown() then self:RenderPolicy() end
 end
 body:HookScript("OnShow",function() V:Refresh() end)
 V:Layout()
 return V
end
