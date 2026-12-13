#!/usr/bin/env python3
"""Exercise the embedded wallbang hook in a fake executor, not Roblox."""
import os
from pathlib import Path
import subprocess
import tempfile

root = Path(__file__).resolve().parent.parent
source = (root / "Sonuc").read_text(encoding="utf-8")
start = source.index("-- Wallbang: lets the gun's own bullet raycast continue past walls")
end = source.index("\nlocal VisualExtras =", start)
block = source[start:end]
harness = (root / "tests/wallbang_mock.luau").read_text(encoding="utf-8")
assert harness.count("-- INSERT WALLBANG HERE") == 1
setup = harness.split("-- INSERT WALLBANG HERE")[0]
script = setup + """
local origin, direction = Vec(0, 0, 0), Vec(100, 0, 0)
""" + block + """
-- 1. Without a resolved gun function, enabling must fail and stay uninstalled.
local ok, message = Wallbang.Set(true)
assert(not ok and message:find("Gun function not found") and metatable.__namecall == original)
-- 2. With a gun function, the hook installs and the metatable stays readonly.
SilentAim.DiscoverBullet = function() return bulletFunction end
local enabled, enableMessage = Wallbang.Set(true)
assert(enabled, enableMessage)
local hooked = metatable.__namecall
assert(hooked ~= original and readonly and Wallbang.Get())
-- 3. A bullet raycast through a wall returns the enemy behind it.
local params = RaycastParams.new()
params.FilterDescendantsInstances = {character}
local hit = targetHit(18)
nextResult = hit
calls = 0
assert(hooked(Workspace, origin, direction, params) == hit and calls == 2)
assert(#params.FilterDescendantsInstances == 1 and params.FilterDescendantsInstances[1] == character)
assert(#lastFilter == 2 and lastFilter[2] == wall)
-- 4. Raycasts outside the bullet function are untouched.
frames[2] = nil
calls = 0
assert(hooked(Workspace, origin, direction, params) == wallResult and calls == 1)
frames[2] = bulletFunction
-- 5. A different namecall method or a different instance is untouched.
method = "GetChildren"; calls = 0
assert(hooked(Workspace, origin, direction, params) == wallResult and calls == 1)
method = "Raycast"
calls = 0
assert(hooked({}, origin, direction, params) == wallResult and calls == 1)
-- 6. Nothing behind the wall returns the original wall hit.
nextResult = nil; calls = 0
assert(hooked(Workspace, origin, direction, params) == wallResult and calls == 2)
-- 7. Hits farther than the penetration budget are rejected.
nextResult = targetHit(40); calls = 0
assert(hooked(Workspace, origin, direction, params) == wallResult and calls == 2)
-- 8. Include-filter params are left alone.
nextResult = targetHit(12)
local includeParams = RaycastParams.new()
includeParams.FilterType = Enum.RaycastFilterType.Include
includeParams.FilterDescendantsInstances = {character}
calls = 0
assert(hooked(Workspace, origin, direction, includeParams) == wallResult and calls == 1)
assert(#includeParams.FilterDescendantsInstances == 1)
-- 9. Repeated obstacles are bounded and never loop forever.
nextResult = function() return partAt(11) end
calls = 0
assert(hooked(Workspace, origin, direction, params) == wallResult and calls == 7)
-- 10. Disabling restores the original namecall and readonly state.
assert(Wallbang.Set(false) and metatable.__namecall == original and readonly and not Wallbang.Get())
-- 11. Re-enabling installs a fresh wrapper.
assert(Wallbang.Set(true))
hooked = metatable.__namecall
nextResult = targetHit(12)
calls = 0
assert(hooked(Workspace, origin, direction, params) ~= wallResult and calls == 2)
-- 12. Another module hooking above us is re-chained without recursing.
local chained = function(...) return hooked(...) end
metatable.__namecall = chained
assert(Wallbang.Set(true) and metatable.__namecall ~= chained)
local readopted = metatable.__namecall
calls = 0
assert(readopted(Workspace, origin, direction, params) ~= wallResult and calls == 2)
-- 13. Disabling while another hook sits above ours does not clobber it.
metatable.__namecall = chained
local stopped, stopMessage = Wallbang.Set(false)
assert(not stopped and stopMessage:find("chained") and metatable.__namecall == chained)
-- 14. The wrapper below the other hook is pass-through once disabled.
calls = 0
assert(chained(Workspace, origin, direction, params) == wallResult and calls == 1)
-- 15. Missing executor APIs disable the feature instead of erroring.
env._NF_WallbangStop = nil
local savedGetraw = getrawmetatable
getrawmetatable = nil
local unavailable, unavailableMessage = Wallbang.Set(true)
assert(not unavailable and unavailableMessage:find("getrawmetatable"))
getrawmetatable = savedGetraw
print("Wallbang gating and hook mock: PASS")
"""
if os.environ.get("WALLBANG_KEEP"):
    path = Path(os.environ["WALLBANG_KEEP"])
    path.write_text(script, encoding="utf-8")
    print(f"wrote {path}")
else:
    with tempfile.TemporaryDirectory() as directory:
        path = Path(directory) / "wallbang_mock.luau"
        path.write_text(script, encoding="utf-8")
        subprocess.run([os.environ.get("LUAU", "luau"), str(path)], check=True)
