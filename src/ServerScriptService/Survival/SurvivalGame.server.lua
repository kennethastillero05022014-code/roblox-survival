local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local GameConfig = require(game.ReplicatedStorage.Shared.GameConfig)
local SurvivalConfig = require(game.ReplicatedStorage.Shared.SurvivalConfig)

local currentServer
for _, server in ipairs(GameConfig.Servers) do
    if server.PlaceId ~= 0 and server.PlaceId == game.PlaceId then
        currentServer = server
        break
    end
end

if not currentServer then
    return
end

local PlayerStats = require(script.Parent.PlayerStats)
local EnvironmentBuilder = require(script.Parent.EnvironmentBuilder)

local survivalFolder = ReplicatedStorage:FindFirstChild("Survival")
if not survivalFolder then
    survivalFolder = Instance.new("Folder")
    survivalFolder.Name = "Survival"
    survivalFolder.Parent = ReplicatedStorage
end

if survivalFolder:GetAttribute("GameRunning") then
    return
end
survivalFolder:SetAttribute("GameRunning", true)

local function ensureRemote(name, className)
    local remote = survivalFolder:FindFirstChild(name)
    if remote then
        return remote
    end

    remote = Instance.new(className)
    remote.Name = name
    remote.Parent = survivalFolder
    return remote
end

local craftRequest = ensureRemote("CraftRequest", "RemoteEvent")
local requestStats = ensureRemote("RequestStats", "RemoteEvent")
local statsUpdated = ensureRemote("StatsUpdated", "RemoteEvent")
local notify = ensureRemote("Notify", "RemoteEvent")

local deadPlayers = {}
local connectedPlayers = {}
local gatherCooldowns = {}
local attackCooldowns = {}
local enemies = {}

local function sendStats(player)
    statsUpdated:FireClient(player, PlayerStats.snapshot(player))
end

local function notifyPlayer(player, message)
    notify:FireClient(player, message)
end

if not requestStats:GetAttribute("SurvivalConnected") then
    requestStats:SetAttribute("SurvivalConnected", true)
    requestStats.OnServerEvent:Connect(function(player)
        sendStats(player)
    end)
end

local function handleDeath(player)
    if deadPlayers[player.UserId] then
        return
    end

    deadPlayers[player.UserId] = true
    notifyPlayer(player, "You died. Respawning...")
end

local function setupCharacter(player, character)
    task.spawn(function()
        local humanoid = character:WaitForChild("Humanoid", 5)
        if not humanoid or not character.Parent then
            return
        end

        humanoid.MaxHealth = SurvivalConfig.MaxHealth
        local state = PlayerStats.get(player)
        humanoid.Health = state.Health > 0 and state.Health or SurvivalConfig.MaxHealth

        if not humanoid:GetAttribute("SurvivalConnected") then
            humanoid:SetAttribute("SurvivalConnected", true)
            humanoid.HealthChanged:Connect(function(health)
                local currentState = PlayerStats.get(player)
                if currentState.Health ~= health then
                    currentState.Health = health
                    sendStats(player)
                end
                if health <= 0 then
                    handleDeath(player)
                end
            end)
        end

        sendStats(player)
    end)
end

local function setupPlayer(player)
    if connectedPlayers[player.UserId] then
        return
    end
    connectedPlayers[player.UserId] = true

    player.CharacterAdded:Connect(function(character)
        if deadPlayers[player.UserId] then
            PlayerStats.reset(player)
            deadPlayers[player.UserId] = nil
        end
        setupCharacter(player, character)
        sendStats(player)
    end)

    if player.Character then
        setupCharacter(player, player.Character)
    end

    PlayerStats.get(player)
    sendStats(player)
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in ipairs(Players:GetPlayers()) do
    setupPlayer(player)
end

Players.PlayerRemoving:Connect(function(player)
    deadPlayers[player.UserId] = nil
    connectedPlayers[player.UserId] = nil
    gatherCooldowns[player.UserId] = nil
    attackCooldowns[player.UserId] = nil
end)

local function getRecipe(recipeName)
    for _, recipe in ipairs(SurvivalConfig.Recipes) do
        if recipe.Name == recipeName then
            return recipe
        end
    end
    return nil
end

if not craftRequest:GetAttribute("SurvivalConnected") then
    craftRequest:SetAttribute("SurvivalConnected", true)
    craftRequest.OnServerEvent:Connect(function(player, recipeName)
        if deadPlayers[player.UserId] then
            return
        end

        local recipe = getRecipe(recipeName)
        if not recipe then
            notifyPlayer(player, "Unknown recipe.")
            return
        end

        local alreadyOwnsTool = false
        if recipe.Name == "Axe" then
            alreadyOwnsTool = PlayerStats.hasTool(player, "Axe")
        elseif recipe.Name == "Pickaxe" then
            alreadyOwnsTool = PlayerStats.hasTool(player, "Pickaxe")
        end

        if alreadyOwnsTool then
            notifyPlayer(player, "You already own " .. recipe.Name .. ".")
            return
        end

        if not PlayerStats.pay(player, recipe.Cost) then
            notifyPlayer(player, "Not enough resources.")
            return
        end
        if recipe.Name == "Healing Meal" then
            PlayerStats.changeHealth(player, 25)
            PlayerStats.changeHunger(player, 25)
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.Health = PlayerStats.get(player).Health
            end
        else
            PlayerStats.setTool(player, recipe.Name)
        end

        sendStats(player)
        notifyPlayer(player, "Crafted " .. recipe.Name .. ".")
    end)
