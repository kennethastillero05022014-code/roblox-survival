local Players = game:GetService("Players")

local SurvivalConfig = require(game.ReplicatedStorage.Shared.SurvivalConfig)

local states = {}

local PlayerStats = {}

local function createState()
    return {
        Health = SurvivalConfig.MaxHealth,
        Hunger = SurvivalConfig.MaxHunger,
        Wood = 0,
        Stone = 0,
        Food = 0,
        Axe = false,
        Pickaxe = false,
    }
end

function PlayerStats.get(player)
    if not states[player.UserId] then
        states[player.UserId] = createState()
    end
    return states[player.UserId]
end

function PlayerStats.reset(player)
    states[player.UserId] = createState()
    return states[player.UserId]
end

function PlayerStats.snapshot(player)
    local state = PlayerStats.get(player)
    return {
        Health = state.Health,
        MaxHealth = SurvivalConfig.MaxHealth,
        Hunger = state.Hunger,
        MaxHunger = SurvivalConfig.MaxHunger,
        Wood = state.Wood,
        Stone = state.Stone,
        Food = state.Food,
        Axe = state.Axe,
        Pickaxe = state.Pickaxe,
    }
end

function PlayerStats.addResource(player, resource, amount)
    if resource ~= "Wood" and resource ~= "Stone" and resource ~= "Food" then
        return false
    end

    local state = PlayerStats.get(player)
    state[resource] = math.min(state[resource] + amount, 999)
    return true
end

function PlayerStats.canAfford(player, cost)
    local state = PlayerStats.get(player)
    for resource, amount in pairs(cost) do
        if (state[resource] or 0) < amount then
            return false
        end
    end
    return true
end

function PlayerStats.pay(player, cost)
    if not PlayerStats.canAfford(player, cost) then
        return false
    end

    local state = PlayerStats.get(player)
    for resource, amount in pairs(cost) do
        state[resource] = state[resource] - amount
    end
    return true
end

function PlayerStats.setTool(player, tool)
    if tool ~= "Axe" and tool ~= "Pickaxe" then
        return false
    end

    PlayerStats.get(player)[tool] = true
    return true
end

function PlayerStats.hasTool(player, tool)
    return PlayerStats.get(player)[tool] == true
end

function PlayerStats.changeHealth(player, amount)
    local state = PlayerStats.get(player)
    state.Health = math.clamp(state.Health + amount, 0, SurvivalConfig.MaxHealth)
    return state.Health
end

function PlayerStats.changeHunger(player, amount)
    local state = PlayerStats.get(player)
    state.Hunger = math.clamp(state.Hunger + amount, 0, SurvivalConfig.MaxHunger)
    return state.Hunger
end

Players.PlayerRemoving:Connect(function(player)
    states[player.UserId] = nil
end)

return PlayerStats
