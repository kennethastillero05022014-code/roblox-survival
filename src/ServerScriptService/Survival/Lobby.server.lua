local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local GameConfig = require(game.ReplicatedStorage.Shared.GameConfig)

if GameConfig.LobbyPlaceId == 0 or game.PlaceId ~= GameConfig.LobbyPlaceId then
    return
end

local ServerManager = require(script.Parent.ServerManager)
local EnvironmentBuilder = require(script.Parent.EnvironmentBuilder)

local lobbyFolder = EnvironmentBuilder.ensureFolder(Workspace, "SurvivalLobby")

EnvironmentBuilder.ensurePart(
    lobbyFolder,
    "LobbyFloor",
    Vector3.new(0, -0.5, 0),
    Vector3.new(40, 1, 40),
    Color3.fromRGB(70, 70, 70)
)

local spawn = EnvironmentBuilder.ensurePart(
    lobbyFolder,
    "LobbySpawn",
    Vector3.new(0, 0.5, 0),
    Vector3.new(4, 1, 4),
    Color3.fromRGB(80, 160, 255)
)

local function handlePlayer(player)
    player.CharacterAdded:Connect(function(character)
        EnvironmentBuilder.moveCharacterToSpawn(character, spawn)
    end)

    if player.Character then
        EnvironmentBuilder.moveCharacterToSpawn(player.Character, spawn)
    end
end

Players.PlayerAdded:Connect(handlePlayer)
for _, player in ipairs(Players:GetPlayers()) do
    handlePlayer(player)
end

for index, server in ipairs(GameConfig.Servers) do
    local x = (index % 2 == 0 and 1 or -1) * (6 + math.floor(index / 2) * 6)
    local pad = EnvironmentBuilder.ensurePart(
        lobbyFolder,
        server.Name .. "Pad",
        Vector3.new(x, 0.5, 6),
        Vector3.new(4, 1, 4),
        Color3.fromRGB(240, 180, 60)
    )
    local prompt = EnvironmentBuilder.ensurePrompt(pad, "TeleportPrompt", "Enter " .. server.Name)

    if not prompt:GetAttribute("SurvivalConnected") then
        prompt:SetAttribute("SurvivalConnected", true)
        prompt.PromptTriggered:Connect(function(player)
            task.spawn(function()
                local success, message = ServerManager.teleportToServer(player, server.Name)
                if not success then
                    warn(("[Lobby] %s could not enter %s: %s"):format(player.Name, server.Name, tostring(message)))
                end
            end)
        end)
    end
end
