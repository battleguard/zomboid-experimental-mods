if not getActivatedMods():contains("NeatUI_Framework") then return end
require "ZomboidExperimentalMods/mods/NeatUI_Framework/crafting-wishlist"
require "ZomboidExperimentalMods/mods/NeatUI_Framework/theme"
require "ISUI/ISCollapsableWindowJoypad"
require "ISUI/ISTextEntryBox"
require "ISUI/ISComboBox"
require "NeatUI_Framework/ScrollView/niscrollbar"
require "NeatUI_Framework/ScrollView/NIScrollView"
require "NeatUI_Framework/NeatTool/neattool_truncatetext"

local Wish, Theme = ZEMWishlist, ZEMWishlistTheme
local Base = ISCollapsableWindowJoypad
local Window = Base:derive("ZEMCraftingWishlist")
local font = UIFont.Small
local line = getTextManager():getFontHeight(font)
local row = math.max(36, line+16)
local pad = 12
local options = PZAPI.ModOptions:getOptions("ZomboidExperimentalMods")
local titles = {missing="Don't have", want="Want", have="Have"}

function Window:titleBarHeight() return Theme.windowTitleBarHeight(self, Base) end
function Window:getWindowTitle() return self.title end

function Window:createChildren()
    Base.createChildren(self)
    Theme.createWindowHeader(self)
    local top = self:titleBarHeight()+pad
    local width = self.width-2*pad
    local action = math.max(116, getTextManager():MeasureStringX(font,"Wanted only")+32)
    self.hideWidth = math.max(66, getTextManager():MeasureStringX(font,"Unhide")+16)
    self.hideX = width-self.hideWidth-18
    self.statusWidth = math.max(94, getTextManager():MeasureStringX(font,titles.missing)+18)
    self.statusX = self.hideX-self.statusWidth-6
    self.tradeX = math.floor(self.statusX*0.55)
    self.search = ISTextEntryBox:new("",pad,top,width-action*2-16,row-4)
    self.search:initialise()
    self:addChild(self.search)
    self.search:setClearButton(true)
    self.search:setPlaceholderText("Search tools or trades")
    Theme.styleInput(self.search)
    self.filter = Theme.createButton(pad+width-action*2-8,top,action,row-4,"All tools",self,
        function(panel,button)
            panel.wantedOnly = not panel.wantedOnly
            button:setTitle(panel.wantedOnly and "Wanted only" or "All tools")
            button:setActive(panel.wantedOnly)
            panel:populate()
        end)
    self.filter:initialise()
    self:addChild(self.filter)
    self.visibility = Theme.createButton(pad+width-action,top,action,row-4,"Show hidden",self,
        function(panel,button)
            panel.showHidden = not panel.showHidden
            button:setActive(panel.showHidden)
            panel:populate()
        end)
    self.visibility:initialise()
    self.visibility:setTooltip("Include hidden tools so you can unhide them.")
    self:addChild(self.visibility)
    local tradeY = top+row+4
    self.tradeBox = ISComboBox:new(pad,tradeY,width-action-8,row-4,self,function(panel,box)
        panel.trade = box.selected > 1 and box:getOptionText(box.selected) or nil
        panel:populate()
    end)
    self.tradeBox:initialise()
    self.tradeBox:instantiate()
    Theme.styleInput(self.tradeBox)
    self.tradeBox:addOption("All trades")
    local seen, trades = {}, {}
    for _,group in ipairs(ZEMToolGroups) do
        if not seen[group.trade] then
            seen[group.trade] = true
            table.insert(trades,group.trade)
        end
    end
    table.sort(trades)
    for _,trade in ipairs(trades) do self.tradeBox:addOption(trade) end
    self:addChild(self.tradeBox)
    self.tradeButton = Theme.createButton(pad+width-action,tradeY,action,row-4,"Hide trade",self,
        function(panel)
            Wish.toggleTrade(panel.player,panel.trade)
            panel:populate()
        end)
    self.tradeButton:initialise()
    self.tradeButton:setTooltip("Applies to the entire selected trade, including tools outside the search.")
    self:addChild(self.tradeButton)
    self.headY = tradeY+row+6
    local listY = self.headY+row-6
    self.rows = NIScrollView:new(pad,listY,width,self.height-listY-row-4)
    self.rows:initialise()
    self:addChild(self.rows)
    self.search.target = self
    self.search.onTextChangeFunction = function(panel) panel:populate() end
