local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local SurvivalConfig = require(game.ReplicatedStorage.Shared.SurvivalConfig)
local playerGui = player:WaitForChild("PlayerGui", 10)

if not playerGui then
    return
end

local existingGui = playerGui:FindFirstChild("SurvivalUI")
if existingGui then
    existingGui:Destroy()
end

local survivalFolder = ReplicatedStorage:WaitForChild("Survival", 15)
if not survivalFolder then
    return
end

local craftRequest = survivalFolder:WaitForChild("CraftRequest", 5)
local requestStats = survivalFolder:WaitForChild("RequestStats", 5)
local statsUpdated = survivalFolder:WaitForChild("StatsUpdated", 5)
local notify = survivalFolder:WaitForChild("Notify", 5)

if not craftRequest or not requestStats or not statsUpdated or not notify then
    return
end

local gui = Instance.new("ScreenGui")
gui.Name = "SurvivalUI"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local function addCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
end

local function createLabel(parent, name, text, position, size)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Text = text
    label.Position = position
    label.Size = size
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextSize = 16
    label.Font = Enum.Font.Gotham
    label.Parent = parent
    return label
end

local function createBar(parent, name, position, color)
    local bar = Instance.new("Frame")
    bar.Name = name
    bar.Position = position
    bar.Size = UDim2.fromOffset(260, 10)
    bar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    bar.Parent = parent
    addCorner(bar, 4)

    local fill = Instance.new("Frame")
    fill.Name = "Fill"
    fill.Size = UDim2.fromScale(1, 1)
    fill.BackgroundColor3 = color
    fill.Parent = bar
    addCorner(fill, 4)
    return fill
end

local frame = Instance.new("Frame")
frame.Name = "StatsFrame"
frame.Position = UDim2.fromOffset(10, 10)
frame.Size = UDim2.fromOffset(280, 340)
frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
frame.BackgroundTransparency = 0.2
frame.Parent = gui
addCorner(frame, 8)

local healthLabel = createLabel(frame, "HealthLabel", "Health: 100/100", UDim2.fromOffset(10, 10), UDim2.fromOffset(260, 20))
local healthFill = createBar(frame, "HealthBar", UDim2.fromOffset(10, 35), Color3.fromRGB(80, 200, 120))
local hungerLabel = createLabel(frame, "HungerLabel", "Hunger: 100/100", UDim2.fromOffset(10, 55), UDim2.fromOffset(260, 20))
local hungerFill = createBar(frame, "HungerBar", UDim2.fromOffset(10, 80), Color3.fromRGB(240, 180, 60))
local inventoryLabel = createLabel(frame, "InventoryLabel", "Wood: 0 | Stone: 0 | Food: 0", UDim2.fromOffset(10, 105), UDim2.fromOffset(260, 40))
inventoryLabel.TextWrapped = true
local notificationLabel = createLabel(frame, "NotificationLabel", "", UDim2.fromOffset(10, 150), UDim2.fromOffset(260, 40))
notificationLabel.TextWrapped = true
createLabel(frame, "ControlsLabel", "Hold prompts to gather or attack.", UDim2.fromOffset(10, 195), UDim2.fromOffset(260, 20))

local function formatCost(cost)
    local parts = {}
    for resource, amount in pairs(cost) do
        table.insert(parts, amount .. " " .. resource)
    end
    table.sort(parts)
    return table.concat(parts, ", ")
end

for index, recipe in ipairs(SurvivalConfig.Recipes) do
    local button = Instance.new("TextButton")
    button.Name = recipe.Name .. "Button"
    button.Position = UDim2.fromOffset(10, 220 + (index - 1) * 35)
    button.Size = UDim2.fromOffset(260, 30)
    button.Text = "Craft " .. recipe.Name .. " (" .. formatCost(recipe.Cost) .. ")"
    button.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 14
    button.Font = Enum.Font.Gotham
    button.Parent = frame
    addCorner(button, 6)
    button.Activated:Connect(function()
        craftRequest:FireServer(recipe.Name)
    end)
end

statsUpdated.OnClientEvent:Connect(function(data)
    healthLabel.Text = "Health: " .. data.Health .. "/" .. data.MaxHealth
    healthFill.Size = UDim2.fromScale(math.clamp(data.Health / data.MaxHealth, 0, 1), 1)
    hungerLabel.Text = "Hunger: " .. data.Hunger .. "/" .. data.MaxHunger
    hungerFill.Size = UDim2.fromScale(math.clamp(data.Hunger / data.MaxHunger, 0, 1), 1)
    inventoryLabel.Text = "Wood: " .. data.Wood .. " | Stone: " .. data.Stone .. " | Food: " .. data.Food
end)

local notificationVersion = 0
notify.OnClientEvent:Connect(function(message)
    notificationVersion = notificationVersion + 1
    local version = notificationVersion
    notificationLabel.Text = message
    task.delay(3, function()
        if version == notificationVersion then
            notificationLabel.Text = ""
        end
    end)
end)

requestStats:FireServer()
