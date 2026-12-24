# Roblox Survival

A Roblox survival game foundation with a generated lobby and teleportation to configurable server places.

## Included

- Lobby floor, spawn pad, and server selection pads.
- Survival and Hardcore server destinations.
- Return-to-lobby pads in server places.
- Character spawn positioning and a five-second teleport cooldown.
- Rojo project configuration.

## Setup

1. Create a Lobby place and one place for each server in `src/ReplicatedStorage/Shared/GameConfig.lua`.
2. Set `LobbyPlaceId` and each server's `PlaceId` to the Roblox place IDs.
3. Install [Rojo](https://rojo.io/) and sync `default.project.json` to each place.
4. Start Studio. The lobby script builds `Workspace.SurvivalLobby`; each server script builds its own `Workspace.SurvivalServer_<Name>` folder.

## Project structure

- `src/ReplicatedStorage/Shared/GameConfig.lua`: place IDs and server list.
- `src/ServerScriptService/Survival/ServerManager.lua`: validated teleportation and cooldowns.
- `src/ServerScriptService/Survival/EnvironmentBuilder.lua`: idempotent environment creation.
- `src/ServerScriptService/Survival/Lobby.server.lua`: lobby setup.
- `src/ServerScriptService/Survival/Server.server.lua`: server setup and return pads.

## Verification

JSON project validation and source checks are run locally. Roblox Studio runtime testing requires the place IDs and Rojo sync above.
