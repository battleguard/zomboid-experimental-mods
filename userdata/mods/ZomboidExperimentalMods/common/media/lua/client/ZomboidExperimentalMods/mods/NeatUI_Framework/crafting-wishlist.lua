if not getActivatedMods():contains("NeatUI_Framework") then return end
require "ZomboidExperimentalMods/settings"
require "ZomboidExperimentalMods/mods/NeatUI_Framework/catalog"
require "ZomboidExperimentalMods/mods/NeatUI_Framework/home"
require "ISUI/ISInventoryPane"

local options = PZAPI.ModOptions:getOptions("ZomboidExperimentalMods")
local function on(id) return options:getOption(id):getValue() end
local Wish = { groups = {} }
ZEMWishlist = Wish
for _, group in ipairs(ZEMToolGroups) do
    for _, id in ipairs(group.ids) do Wish.groups[id] = group.name end
end

function Wish.enabled()
    return on("enabled") and on("crafting-wishlist")
end

function Wish.status(player, name)
    local marks = player:getModData().ZEMCraftingTools
    return marks and marks[name] or "missing"
end

local nextMark = { missing = "want", want = "have" }
function Wish.cycle(player, name)
    local data = player:getModData()
    data.ZEMCraftingTools = data.ZEMCraftingTools or {}
    data.ZEMCraftingTools[name] = nextMark[Wish.status(player, name)]
end

function Wish.isHidden(player, name)
    local hidden = player:getModData().ZEMHiddenTools
    return hidden and (hidden[name] == true or hidden[name] == "trade") or false
end

function Wish.toggleHidden(player, name)
    local data = player:getModData()
    data.ZEMHiddenTools = data.ZEMHiddenTools or {}
    data.ZEMHiddenTools[name] = not Wish.isHidden(player, name) or nil
end

-- Preserve individual hides when restoring a trade.
function Wish.tradeHidden(player, trade)
    local found = false
    local hidden = player:getModData().ZEMHiddenTools or {}
    for _,group in ipairs(ZEMToolGroups) do
        if group.trade == trade then
            if not Wish.isHidden(player,group.name) then return false end
            if hidden[group.name] == "trade" then found = true end
        end
    end
    return found
end

function Wish.toggleTrade(player, trade)
    if not trade then return end
    local restore = Wish.tradeHidden(player,trade)
    local data = player:getModData()
    data.ZEMHiddenTools = data.ZEMHiddenTools or {}
    local hidden = data.ZEMHiddenTools
    for _,group in ipairs(ZEMToolGroups) do
        if group.trade == trade then
            if restore and hidden[group.name] == "trade" then hidden[group.name] = nil
            elseif not restore and not hidden[group.name] then hidden[group.name] = "trade" end
        end
    end
end

function Wish.useHome()
    return on("home") and HomeInventory and HomeInventory.Manager
end

function Wish.matches(item, playerNum)
    if not item then return false end
    local name = Wish.groups[item:getFullType()]
    if not name or not Wish.enabled() or not on("highlight") then return false end
    local player = getSpecificPlayer(playerNum or 0)
    if not player or Wish.status(player, name) ~= "want" or Wish.isHidden(player, name) then return false end
    local container = item:getContainer()
    if not container then return false end
    container = container:getOutermostContainer() or container
    if container:isInCharacterInventory(player) then return false end
    if not Wish.useHome() then return not container:isHasBeenLooted() end
    ZEMToolHome.refresh(Wish.groups, getTimestampMs())
    return ZEMToolHome.allows(name, container)
end

function Wish.outline(view, x, y, width, height)
    view:drawRect(x, y, width, height, 0.10, 1, 0.68, 0.12)
    for i = 1, 2 do
        view:drawRectBorder(x+i, y+i, width-2*i, height-2*i, 0.94, 1, 0.72, 0.16)
    end
end

local details = ISInventoryPane.drawItemDetails
function ISInventoryPane:drawItemDetails(item, y, xoff, yoff, red)
    details(self, item, y, xoff, yoff, red)
    local loot = getPlayerLoot(self.player)
    if loot and loot.inventoryPane == self and Wish.matches(item, self.player) then
        Wish.outline(self, 0, self.headerHgt + y*self.itemHgt + yoff, self.width, self.itemHgt)
    end
end

-- Draw over the completed tile, including cached tiles. Never reveal veiled loot.
if getActivatedMods():contains("ComfyGrid") then
    require "ComfyGrid/UI/TileCache"
    local ui = ComfyGrid.UI
    local draw = ui.TileCache.draw
    function ui.TileCache.draw(ctx, now, live)
        local result = draw(ctx, now, live)
        if not ctx.veiled and Wish.matches(ctx.item, ctx.view.playerNum) then
            Wish.outline(ctx.view, ctx.x, ctx.y, ui.Style.CELL, ui.Style.CELL)
        end
        return result
    end
end
