from pathlib import Path
import unittest
from lupa.lua51 import LuaRuntime

ROOT = Path(__file__).resolve().parents[1]
CLIENT = ROOT / "userdata/mods/ZomboidExperimentalMods/common/media/lua/client"

class WishlistTest(unittest.TestCase):
    def test_rules(self):
        lua = LuaRuntime()
        for path in CLIENT.rglob("*.lua"):
            lua.compile(path.read_text(encoding="utf-8"), name=path.name)
        lua.globals().client = CLIENT.as_posix()
        lua.execute((ROOT / "tests/crafting-wishlist.lua").read_text())

if __name__ == "__main__":
    unittest.main()
