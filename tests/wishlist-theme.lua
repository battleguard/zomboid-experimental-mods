-- Both UI paths must work without installing Workshop files on CI.
local function loadTheme(withHome)
    getActivatedMods = function()
        return {contains=function(_,id)
            return id=="NeatUI_Framework" or (withHome and id=="home_inventory_cleanui")
        end}
    end
    require = function() end
    dofile(client .. "/ZomboidExperimentalMods/mods/NeatUI_Framework/theme.lua")
    return ZEMWishlistTheme
end

local cases = {}
function cases.home()
    local theme = {initWindow=function() end, createWindowHeader=function() end,
        isNeatUI=function() return true end}
    HomeInventory = {UI={Theme=theme}}
    assert(loadTheme(true)==theme)
    assert(loadTheme(false)~=theme)
end

function cases.standalone()
    local theme = loadTheme(false)
    local draws = {}
    function getTexture(path) return path end
    ISButton = {new=function()
        return {width=110,height=30,setDisplayBackground=function() end,
            isMouseOver=function() return false end,updateTooltip=function() end}
    end}
    NeatTool = {ThreePatch={drawHorizontal=function(_,x,y,w,h,left,middle,right,a,r,g,b)
        assert(left:find("Button_FULL_L.png",1,true) and middle and right)
        table.insert(draws,{r,g,b})
    end}}
    local button = theme.createButton()
    button:prerender()
    button:setActiveColor(0.18,0.50,0.34)
    button:setActive(true)
    button:prerender()
    assert(draws[1][1]==draws[1][2])
    assert(draws[2][2]>draws[2][1])
end
return cases
