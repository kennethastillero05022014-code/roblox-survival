return {
    MaxHealth = 100,
    MaxHunger = 100,
    HungerTickSeconds = 5,
    HungerDrainPerTick = 1,
    StarvationDamagePerTick = 5,
    HealthRegenPerTick = 2,
    GatherCooldownSeconds = 2,
    AttackCooldownSeconds = 1,
    PlayerAttackDamage = 25,
    Recipes = {
        {
            Name = "Axe",
            Cost = { Wood = 10 },
            Description = "Doubles wood gathering.",
        },
        {
            Name = "Pickaxe",
            Cost = { Wood = 10, Stone = 5 },
            Description = "Doubles stone gathering.",
        },
        {
            Name = "Healing Meal",
            Cost = { Food = 5 },
            Description = "Restores health and hunger.",
        },
    },
    Enemy = {
        MaxHealth = 50,
        Damage = 5,
        Speed = 12,
        AggroRange = 30,
        AttackRange = 5,
        AttackIntervalSeconds = 2,
        RespawnSeconds = 10,
    },
}
