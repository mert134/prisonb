local function signal()
    local event = { listeners = {} }
    function event:Connect(fn)
        local connection = { Connected = true }
        function connection:Disconnect() self.Connected = false end
        table.insert(self.listeners, { fn = fn, connection = connection })
        return connection
    end
    function event:Fire(...)
        for _, entry in ipairs(self.listeners) do if entry.connection.Connected then entry.fn(...) end end
    end
    return event
end
local Enum = setmetatable({}, { __index = function(t, key)
    local v = setmetatable({}, { __index = function(_, name) return key .. "." .. name end })
    rawset(t, key, v)
    return v
end })
local Color3 = { fromRGB = function(r,g,b) return {r,g,b} end }
local UDim = { new = function(scale, offset) return {Scale = scale, Offset = offset} end }
local UDim2 = {}
function UDim2.new(xs, xo, ys, yo) return { X = { Scale = xs or 0, Offset = xo or 0 }, Y = { Scale = ys or 0, Offset = yo or 0 } } end
function UDim2.fromScale(x,y) return UDim2.new(x,0,y,0) end
function UDim2.fromOffset(x,y) return UDim2.new(0,x,0,y) end
local Vector2 = { new = function(x,y) return {X=x,Y=y} end }
local eventNames = { Activated = true, MouseEnter = true, MouseLeave = true, InputBegan = true, FocusLost = true, Destroying = true }
local methods = {}
function methods:GetChildren() return table.clone(self._children) end
function methods:IsA(name) return self.ClassName == name end
function methods:GetPropertyChangedSignal(name)
    if not self._events[name] then self._events[name] = signal() end
    return self._events[name]
end
function methods:FindFirstChild(name)
    for _, child in ipairs(self._children) do if child.Name == name then return child end end
    return nil
end
function methods:WaitForChild(name) return assert(self:FindFirstChild(name), name) end
function methods:Destroy()
    if self._events.Destroying then self._events.Destroying:Fire() end
    local parent = self.Parent
    if parent then
        local at = table.find(parent._children, self)
        if at then table.remove(parent._children, at) end
    end
    self._props.Parent = nil
    self._destroyed = true
end
local Instance = {}
function Instance.new(class)
    local props = {ClassName = class, Name = class, Visible = true, AbsoluteSize = {X=100,Y=20}, AbsolutePosition = {X=0,Y=0}, AbsoluteContentSize = {X=100,Y=0}}
    local obj = {_props=props, _children={}, _events={}}
    return setmetatable(obj, {
        __index = function(self, key)
            if methods[key] then return methods[key] end
            if eventNames[key] then
                if not self._events[key] then self._events[key] = signal() end
                return self._events[key]
            end
            return self._props[key]
        end,
        __newindex = function(self,key,value)
            if key == "Parent" then
                local old = self._props.Parent
                if old then local index=table.find(old._children, self); if index then table.remove(old._children,index) end end
                if value then table.insert(value._children,self) end
            end
            self._props[key] = value
            if self._events[key] then self._events[key]:Fire() end
        end,
    })
end
local env = {}
local function getgenv() return env end
local function warn(...) print(...) end
local task = {delay = function() end}
local core = Instance.new("Folder")
local game = {GetService = function(_, name) assert(name == "CoreGui"); return core end}
local LocalPlayer = Instance.new("Player")
local UserInputService = { InputBegan = signal(), InputChanged = signal(), InputEnded = signal(), GetFocusedTextBox = function() return nil end }
local RunService = { RenderStepped = signal() }
local camera = Instance.new("Camera")
camera.ViewportSize = {X=800,Y=600}
local Workspace = Instance.new("Workspace")
Workspace.CurrentCamera = camera
local function trackConn(conn) return conn end
-- INSERT UI HERE
local window = UI:CreateWindow({Scale = 0.9})
local gui = assert(env.NightFallGUI)
local main = assert(gui:FindFirstChild("MainFrame"))
local tab = window:Tab({Title="Player"})
local otherTab = window:Tab({Title="Combat"})
local gotToggle, gotSlider, gotDropdown, gotInput, clicked
local toggle = tab:Toggle({Title="Toggle", Value=false, Callback=function(v) gotToggle=v end})
local slider = tab:Slider({Title="Slider", Value={Min=0,Max=100,Default=25}, Callback=function(v) gotSlider=v end})
local dropdown = tab:Dropdown({Title="Dropdown", Values={"One","Two"}, Value="One", Callback=function(v) gotDropdown=v end})
local field = tab:Input({Title="Input", Value="init", Callback=function(v) gotInput=v end})
tab:Section({Title="Section"})
tab:Button({Title="Run", Callback=function() clicked=true end})
assert(toggle:Get()==false and slider:Get()==25 and dropdown:Get()=="One" and field:Get()=="init")
toggle:Set(true); assert(toggle:Get() and gotToggle == true)
toggle:Set(false,true); assert(toggle:Get()==false and gotToggle==true)
slider:Set(200); assert(slider:Get()==100 and gotSlider==100)
slider:Set(20,true); assert(slider:Get()==20 and gotSlider==100)
dropdown:Set("Two"); assert(dropdown:Get()=="Two" and gotDropdown=="Two")
dropdown:Refresh({"Three", "Four"})
field:Set("hello"); assert(field:Get()=="hello" and gotInput=="hello")
local function find(root, class, label)
    for _, child in ipairs(root:GetChildren()) do
        if child.ClassName == class and child.Text == label then return child end
        local nested = find(child,class,label)
        if nested then return nested end
    end