end

local resourcesFolder = EnvironmentBuilder.ensureFolder(Workspace, "SurvivalResources_" .. currentServer.Name)
local resourceNodes = {
    {
        Name = "TreeWest",
        Resource = "Wood",
        Amount = 3,
        Position = Vector3.new(-12, 2, -8),
        Size = Vector3.new(3, 4, 3),
        Color = Color3.fromRGB(80, 140, 60),
    },
    {
        Name = "TreeEast",
        Resource = "Wood",
        Amount = 3,
        Position = Vector3.new(12, 2, -8),
        Size = Vector3.new(3, 4, 3),
        Color = Color3.fromRGB(80, 140, 60),
    },
    {
        Name = "RockWest",
        Resource = "Stone",
        Amount = 2,
        Position = Vector3.new(-12, 1, 8),
        Size = Vector3.new(3, 2, 3),
        Color = Color3.fromRGB(120, 120, 120),
    },
    {
        Name = "RockEast",
        Resource = "Stone",
        Amount = 2,
        Position = Vector3.new(12, 1, 8),
        Size = Vector3.new(3, 2, 3),
        Color = Color3.fromRGB(120, 120, 120),
    },
    {
        Name = "BushNorth",
        Resource = "Food",
        Amount = 2,
        Position = Vector3.new(0, 1, -12),
        Size = Vector3.new(3, 2, 3),
        Color = Color3.fromRGB(200, 80, 120),
    },
    {
        Name = "BushSouth",
        Resource = "Food",
        Amount = 2,
        Position = Vector3.new(0, 1, 12),
        Size = Vector3.new(3, 2, 3),
        Color = Color3.fromRGB(200, 80, 120),
    },
}

for _, definition in ipairs(resourceNodes) do
    local nodeName = definition.Name
    local resourceName = definition.Resource
    local baseAmount = definition.Amount
    local nodePart = EnvironmentBuilder.ensurePart(
        resourcesFolder,
        nodeName,
        definition.Position,
        definition.Size,
        definition.Color
    )
    local prompt = EnvironmentBuilder.ensurePrompt(nodePart, "GatherPrompt", "Gather " .. resourceName)

    if not prompt:GetAttribute("SurvivalConnected") then
        prompt:SetAttribute("SurvivalConnected", true)
        prompt.PromptTriggered:Connect(function(player)
            task.spawn(function()
                if deadPlayers[player.UserId] then
                    return
                end

                local now = os.time()
                if now - (gatherCooldowns[player.UserId] or 0) < SurvivalConfig.GatherCooldownSeconds then
                    return
                end

                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")
                if not root then
                    return
                end

                if (root.Position - nodePart.Position).Magnitude > 12 then
                    notifyPlayer(player, "Move closer to gather.")
                    return
                end

                gatherCooldowns[player.UserId] = now
                local amount = baseAmount
                if resourceName == "Wood" and PlayerStats.hasTool(player, "Axe") then
                    amount = amount * 2
                elseif resourceName == "Stone" and PlayerStats.hasTool(player, "Pickaxe") then
                    amount = amount * 2
                end

                PlayerStats.addResource(player, resourceName, amount)
                sendStats(player)
                notifyPlayer(player, "Gathered " .. amount .. " " .. resourceName .. ".")
            end)
        end)
    end
end

local enemiesFolder = EnvironmentBuilder.ensureFolder(Workspace, "SurvivalEnemies_" .. currentServer.Name)

local function removeEnemy(enemy)
    for index, value in ipairs(enemies) do
        if value == enemy then
            table.remove(enemies, index)
            break
        end
    end
end

local function updateEnemyColor(enemy)
    local health = enemy:GetAttribute("Health") or 0
    local ratio = health / SurvivalConfig.Enemy.MaxHealth
    if ratio > 0.5 then
        enemy.Color = Color3.fromRGB(200, 80, 80)
    else
        enemy.Color = Color3.fromRGB(255, 140, 40)
    end
end

local spawnEnemy
local handleEnemyDeath

handleEnemyDeath = function(enemy)
    if not enemy.Parent then
        return
    end

    local attackerName = enemy:GetAttribute("LastAttacker")
    local player = attackerName and Players:FindFirstChild(attackerName)
    if player then
        PlayerStats.addResource(player, "Food", 5)
        sendStats(player)
        notifyPlayer(player, "Defeated an enemy: +5 Food.")
    end

    local position = enemy.Position
    removeEnemy(enemy)
    enemy:Destroy()
    task.delay(SurvivalConfig.Enemy.RespawnSeconds, function()
        spawnEnemy(position)
    end)