end

function Window:prerender()
    Base.prerender(self)
    Theme.drawWindowBody(self)
    local visible = Theme.isWindowBodyVisible(self)
    if visible ~= self.bodyVisible then
        self.bodyVisible = visible
        self.tradeBox:setVisible(visible)
        self.tradeButton:setVisible(visible and self.canToggleTrade)
        self.search:setVisible(visible)
        self.filter:setVisible(visible)
        self.visibility:setVisible(visible)
        self.rows:setVisible(visible)
    end
    if not visible then return end
    local y, w = self.headY, self.rows.width
    Theme.drawContentPanel(self,pad,y,w,self.rows.height+row-6)
    Theme.drawInnerTitle(self,pad,y,w,row-6)
    local textY = y+math.floor((row-6-line)/2)
    self:drawText("Tool",pad+10,textY,1,1,1,1,font)
    self:drawText("Trade",pad+self.tradeX,textY,1,1,1,1,font)
    self:drawTextCentre("Status",pad+self.statusX+self.statusWidth/2,textY,1,1,1,1,font)
    self:drawTextCentre("List",pad+self.hideX+self.hideWidth/2,textY,1,1,1,1,font)
    if self.shown == 0 then
        self:drawTextCentre("No matching tools",self.width/2,self.rows.y+row,0.78,0.78,0.78,1,font)
    end
    local bottom = self.height-math.floor((row+line)/2)-2
    self:drawText(self.summary or "",pad+4,bottom,1,0.68,0.30,1,font)
    self:drawTextRight((self.shown or 0).." of "..#ZEMToolGroups.." tools",
        self.width-pad-4,bottom,0.83,0.83,0.83,1,font)
end

function Window:render() Theme.renderWindow(self,Base) end

function Window:updateSummary()
    local want, have, hidden = 0, 0, 0
    for _, group in ipairs(ZEMToolGroups) do
        local mark = Wish.status(self.player,group.name)
        if Wish.isHidden(self.player,group.name) then hidden = hidden+1
        elseif mark == "want" then want = want+1
        elseif mark == "have" then have = have+1 end
    end
    self.summary = want.." wanted     "..have.." owned     "..hidden.." hidden"
end

local function paint(button,mark)
    button:setTitle(titles[mark])
    if mark=="have" then button:setActiveColor(0.18,0.50,0.34)
    else button:setActiveColor(0.90,0.46,0.09) end
    button:setActive(mark~="missing")
end

local function cycle(panel,button)
    Wish.cycle(panel.player,button.tool)
    if panel.wantedOnly then panel:populate() else
        paint(button,Wish.status(panel.player,button.tool))
        panel:updateSummary()
    end
end

local function drawRow(self)
    local shade = self:isMouseOver() and 0.13 or (self.alt and 0.055 or 0)
    self:drawRect(0,0,self.width,row-1,shade,1,1,1)
    self:drawRectBorder(0,0,self.width,row,0.16,0.55,0.55,0.55)
    if self.icon then
        self:drawTextureScaledAspect(self.icon,6,4,row-8,row-8,1,1,1,1)
    end
    local y = math.floor((row-line)/2)
    self:drawText(self.nameText,row+6,y,0.96,0.96,0.96,1,font)
    self:drawText(self.tradeText,self.tradeX,y,0.77,0.79,0.79,1,font)
end

local function toggleHidden(panel,button)
    Wish.toggleHidden(panel.player,button.groupName)
    panel:populate(true)
end