end
local function findName(root, class, name)
    for _, child in ipairs(root:GetChildren()) do
        if child.ClassName == class and child.Name == name then return child end
        local nested = findName(child,class,name)
        if nested then return nested end
    end
end
RunService.RenderStepped:Fire(0.25); RunService.RenderStepped:Fire(0.25)
assert(find(main,"TextLabel","| FPS: 4"))
local nav = assert(findName(main,"TextButton","Player"))
local otherNav = assert(findName(main,"TextButton","Combat"))
local page = assert(findName(main,"ScrollingFrame","PlayerPage"))
local otherPage = assert(findName(main,"ScrollingFrame","CombatPage"))
otherNav.Activated:Fire(); assert(otherPage.Visible and not page.Visible)
nav.Activated:Fire(); assert(page.Visible and not otherPage.Visible)
local group = assert(findName(page,"Frame","Section_General"))
local group2 = assert(findName(page,"Frame","Section_Section"))
assert(group.Parent ~= group2.Parent)
local groupLayout = assert(findName(group,"UIListLayout","UIListLayout"))
groupLayout.AbsoluteContentSize = {X=100,Y=140}
assert(group.Size.Y.Offset == 152)
local columnLayout = assert(findName(group.Parent,"UIListLayout","UIListLayout"))
columnLayout.AbsoluteContentSize = {X=100,Y=152}
assert(page.CanvasSize.Y.Offset == 234)
local choice = assert(find(main,"TextButton","Two  ▾")); choice.Activated:Fire()
local option = assert(find(main,"TextButton","Three")); assert(option.Parent.Visible); option.Activated:Fire()
assert(dropdown:Get()=="Three" and gotDropdown=="Three")
local toggleLabel = assert(find(main,"TextLabel","Toggle"))
local toggleButton = assert(find(toggleLabel.Parent, "TextButton", ""))
toggleButton.Activated:Fire(); assert(toggle:Get() and gotToggle == true)
local sliderLabel = assert(find(main,"TextLabel","Slider"))
local bar = assert(find(sliderLabel.Parent, "TextButton", ""))
local press = { UserInputType=Enum.UserInputType.MouseButton1, Position={X=80,Y=0} }
bar.InputBegan:Fire(press); assert(slider:Get()==80 and gotSlider==80)
UserInputService.InputChanged:Fire({UserInputType=Enum.UserInputType.MouseMovement, Position={X=30,Y=0}})
assert(slider:Get()==30 and gotSlider==30)
UserInputService.InputEnded:Fire(press)
local runLabel = assert(find(main,"TextLabel","Run")); runLabel.Parent.Activated:Fire(); assert(clicked)
otherTab:Select(); assert(otherPage.Visible and not page.Visible)
window:Home(); assert(page.Visible and not otherPage.Visible)
UserInputService.InputBegan:Fire({KeyCode=Enum.KeyCode.RightShift}, false)
assert(main.Visible == false and gui:FindFirstChild("TextButton").Visible == true)
UserInputService.InputBegan:Fire({KeyCode=Enum.KeyCode.RightShift}, false)
assert(main.Visible == true)
local uiScale = assert(findName(main,"UIScale","UIScale"))
window:SetScale(1); assert(math.abs(uiScale.Scale - 780/830) < 0.0001)
camera.ViewportSize = {X=400,Y=600}; assert(math.abs(uiScale.Scale - 380/830) < 0.0001)
local replacementCamera = Instance.new("Camera"); replacementCamera.ViewportSize = {X=800,Y=600}
Workspace.CurrentCamera = replacementCamera; assert(math.abs(uiScale.Scale - 780/830) < 0.0001)
camera.ViewportSize = {X=200,Y=600}; assert(math.abs(uiScale.Scale - 780/830) < 0.0001)
window:Center(); window:SetSmoke(false); window:Home(); tab:Select()
UI:Notify({Title="Test", Content="OK"})
gui:Destroy()
assert(not RunService.RenderStepped.listeners[1].connection.Connected)
print("UI compatibility mock: PASS")
