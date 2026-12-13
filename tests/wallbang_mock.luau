-- Executor / Roblox mock: validates gating, stack scoping, penetration and hook ownership.
local nativeTypeof = typeof
local function typeof(value)
    if type(value) == "table" and value._type then return value._type end
    return nativeTypeof(value)
end
local Enum = { RaycastFilterType = { Exclude = "Exclude", Include = "Include" } }
local vectorMeta = {}
vectorMeta.__index = vectorMeta
local function Vec(x, y, z)
    local vector = setmetatable({ x = x or 0, y = y or 0, z = z or 0,
        Magnitude = math.sqrt((x or 0) ^ 2 + (y or 0) ^ 2 + (z or 0) ^ 2), _type = "Vector3" }, vectorMeta)
    return vector
end
vectorMeta.__sub = function(a, b) return Vec(a.x - b.x, a.y - b.y, a.z - b.z) end
local Workspace = { Name = "Workspace" }
local function makePart()
    local part = { _model = nil, _humanoid = nil, Parent = nil }
    function part:IsA(kind) return kind == "Model" and self._model == self end
    function part:FindFirstChildOfClass(kind) if kind == "Humanoid" and self._humanoid then return {} end end
    function part:IsDescendantOf(root) return root == Workspace end
    return part
end
local wall = makePart()
local character = makePart()
character._model, character._humanoid = character, true
local target = makePart()
target.Parent = character
local paramsType = "RaycastParams"
local RaycastParams = { new = function()
    return { _type = paramsType, FilterType = Enum.RaycastFilterType.Exclude,
        FilterDescendantsInstances = {}, IgnoreWater = false, CollisionGroup = "Default", RespectCanCollide = false }
end }
-- Stack frames as debug.info(level, "f") reports them; index 2 is the bullet function.
local bulletFunction = function() end
local frames = { [2] = bulletFunction }
local debug = { info = function(level, mode)
    if mode ~= "f" then return nil end
    return frames[level]
end }
local method = "Raycast"
local function getnamecallmethod() if method == "error" then error("unavailable") end; return method end
local readonly = true
local function isreadonly() return readonly end
local function setreadonly(_, state) readonly = state end
local calls, lastFilter, nextResult = 0, nil, nil
local function partAt(distance)
    local part = makePart()
    return { Instance = part, Position = Vec(distance, 0, 0) }
end
local function targetHit(distance)
    local part = makePart()
    part.Parent = character
    return { Instance = part, Position = Vec(distance, 0, 0) }
end
local wallResult = { Instance = wall, Position = Vec(10, 0, 0) }
local metatable = {}
local original = function(_, _, _, params)
    calls += 1
    if params and table.find(params.FilterDescendantsInstances, wall) then
        lastFilter = table.clone(params.FilterDescendantsInstances)
        if type(nextResult) == "function" then return nextResult() end
        return nextResult
    end
    return wallResult
end
metatable.__namecall = original
local function getrawmetatable() return metatable end
local env = {}
local function getgenv() return env end
local SilentAim = { DiscoverBullet = function() return nil end }
-- INSERT WALLBANG HERE
