-- Executor / Roblox mock: validates gating, bounded raycasts and hook ownership only.
local nativeTypeof = typeof
local function typeof(value)
    if type(value) == "table" and value._type then return value._type end
    return nativeTypeof(value)
end
local Enum = { RaycastFilterType = { Exclude = "Exclude", Include = "Include" } }
local Workspace = { Name = "Workspace" }
local game
local controller = { Name = "Controller" }
function controller:IsA(kind) return kind == "LocalScript" end
function controller:IsDescendantOf(root) return root == game end
local folder = {}
function folder:FindFirstChild(name) if name == "Controller" then return controller end end
game = { PlaceId = 100, PlaceVersion = 1 }
function game:FindFirstChild(name) if name == "Folder" then return folder end end
local gunFunction = function() end
local stackFunction, callingScript = gunFunction, controller
local debug = {}
-- Simulate an inspectable stack even before the verified function's frame.
debug.info = function(item, mode)
    if type(item) == "function" and mode == "s" then return "mock verified source" end
    if type(item) == "number" and mode == "f" then
        if item == 2 then return function() end end
        if item == 3 then return stackFunction end
    end
end
local function getcallingscript() return callingScript end
local method = "Raycast"
local function getnamecallmethod() if method == "error" then error("unavailable") end; return method end
local readonly = true
local function isreadonly() return readonly end
local function setreadonly(_, state) readonly = state end
local paramsType = "RaycastParams"
local RaycastParams = {new = function()
    return { _type=paramsType, FilterType=Enum.RaycastFilterType.Exclude,
        FilterDescendantsInstances={}, IgnoreWater=false, CollisionGroup="Default", RespectCanCollide=false }
end}
local model = {}
function model:FindFirstChildOfClass(kind) if kind == "Humanoid" then return {} end end
local wall = {}
function wall:FindFirstAncestorOfClass() return nil end
function wall:IsDescendantOf(root) return root == Workspace end
local target = {}
function target:FindFirstAncestorOfClass(kind) if kind == "Model" then return model end end
local calls, expectedFilter = 0, nil
local hitWall, hitTarget = {Instance=wall}, {Instance=target}
local nextAfterWall = hitTarget
local original = function(_, _, _, params)
    calls += 1
    if params and table.find(params.FilterDescendantsInstances, wall) then
        expectedFilter = table.clone(params.FilterDescendantsInstances)
        if type(nextAfterWall) == "function" then return nextAfterWall() end
        return nextAfterWall
    end
    return hitWall
end
local mt = {__namecall = original}
local function getrawmetatable() return mt end
local env = {}
local function getgenv() return env end
-- INSERT WALLBANG HERE
local origin = {_type="Vector3", Magnitude=1}
local direction = {_type="Vector3", Magnitude=100}
local ok, message = Wallbang.Set(true)
assert(not ok and message:find("unset") and mt.__namecall == original)
env.NF_WallbangResolver = nil -- The resolver is read when the script is loaded.
