-- GREED response definitions. Stable IDs preserve wire compatibility and award history.
GREEDResponses={}
local R=GREEDResponses
local default={
 {id="++",label="BiS",color="6BD987",auto=false},
 {id="+",label="Upgrade",color="EBC778",auto=false},
 {id="OS",label="Offspec",color="F0A24B",auto=false},
}
local pass={id="-",label="Pass",color="91969E",auto=false}
local ids={"++","+","OS","R1","R2","R3","R4","R5","R6"}
local function validID(id) for _,v in ipairs(ids) do if id==v then return true end end end
function R.cleanLabel(label)
 if type(label)~="string" then return end
 label=label:match("^%s*(.-)%s*$")
 if #label<1 or #label>18 or label:find("[%c|~]") then return end
 return label
end
local function copy(v) return {id=v.id,label=v.label,color=v.color,auto=v.auto==true} end
function R.defaults()
 local t={}; for _,v in ipairs(default) do t[#t+1]=copy(v) end; return t
end
function R.validate(raw)
 if type(raw)~="table" or #raw<1 or #raw>6 then return end
 local seen,labels,out={},{},{}
 for _,v in ipairs(raw) do
  if type(v)~="table" or not validID(v.id) or seen[v.id] or type(v.color)~="string" or not v.color:match("^%x%x%x%x%x%x$") then return end
  local label=R.cleanLabel(v.label)
  if not label or labels[label:lower()] or label:lower()=="pass" then return end
  seen[v.id]=true; labels[label:lower()]=true; out[#out+1]={id=v.id,label=label,color=v.color:upper(),auto=v.auto==true}
 end
 return out
end
function R.saved()
 local rows=GREEDLootDB and R.validate(GREEDLootDB.responseButtons)
 if not rows then rows=R.defaults() end
 return rows
end
function R.save(rows)
 local clean=R.validate(rows); if not clean or not GREEDLootDB then return false end
 GREEDLootDB.responseButtons=clean; return true
end
function R.choices(rows)
 local out={}; for _,v in ipairs(rows or R.defaults()) do out[#out+1]=copy(v) end
 out[#out+1]=copy(pass); return out
end
function R.find(rows,id)
 if id=="-" then return pass end
 for _,v in ipairs(rows or R.defaults()) do if v.id==id then return v end end
end
function R.rgb(hex)
 hex=hex or "91969E"; return tonumber(hex:sub(1,2),16)/255,tonumber(hex:sub(3,4),16)/255,tonumber(hex:sub(5,6),16)/255
end
function R.pack(rows)
 local s={}; for _,v in ipairs(rows) do s[#s+1]=v.id.."~"..v.color.."~"..(v.auto and "1" or "0").."~"..v.label end; return table.concat(s,"\t")
end
function R.unpack(s)
 if type(s)~="string" or #s>210 then return end
 local out={}
 for row in s:gmatch("[^\t]+") do
  local id,color,auto,label=row:match("^([^~]+)~(%x%x%x%x%x%x)~([01])~([^~]+)$")
  if not id then return end
  out[#out+1]={id=id,color=color,label=label,auto=auto=="1"}
 end
 return R.validate(out)
end
function R.add(rows)
 if #rows>=6 then return end
 for _,id in ipairs({"R1","R2","R3","R4","R5","R6"}) do
  if not R.find(rows,id) then
   local n=1; local label
   repeat label="Response "..n; n=n+1; local used=false; for _,v in ipairs(rows) do if v.label:lower()==label:lower() then used=true end end until not used
   rows[#rows+1]={id=id,label=label,color="D3B16A",auto=false}; return true
  end
 end
end
-- Compact settings editor: explicit Save avoids partially edited or invalid labels.
function R.createSettings(parent,allowed)
 local p=CreateFrame("Frame",nil,parent,"BackdropTemplate")
 p:SetPoint("TOPLEFT",12,-151); p:SetPoint("BOTTOMRIGHT",-12,8)
 p:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
 p:SetBackdropColor(.075,.085,.105,1); p:SetBackdropBorderColor(.35,.29,.20,1)
 local function text(parent,value,x,y,w)
  local t=parent:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); t:SetPoint("TOPLEFT",x,y); t:SetWidth(w); t:SetJustifyH("LEFT"); t:SetText(value); t:SetTextColor(.88,.79,.60); return t
 end
 local function btn(parent,label,w,fn,primary)
  local b=CreateFrame("Button",nil,parent,"BackdropTemplate"); b:SetSize(w,28)
  b:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1})
  b:SetBackdropColor(primary and .68 or .13,primary and .48 or .14,primary and .20 or .17,1); b:SetBackdropBorderColor(.67,.52,.31,1)
  local t=b:CreateFontString(nil,"OVERLAY","GameFontHighlight"); t:SetPoint("CENTER"); t:SetTextColor(primary and .08 or .95,primary and .06 or .80,primary and .04 or .51); b:SetFontString(t); b:SetText(label); b:SetScript("OnClick",fn); return b
 end
 text(p,"RESPONSE BUTTONS",14,-12,400)
 text(p,"Configure the choices raiders see. Autoroll generates one 1–100 roll per player and item. Pass is always available.",14,-34,1000)
 local draft,rows={},{}
 local status=text(p,"",14,-61,760)
 local function collect()
  for i,v in ipairs(draft) do v.label=rows[i].input:GetText(); v.auto=not not rows[i].auto:GetChecked(); v.color=rows[i].color end
 end
 local render
 local function colour(row)
  if not allowed() then return end
  local picker=ColorPickerFrame
  if not picker then status:SetText("Colour picker unavailable on this client."); return end
  local old=row.color
  local function apply(r,g,b)
   row.color=string.format("%02X%02X%02X",math.floor(r*255+.5),math.floor(g*255+.5),math.floor(b*255+.5))
   row.swatch:SetBackdropColor(r,g,b,1)
  end
  local r,g,b=R.rgb(old)
  local function callback() if picker.GetColorRGB then apply(picker:GetColorRGB()) end end
  local function cancel() apply(R.rgb(old)) end
  if picker.SetupColorPickerAndShow then picker:SetupColorPickerAndShow({r=r,g=g,b=b,hasOpacity=false,swatchFunc=callback,cancelFunc=cancel})
  else picker.func=callback; picker.cancelFunc=cancel; picker.hasOpacity=false; picker.previousValues={r,g,b}; picker:SetColorRGB(r,g,b); picker:Hide(); picker:Show() end
  if picker.GetFrameStrata and picker.SetFrameStrata then
   local former=picker:GetFrameStrata()
   picker:SetFrameStrata("TOOLTIP")
   if picker.HookScript and not R.pickerHooked then
    R.pickerHooked=true
    picker:HookScript("OnHide",function(self) if R.pickerStrata then self:SetFrameStrata(R.pickerStrata); R.pickerStrata=nil end end)
   end
   R.pickerStrata=R.pickerStrata or former
  end
  if picker.Raise then picker:Raise() end
 end
 local add=btn(p,"Add response",135,function()
  if not allowed() then return end; collect(); if R.add(draft) then render(); status:SetText("Unsaved changes") else status:SetText("Maximum of six response buttons.") end
 end)
 add:SetPoint("BOTTOMLEFT",14,12)
 local reset=btn(p,"Restore defaults",135,function() if allowed() then draft=R.defaults(); render(); status:SetText("Defaults restored — click Save responses.") end end); reset:SetPoint("LEFT",add,"RIGHT",8,0)
 local save=btn(p,"Save responses",150,function()
  if not allowed() then return end; collect()
  if R.save(draft) then draft=R.saved(); render(); status:SetText("Saved. These choices will be used for the next item.")
  else status:SetText("Use distinct names, 1–18 bytes; Pass is reserved. Keep at least one response.") end
 end,true); save:SetPoint("BOTTOMRIGHT",-14,12)
 render=function()
  for i=1,6 do
   local row=rows[i]
   if not row then
    row=CreateFrame("Frame",nil,p,"BackdropTemplate"); rows[i]=row
    row:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Buttons\\WHITE8X8",edgeSize=1}); row:SetBackdropColor(.11,.12,.14,1); row:SetBackdropBorderColor(.28,.24,.18,1)
    row.input=CreateFrame("EditBox",nil,row,"InputBoxTemplate"); row.input:SetSize(166,26); row.input:SetPoint("LEFT",12,0); row.input:SetAutoFocus(false); row.input:SetMaxLetters(18)
    row.auto=CreateFrame("CheckButton",nil,row,"UICheckButtonTemplate"); row.auto:SetPoint("LEFT",252,0); row.auto:SetSize(26,26)
    local autoLabel=row:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall"); autoLabel:SetPoint("RIGHT",row.auto,"LEFT",-2,0); autoLabel:SetText("Autoroll")
    row.swatch=btn(row,"",30,function() colour(row) end); row.swatch:SetPoint("LEFT",287,0)
    row.remove=btn(row,"Delete",75,function()
     if not allowed() then return end; collect()
     if #draft<=1 then status:SetText("Keep at least one response."); return end
     table.remove(draft,i); render(); status:SetText("Unsaved changes")
    end); row.remove:SetPoint("RIGHT",-10,0)
   end
   row:ClearAllPoints(); row:SetPoint("TOPLEFT",p,"TOPLEFT",14+((i-1)%2)*510,-85-math.floor((i-1)/2)*50); row:SetSize(496,44)
   local v=draft[i]; row:SetShown(v~=nil)
   if v then row.input:SetText(v.label); row.auto:SetChecked(v.auto); row.color=v.color; local r,g,b=R.rgb(v.color); row.swatch:SetBackdropColor(r,g,b,1); row.swatch:SetBackdropBorderColor(.80,.68,.45,1) end
  end
 end
 function p:Open() draft=R.saved(); render(); status:SetText("Changes apply to the next item started by you."); self:Show() end
 p:Hide(); return p
end
