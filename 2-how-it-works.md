# How a mode works

## 1. Your rules run on the host

Only the player who hosts runs `authority.lua`. Everyone else's game just shows
what the host decides: the enemies, the windows, the quests.

That keeps things simple. There is one copy of your rules, one wave counter,
one truth. You never have to sync anything yourself.

## 2. DD2gether calls your functions

You don't write a main loop. You fill in the functions you need, and the
framework calls them:

| Function | When it runs |
|---|---|
| `on_start(api)` | The mode begins |
| `on_tick(api, dt)` | Every frame. `dt` is the seconds since the last one |
| `on_player_join(api, player)` | Someone joins while the mode runs |
| `on_player_leave(api, player)` | Someone leaves |
| `on_enemy_killed(api, kill)` | An enemy dies |
| `on_wipe(api)` | Every player is down at the same time |
| `on_summon(api, summon)` | One of your Forge enemies is about to summon helpers |
| `on_stop(api)` | The mode ends |
| `on_ui(api)` | The REFramework menu is open (for your own debug buttons) |

Leave out the ones you don't need. Every function gets `api` first: that's
your toolbox for everything else.

## 3. Show things through the api

Because your code only runs on the host, use the api to show things. Then every
player sees them:

- `api.ui` for windows, status lines, menus and cards
- `api.quests` for entries in the game's own journal
- `api.markers` for glowing circles on the ground

See [What players see](4-what-players-see.md).

## 4. Players start fresh

In a mode, everyone keeps their looks but starts as a **level 1 Fighter** with
nothing. Their story save is never touched.

Your mode decides how they grow: levels, gold, skills, gear. The host's
launcher remembers each player's character for your mode, so next time they
pick up where they left off. **Reset progress** on the mode's card wipes that.
See [Characters and rewards](5-characters.md).

## 5. Remembering things

While the mode runs, plain Lua variables are all you need.

To keep something **between sessions** (a best score, how many runs were
won), use `api.data`. The host's launcher saves it for you:

```lua
local records = api.data("records")
local best = records:get("best") or { wave = 0 }
if wave > best.wave then
    records:set("best", { wave = wave })
end
```

## Good habits

- **Check what spawns return.** `api.enemies.spawn` gives back an id, or `nil`
  and the reason. Log the reason, and you'll know at once why nothing appeared.
- **Use tags.** Tag your enemies (`tag = "wave"`), then count or clear them by
  tag.
- **Think about late joiners.** A window shown to `"all"` reaches the players
  who are there right now. Show it again in `on_player_join`.
- **Keep the numbers apart.** Put counts, gold and positions in their own file
  (`require("settings")` loads `scripts/settings.lua`). Tuning gets much easier.

**Next:** pick a topic from the [start page](README.md).
