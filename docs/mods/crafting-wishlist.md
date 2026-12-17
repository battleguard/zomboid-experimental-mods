---
title: Crafting Wishlist
---

Find missing tools while looting. This experiment brings the [browser checklist](https://battleguard.github.io/zomboid-tool-wishlist/) into Project Zomboid. Its 65 groups cover 198 item types, including Rubber Hose for siphoning gas. Each character has a separate list. Browser selections stay in the browser.

<figure>
  <a href="media/crafting-wishlist/wishlist.png?v=trade"><img src="media/crafting-wishlist/wishlist.png?v=trade" alt="Crafting Wishlist beside the Comfy Grid loot window. Hammer and hand drill have gold borders." width="1600" height="1000" loading="lazy"></a>
  <figcaption>The hammer and hand drill are marked Want. The screwdriver between them is marked Have, so it has no border. Select any screenshot for the full-size view.</figcaption>
</figure>

## Set up

Enable [NeatUI Framework](https://steamcommunity.com/sharedfiles/filedetails/?id=3508537032) and [the collection](../downloads/ZomboidExperimentalMods.zip?v=trade). The window uses NeatUI panels, buttons and scrolling. With Home Inventory installed and enabled, the wishlist shares its window theme and search styling.

Right-click any inventory item and select **Crafting Wishlist**. You can also assign **Open crafting wishlist** in Mod Options. The list shows each tool, its trade and its status. Search by tool, trade or item ID. Click **All tools** to show just wanted groups.

<figure>
  <a href="media/crafting-wishlist/tailoring.png?v=trade"><img src="media/crafting-wishlist/tailoring.png?v=trade" alt="Seven tailoring tools with Knitting needles marked Want." width="1600" height="1000" loading="lazy"></a>
  <figcaption>Search for tailoring to see sewing needles, knitting needles, scissors and other tools for that trade.</figcaption>
</figure>

## Filter by trade

Open **All trades** below the search box and select **Glassmaking** to see the glass blowing pipe and sheet mold. Choose **All trades** again to clear the filter. Search and **Wanted only** still apply.

**Hide trade** stops highlights and hides the entire selected trade, even tools filtered out by search. Select that trade and click **Unhide trade** to restore it. Individually hidden tools stay hidden. Each tool keeps its saved status.

<figure>
  <a href="media/crafting-wishlist/trade.png?v=trade"><img src="media/crafting-wishlist/trade.png?v=trade" alt="Glassmaking selected with two tools and the Hide trade button." width="1600" height="1000" loading="lazy"></a>
  <figcaption>Hiding Glassmaking leaves pottery and stone tools visible.</figcaption>
</figure>

## Hide a tool

Click **Hide** beside a tool to remove it from the list and stop its loot highlights for this character. The status is saved. Turn on **Show hidden** and click **Unhide** to restore it. Search and **Wanted only** still apply while hidden tools are visible.

<figure>
  <a href="media/crafting-wishlist/hidden.png?v=trade"><img src="media/crafting-wishlist/hidden.png?v=trade" alt="Hidden Rubber Hose with its Want status and Unhide button." width="1600" height="1000" loading="lazy"></a>
  <figcaption>Search for “siphon” with hidden tools visible. Select Unhide to restore Rubber Hose to the wanted list.</figcaption>
</figure>

## Try it with a hammer

Click the button next to Hammer to cycle through the three states.

| State | When you find a hammer |
| --- | --- |
| Don't have | No highlight. The tool is unmarked. |
| Want | Look for a gold outline on eligible loot. |
| Have | The checklist counts the tool as owned and stops highlighting it. |

A stone hammer and a forged hammer belong to the same group. Hover over its button to see the matching IDs. Taking an item does not change the status. The wishlist never changes Favorite or Unwanted flags.

<figure>
  <a href="media/crafting-wishlist/wanted.png?v=trade"><img src="media/crafting-wishlist/wanted.png?v=trade" alt="Wanted only shows Hammer, Hand drill and Knitting needles." width="1600" height="1000" loading="lazy"></a>
  <figcaption>Before changing Hammer, the wishlist shows three wanted tools. Two are on the ground.</figcaption>
</figure>

<figure>
  <a href="media/crafting-wishlist/collected.png?v=trade"><img src="media/crafting-wishlist/collected.png?v=trade" alt="After marking Hammer as Have, only the hand drill retains its gold outline." width="1600" height="1000" loading="lazy"></a>
  <figcaption>After changing Hammer to Have, it disappears from Wanted only and loses its border. The hammer is still on the ground.</figcaption>
</figure>

## Where highlights appear

- [Comfy Grid](https://steamcommunity.com/sharedfiles/filedetails/?id=3772457854) gets a gold tile border once the item is revealed. The standard inventory uses a gold row outline. Carried items are excluded.
- With [Home Inventory — NeatUI Fork](https://steamcommunity.com/sharedfiles/filedetails/?id=3798520467), define a home zone and refresh its inventory. Tools inside a zone and groups already stocked in any zone are skipped. A stocked group stays marked Want, so it can light up again when supplies run out. Refresh Home Inventory and reopen the checklist if the count looks old.
- Without a zone, the outline uses the game's looted flag. Taking **any** item can mark the whole container looted, even if you left the hammer behind. Opening a container alone does not reliably set this flag.

## Test status

These screenshots come from a disposable Build 42.22.2 single-player world with Comfy Grid 1.12.0. The [in-game scenario](https://github.com/battleguard/zomboid-experimental-mods/tree/main/tests/native) checks status changes, trade search, the wanted filter, hiding and restoring Rubber Hose, hiding and restoring a trade, and reopening the panel. The screenshots show the highlight change with the same loot in place.

[Automated tests](https://github.com/battleguard/zomboid-experimental-mods/actions/workflows/tests.yml) also check character separation, carried bags, switches, vanilla rows and Home Inventory rules using simulated data. Saving and reloading a character and refreshing a real home zone still need a playtest.
