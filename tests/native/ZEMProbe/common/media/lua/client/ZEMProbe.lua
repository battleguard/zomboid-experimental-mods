if not getDebug() or isClient() or isServer() then return end
local marker = getFileReader("ZombiePrototype.enabled.txt", false)
if not marker then return end
marker:close()
require "DebugUIs/DebugScenarios"
local function start()
    Events.OnMainMenuEnter.Remove(start)
    ActiveMods.getById("currentGame"):copyFrom(ActiveMods.getById("default"))
    doDebugScenarios()
    DebugScenarios.instance:launchScenario({
        name="Crafting Wishlist",
        startLoc={x=10654,y=9371,z=0},
        onStart=function() end,
        setSandbox=function()
            SandboxVars.Zombies=6
            SandboxVars.ZombieConfig.PopulationMultiplier=0
            SandboxVars.ZombieConfig.RespawnHours=0
        end,
    })
end
Events.OnMainMenuEnter.Add(start)

local panel, step, due = nil, 0, 0
local function button(name)
    for _, child in ipairs(panel.rows.scrollChildren) do
        if child.tool == name then return child end
    end
    error("Missing button " .. name)
end
local function mark(name, expected)
    local b=button(name)
    b.onclick(b.target,b)
    assert(ZEMWishlist.status(getPlayer(),name)==expected)
end
local function capture(name)
    getCore():TakeFullScreenshot(name .. ".png")
    print("[ZEM] captured " .. name)
end
local function tick()
    if getTimestampMs() < due then return end
    step=step+1
    due=getTimestampMs()+2300
    if step==1 then
        local console=UIManager.getDebugConsole()
        if console then console:setVisible(false) end
        getPlayerInfoPanel(0):setVisible(false)
        local sq=getPlayer():getSquare()
        for i,id in ipairs({"Base.Hammer","Base.Screwdriver","Base.HandDrill","Base.Wrench","Base.Nails","Base.Saw"}) do
            local item=instanceItem(id)
            if item then sq:AddWorldInventoryItem(item,0.25+0.08*i,0.5,0) end
        end
        local loot=getPlayerLoot(0)
        loot:setVisible(true)
        loot.pin=true
        loot.isCollapsed=false
        loot:clearMaxDrawHeight()
        loot:refreshBackpacks()
        panel=ZEMWishlist.show(getPlayer())
        panel:setX(88)
        panel:setY(52)
        mark("Hammer","want")
        mark("Hammer","have")
        mark("Hammer","missing")
        mark("Hammer","want")
        mark("Multitool","want")
        mark("Multitool","have")
        mark("Screwdriver","want")
        mark("Screwdriver","have")
        mark("Hand drill","want")
        mark("Knitting needles","want")
        print("[ZEM] cycle passed")
    elseif step==2 then
        capture("wishlist")
    elseif step==3 then
        panel.search:setText("tailoring")
        panel:populate()
        assert(button("Knitting needles"):getTitle()=="Want")
        for _,child in ipairs(panel.rows.scrollChildren) do assert(child.tool~="Hammer") end
        print("[ZEM] search passed")
    elseif step==4 then
        capture("tailoring")
    elseif step==5 then
        panel.search:setText("")
        panel:populate()
        for _,child in pairs(panel.children) do
            if child.title=="All tools" then child.onclick(child.target,child) break end
        end
        assert(panel.wantedOnly)
        local total=0
        for _,child in ipairs(panel.rows.scrollChildren) do
            if child.tool then total=total+1 assert(child:getTitle()=="Want") end
        end
        assert(total==3)
        print("[ZEM] wanted filter passed")
    elseif step==6 then
        capture("wanted")
    elseif step==7 then
        panel:close()
    elseif step==8 then
        capture("loot")
        panel=ZEMWishlist.show(getPlayer())
        assert(button("Hammer"):getTitle()=="Want")
        mark("Hammer","have")
        assert(ZEMWishlist.status(getPlayer(),"Hammer")=="have")
        print("[ZEM] reopen passed")
    elseif step==9 then
        capture("collected")
    elseif step==10 then
        panel.filter.onclick(panel,panel.filter)
        panel.search:setText("siphon")
        panel:populate()
        assert(panel.shown==1)
        mark("Rubber Hose","want")
        local function hideButton()
            for _,child in ipairs(panel.rows.scrollChildren) do
                if child.groupName=="Rubber Hose" then return child end
            end
            error("Missing hose visibility control")
        end
        local hide=hideButton()
        hide.onclick(panel,hide)
        assert(panel.shown==0)
        panel.visibility.onclick(panel,panel.visibility)
        assert(panel.shown==1 and hideButton():getTitle()=="Unhide")
    elseif step==11 then
        capture("hidden")
        local restore
        for _,child in ipairs(panel.rows.scrollChildren) do
            if child.groupName=="Rubber Hose" then restore=child end
        end
        restore.onclick(panel,restore)
        panel.visibility.onclick(panel,panel.visibility)
        assert(panel.shown==1 and button("Rubber Hose"):getTitle()=="Want")
        print("[ZEM] hide and restore passed")
        panel.search:setText("")
        local box = panel.tradeBox
        for i=1,#box.options do
            if box:getOptionText(i)=="Glassmaking" then box.selected=i end
        end
        box.onChange(panel,box)
        assert(panel.shown==2 and panel.trade=="Glassmaking")
    elseif step==12 then
        capture("trade")
        panel.tradeButton.onclick(panel,panel.tradeButton)
        assert(panel.shown==0 and panel.tradeButton:getTitle()=="Unhide trade")
        panel.tradeButton.onclick(panel,panel.tradeButton)
        assert(panel.shown==2)
        print("[ZEM] trade passed")
        Events.OnTickEvenPaused.Remove(tick)
        print("[ZEM] complete")
    end
end
Events.OnGameStart.Add(function()
    due=getTimestampMs()+3500
    Events.OnTickEvenPaused.Add(tick)
end)
