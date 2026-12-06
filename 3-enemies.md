# Enemies

## Spawning

```lua
local id, reason = api.enemies.spawn("ch223000_00", { x = 704.2, y = 73.7, z = 1995.0 }, {
    tag = "wolves",
    aggro = true,
})
if not id then
    api.log.info("no wolf: " .. tostring(reason))
end
```

The first argument is **what** to spawn:

- a game enemy by its id, like `"ch220000_00"` (goblin) or `"ch223000_00"` (wolf):
  the [list of game enemies](reference/enemies.md) has them all,
- or one of **your own enemies** by the name you gave it in Forge Studio
  (see below).

The second is **where**, in world coordinates. Not sure where a spot is?
[Here's a trick](4-what-players-see.md#find-a-position).

The third is optional. The ones you'll use most:

| Option | What it does |
|---|---|
| `tag` | A label for counting and clearing (`"wave"`, `"boss"`) |
| `aggro = true` | Hunts the players right away, from any distance |
| `stats` | Its own numbers: `{ hp = 5000, attack = 300 }` |
| `name` | The name on its boss bar, for enemies that have one |
| `bounty` | XP for killing it. `0` gives none |
| `corpse_lifetime` | Seconds until the body disappears |
| `lifetime` | Seconds until it dies on its own |

All options are in the [api reference](reference/api.md#apienemies).

> **Good to know:** an enemy only appears while a player is within 180 m of
> where you spawned it. Further away it waits, and shows up as soon as someone
> comes close.

## Counting and clearing

```lua
api.enemies.count("wolves", "alive")      -- how many are still alive

for id in api.enemies.each("wolves") do   -- every wolf, alive or dead
    api.enemies.despawn(id)
end
```

"Are they all dead?" is usually the heart of a wave mode:

```lua
function M.on_tick(api, dt)
    if fighting and api.enemies.count("wolves", "alive") == 0 then
        fighting = false
        -- wave cleared: reward, pause, next wave...
    end
end
```

## When something dies

```lua
function M.on_enemy_killed(api, kill)
    if kill.tag == "boss" then
        api.log.info("the boss fell at " .. kill.pos.x .. ", " .. kill.pos.z)
    end
end
```

Kills already give the players XP, the game's amount for that enemy (or the
`bounty` you set). Use `on_enemy_killed` for anything extra. Everything in `kill` is
on [a kill](reference/objects.md#a-kill).

## Loot

In a mode, enemies drop nothing until you give them a loot table. Put your
tables in the table `authority.lua` returns, next to your callbacks:

```lua
M.loot = {
    tables = {
        wolf = { min = 0, max = 2, chance = 0.5, pool = {
            { item = 1, weight = 3 },             -- a game item, by its id
            { item = "ember_bow", weight = 1 },   -- one of your own items
        } },
    },
    enemies = {
        ch223000_00 = "wolf",   -- every wolf
        frost_wolf = "wolf",    -- your Forge enemy needs its own line
    },
}
```

Players search the body to get it. How a table rolls:

- First `min` items, always. Each one after that, up to `max`, needs a
  `chance` roll. The first miss ends it.
- Each item is one pick from `pool`; a higher `weight` comes up more often.
  `count = 3` or `count = { 1, 3 }` drops a stack.
- `per_player = true` rolls the table once for every player, and each gets
  their own.

Some more ways to use your tables:

```lua
-- this one enemy gets its own table
api.enemies.spawn("ch223000_00", spot, { name = "Old Greyfang", loot = "boss_chest" })

-- a table straight onto the ground, no body needed
api.loot.drop(spot, "boss_chest")

-- everything lying on the ground disappears (handy when a run ends)
api.loot.clear()
```

If a table has a mistake, the red error line tells you when the mode starts,
and the mode runs without loot. The full format is in the
[api reference](reference/api.md#loot-tables).

Game item ids are in the [list of game items](reference/items.md): every weapon
and armour piece with its id.

## Scaling with the party

`api.players.count()` tells you how many are playing. Two common patterns:

```lua
-- more enemies in a bigger party
local count = 3 + api.players.count()

-- a tougher boss in a bigger party
local stats = { hp = 6000 * api.players.count() }
```

## Your own enemies

Forge Studio lets you build enemies on top of the game's: new looks, new
moves, new attacks, summons. They're saved into your package's `enemies/`
folder, and you spawn them by their name:

```lua
api.enemies.spawn("frost_wolf", spot, { tag = "wave" })
```

To open the Studio, go to the launcher's **Forge Studio** tab, pick your
package and click **Open in Forge Studio**. In the game, **F2** opens and
closes the editor.

The [Forge Studio guide](https://docs.google.com/document/d/1Hw52dlra94rCfEGDffJ2l74J6DGXqZ7eLCc0OgBEwPI#heading=h.ywj848e01gk) shows how: making an
enemy, its moves, how it fights, its look, stats and summons.

### Summons

If one of your Forge enemies summons helpers, `on_summon` lets you decide how
many, for example by party size:

```lua
function M.on_summon(api, s)
    s.number = 1 + api.players.count()   -- helpers this time
    s.max_alive = 2 * s.number           -- at most this many at once
end
```

Set `s.number = 0` to stop a summon.
