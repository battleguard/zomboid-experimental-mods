if not getActivatedMods():contains("NeatUI_Framework") then return end
require "ZomboidExperimentalMods/mods/NeatUI_Framework/crafting-wishlist"
require "ISUI/ISCollapsableWindow"
require "ISUI/ISButton"
require "ISUI/ISLabel"
require "ISUI/ISTextEntryBox"
require "ISUI/ISImage"
require "NeatUI_Framework/ScrollView/niscrollbar"
require "NeatUI_Framework/ScrollView/NIScrollView"

local Wish = ZEMWishlist
local Window = ISCollapsableWindow:derive("ZEMCraftingWishlist")
local font = UIFont.Small
local line = getTextManager():getFontHeight(font)
local row = math.max(32, line + 14)
local options = PZAPI.ModOptions:getOptions("ZomboidExperimentalMods")
local titles = { missing = "Don't have", want = "Want", have = "Have" }
local colors = {
    missing = {r=0.16,g=0.18,b=0.19,a=1},
    want = {r=0.47,g=0.29,b=0.04,a=1},
    have = {r=0.12,g=0.32,b=0.21,a=1},
}

function Window:createChildren()
    ISCollapsableWindow.createChildren(self)
    local top = self:titleBarHeight() + 10
    local width = self.width - 24
    self.search = ISTextEntryBox:new("", 12, top, width-130, row)
    self.search:initialise()
    self:addChild(self.search)
    self.search:setClearButton(true)
    self.search:setPlaceholderText("Search tools or trades")
    self.search.target = self
    self.search.onTextChangeFunction = function(panel) panel:populate() end
    local filter = ISButton:new(self.width-134, top, 122, row, "All tools", self,
        function(panel, button)
            panel.wantedOnly = not panel.wantedOnly
            button:setTitle(panel.wantedOnly and "Wanted only" or "All tools")
            panel:populate()
        end)
    filter:initialise()
    self:addChild(filter)
    top = top + row + 8
    self.rows = NIScrollView:new(12, top, width, self.height-top-line-22)
    self.rows:initialise()
    self:addChild(self.rows)
    self.summary = ISLabel:new(12, self.height-line-12, line, "", 1, 0.79, 0.36, 1, font, true)
    self.summary:initialise()
    self:addChild(self.summary)
end

function Window:updateSummary()
    local want, have = 0, 0
    for _, group in ipairs(ZEMToolGroups) do
        local mark = Wish.status(self.player, group.name)
        if mark == "want" then want = want + 1 end
        if mark == "have" then have = have + 1 end
    end
    self.summary:setName(want .. " wanted     " .. have .. " owned     " .. #ZEMToolGroups .. " tools")
end

local function paint(button, mark)
    button:setTitle(titles[mark])
    button.backgroundColor = colors[mark]
end

local function cycle(panel, button)
    Wish.cycle(panel.player, button.tool)
    if panel.wantedOnly then
        panel:populate()
    else
        paint(button, Wish.status(panel.player, button.tool))
        panel:updateSummary()
    end
end

function Window:populate()
    local scroll = self.rows
    while #scroll.scrollChildren > 0 do
        scroll:removeScrollChild(scroll.scrollChildren[#scroll.scrollChildren])
    end
    scroll:resetScroll()
    local function add(child)
        child:initialise()
        scroll:addScrollChild(child)
    end
    local query = string.lower(self.search:getInternalText() or "")
    local y, trade = 0, nil
    local home = Wish.useHome()
    if home then ZEMToolHome.refresh(Wish.groups, getTimestampMs()) end
    for _, group in ipairs(ZEMToolGroups) do
        local mark = Wish.status(self.player, group.name)
        local terms = group.name .. " " .. group.trade .. " " .. table.concat(group.ids, " ")
        if (not self.wantedOnly or mark == "want") and string.find(string.lower(terms), query, 1, true) then
            if trade ~= group.trade then
                trade = group.trade
                add(ISLabel:new(2, y, row, trade, 1, 0.78, 0.38, 1, font, true))
                y = y + row
            end
            local script = getScriptManager():FindItem(group.ids[1])
            local texture = script and script:getNormalTexture()
            if texture then
                local image = ISImage:new(2, y+3, row-8, row-8, texture)
                image.autoScale = true
                add(image)
            end
            local note = home and ZEMToolHome.has(group.name) and "  (at home)" or ""
            add(ISLabel:new(row, y, row, group.name .. note, 0.94, 0.95, 0.94, 1, font, true))
            local button = ISButton:new(scroll.width-142, y+1, 116, row-3, "", self, cycle)
            button.tool = group.name
            add(button)
            paint(button, mark)
            button:setTooltip(table.concat(group.ids, " / "))
            y = y + row
        end
    end
    if y == 0 then add(ISLabel:new(4, 4, row, "No matching tools", 1, 1, 1, 1, font, true)) end
    scroll:setScrollHeight(y)
    scroll:updateScroll()
    self:updateSummary()
end

local window
function Wish.show(player)
    if not player or not Wish.enabled() then return end
    if not window then
        local w = math.min(getCore():getScreenWidth(), math.max(510, line*32))
        local h = math.min(getCore():getScreenHeight()-40, 630)
        window = Window:new(math.floor((getCore():getScreenWidth()-w)/2), 30, w, h)
        window.resizable = false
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
