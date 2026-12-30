-- Ebon Grid: layout only. Ebonhold owns the buttons, item data and all actions.
local driver=CreateFrame("Frame")
local native, compact, failed, db
local first, pending, previousFocus, cells = {}, nil, nil, 0
-- ExtBank uses one frame for both stores. The native gold controls are
-- shown only on the unlocked Warband tab, even with zero gold.
local columns, sizeKey, bankName
local function selectBank()
    local warband=ExtBankWarbandDepositButton and ExtBankWarbandDepositButton:IsShown()
    local key=warband and "warbandColumns" or "columns"
    if key~=sizeKey then pending,previousFocus=nil,nil end
    sizeKey=key
    bankName=warband and "Warband Bank" or "Extended Bank"
    columns=db[key]
end
local function saveSize(n)
    db[sizeKey]=n
    columns=n
end
local function say(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|cff77dfccEbon Grid|r "..msg)
end
local function cell(i) return _G["ExtBankCell"..i] end
local function scroll(y)
    local view=ExtBankScrollFrame
    local maxY=math.max(0,view:GetScrollChild():GetHeight()-view:GetHeight())
    ExtBankScrollFrameScrollBar:SetValue(math.max(0,math.min(y,maxY)))
end

-- Search and bag jumps run after the game's redraw. Apply the compact row last.
local function jump(y)
    pending=y
    driver:Show()
end
driver:SetScript("OnUpdate",function(self)
    self:Hide()
    if pending and compact and ExtBankFrame:IsShown() then scroll(pending) end
    pending=nil
end)
driver:Hide()
-- Use the same native button glow as Bagster. Never touch item or search state.
local hovered, marked = nil,{}
local function unmark()
    for i=#marked,1,-1 do
        marked[i]:UnlockHighlight()
        marked[i]=nil
    end
end
local function leaveBag(btn)
    if btn and btn~=hovered then return end
    unmark()
    hovered=nil
end
local function markBag(btn)
    local bag=btn.bagIndex
    if not compact or db.hideBags or not btn:IsShown() or not first[bag] then return end
    hovered=btn
    for i=1,cells do
        local b=cell(i)
        if b.bag==bag then
            b:LockHighlight()
            marked[#marked+1]=b
        end
    end
end
local function enterBag(btn)
    leaveBag()
    markBag(btn)
end

local function bagClick(btn,key)
    if compact and key=="LeftButton" and first[btn.bagIndex] then
        jump(first[btn.bagIndex])
    end
end
local function watchBags()
    for i=1,16 do
        local b=_G["ExtBankBagSlot"..i]
        if b and not b.ebonGridHook then
            b:HookScript("OnClick",bagClick)
            b:HookScript("OnEnter",enterBag)
            b:HookScript("OnLeave",leaveBag)
            b:HookScript("OnHide",leaveBag)
            b.ebonGridHook=true
        end
    end
end
local function reset()
    leaveBag()
    for i=1,cells do cell(i):SetScale(1) end
    compact,pending,previousFocus,cells=false,nil,nil,0
    first={}
end
local toggle
local function toggleBags()
    leaveBag()
    db.hideBags=not db.hideBags
    if ExtBankFrame and ExtBankFrame:IsShown() then ExtBank_Redraw() end
end
local function makeToggle()
    local b=CreateFrame("Button","EbonGridBagToggle",ExtBankFrame)
    b:SetSize(28,28)
    b:SetPoint("TOPRIGHT",ExtBankFrame,"TOPRIGHT",-8,-40)
    local sheet="Interface\\AddOns\\ProjectEbonhold\\DragonUI\\Textures\\Bags\\bagslots2x"
    local function layer(level,x,y)
        local tex=b:CreateTexture(nil,level)
        tex:SetTexture(sheet)
        tex:SetSize(34,34)
        tex:SetPoint("CENTER",b,"CENTER",0,0)
        tex:SetTexCoord(x/512,(x+61)/512,y/128,(y+61)/128)
        return tex
    end
    layer("BACKGROUND",295,64)
    local icon=b:CreateTexture(nil,"ARTWORK")
    icon:SetTexture("Interface\\Buttons\\Button-Backpack-Up")
    icon:SetSize(21,21)
    icon:SetPoint("CENTER",b,"CENTER",-1,1)
    icon:SetTexCoord(.08,.92,.08,.92)
    layer("OVERLAY",295,1)
    b:SetHighlightTexture(sheet)
    local glow=b:GetHighlightTexture()
    glow:SetTexCoord(358/512,419/512,1/128,62/128)
    glow:SetBlendMode("ADD")
    glow:SetAlpha(.45)
    local function tip(self)
        GameTooltip:SetOwner(self,"ANCHOR_LEFT")
        GameTooltip:SetText(db.hideBags and "Show equipped bags" or "Hide equipped bags")
        GameTooltip:AddLine("Extended Bank and Warband Bank",.8,.8,.8)
        GameTooltip:Show()
    end
    b:SetScript("OnEnter",tip)
    b:SetScript("OnLeave",function() GameTooltip:Hide() end)
    b:SetScript("OnClick",function(self) toggleBags() tip(self) end)
    return b
end

-- ExtBank restores the strip and original viewport on every redraw.
-- Use the native Purchase row as the lower limit, including on paged banks.
local function layoutBags(view,pitch)
    local purchase=ExtBankPurchaseButton
    local bag=ExtBankBagSlot1
    if not purchase or not bag or not bag:IsShown() then return end
    toggle=toggle or makeToggle()
    toggle:Show()
    if db.hideBags then toggle:UnlockHighlight() else toggle:LockHighlight() end
    local _,_,_,_,top=view:GetPoint(1)
    local _,_,_,_,bottom=purchase:GetPoint(1)
    local room=top-bottom-6
    if room<=view:GetHeight() then return end
    local slots,arrows={},{}
    for i=1,16 do
        local slot=_G["ExtBankBagSlot"..i]
        if slot and slot:IsShown() then slots[#slots+1]=slot end
    end
    -- Ebonhold positions the two unnamed page arrows in the last column.
    for _,btn in ipairs({ExtBankFrame:GetChildren()}) do
        if btn:IsShown() and btn:IsObjectType("Button") and not btn:GetName()
            and btn:GetWidth()==24 and btn:GetHeight()==24 then
            local anchor,parent,_,x,y=btn:GetPoint(1)
            if anchor=="TOPLEFT" and parent==ExtBankFrame and math.abs(x-375)<1
                and y<top-view:GetHeight() and y>bottom then
                arrows[#arrows+1]={button=btn,y=y}
            end
        end
    end
    if db.hideBags then
        for _,slot in ipairs(slots) do slot:Hide() end
        for _,arrow in ipairs(arrows) do arrow.button:Hide() end
        view:SetHeight(room)
        return
    end

    -- Equipped bags and item cells use the same 37-unit button and 41-unit pitch.
    -- Reserve the arrow gutter on every page, even a partly filled last page.
    table.sort(arrows,function(a,b) return a.y>b.y end)
    local space=view:GetWidth()-#arrows*26
    local perRow=math.max(1,math.min(columns,math.floor(space/pitch+.0001)))
    local capacity=#arrows>0 and math.max(14,#slots) or #slots
    local strip=math.max(math.ceil(capacity/perRow)*pitch,#arrows>0 and 24 or 0)
    local scale=pitch/41
    view:SetHeight(math.max(view:GetHeight(),room-strip))
    for i,slot in ipairs(slots) do
        local row=math.floor((i-1)/perRow)
        slot:SetScale(scale)
        slot:ClearAllPoints()
        slot:SetPoint("TOPLEFT",view,"BOTTOMLEFT",2+((i-1)%perRow)*41,-2-row*41-3/scale)
    end
    for i,arrow in ipairs(arrows) do
        arrow.button:ClearAllPoints()
        arrow.button:SetPoint("CENTER",view,"BOTTOMLEFT",space+(i-.5)*26,-strip/2-3)
    end
end

-- One whole column per step keeps rows aligned with the viewport edges.
local sizeBar, pitchNow
local function resize(delta)
    if not compact or not pitchNow then return end
    local cols=delta==0 and 15 or math.max(10,math.min(18,columns-delta))
    if cols==columns then return end
    local view=ExtBankScrollFrame
    local y=view:GetVerticalScroll() or 0
    local top=math.floor(y/pitchNow+.001)*columns
    local atEnd=y>0 and y+view:GetHeight()>=view:GetScrollChild():GetHeight()-1
    saveSize(cols)
    pending=nil
    ExtBank_Redraw()
    if compact then
        scroll(atEnd and view:GetScrollChild():GetHeight() or math.floor(top/cols)*pitchNow)
    end
end

local function makeSizeBar()
    local bar=CreateFrame("Frame",nil,ExtBankFrame)
    bar:SetSize(158,22)
    bar:SetPoint("RIGHT",ExtBankPurchaseButton,"LEFT",-17,0)
    local label=bar:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    label:SetPoint("LEFT",bar,"LEFT",0,0)
    label:SetText("Slot size")
    local function control(x,w,text,delta,tip)
        local b=CreateFrame("Button",nil,bar,"UIPanelButtonTemplate")
        b:SetSize(w,22)
        b:SetPoint("LEFT",bar,"LEFT",x,0)
        b:SetText(text)
        b:SetScript("OnEnter",function(self)
            GameTooltip:SetOwner(self,"ANCHOR_TOP")
            GameTooltip:SetText(tip)
            GameTooltip:AddLine(bankName.."  -  "..columns.." columns",.8,.8,.8)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
        b:SetScript("OnClick",function() GameTooltip:Hide() resize(delta) end)
        return b
    end
    bar.minus=control(51,24,"-",-1,"Smaller slots")
    bar.value=control(77,55,"100%",0,"Reset to 100% (15 columns)")
    bar.plus=control(134,24,"+",1,"Larger slots")
    return bar
end

local function updateSizeBar(pitch)
    pitchNow=pitch
    if not ExtBankPurchaseButton then return end
    sizeBar=sizeBar or makeSizeBar()
    sizeBar.value:SetText(math.floor(1500/columns+.5).."%")
    if columns==18 then sizeBar.minus:Disable() else sizeBar.minus:Enable() end
    if columns==10 then sizeBar.plus:Disable() else sizeBar.plus:Enable() end
    sizeBar:Show()
end

local function render(view,child,full)
    -- Ask the native pool for every occupied AND empty slot, once per
    -- content redraw. Restore the viewport methods even if the renderer fails.
    local getH,getY=view.GetHeight,view.GetVerticalScroll
    view.GetHeight=function() return full end
    view.GetVerticalScroll=function() return 0 end
    local ok,err=pcall(native)
    view.GetHeight,view.GetVerticalScroll=getH,getY
    if not ok then error(err) end

    local buttons=0
    while cell(buttons+1) and cell(buttons+1):IsShown() do
        local b=cell(buttons+1)
        assert(b:GetParent()==child and b.bag and b.slot,"Unexpected bank button")
        buttons=buttons+1
    end
    if buttons==0 then return end
    local width=view:GetWidth()
    local pitch=width/columns
    layoutBags(view,pitch)
    local rows=math.ceil(buttons/columns)
    -- Avoid a scrollbar for just a few pixels of the final row.
    local fit=view:GetHeight()/rows
    if db.hideBags and fit<pitch and fit>=pitch*.97 then pitch=fit end
    local scale=pitch/41
    local inset=(width-columns*pitch)/(2*scale)
    local step=math.floor(view:GetHeight()/pitch)
    local height=math.ceil(buttons/columns)*pitch
    local oldCells=cells
    cells=math.max(buttons,oldCells)
    first={}
    for i=1,buttons do
        local b=cell(i)
        local row=math.floor((i-1)/columns)
        first[b.bag]=first[b.bag] or row*pitch
        b:SetScale(scale)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT",child,"TOPLEFT",inset+2+((i-1)%columns)*41,-2-row*41)
    end
    for i=buttons+1,oldCells do cell(i):SetScale(1) end
    cells=buttons
    for _,r in ipairs({child:GetRegions()}) do
        if r:IsObjectType("FontString") then r:Hide() end
    end
    compact=true
    local off=getY(view) or 0
    child:SetHeight(math.max(height,getH(view)))
    view:UpdateScrollChildRect()
    scroll(off)
    updateSizeBar(pitch)
    watchBags()
    if hovered then enterBag(hovered) end

    -- Native search places its pulsing overlay directly on the matched cell.
    local focus
    for _,marker in ipairs({child:GetChildren()}) do
        if marker.tex and marker:IsShown() then
            local _,b=marker:GetPoint(1)
            if b and b.bag and b.slot then
                focus=b.bag*256+b.slot
                if focus~=previousFocus then
                    local _,_,_,_,y=b:GetPoint(1)
                    jump(-y*scale-pitch*math.floor(step/3))
                end
                break
            end
        end
    end
    previousFocus=focus
end

local function redraw()
    -- Ebonhold has just restored the native anchors. Restore scale too,
    -- including when the addon is disabled or falls back to native layout.
    for i=1,16 do
        local slot=_G["ExtBankBagSlot"..i]
        if slot and slot:GetScale()~=1 then slot:SetScale(1) end
    end
    if sizeBar then sizeBar:Hide() end
    if toggle then toggle:Hide() end
    local view=ExtBankScrollFrame
    if not view or not ExtBankFrame or not ExtBankFrame:IsShown() then return end
    selectBank()
    local child=view:GetScrollChild()
    if not child then return end
    local full=child:GetHeight()
    -- Ebonhold can hold hundreds of bags. Leave very large stores virtualized.
    if not db.enabled or failed or full<=1 or full>3600 then
        if compact then reset() native() end
        return
    end
    local ok,err=pcall(render,view,child,full)
    if not ok then
        failed=true
        reset()
        say("Restored original layout. "..tostring(err))
        ExtBank_Redraw()
    elseif cells>0 and not cell(1):IsShown() then
        reset()
        native()
    end
end
driver:RegisterEvent("PLAYER_LOGIN")
driver:SetScript("OnEvent",function()
    EbonGridDB=EbonGridDB or {}
    db=EbonGridDB
    if db.enabled==nil then db.enabled=true end
    -- Keep the original value for Extended and seed Warband only once.
    db.columns=math.floor(math.max(10,math.min(18,tonumber(db.columns) or 15)))
    db.warbandColumns=math.floor(math.max(10,math.min(18,tonumber(db.warbandColumns) or db.columns)))
    selectBank()
    if type(ExtBank_LayoutVisible)~="function" or type(ExtBank_Redraw)~="function" then
        say("Ebonhold bank layout unavailable. No changes made.")
        return
    end
    native=ExtBank_LayoutVisible
    -- While compact, the scroll child already contains all cells. Prevent
    -- the stock scroll callback from recycling them under the mouse.
    ExtBank_LayoutVisible=function()
        if not compact then return native() end
    end
    hooksecurefunc("ExtBank_Redraw",redraw)
end)
SLASH_EBONGRID1="/ebgrid"
SlashCmdList.EBONGRID=function(msg)
    if not db or not native then say("Bank layout unavailable.") return end
    local arg=msg:lower():match("^%s*(.-)%s*$")
    local n=tonumber(arg)
    if arg=="bags" then
        if not db.enabled then say("Enable Ebon Grid with /ebgrid on first.") return end
        toggleBags()
        say(db.hideBags and "Equipped bags hidden." or "Equipped bags shown.")
        return
    elseif arg=="off" then db.enabled=false
    elseif arg=="on" then db.enabled=true
    elseif n and n>=10 and n<=18 and n==math.floor(n) then
        if not ExtBankFrame or not ExtBankFrame:IsShown() then
            say("Open Extended Bank or Warband Bank to change its slot size.")
            return
        end
        selectBank()
        db.enabled=true
        saveSize(n)
    else
        say((db.enabled and "On" or "Off").." / Extended: "..db.columns.." columns / Warband: "..db.warbandColumns.." columns / "..(compact and "merged" or "native")..". Use /ebgrid bags, on, off or 10-18.")
        return
    end
    failed=false
    reset()
    if ExtBankFrame and ExtBankFrame:IsShown() then ExtBank_Redraw() end
    say(db.enabled and (n and (bankName.." set to "..columns.." columns.") or "Enabled.") or "Original bank layout restored.")
end
