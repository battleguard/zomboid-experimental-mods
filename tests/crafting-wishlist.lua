local values = {enabled=true, ["crafting-wishlist"]=true, home=true, highlight=true}
local options = {getOption=function(_, key) return {getValue=function() return values[key] end} end}
PZAPI = {ModOptions={getOptions=function() return options end}}
ISInventoryPane = {drawItemDetails=function() end}
local draws, borders = 0, 0
ComfyGrid = {UI={Style={CELL=48}, TileCache={draw=function() draws=draws+1 end}}}
function getActivatedMods() return {contains=function() return true end} end
function require(path)
    if path:find("NeatUI_Framework/", 1, true) then dofile(client .. "/" .. path .. ".lua") end
end
local now = 10
function getTimestampMs() return now end
local data = {}
local player = {getModData=function() return data end}
function getSpecificPlayer() return player end
local bin = {
    getOutermostContainer=function(self) return self.outer or self end,
    isInCharacterInventory=function(self) return self.carried end,
    isHasBeenLooted=function(self) return self.looted end,
    getSourceGrid=function(self) return self.square end,
}
local item = { getContainer=function() return bin end, getFullType=function() return "Base.Hammer" end }
require("ZomboidExperimentalMods/mods/NeatUI_Framework/crafting-wishlist")
local wish = ZEMWishlist
local cases = {}

function cases.rules()
    local count = 0
    for _ in pairs(wish.groups) do count=count+1 end
    assert(#ZEMToolGroups==65 and count==198)
    local seen = {}
    for _, group in ipairs(ZEMToolGroups) do
        assert(#group.ids > 0 and not seen[group.name], group.name)
        seen[group.name] = true
        for _, id in ipairs(group.ids) do
            assert(wish.groups[id] == group.name, id)
        end
    end
    assert(not wish.matches(item))
    wish.cycle(player,"Hammer")
    assert(wish.matches(item))
    local ctx = {item=item, x=0,y=0,view={drawRect=function() end,drawRectBorder=function() borders=borders+1 end}}
    ComfyGrid.UI.TileCache.draw(ctx)
    ctx.veiled = true
    ComfyGrid.UI.TileCache.draw(ctx)
    assert(draws==2 and borders==2)
    bin.carried=true
    assert(not wish.matches(item))
    bin.carried=false
    bin.looted=true
    assert(not wish.matches(item))
    local cache = {tiles={}}
    local zone = {id=1,x1=5,y1=5,x2=9,y2=9,z=0}
    HomeInventory = {Manager={getAllZones=function() return {zone} end,zoneItemCache={[1]=cache}}}
    assert(wish.matches(item))
    bin.square = {getX=function() return 6 end,getY=function() return 6 end,getZ=function() return 0 end}
    assert(not wish.matches(item))
    bin.square=nil
    cache.tiles[1]={items={{itemType="Base.HammerStone",amount=1}}}
    now=now+2100
    assert(not wish.matches(item))
    cache.tiles={}
    now=now+2100
    assert(wish.matches(item))
    values.enabled=false
    assert(not wish.matches(item))
    values.enabled=true
    wish.cycle(player,"Hammer")
    assert(wish.status(player,"Hammer")=="have" and not wish.matches(item))
    wish.cycle(player,"Hammer")
    assert(wish.status(player,"Hammer")=="missing" and not wish.matches(item))
end

function cases.characters()
    local other = {}
    local second = {getModData=function() return other end}
    wish.cycle(player,"Hammer")
    assert(wish.status(second,"Hammer")=="missing")
    local restored = {getModData=function() return data end}
    assert(wish.status(restored,"Hammer")=="want")
    wish.cycle(second,"Hammer")
    wish.cycle(second,"Hammer")
    assert(wish.status(player,"Hammer")=="want")
end

function cases.nested_bags()
    wish.cycle(player,"Hammer")
    bin.outer = setmetatable({carried=true}, {__index=bin})
    assert(not wish.matches(item))
    bin.outer.carried=false
    assert(wish.matches(item))
    bin.outer.looted=true
    assert(not wish.matches(item))
end

function cases.options()
    wish.cycle(player,"Hammer")
    for _,key in ipairs({"enabled","crafting-wishlist","highlight"}) do
        values[key]=false
        assert(not wish.matches(item))
        values[key]=true
        assert(wish.matches(item))
    end
    assert(not wish.matches(nil))
    assert(not wish.matches({getFullType=function() return "Base.Nails" end}))
end

function cases.home_boundaries()
    wish.cycle(player,"Hammer")
    local x,y,z=3,4,1
    bin.square={getX=function() return x end,getY=function() return y end,getZ=function() return z end}
    local zone={id=2,x1=7,y1=9,x2=3,y2=4,z=1}
    HomeInventory={Manager={getAllZones=function() return {zone} end,zoneItemCache={}}}
    assert(not wish.matches(item))
    z=0
    assert(wish.matches(item))
    z,x=1,7
    assert(wish.matches(item))
    x,y=6,9
    assert(wish.matches(item))
    y=8
    assert(not wish.matches(item))
    values.home=false
    assert(wish.matches(item))
end

function cases.vehicle_cache()
    wish.cycle(player,"Hammer")
    local entry={itemType="Base.HammerForged",amount=1}
    local cache={vehicles={truck={items={entry}}}}
    HomeInventory={Manager={getAllZones=function() return {{id=1}} end,zoneItemCache={[1]=cache}}}
    assert(not wish.matches(item))
    entry.amount=0
    now=now+1999
    assert(not wish.matches(item))
    now=now+1
    assert(wish.matches(item))
end

function cases.vanilla_rows()
    wish.cycle(player,"Hammer")
    local pane={player=0,width=300,headerHgt=20,itemHgt=32,drawRect=function() end,
        drawRectBorder=function(_,x,y,w,h)
            borders=borders+1
            assert(y==20+2*32+4+x and w==300-2*x and h==32-2*x)
        end}
    function getPlayerLoot() return {inventoryPane=pane} end
    ISInventoryPane.drawItemDetails({player=0}, item, 2, 0, 4, false)
    assert(borders==0)
    ISInventoryPane.drawItemDetails(pane, item, 2, 0, 4, false)
    assert(borders==2)
end

function cases.hidden()
    local hose = {getContainer=function() return bin end,getFullType=function() return "Base.RubberHose" end}
    local other = {getModData=function() return {} end}
    local name = assert(wish.groups[hose:getFullType()])
    wish.cycle(player,name)
    assert(wish.matches(hose))
    wish.toggleHidden(player,name)
    assert(wish.isHidden(player,name) and not wish.isHidden(other,name))
    assert(not wish.matches(hose) and wish.status(player,name)=="want")
    wish.toggleHidden(player,name)
    assert(wish.matches(hose))
    wish.cycle(player,name)
    wish.toggleHidden(player,name)
    wish.toggleHidden(player,name)
    assert(wish.status(player,name)=="have" and not wish.matches(hose))
end

function cases.trade()
    local pipe, mold = "Glass blowing pipe", "Sheet mold"
    wish.cycle(player,pipe)
    wish.toggleHidden(player,mold)
    wish.toggleTrade(player,"Glassmaking")
    assert(wish.tradeHidden(player,"Glassmaking") and wish.isHidden(player,pipe))
    assert(not wish.isHidden(player,"Clay sculpting tool"))
    wish.toggleTrade(player,"Glassmaking")
    assert(not wish.isHidden(player,pipe) and wish.status(player,pipe)=="want")
    assert(wish.isHidden(player,mold))
end

return cases
