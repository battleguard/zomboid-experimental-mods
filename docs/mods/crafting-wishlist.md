---
title: Crafting Wishlist
---

Find missing tools while looting. This experiment brings the [browser checklist](https://battleguard.github.io/zomboid-tool-wishlist/) into Project Zomboid. Its 64 groups cover 197 item types. Each character has a separate list. Browser selections stay in the browser.

## Set up

Enable [NeatUI Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3508537032) and [the collection](../downloads/ZomboidExperimentalMods.zip). The panel uses the framework’s scrolling list.

Right-click any inventory item and select **Crafting Wishlist**. You can also assign **Open crafting wishlist** in Mod Options. Search by tool, trade or item ID. Click **All tools** to show just wanted groups.

## Try it with a hammer

Click the button next to Hammer to cycle through the three states.

| State | When you find a hammer |
| --- | --- |
| Don't have | No highlight. The tool is unmarked. |
| Want | Look for a gold outline on eligible loot. |
| Have | The checklist counts the tool as owned and stops highlighting it. |

A stone hammer and a forged hammer belong to the same group. Hover over its button to see the matching IDs. Taking an item does not change the status. The wishlist never changes Favorite or Unwanted flags.

## Where highlights appear

- [Comfy Grid](https://steamcommunity.com/sharedfiles/filedetails/?id=3772457854) gets a gold tile border once the item is revealed. The standard inventory uses a gold row outline. Carried items are excluded.
- With [Home Inventory — NeatUI Fork](https://steamcommunity.com/sharedfiles/filedetails/?id=3798520467), define a home zone and refresh its inventory. Tools inside a zone and groups already stocked in any zone are skipped. A stocked group stays marked Want, so it can light up again when supplies run out. Refresh Home Inventory and reopen the checklist if the count looks old.
- Without a zone, the outline uses the game's looted flag. Taking **any** item can mark the whole container looted, even if you left the hammer behind. Opening a container alone does not reliably set this flag.

## Test status

Build 42.22.2, single-player. An isolated game loaded the panel with test character data, cycled Hammer and filtered for knitting needles. Lua tests cover highlight rules with simulated containers. Highlight placement, saved character persistence and live home counts still need a playtest.
