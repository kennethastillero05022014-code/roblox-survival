local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

local GameConfig = require(game.ReplicatedStorage.Shared.GameConfig)

local cooldowns = {}

local ServerManager = {}

local function getServer(serverName)
    for _, server in ipairs(GameConfig.Servers) do
        if server.Name == serverName then
            return server
        end
    end
    return nil
end

local function canTeleport(player)
    local now = os.time()
    local availableAt = cooldowns[player.UserId] or 0
    if now < availableAt then
        return false, math.ceil(availableAt - now)
    end
    return true
end

local function teleport(player, placeId, destinationName)
    if placeId == 0 then
        return false, destinationName .. " place ID is not configured."
    end

    local allowed, remaining = canTeleport(player)
    if not allowed then
        return false, "Please wait " .. remaining .. " seconds."
    end

    cooldowns[player.UserId] = os.time() + GameConfig.TeleportCooldownSeconds

    local success, result = pcall(function()
        TeleportService:TeleportAsync(placeId, { player })
    end)

    if not success or result == false then
        cooldowns[player.UserId] = nil
        return false, "Teleport failed: " .. tostring(result)
    end

    return true
end

function ServerManager.teleportToServer(player, serverName)
    if not player then
        return false, "Player is required."
    end

    local server = getServer(serverName)
    if not server then
        return false, "Unknown server: " .. tostring(serverName)
    end

    return teleport(player, server.PlaceId, server.Name)
end

function ServerManager.teleportToLobby(player)
    if not player then
        return false, "Player is required."
    end

    return teleport(player, GameConfig.LobbyPlaceId, "Lobby")
end

Players.PlayerRemoving:Connect(function(player)
    cooldowns[player.UserId] = nil
end)

return ServerManager
