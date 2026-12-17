from pathlib import Path
import unittest
from zipfile import ZipFile
from lupa.lua51 import LuaRuntime

ROOT = Path(__file__).resolve().parents[1]
CLIENT = ROOT / "userdata/mods/ZomboidExperimentalMods/common/media/lua/client"


class DistributionTest(unittest.TestCase):
    def test_native_fixture_compiles(self):
        fixture = ROOT / "tests/native/ZEMProbe/common/media/lua/client/ZEMProbe.lua"
        LuaRuntime().compile(fixture.read_text(encoding="utf-8"), name=fixture.name)

    def test_download_matches_source_and_excludes_test_mod(self):
        mods = ROOT / "userdata/mods"
        name = "ZomboidExperimentalMods"
        source = {
            path.relative_to(mods).as_posix(): path.read_bytes().replace(b"\r\n", b"\n")
            for path in (mods / name).rglob("*")
            if path.is_file() and path.name != ".gitkeep"
        }
        with ZipFile(ROOT / "docs/downloads" / (name + ".zip")) as package:
            self.assertIn(name + "/42.0/", package.namelist())
            contents = {
                path: package.read(path).replace(b"\r\n", b"\n")
                for path in package.namelist() if not path.endswith("/")
            }
        self.assertEqual(contents.keys(), source.keys())
        for path in source:
            self.assertEqual(contents[path], source[path], path)


class ThemeTest(unittest.TestCase):
    def setUp(self):
        lua = LuaRuntime()
        lua.globals().client = CLIENT.as_posix()
        self.cases = lua.execute((ROOT / "tests/wishlist-theme.lua").read_text())

    def test_uses_home_inventory_theme_when_active(self):
        self.cases.home()

    def test_standalone_neat_buttons(self):
        self.cases.standalone()


class WishlistTest(unittest.TestCase):
    def setUp(self):
        lua = LuaRuntime()
        for path in CLIENT.rglob("*.lua"):
            lua.compile(path.read_text(encoding="utf-8"), name=path.name)
        lua.globals().client = CLIENT.as_posix()
        self.cases = lua.execute((ROOT / "tests/crafting-wishlist.lua").read_text())

    def test_rules(self):
        self.cases.rules()

    def test_trade(self):
        self.cases.trade()

    def test_hidden_hose(self):
        self.cases.hidden()

    def test_characters(self):
        self.cases.characters()

    def test_nested_bags(self):
        self.cases.nested_bags()

    def test_options(self):
        self.cases.options()

    def test_home_boundaries(self):
        self.cases.home_boundaries()

    def test_vehicle_cache(self):
        self.cases.vehicle_cache()

    def test_vanilla_rows(self):
        self.cases.vanilla_rows()


if __name__ == "__main__":
    unittest.main()