function Window:populate(keepPosition)
    local scroll = self.rows
    local offset = keepPosition and scroll:getYScroll() or 0
    while #scroll.scrollChildren>0 do
        scroll:removeScrollChild(scroll.scrollChildren[#scroll.scrollChildren])
    end
    scroll:resetScroll()
    local query = string.lower(self.search:getInternalText() or "")
    local home = Wish.useHome()
    if home then ZEMToolHome.refresh(Wish.groups,getTimestampMs()) end
    local restore = self.trade and Wish.tradeHidden(self.player,self.trade)
    self.canToggleTrade = restore or false
    self.tradeButton:setTitle(restore and "Unhide trade" or "Hide trade")
    self.shown = 0
    for _,group in ipairs(ZEMToolGroups) do
        local mark = Wish.status(self.player,group.name)
        local hidden = Wish.isHidden(self.player,group.name)
        local terms = (group.action or "").." "..group.name.." "..group.trade.." "..table.concat(group.ids," ")
        if group.trade == self.trade and not hidden then self.canToggleTrade = true end
        if (not self.trade or group.trade == self.trade)
            and (self.showHidden or not hidden) and (not self.wantedOnly or mark=="want")
            and string.find(string.lower(terms),query,1,true) then
            local y = self.shown*row
            local label = ISUIElement:new(0,y,scroll.width-16,row)
            label:initialise()
            label.alt = self.shown%2==1
            local script = getScriptManager():FindItem(group.ids[1])
            label.icon = script and script:getNormalTexture()
            local stocked = home and ZEMToolHome.has(group.name)
            local name = group.name .. (stocked and " (at home)" or "")
            label.nameText = NeatTool.truncateText(name,self.tradeX-row-14,font)
            label.tradeX = self.tradeX
            label.tradeText = NeatTool.truncateText(group.trade,self.statusX-self.tradeX-8,font)
            label.render = drawRow
            scroll:addScrollChild(label)
            local button = Theme.createButton(self.statusX,y+3,self.statusWidth,row-6,"",self,cycle)
            button:initialise()
            button.tool = group.name
            paint(button,mark)
            button:setTooltip((group.action or name).." / "..table.concat(group.ids," / "))
            scroll:addScrollChild(button)
            local hide = Theme.createButton(self.hideX,y+3,self.hideWidth,row-6,
                hidden and "Unhide" or "Hide",self,toggleHidden)
            hide:initialise()
            hide.groupName = group.name
            hide:setActive(hidden)
            hide:setTooltip(hidden and "Restore this tool and its saved status." or
                "Hide this tool and stop highlighting it in loot.")
            scroll:addScrollChild(hide)
            self.shown = self.shown+1
        end
    end
    self.tradeButton:setVisible(self.canToggleTrade and Theme.isWindowBodyVisible(self))
    scroll:setScrollHeight(self.shown*row)
    scroll:setYScroll(offset)
    scroll:updateScroll()
    self:updateSummary()
end

local window
function Wish.show(player)
    if not player or not Wish.enabled() then return end
    if not window then
        local w = math.min(getCore():getScreenWidth(), math.max(582, line*35))
        local h = math.min(getCore():getScreenHeight()-40, 630)
        window = Window:new(math.floor((getCore():getScreenWidth()-w)/2), 30, w, h)
        Theme.initWindow(window)
        window:setResizable(false)
        window:setTitle("Crafting Wishlist")
        window:initialise()
        window:addToUIManager()
    end
    window.player = player
    window:setVisible(true)
    window:populate()
    window:bringToTop()
    return window
end

local function open() Wish.show(getSpecificPlayer(0)) end

Events.OnFillInventoryObjectContextMenu.Add(function(playerNum, context)
    if playerNum == 0 and Wish.enabled() then context:addOption("Crafting Wishlist", nil, open) end
end)
Events.OnKeyPressed.Add(function(key)
    if key ~= 0 and key == options:getOption("toggle"):getValue() then
        if window and window:getIsVisible() then window:close() else open() end
    end
end)
Events.OnMainMenuEnter.Add(function() window = nil end)
options.apply = function()
    if window and window:getIsVisible() then
        if Wish.enabled() then window:populate() else window:close() end
    end
end
