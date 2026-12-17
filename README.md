# Zomboid Experimental Mods

Small, independently switchable Project Zomboid Build 42 experiments.

[Catalog and download](https://battleguard.github.io/zomboid-experimental-mods/) · [Crafting Wishlist](docs/mods/crafting-wishlist.md) · [Adding an experiment](docs/contributing.md)

Run the Lua 5.1 checks from the repository root with **uv run --with lupa python -m unittest discover -s tests -v**. Run **python package.py** to rebuild the download. Package only the collection. Workshop dependencies are installed separately.

The documentation theme is adapted from Zomboid Game Patches under the MIT license in docs/assets/LICENSE.txt.

## In-game screenshot test

Use a fresh, disposable Build 42 debug profile with NeatUI Framework, Comfy Grid, Home Inventory (NeatUI Fork), the collection and the test mod in **tests/native/ZEMProbe**. Keep this test mod out of regular games. The Zomboid controller creates the required Lua/ZombiePrototype.enabled.txt marker in its isolated profile.

Launch at the main menu. The test starts a zombie-free scenario. Click to Start when prompted. The scenario cycles the Hammer button, searches by trade, filters wanted tools and checks that reopening the panel keeps your choices. It invokes the UI callbacks directly. Check the console for **[ZEM] complete** and inspect the profile’s Screenshots folder.

In wishlist.png the hammer and hand drill should have gold borders and the screwdriver should have none. In collected.png only the drill should retain its border. The scenario changes the Hammer status to Have without moving any loot.
