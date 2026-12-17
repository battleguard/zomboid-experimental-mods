-- Read the same zone summaries as Home Inventory, before names are translated.
-- Only index tool types. Never request a world scan from a drawing callback.
local Home = {}
local refreshAt, stocked, zones = 0, {}, {}

local function add(items, groups)
    for _, item in ipairs(items or {}) do
        local group = groups[item.itemType or item.name]
        if group and (tonumber(item.amount) or 1) > 0 then stocked[group] = true end
    end
end

function Home.refresh(groups, now)
    if now < refreshAt then return end
    refreshAt, stocked, zones = now + 2000, {}, {}
    local manager = HomeInventory and HomeInventory.Manager
    if not manager or not manager.getAllZones then return end
    for _, zone in ipairs(manager:getAllZones()) do
        table.insert(zones, zone)
        local key = zone.id or zone.name or (zone.x1 .. "," .. zone.y1 .. "," .. (zone.z or 0))
        local cache = manager.zoneItemCache and manager.zoneItemCache[key]
        if cache then
            add(cache.legacy or cache, groups)
            for _, record in pairs(cache.tiles or {}) do add(record.items, groups) end
            for _, record in pairs(cache.vehicles or {}) do add(record.items, groups) end
        end
    end
end

function Home.has(group)
    return stocked[group] == true
end

function Home.allows(group, container)
    if #zones == 0 then return not container:isHasBeenLooted() end
    if Home.has(group) then return false end
    local square = container:getSourceGrid()
    if square then
        local x, y, z = square:getX(), square:getY(), square:getZ()
        for _, zone in ipairs(zones) do
            if z == (zone.z or 0) and x >= math.min(zone.x1, zone.x2) and x < math.max(zone.x1, zone.x2)
                and y >= math.min(zone.y1, zone.y2) and y < math.max(zone.y1, zone.y2) then
                return false
            end
        end
    end
    return true
end

ZEMToolHome = Home
