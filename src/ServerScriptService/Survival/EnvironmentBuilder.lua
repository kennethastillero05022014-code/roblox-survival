local EnvironmentBuilder = {}

function EnvironmentBuilder.ensureFolder(parent, name)
    local existing = parent:FindFirstChild(name)
    if existing then
        return existing
    end

    local folder = Instance.new("Folder")
    folder.Name = name
    folder.Parent = parent
    return folder
end

function EnvironmentBuilder.ensurePart(parent, name, position, size, color)
    local existing = parent:FindFirstChild(name)
    if existing then
        return existing
    end

    local part = Instance.new("Part")
    part.Name = name
    part.Position = position
    part.Size = size
    part.Color = color
    part.Material = Enum.Material.SmoothPlastic
    part.Anchored = true
    part.Parent = parent
    return part
end

function EnvironmentBuilder.ensurePrompt(pad, promptName, actionText)
    local prompt = pad:FindFirstChild(promptName)
    if prompt then
        return prompt
    end

    prompt = Instance.new("ProximityPrompt")
    prompt.Name = promptName
    prompt.ActionText = actionText
    prompt.ObjectText = actionText
    prompt.HoldDuration = 0.5
    prompt.MaxActivationDistance = 12
    prompt.Parent = pad
    return prompt
end

function EnvironmentBuilder.moveCharacterToSpawn(character, spawn)
    task.spawn(function()
        local humanoid = character:WaitForChild("Humanoid", 5)
        if not humanoid or not character.Parent then
            return
        end

        local target = CFrame.new(spawn.Position + Vector3.new(0, spawn.Size.Y / 2 + 3, 0))
        character:PivotTo(target)
    end)
end

return EnvironmentBuilder
