require "PZAPI/ModOptions"

local options = PZAPI.ModOptions:create("ZomboidExperimentalMods", "UI_ZEM_Title")
options:addTickBox("enabled", "UI_ZEM_Enable", true)
options:addTickBox("crafting-wishlist", "UI_ZEM_Tools", true)
options:addKeyBind("toggle", "UI_ZEM_Key", 0)
options:addTickBox("highlight", "UI_ZEM_Glow", true)
options:addTickBox("home", "UI_ZEM_Home", true)
PZAPI.ModOptions:load()
