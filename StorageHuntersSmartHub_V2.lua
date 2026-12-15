-- Storage Hunters Smart Hub V2 | Manual auction calculator
-- Standalone LocalScript for Roblox Studio; no external requests or game data changes.
local player = game:GetService("Players").LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("StorageSmartHub")
if old then old:Destroy() end

local function number(text)
    local n = tonumber(text)
    if not n or n ~= n or n == math.huge or n == -math.huge then return nil end
    return n
end

local function evaluate(value, bid, costs, target)
    if not value or not bid or not costs or not target or value <= 0 or bid < 0 or costs < 0 or target < 0 or target > 100 then
        return nil
    end
    local profit = value - bid - costs
    local margin = profit / value * 100
    local ceiling = value * (1 - target / 100) - costs
    local maxBid = math.floor(ceiling + 0.0000001)
    return profit, margin, maxBid, bid <= maxBid
end

local gui = Instance.new("ScreenGui")
gui.Name = "StorageSmartHub"
gui.ResetOnSpawn = false
gui.Parent = pg
local frame = Instance.new("Frame", gui)
frame.Name = "Panel"
frame.Size = UDim2.fromOffset(310, 340)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
Instance.new("UICorner", frame)
local scale = Instance.new("UIScale", frame)
local camera = workspace.CurrentCamera
local function resize()
    if camera then
        scale.Scale = math.min(1, camera.ViewportSize.X / 330, camera.ViewportSize.Y / 400)
    end
end
resize()
if camera then
    local connection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
    gui.Destroying:Connect(function() connection:Disconnect() end)
end

local function create(class, name, txt, x, y, w, h)
    local obj = Instance.new(class, frame)
    obj.Name = name
    obj.Size = UDim2.fromOffset(w, h)
    obj.Position = UDim2.fromOffset(x, y)
    obj.BackgroundColor3 = Color3.fromRGB(38, 42, 55)
    obj.TextColor3 = Color3.fromRGB(245, 245, 250)
    obj.Font = Enum.Font.GothamBold
    obj.TextSize = 14
    obj.Text = txt
    Instance.new("UICorner", obj)
    return obj
end
local title = create("TextLabel", "Title", "STORAGE HUNTERS | V2", 12, 10, 286, 32)
local function field(name, label, default, y)
    local l = create("TextLabel", name .. "Label", label, 12, y, 140, 32)
    l.BackgroundTransparency = 1
    l.TextSize = 12
    local box = create("TextBox", name, default, 156, y, 142, 32)
    box.PlaceholderText = "0"
    box.ClearTextOnFocus = false
    return box
end
local value = field("Value", "Estimated sale value", "", 50)
local bid = field("Bid", "Current bid", "", 87)
local costs = field("Costs", "Extra costs", "0", 124)
local target = field("Target", "Target margin %", "25", 161)
local calculate = create("TextButton", "Calculate", "CALCULATE", 12, 201, 188, 35)
calculate.BackgroundColor3 = Color3.fromRGB(40, 110, 220)
local reset = create("TextButton", "Reset", "RESET", 208, 201, 90, 35)
local result = create("TextLabel", "Result", "Enter values to begin.", 12, 244, 286, 84)
result.TextWrapped = true
result.TextSize = 13

calculate.Activated:Connect(function()
    local profit, margin, maxBid, good = evaluate(number(value.Text), number(bid.Text), number(costs.Text), number(target.Text))
    if not profit or profit == math.huge or profit == -math.huge or margin == math.huge or margin == -math.huge then
        result.Text = "Invalid numbers. Sale > 0; costs and bid >= 0; margin 0-100%."
        return
    end
    local maxText = maxBid < 0 and "None" or string.format("$%.0f", maxBid)
    result.Text = string.format("Profit: $%.2f | Margin: %.1f%%\nMax whole-dollar bid: %s\n%s", profit, margin, maxText, good and "MEETS TARGET" or "SKIP / BELOW TARGET")
end)
reset.Activated:Connect(function()
    value.Text = ""
    bid.Text = ""
    costs.Text = "0"
    target.Text = "25"
    result.Text = "Enter values to begin."
end)
local toggle = Instance.new("TextButton", gui)
toggle.Name = "Toggle"
toggle.Size = UDim2.fromOffset(65, 40)
toggle.Position = UDim2.new(0, 10, 0.4, 0)
toggle.Text = "HUB"
toggle.Font = Enum.Font.GothamBold
toggle.BackgroundColor3 = Color3.fromRGB(35, 100, 220)
toggle.TextColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", toggle)
toggle.Activated:Connect(function() frame.Visible = not frame.Visible end)
