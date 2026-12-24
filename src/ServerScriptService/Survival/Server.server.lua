local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local GameConfig = require(game.ReplicatedStorage.Shared.GameConfig)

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

local ServerManager = require(script.Parent.ServerManager)
local EnvironmentBuilder = require(script.Parent.EnvironmentBuilder)

local serverFolder = EnvironmentBuilder.ensureFolder(Workspace, "SurvivalServer_" .. currentServer.Name)

EnvironmentBuilder.ensurePart(
    serverFolder,
    "ServerFloor",
    Vector3.new(0, -0.5, 0),
    Vector3.new(40, 1, 40),
    Color3.fromRGB(70, 70, 70)
)

local spawn = EnvironmentBuilder.ensurePart(
    serverFolder,
    currentServer.SpawnName,
    Vector3.new(0, 0.5, 0),
    Vector3.new(4, 1, 4),
    Color3.fromRGB(80, 255, 140)
)

local returnPad = EnvironmentBuilder.ensurePart(
    serverFolder,
    "LobbyReturnPad",
    Vector3.new(6, 0.5, 0),
    Vector3.new(4, 1, 4),
    Color3.fromRGB(240, 180, 60)
)

local returnPrompt = EnvironmentBuilder.ensurePrompt(returnPad, "ReturnPrompt", "Return to Lobby")
if not returnPrompt:GetAttribute("SurvivalConnected") then
    returnPrompt:SetAttribute("SurvivalConnected", true)
    returnPrompt.PromptTriggered:Connect(function(player)
        task.spawn(function()
            local success, message = ServerManager.teleportToLobby(player)
            if not success then
                warn(("[Server] %s could not return to lobby: %s"):format(player.Name, tostring(message)))
            end
        end)
    end)
end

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
