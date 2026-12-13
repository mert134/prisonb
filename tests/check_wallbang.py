#!/usr/bin/env python3
"""Exercise the embedded wallbang hook in a fake executor, not Roblox."""
import os
from pathlib import Path
import subprocess
import tempfile

root = Path(__file__).resolve().parent.parent
source = (root / "Sonuc").read_text(encoding="utf-8")
start = source.index("-- Wallbang resolver:")
end = source.index("\nlocal VisualExtras =", start)
block = source[start:end]
harness = (root / "tests/wallbang_mock.luau").read_text(encoding="utf-8")
assert harness.count("-- INSERT WALLBANG HERE") == 1
setup, suffix = harness.split("-- INSERT WALLBANG HERE")
# Re-evaluate the same adapter after supplying verified mock runtime identities.
script = setup + block + suffix + '''
env.NF_WallbangResolver = {
    placeId=100, placeVersion=1, controllerPath={"Folder", "Controller"},
    fireSource="mock verified source", source="mock runtime fixture",
    resolveFireFunction=function(value) assert(value == controller); return gunFunction end,
}
''' + block.replace("local Wallbang =", "local WallbangConfigured =", 1) + '''
local params = RaycastParams.new()
local untouched = {}
params.FilterDescendantsInstances = {untouched}
local ok, errorMessage = WallbangConfigured.Set(true)
assert(ok, errorMessage)
assert(mt.__namecall ~= original and readonly)
local hooked = mt.__namecall
calls = 0
local result = hooked(Workspace, origin, direction, params)
assert(result == hitTarget and calls == 2)
assert(#params.FilterDescendantsInstances == 1 and params.FilterDescendantsInstances[1] == untouched)
assert(#expectedFilter == 2 and expectedFilter[2] == wall)
method = "error"; calls = 0
assert(hooked(Workspace, origin, direction, params) == hitWall and calls == 1)
method = "Raycast"
callingScript = nil; calls = 0
assert(hooked(Workspace, origin, direction, params) == hitWall and calls == 1)
callingScript = controller; stackFunction = function() end; calls = 0
assert(hooked(Workspace, origin, direction, params) == hitWall and calls == 1)
stackFunction = gunFunction; params.FilterType = Enum.RaycastFilterType.Include; calls = 0
assert(hooked(Workspace, origin, direction, params) == hitWall and calls == 1)
params.FilterType = Enum.RaycastFilterType.Exclude; nextAfterWall = nil; calls = 0
assert(hooked(Workspace, origin, direction, params) == hitWall and calls == 2)
nextAfterWall = hitWall; calls = 0
assert(hooked(Workspace, origin, direction, params) == hitWall and calls == 2)
nextAfterWall = function()
    local obstacle = {}
    function obstacle:FindFirstAncestorOfClass() return nil end
    function obstacle:IsDescendantOf(root) return root == Workspace end
    return {Instance=obstacle}
end
calls = 0; assert(hooked(Workspace, origin, direction, params) == hitWall and calls == 33)
assert(#params.FilterDescendantsInstances == 1)
nextAfterWall = hitTarget
env.NF_WallbangResolver.placeVersion = 2
local reenabled = WallbangConfigured.Set(true)
assert(not reenabled and not WallbangConfigured.Get() and mt.__namecall == original)
env.NF_WallbangResolver.placeVersion = 1
assert(WallbangConfigured.Set(true)); hooked = mt.__namecall
local chained = function(...) return hooked(...) end
mt.__namecall = chained
local stopped, reason = WallbangConfigured.Set(false)
assert(not stopped and reason:find("chained") and mt.__namecall == chained)
local reenableChained, reenableReason = WallbangConfigured.Set(true)
assert(not reenableChained and reenableReason:find("chained") and mt.__namecall == chained)
calls = 0; assert(chained(Workspace, origin, direction, params) == hitWall and calls == 1)
mt.__namecall = hooked
assert(WallbangConfigured.Stop() and mt.__namecall == original and readonly)
print("Wallbang gating and hook mock: PASS")
'''
with tempfile.TemporaryDirectory() as directory:
    path = Path(directory) / "wallbang_mock.luau"
    path.write_text(script, encoding="utf-8")
    subprocess.run([os.environ.get("LUAU", "luau"), str(path)], check=True)