end

spawnEnemy = function(position)
    local enemy = Instance.new("Part")
    enemy.Name = "Enemy"
    enemy.Size = Vector3.new(3, 4, 3)
    enemy.Position = position
    enemy.Color = Color3.fromRGB(200, 80, 80)
    enemy.Material = Enum.Material.SmoothPlastic
    enemy.Anchored = true
    enemy.CanCollide = false
    enemy.Parent = enemiesFolder
    enemy:SetAttribute("Health", SurvivalConfig.Enemy.MaxHealth)
    table.insert(enemies, enemy)

    local prompt = EnvironmentBuilder.ensurePrompt(enemy, "AttackPrompt", "Attack Enemy")
    prompt.PromptTriggered:Connect(function(player)
        task.spawn(function()
            if deadPlayers[player.UserId] or not enemy.Parent then
                return
            end

            local health = enemy:GetAttribute("Health") or 0
            if health <= 0 then
                return
            end

            local now = os.time()
            if now - (attackCooldowns[player.UserId] or 0) < SurvivalConfig.AttackCooldownSeconds then
                return
            end

            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if not root then
                return
            end

            if (root.Position - enemy.Position).Magnitude > 10 then
                notifyPlayer(player, "Move closer to attack.")
                return
            end

            attackCooldowns[player.UserId] = now
            enemy:SetAttribute("LastAttacker", player.Name)
            local newHealth = health - SurvivalConfig.PlayerAttackDamage
            enemy:SetAttribute("Health", newHealth)
            updateEnemyColor(enemy)

            if newHealth <= 0 then
                handleEnemyDeath(enemy)
            end
        end)
    end)

    return enemy
end

local enemySpawns = {
    Vector3.new(-6, 2, 0),
    Vector3.new(0, 2, -6),
}
for _, position in ipairs(enemySpawns) do
    spawnEnemy(position)
end

local function enemyLoop()
    while true do
        task.wait(0.5)
        for _, enemy in ipairs(table.clone(enemies)) do
            if enemy.Parent then
                local health = enemy:GetAttribute("Health") or 0
                if health > 0 then
                    local nearestPlayer
                    local nearestRoot
                    local nearestDistance

                    for _, player in ipairs(Players:GetPlayers()) do
                        if not deadPlayers[player.UserId] then
                            local character = player.Character
                            local root = character and character:FindFirstChild("HumanoidRootPart")
                            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                            if root and humanoid and humanoid.Health > 0 then
                                local distance = (enemy.Position - root.Position).Magnitude
                                if not nearestDistance or distance < nearestDistance then
                                    nearestPlayer = player
                                    nearestRoot = root
                                    nearestDistance = distance
                                end
                            end
                        end
                    end

                    if nearestPlayer and nearestRoot.Parent and nearestDistance <= SurvivalConfig.Enemy.AggroRange then
                        if nearestDistance > SurvivalConfig.Enemy.AttackRange then
                            local direction = (nearestRoot.Position - enemy.Position).Unit
                            local movement = math.min(
                                SurvivalConfig.Enemy.Speed * 0.5,
                                nearestDistance - SurvivalConfig.Enemy.AttackRange
                            )
                            local newPosition = enemy.Position + direction * movement
                            enemy.Position = Vector3.new(newPosition.X, 2, newPosition.Z)
                        else
                            local now = os.time()
                            local lastAttack = enemy:GetAttribute("LastAttack") or 0
                            if now - lastAttack >= SurvivalConfig.Enemy.AttackIntervalSeconds then
                                enemy:SetAttribute("LastAttack", now)
                                local character = nearestPlayer.Character
                                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                                if humanoid then
                                    humanoid:TakeDamage(SurvivalConfig.Enemy.Damage)
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

local function survivalLoop()
    while true do
        task.wait(SurvivalConfig.HungerTickSeconds)
        for _, player in ipairs(Players:GetPlayers()) do
            if not deadPlayers[player.UserId] then
                local state = PlayerStats.get(player)
                if state.Health > 0 then
                    state.Hunger = math.max(0, state.Hunger - SurvivalConfig.HungerDrainPerTick)
                    if state.Hunger == 0 then
                        PlayerStats.changeHealth(player, -SurvivalConfig.StarvationDamagePerTick)
                    elseif state.Hunger > 50 and state.Health < SurvivalConfig.MaxHealth then
                        PlayerStats.changeHealth(player, SurvivalConfig.HealthRegenPerTick)
                    end

                    local character = player.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        humanoid.Health = PlayerStats.get(player).Health
                    end

                    sendStats(player)
                    if PlayerStats.get(player).Health <= 0 then
                        handleDeath(player)
                    end
                end
            end
        end
    end
end

task.spawn(survivalLoop)
task.spawn(enemyLoop)
