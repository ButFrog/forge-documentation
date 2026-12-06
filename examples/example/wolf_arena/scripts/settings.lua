-- Wolf Arena's numbers in one place, so they are easy to tune.

return {
    WOLF = "ch223000_00",   -- the game's wolf

    -- wolves per wave for one player (each extra player adds one)
    WAVES = { 3, 5, 7 },

    LEADER_NAME = "Old Greyfang",
    LEADER_HP = 6000,       -- per player
    LEADER_ATTACK = 300,

    WAVE_GOLD = 200,
    LEADER_GOLD = 1000,
    PAUSE = 5,              -- seconds between steps

    -- A character below this level (a new one, or after Reset progress) gets
    -- it, and the Fighter's starter set below. Characters start as level 1
    -- Fighters with nothing but the basics: too weak for a pack of wolves.
    START_LEVEL = 20,
    -- equipment slot -> game item id
    -- (slots: 0 weapon, 1 off-hand, 2 head, 3 body, 4 legs, 5 cloak)
    STARTER_GEAR = {
        [0] = 1003,   -- Broadsword
        [1] = 2202,   -- Feather-Light Pelta
        [2] = 4007,   -- Iron Helm
        [3] = 5004,   -- Plate Armor
        [4] = 6004,   -- Patroller Knee Guards
    },

    -- our own items (items/<name>.json) go by their file names
    HELM = "packhunter_helm",   -- everyone gets one when the leader falls

    -- loot tables; authority.lua hands these to DD2gether as M.loot
    LOOT = {
        tables = {
            -- the leader's body: one roll for every player, so each finds
            -- their own Greyfang's Fang (items/greyfangs_fang.json)
            leader = { min = 1, per_player = true, pool = { { item = "greyfangs_fang" } } },
        },
    },

    -- the start circle in front of the spawn
    CIRCLE = {
        pos = { x = 685.10, y = 74.70, z = 2053.89 },
        radius = 4,
        color = 0xFFA040FF,
        label = "Start",
    },

    -- where wolves appear (the arena floor)
    SPOTS = {
        { x = 715.00, y = 73.52, z = 2002.84 },
        { x = 703.90, y = 73.63, z = 2002.90 },
        { x = 693.58, y = 73.68, z = 1994.18 },
        { x = 682.74, y = 73.92, z = 1996.98 },
        { x = 673.48, y = 73.72, z = 1997.32 },
    },
    LEADER_SPOT = { x = 704.23, y = 73.71, z = 1994.96 },
}
