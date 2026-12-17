if not getActivatedMods():contains("NeatUI_Framework") then return end
require "ISUI/ISButton"
require "NeatUI_Framework/NeatTool/neattool_3patch"
require "NeatUI_Framework/UI/NI_SquareButton"

-- Prefer the same theme instance as the Home Inventory floating window.
if getActivatedMods():contains("home_inventory_cleanui") then
    require "HomeInventory/UI/Theme"
    local theme = HomeInventory and HomeInventory.UI and HomeInventory.UI.Theme
    if theme and theme.initWindow and theme.createWindowHeader and theme.isNeatUI() then
        ZEMWishlistTheme = theme
        return
    end
end

-- NeatUI itself supplies textures and drawing primitives, but no window class.
local Theme = {}
ZEMWishlistTheme = Theme
local root = "media/ui/NeatUI/"
local function surface(panel, texture, x, y, w, h, tint, alpha)
    local patch = NinePatchTexture.getSharedTexture(root .. "DefaultPanel/" .. texture .. ".png")
    if patch then
        patch:render(panel:getAbsoluteX()+x, panel:getAbsoluteY()+y, w, h, tint, tint, tint, alpha)
    else
        panel:drawRect(x, y, w, h, alpha, tint, tint, tint)
    end
end

local function style(button)
    button:setDisplayBackground(false)
    local left = getTexture(root .. "Button/Button_FULL_L.png")
    local middle = getTexture(root .. "Button/Button_FULL_M.png")
    local right = getTexture(root .. "Button/Button_FULL_R.png")
    function button:prerender()
        local c = self.isActive and self.activeColor or {0.34, 0.34, 0.34}
        local k = self.pressed and 0.7 or (self:isMouseOver() and 1.16 or 1)
        NeatTool.ThreePatch.drawHorizontal(self, 0, 0, self.width, self.height,
            left, middle, right, 1, c[1]*k, c[2]*k, c[3]*k)
        self:updateTooltip()
    end
    function button:setActive(value) self.isActive = value end
    function button:setActiveColor(r,g,b) self.activeColor = {r,g,b} end
    button:setActiveColor(0.95,0.5,0.1)
    return button
end

function Theme.createButton(...)
    return style(ISButton:new(...))
end

function Theme.styleInput(entry)
    entry.backgroundColor = {r=0.02,g=0.02,b=0.02,a=0.74}
    entry.borderColor = {r=0.55,g=0.55,b=0.55,a=0.65}
end

function Theme.initWindow(panel)
    panel.drawFrame, panel.background = false, false
end

function Theme.windowTitleBarHeight()
    return math.max(36, getTextManager():getFontHeight(UIFont.Small)+16)
end

function Theme.createWindowHeader(panel)
    local size = panel:titleBarHeight()-12
    for _, b in ipairs({panel.closeButton, panel.collapseButton, panel.pinButton}) do
        style(b)
        b:setX(b == panel.closeButton and panel.width-size-6 or 6)
        b:setY(6)
        b:setWidth(size)
        b:setHeight(size)
    end
    panel.closeButton:setImage(getTexture(root .. "ICON/Icon_False.png"))
end

function Theme.isWindowBodyVisible(panel) return not panel.isCollapsed end

function Theme.drawWindowBody(panel)
    local h = panel:titleBarHeight()
    surface(panel,"MainTitle_BG",0,0,panel.width,h,0.10,0.9)
    panel:drawTextCentre(panel.title,panel.width/2,(h-getTextManager():getFontHeight(UIFont.Small))/2,
        1,1,1,1,UIFont.Small)
    if not panel.isCollapsed then
        surface(panel,"MainPanelBG_FlatTop",0,h,panel.width,panel.height-h,0.15,0.84)
    end
end

function Theme.drawContentPanel(panel,x,y,w,h)
    surface(panel,"ContentPanel_BG",x,y,w,h,0.10,0.66)
end

function Theme.drawInnerTitle(panel,x,y,w,h)
    surface(panel,"InnerTitle_BG",x,y,w,h,0.20,0.84)
end

function Theme.renderWindow(panel,base) base.render(panel) end
