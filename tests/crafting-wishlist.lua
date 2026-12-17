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
local count = 0
for _ in pairs(wish.groups) do count=count+1 end
assert(#ZEMToolGroups==64 and count==197)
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
