-- Full-load harness: stub enough Roblox to execute a whole menu script.
-- Usage: this file is concatenated with the script under test and run by
-- tests/check_load.py. Prints "LOADOK" or a traceback prefixed "LOADFAIL:".
-- Stubs are permissive on purpose: unknown members return callable
-- permissives so stub gaps degrade instead of false-crashing.

local function signal()
    local event = { listeners = {} }
    function event:Connect(fn)
        local connection = { Connected = true }
        function connection:Disconnect() self.Connected = false end
        table.insert(self.listeners, { fn = fn, connection = connection })
        return connection
    end
    function event:Once(fn)
        local connection
        connection = self:Connect(function(...)
            connection:Disconnect()
            fn(...)
        end)
        return connection
    end
    function event:Wait()
        coroutine.yield()
        return nil
    end
    function event:Fire(...)
        local snapshot = table.clone(self.listeners)
        for _, entry in ipairs(snapshot) do
            if entry.connection.Connected then entry.fn(...) end
        end
    end
    return event
end

local function permissive(tag)
    local obj = {}
    setmetatable(obj, {
        __index = function(self, key)
            local v = permissive(tag .. "." .. tostring(key))
            rawset(self, key, v)
            return v
        end,
        __newindex = function(self, key, value) rawset(self, key, value) end,
        __call = function() return permissive(tag .. "()") end,
        __tostring = function() return tag end,
        __len = function() return 0 end,
        __add = function() return permissive(tag .. "+") end,
        __sub = function() return permissive(tag .. "-") end,
        __mul = function() return permissive(tag .. "*") end,
        __div = function() return permissive(tag .. "/") end,
        __mod = function() return permissive(tag .. "%") end,
        __pow = function() return permissive(tag .. "^") end,
        __unm = function() return permissive(tag .. "-u") end,
    })
    return obj
end

local Enum = setmetatable({}, { __index = function(t, key)
    local v = setmetatable({}, { __index = function(_, name) return key .. "." .. name end })
    rawset(t, key, v)
    return v
end })
local Color3 = {
    fromRGB = function(r, g, b) return { R = r, G = g, B = b } end,
    fromHSV = function(h, s, v) return { H = h, S = s, V = v } end,
    fromHex = function() return { R = 0, G = 0, B = 0 } end,
    new = function(r, g, b) return { R = r, G = g, B = b } end,
}
Color3.__index = Color3
local UDim = { new = function(scale, offset) return { Scale = scale, Offset = offset } end }
local udim2mt
local function udim2new(xs, xo, ys, yo)
    return setmetatable({ X = { Scale = xs or 0, Offset = xo or 0 }, Y = { Scale = ys or 0, Offset = yo or 0 } }, udim2mt)
end
udim2mt = {
    __add = function(a, b) return udim2new(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset) end,
    __sub = function(a, b) return udim2new(a.X.Scale - b.X.Scale, a.X.Offset - b.X.Offset, a.Y.Scale - b.Y.Scale, a.Y.Offset - b.Y.Offset) end,
    __eq = function(a, b) return a.X.Offset == b.X.Offset and a.Y.Offset == b.Y.Offset and a.X.Scale == b.X.Scale and a.Y.Scale == b.Y.Scale end,
    __tostring = function() return "UDim2" end,
}
local UDim2 = { new = udim2new }
function UDim2.fromScale(x, y) return UDim2.new(x, 0, y, 0) end
function UDim2.fromOffset(x, y) return UDim2.new(0, x, 0, y) end
local vec2mt, vec3mt
local function vec2(x, y)
    local v = setmetatable({ X = x or 0, Y = y or 0 }, vec2mt)
    v.Magnitude = math.sqrt((x or 0) ^ 2 + (y or 0) ^ 2)
    return v
end
vec2mt = {
    __add = function(a, b) return vec2(a.X + b.X, a.Y + b.Y) end,
    __sub = function(a, b) return vec2(a.X - b.X, a.Y - b.Y) end,
    __mul = function(a, b)
        if type(a) == "number" then return vec2(a * b.X, a * b.Y) end
        if type(b) == "number" then return vec2(a.X * b, a.Y * b) end
        return vec2(a.X * b.X, a.Y * b.Y)
    end,
    __div = function(a, b) return vec2(a.X / b, a.Y / b) end,
    __unm = function(a) return vec2(-a.X, -a.Y) end,
    __index = function(self, key)
        if key == "Unit" then
            local m = self.Magnitude
            if m == 0 then return vec2(0, 0) end
            return vec2(self.X / m, self.Y / m)
        end
        if key == "Dot" then return function(_, o) return self.X * o.X + self.Y * o.Y end end
        return permissive("Vector2." .. tostring(key))
    end,
    __tostring = function() return "Vector2" end,
}
local function vec3(x, y, z)
    local v = setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, vec3mt)
    v.Magnitude = math.sqrt((x or 0) ^ 2 + (y or 0) ^ 2 + (z or 0) ^ 2)
    return v
end
vec3mt = {
    __add = function(a, b) return vec3(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end,
    __sub = function(a, b) return vec3(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end,
    __mul = function(a, b)
        if type(a) == "number" then return vec3(a * b.X, a * b.Y, a * b.Z) end
        if type(b) == "number" then return vec3(a.X * b, a.Y * b, a.Z * b) end
        return vec3(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
    end,
    __div = function(a, b) return vec3(a.X / b, a.Y / b, a.Z / b) end,
    __unm = function(a) return vec3(-a.X, -a.Y, -a.Z) end,
    __index = function(self, key)
        if key == "Unit" then
            local m = self.Magnitude
            if m == 0 then return vec3(0, 0, 0) end
            return vec3(self.X / m, self.Y / m, self.Z / m)
        end
        if key == "Dot" then return function(_, o) return self.X * o.X + self.Y * o.Y + self.Z * o.Z end end
        if key == "Cross" then return function(_, o) return vec3(self.Y * o.Z - self.Z * o.Y, self.Z * o.X - self.X * o.Z, self.X * o.Y - self.Y * o.X) end end
        return permissive("Vector3." .. tostring(key))
    end,
    __tostring = function() return "Vector3" end,
}
local Vector2 = {
    new = function(x, y) return vec2(x, y) end,
    zero = vec2(0, 0),
    one = vec2(1, 1),
}
local Vector3 = {
    new = function(x, y, z) return vec3(x, y, z) end,
    zero = vec3(0, 0, 0),
    one = vec3(1, 1, 1),
    fromAxis = function() return vec3(0, 1, 0) end,
    xAxis = vec3(1, 0, 0), yAxis = vec3(0, 1, 0), zAxis = vec3(0, 0, 1),
}
local CFrame = setmetatable({
    new = function(...) return permissive("CFrame") end,
    identity = permissive("CFrame"),
    fromEulerAnglesXYZ = function() return permissive("CFrame") end,
    fromEulerAnglesYXZ = function() return permissive("CFrame") end,
    fromOrientation = function() return permissive("CFrame") end,
    lookAt = function() return permissive("CFrame") end,
    angles = function() return permissive("CFrame") end,
}, { __call = function() return permissive("CFrame") end })
local TweenInfo = setmetatable({
    new = function(...) return { Time = 0, EasingStyle = "Linear", EasingDirection = "Out", RepeatCount = 0, Reverses = false, DelayTime = 0 } end,
}, { __call = function(_, ...) return TweenInfo.new(...) end })
local BrickColor = { new = function(name) return { Name = name } end, Black = { Name = "Black" }, White = { Name = "White" } }
local NumberRange = { new = function(a, b) return { Min = a, Max = b or a } end }
local NumberSequenceKeypoint = { new = function(t, v) return { Time = t, Value = v } end }
local NumberSequence = { new = function(v) return { Value = v } end }
local ColorSequenceKeypoint = { new = function(t, c) return { Time = t, Value = c } end }
local ColorSequence = { new = function(c) return { Value = c } end }
local Ray = { new = function(o, d) return { Origin = o, Direction = d } end }
local Region3 = { new = function(a, b) return { Min = a, Max = b } end }
local Rect = { new = function(a, b) return { Min = a, Max = b } end }
local Font = {
    new = function(family, weight, style) return { Family = family, Weight = weight, Style = style } end,
    fromEnum = function(e) return { FromEnum = e } end,
    fromName = function(n, w) return { Name = n, Weight = w } end,
}
local Random = { new = function(seed)
    return {
        NextNumber = function() return 0.5 end,
        NextInteger = function() return 1 end,
        NextUnitVector = function() return Vector3.new(0, 1, 0) end,
        NextNumberInRange = function() return 0.5 end,
    }
end }
local DateTime = { now = function() return { UnixTimestampMillis = 0, Format = function() return "" end } end }
local RaycastParams = { new = function() return permissive("RaycastParams") end }
local OverlapParams = { new = function() return permissive("OverlapParams") end }
local PhysicalProperties = {
    new = function() return permissive("PhysicalProperties") end,
    Density = 0, Friction = 0, Elasticity = 0, FrictionWeight = 1, ElasticityWeight = 1,
}
local FloatCurveKey = { new = function(...) return permissive("FloatCurveKey") end }
local Faces = { new = function(...) return permissive("Faces") end }
local Axes = { new = function(...) return permissive("Axes") end }

local eventNames = {
    Activated = true, MouseEnter = true, MouseLeave = true, MouseButton1Click = true,
    MouseButton1Down = true, MouseButton1Up = true, MouseButton2Down = true, MouseButton2Up = true,
    InputBegan = true, InputChanged = true, InputEnded = true, InputChanged = true,
    FocusLost = true, Focused = true, Destroying = true, AncestryChanged = true,
    Changed = true, ChildAdded = true, ChildRemoved = true, DescendantAdded = true,
    DescendantRemoving = true, CharacterAdded = true, CharacterRemoving = true,
    PlayerAdded = true, PlayerRemoving = true, Heartbeat = true, RenderStepped = true,
    Stepped = true, PreRender = true, PreSimulation = true, PostSimulation = true,
    PreAnimation = true, TouchTap = true, Swipe = true, Pinch = true, Pan = true,
    Tap = true, Close = true, MouseWheel = true, WindowFocused = true, WindowFocusReleased = true,
    MessageOut = true, Done = true, Completed = true, PlaybackCompleted = true, Ended = true,
}

local Instance = {}
local methods = {}
function methods:GetChildren() return table.clone(self._children) end
function methods:GetDescendants()
    local out = {}
    local function walk(node)
        for _, child in ipairs(node._children) do
            table.insert(out, child)
            walk(child)
        end
    end
    walk(self)
    return out
end
local classParents = {
    TextButton = { GuiButton = true, GuiObject = true, GuiBase2d = true },
    ImageButton = { GuiButton = true, GuiObject = true, GuiBase2d = true },
    TextLabel = { GuiObject = true, GuiBase2d = true },
    TextBox = { GuiObject = true, GuiBase2d = true },
    Frame = { GuiObject = true, GuiBase2d = true },
    ScrollingFrame = { GuiObject = true, GuiBase2d = true },
    ImageLabel = { GuiObject = true, GuiBase2d = true },
    ViewportFrame = { GuiObject = true, GuiBase2d = true },
    CanvasGroup = { GuiObject = true, GuiBase2d = true },
    ScreenGui = { LayerCollector = true, GuiBase2d = true },
    SurfaceGui = { LayerCollector = true, GuiBase2d = true },
    BillboardGui = { LayerCollector = true, GuiBase2d = true },
    Part = { BasePart = true, PVInstance = true },
    MeshPart = { BasePart = true, PVInstance = true },
    UnionOperation = { BasePart = true, PVInstance = true },
    TrussPart = { BasePart = true, PVInstance = true },
    WedgePart = { BasePart = true, PVInstance = true },
    SpawnLocation = { BasePart = true, PVInstance = true },
    Seat = { BasePart = true, PVInstance = true },
    VehicleSeat = { BasePart = true, PVInstance = true },
    Model = { PVInstance = true },
    Attachment = { Instance = true },
    LocalScript = { LuaSourceContainer = true },
    Script = { LuaSourceContainer = true },
    ModuleScript = { LuaSourceContainer = true },
}
function methods:IsA(name)
    if self.ClassName == name then return true end
    if name == "Instance" then return true end
    local parents = classParents[self.ClassName]
    return (parents and parents[name]) or false
end
function methods:GetPropertyChangedSignal(name)
    if not self._events[name] then self._events[name] = signal() end
    return self._events[name]
end
function methods:FindFirstChild(name, recursive)
    for _, child in ipairs(self._children) do
        if child.Name == name then return child end
        if recursive then
            local found = child:FindFirstChild(name, true)
            if found then return found end
        end
    end
    return nil
end
function methods:FindFirstChildWhichIsA(name)
    for _, child in ipairs(self._children) do
        if child:IsA(name) then return child end
    end
    return nil
end
function methods:FindFirstAncestorOfClass(name)
    local node = self.Parent
    while node do
        if node.ClassName == name then return node end
        node = node.Parent
    end
    return nil
end
function methods:FindFirstAncestor(name)
    local node = self.Parent
    while node do
        if node.Name == name then return node end
        node = node.Parent
    end
    return nil
end
function methods:WaitForChild(name)
    local found = self:FindFirstChild(name)
    if found then return found end
    local child = Instance.new("Folder")
    child.Name = name
    child.Parent = self
    return child
end
function methods:FindService(name) return self:FindFirstChild(name) end
function methods:GetService(name) return self:FindFirstChild(name) end
function methods:Destroy()
    if self._events.Destroying then self._events.Destroying:Fire() end
    local parent = self._props.Parent
    if parent then
        local at = table.find(parent._children, self)
        if at then table.remove(parent._children, at) end
    end
    self._props.Parent = nil
    self._destroyed = true
    for _, child in ipairs(table.clone(self._children)) do child:Destroy() end
end
function methods:ClearAllChildren()
    for _, child in ipairs(table.clone(self._children)) do child:Destroy() end
end
function methods:Clone()
    local copy = Instance.new(self.ClassName)
    copy.Name = self.Name
    for k, v in pairs(self._props) do
        if k ~= "Parent" then copy[k] = v end
    end
    return copy
end
function methods:GetAttribute() return nil end
function methods:SetAttribute() end
function methods:GetFullName() return tostring(self.Name) end
function methods:IsDescendantOf(other)
    local node = self.Parent
    while node do
        if node == other then return true end
        node = node.Parent
    end
    return false
end
function methods:GetPropertyChangedSignal(name)
    if not self._events[name] then self._events[name] = signal() end
    return self._events[name]
end

function Instance.new(class, parent)
    local props = {
        ClassName = class, Name = class, Visible = true, Enabled = true, Enabled = true,
        AbsoluteSize = { X = 800, Y = 600 }, AbsolutePosition = { X = 0, Y = 0 },
        AbsoluteContentSize = { X = 800, Y = 0 }, Position = UDim2.new(), Size = UDim2.new(),
        AnchorPoint = Vector2.new(0, 0), ZIndex = 1, LayoutOrder = 0, Transparency = 0,
        Text = "", TextSize = 14, TextBounds = { X = 100, Y = 20 }, TextFits = true,
        TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.new(1, 1, 1),
        BackgroundTransparency = 0, BorderSizePixel = 0, ClipsDescendants = false, CanvasSize = UDim2.new(),
        CanvasPosition = Vector2.new(0, 0), Rotation = 0, AutoLocalize = true, RootLocalizationTable = nil,
        Archivable = true, SelectionOrder = 0, SoundId = "", Volume = 0, TimePosition = 0, Playing = false,
        Looped = false, RollOffMaxDistance = 10000, RollOffMinDistance = 10, PlaybackSpeed = 1,
        Icon = "", Image = "", ImageColor3 = Color3.new(1, 1, 1), ScaleType = "Stretch",
        FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"), TextWrapped = false,
        TextTruncate = "None", TextXAlignment = "Left", TextYAlignment = "Top", TextTransparency = 0,
        TextStrokeTransparency = 1, TextStrokeColor3 = Color3.new(0, 0, 0), Interactable = true,
        AutomaticSize = "None", Selectable = false, Active = false, Modal = false, Draggable = false,
        ScrollingEnabled = true, ScrollBarThickness = 12, TopImage = "", MidImage = "", BottomImage = "",
        BorderMode = "Outline", RaiseOnInput = true, TweenPosition = false, PlaceholderText = "",
        MultiLine = false, ClearTextOnFocus = true, TextEditable = true, OverlayNativeInput = false,
        MaxVisibleGraphemes = -1, RichText = false, LineHeight = 1, FontSize = 14, Font = "SourceSans",
    }
    local obj = { _props = props, _children = {}, _events = {} }
    local instance = setmetatable(obj, {
        __index = function(self, key)
            if methods[key] then return methods[key] end
            if eventNames[key] then
                if not self._events[key] then self._events[key] = signal() end
                return self._events[key]
            end
            local v = rawget(self._props, key)
            if v ~= nil then return v end
            local p = permissive(tostring(self.ClassName) .. "." .. tostring(key))
            rawset(self._props, key, p)
            return p
        end,
        __newindex = function(self, key, value)
            if key == "Parent" then
                local old = rawget(self._props, "Parent")
                if old then
                    local at = table.find(old._children, self)
                    if at then table.remove(old._children, at) end
                end
                if value then table.insert(value._children, self) end
            end
            rawset(self._props, key, value)
            if self._events[key] then self._events[key]:Fire(value) end
        end,
    })
    if parent then instance.Parent = parent end
    return instance
end
function Instance.fromExisting(existing) return existing end

-- task: wait() yields (so inline loops suspend instead of spinning)
local task
task = {
    wait = function(n) coroutine.yield(n) end,
    spawn = function(fn, ...)
        local co = coroutine.create(fn)
        local ok, err = coroutine.resume(co, ...)
        if not ok then print("[task.spawn error]", err) end
        return co
    end,
    defer = function(fn, ...) task.spawn(fn, ...) end,
    delay = function(n, fn, ...) end,
    cancel = function(co) end,
    desynchronize = function() end,
    synchronize = function() end,
}

local function service(name)
    local svc = Instance.new(name .. "Service")
    svc.Name = name
    return svc
end

local services = {}
local function getService(name)
    if services[name] then return services[name] end
    local svc
    if name == "Players" then
        svc = service(name)
        local player = Instance.new("Player")
        player.Name = "LoadHarnessPlayer"
        player.DisplayName = "LoadHarnessPlayer"
        player.UserId = 1
        local playerGui = Instance.new("PlayerGui")
        playerGui.Name = "PlayerGui"
        playerGui.Parent = player
        player.PlayerGui = playerGui
        player.Character = nil
        local mouse = Instance.new("Mouse")
        mouse.Icon = ""
        function player:GetMouse() return mouse end
        function player:GetRankInGroup() return 0 end
        function player:IsFriendsWith() return false end
        function player:GetMouse() return mouse end
        svc.LocalPlayer = player
        function svc:GetPlayers() return { player } end
        function svc:GetPlayerFromCharacter() return player end
        function svc:GetPlayerFromUserId() return player end
        function svc:CreateLocalPlayer() return player end
    elseif name == "RunService" then
        svc = service(name)
        svc.IsStudio = false
        function svc:IsClient() return true end
        function svc:IsServer() return false end
        function svc:IsRunning() return true end
        function svc:IsEditMode() return false end
    elseif name == "UserInputService" then
        svc = service(name)
        svc.MouseBehavior = "Default"
        svc.MouseIconEnabled = true
        svc.KeyboardEnabled = true
        svc.TouchEnabled = false
        svc.GamepadEnabled = false
        svc.AccelerometerEnabled = false
        svc.GyroscopeEnabled = false
        svc.MouseLocation = Vector2.new(0, 0)
        svc.GetFocusedTextBox = function() return nil end
        svc.GetMouseLocation = function() return Vector2.new(0, 0) end
        svc.GetMouseDelta = function() return Vector2.new(0, 0) end
        svc.IsKeyDown = function() return false end
        svc.GetGamepadConnected = function() return false end
    elseif name == "TweenService" then
        svc = service(name)
        function svc:Create(instance, info, goals)
            local tween = Instance.new("Tween")
            tween.Instance = instance
            function tween:Play() end
            function tween:Pause() end
            function tween:Cancel() end
            return tween
        end
        function svc:GetValue() return 0 end
    elseif name == "ContentProvider" then
        svc = service(name)
        function svc:PreloadAsync() end
        function svc:LoadAsset() return Instance.new("Model") end
    elseif name == "SoundService" then
        svc = service(name)
        function svc:PlayLocalSound() end
        svc.RespectFilteringEnabled = true
    elseif name == "HttpService" then
        svc = service(name)
        function svc:JSONEncode(v) return tostring(v) end
        function svc:JSONDecode(v) return {} end
        function svc:GenerateGUID() return "00000000-0000-0000-0000-000000000000" end
        function svc:GetEpochTimeStamp() return os.time() end
        function svc:RequestAsync() return { Success = true, Body = "{}", StatusCode = 200 } end
    elseif name == "CollectionService" then
        svc = service(name)
        function svc:GetTagged() return {} end
        function svc:HasTag() return false end
        function svc:GetInstanceAddedSignal() return signal() end
        function svc:GetInstanceRemovedSignal() return signal() end
        function svc:AddTag() end
        function svc:RemoveTag() end
    elseif name == "Debris" then
        svc = service(name)
        function svc:AddItem() end
    elseif name == "MarketplaceService" then
        svc = service(name)
        function svc:UserOwnsGamePassAsync() return false end
        function svc:GetProductInfo() return { Name = "", Description = "" } end
        function svc:PromptGamePassPurchase() end
    elseif name == "TeleportService" then
        svc = service(name)
        function svc:Teleport() end
        function svc:TeleportToPlaceInstance() end
        function svc:TeleportCancel() end
    elseif name == "TextService" then
        svc = service(name)
        function svc:GetTextSize() return { X = 10, Y = 10 } end
        function svc:GetTextBoundsAsync() return { X = 10, Y = 10 } end
    elseif name == "LocalizationService" then
        svc = service(name)
        function svc:GetTranslatorForPlayerAsync()
            return { Translate = function(_, key) return key end, LocaleId = "en-us" }
        end
    elseif name == "StarterGui" then
        svc = service(name)
        function svc:SetCore() end
        function svc:GetCore() return permissive("StarterGui:GetCore") end
    elseif name == "GuiService" then
        svc = service(name)
        svc.MenuIsOpen = false
        function svc:IsTenFootInterface() return false end
    else
        svc = service(name)
    end
    services[name] = svc
    return svc
end

local game = setmetatable({
    PlaceId = 0,
    GameId = 0,
    JobId = "",
    Workspace = nil,
    GetService = function(_, name) return getService(name) end,
    service = function(_, name) return getService(name) end,
    GetFullName = function() return "game" end,
    IsLoaded = true,
}, {
    __index = function(self, key)
        local ok, svc = pcall(getService, tostring(key))
        if ok then return svc end
        return permissive("game." .. tostring(key))
    end,
})

local workspace = getService("Workspace")
local camera = Instance.new("Camera")
camera.Name = "Camera"
camera.ViewportSize = { X = 1280, Y = 720 }
camera.CFrame = CFrame.new()
workspace.CurrentCamera = camera
workspace.Gravity = 196.2
workspace.DistributedGameTime = 0
workspace.GetServerTimeNow = function() return os.clock() end
game.Workspace = workspace

local content = getService("ContentProvider")
local soundService = getService("SoundService")
local UserInputService = getService("UserInputService")
local RunService = getService("RunService")
local Players = getService("Players")
local LocalPlayer = Players.LocalPlayer
local TweenService = getService("TweenService")
local Lighting = getService("Lighting")
local Teams = getService("Teams")
local ReplicatedStorage = getService("ReplicatedStorage")
local CoreGui = getService("CoreGui")
local PlayerGui = LocalPlayer.PlayerGui

local env = {}
local _G = {} -- Roblox executors expose a writable _G; the luau CLI freezes the real one
local function getgenv() return env end
local function getrenv() return env end
local function getsenv() return env end
local function getreg() return {} end
local function getgc() return {} end
local function getinstances() return {} end
local function getnilinstances() return {} end
local function getscripts() return {} end
local function getloadedmodules() return {} end
local function getconnections() return {} end
local function getcallbackvalue() return nil end
local function fireclickdetector() end
local function firesignal() end
local function keypress() end
local function keyrelease() end
local function mousemoverel() end
local function mouse1click() end
local function mouse1press() end
local function mouse1release() end
local function setclipboard() end
local function toclipboard() end
local function setfpscap() end
local function identifyexecutor() return "LoadHarness", "1.0" end
local function request() return { Success = true, Body = "{}", StatusCode = 200, Headers = {} } end
local function http_request() return request() end
local function queue_on_teleport() end
local function setthreadcontext() end
local function getthreadcontext() return 8 end
local function cloneref(x) return x end
local function compareinstances(a, b) return a == b end
local function islclosure() return true end
local function iscclosure() return false end
local function checkcaller() return true end
local function newcclosure(f) return f end
local function hookfunction() end
local function hookmetamethod() end
local function getrawmetatable(t) return getmetatable(t) end
local function setrawmetatable(t, mt) return t end
local function setreadonly() end
local function isreadonly() return false end
local function getnamecallmethod() return "" end
local function setnamecallmethod() end
local function getcustomasset() return "" end
local function writefile() end
local function appendfile() end
local function readfile() error("readfile: no files in harness", 2) end
local function loadfile() error("loadfile: no files in harness", 2) end
local function isfile() return false end
local function isfolder() return false end
local function makefolder() end
local function delfile() end
local function delfolder() end
local function listfiles() return {} end
local function getcustomcharacters() return {} end
local function isnetworkowner() return true end
local function setscriptable() end
local function gethiddenproperty() return nil, false end
local function sethiddenproperty() return true end
local function gethui() return CoreGui end
local function protectgui() end
local function getconnections() return {} end
local function rconsoleprint() end
local function rconsoleclear() end
local function messagebox() end
local function warn(...) print("[warn]", ...) end
local loadstring = loadstring or load
local script = Instance.new("LocalScript")
script.Name = "LoadHarnessScript"
local shared = {}

local ok, err = xpcall(function()
    -- INSERT SCRIPT HERE
end, function(e)
    local traceback = (debug and debug.traceback) and debug.traceback("", 2) or ""
    return "LOADFAIL: " .. tostring(e) .. "\n" .. tostring(traceback)
end)

if ok then
    print("LOADOK")
else
    print(err)
end
