# What the api hands you

Your callbacks and some api calls give you tables: a player, an enemy, a
kill... This page lists the fields of each one. Anything not listed here is
DD2gether's insides and may change between versions.

The tables you build yourself (windows, quests, ground circles, loot tables,
level rules) are on the [api page](api.md).

- [A player](#a-player)
- [An enemy](#an-enemy)
- [A kill](#a-kill)
- [A summon](#a-summon)
- [A character](#a-character)
- [A window event](#a-window-event)

## A player

From `api.players.all()`, `get(pid)` and `me()`, and the `player` in
`on_player_join` and `on_player_leave`.

| Field | What it is |
|---|---|
| `pid` | The player's id (their SteamID, as text). Keep per-player things under it |
| `steam_name` | Their Steam name. Every player has one |
| `name` | Their Arisen's name, or `nil` when it isn't known |
| `alive` | `true` while their health is above 0 |
| `downed` | `true` while they're down, waiting for someone to help them up |
| `hp` | Their health from 0 to 1, a share of their full health. Can be `nil` |
| `pos` | Where they are, `{ x, y, z }` in world coordinates. Can be `nil` |
| `grounded` | `true` while they stand on the ground, `false` while jumping or falling |
| `me` | `true` on the host's own row |

Other players' rows update about once a second, with positions to 10 cm. The
host's own row is always up to date.

In `on_player_leave` you get the last row the host had of them.

## An enemy

From `api.enemies.get(id)`, and the second value of
`for id, enemy in api.enemies.each(tag)`.

| Field | What it is |
|---|---|
| `id` | Its id: the one you gave it, or one DD2gether made up |
| `type` | What you spawned: `"ch220000_00"` or your Forge enemy's id |
| `state` | `"alive"` or `"dead"` |
| `present` | `true` while its body is in the world (a player is within 180 m of its spawn point) |
| `pos` | Its spawn point, `{ x, y, z }`. Not where it is now |
| `tag`, `summon_tag`, `name`, `yaw`, `bounty`, `loot`, `aggro`, `persist` | What you spawned it with (see the [spawn options](api.md#apienemies)) |
| `stats` | The stats you gave it, or `nil` |
| `killer` | The `pid` of the player who killed it, or `nil` |
| `killed_at` | When it died, in real-world seconds (`os.time()`), or `nil` |

## A kill

The `kill` in `on_enemy_killed(api, kill)`.

| Field | What it is |
|---|---|
| `unit` | The enemy's id if your mode spawned it, else `nil` |
| `tag` | That enemy's tag, or `nil` |
| `name` | The game id of its body, like `"ch220000_00"`. For a Forge enemy, its base body's |
| `enemy` | The game's number for that body. You'll rarely need it |
| `pos` | Where it died, `{ x, y, z }` |
| `killer` | The `pid` of the player who killed it, or `nil` |
| `by_pawn` | `true` when that player's pawn made the kill |
| `xp` | The XP the kill was worth |
| `share` | The XP each of `players` got |
| `players` | The `pid`s of the players who got XP |

To know what kind of enemy one of yours was, look it up:
`api.enemies.get(kill.unit).type`.

## A summon

The `s` in `on_summon(api, s)`, before one of your Forge enemies summons. You
can change the last four fields.

| Field | What it is |
|---|---|
| `summoner` | `{ id, type, tag }` of the enemy that summons. All three are `nil` when it isn't one of your mode's enemies |
| `name` | The summon's name in Forge Studio, or `nil` for one inside a move |
| `enemy` | What it summons: a game id or one of your Forge enemies |
| `number` | How many it summons this time. `0` stops it |
| `max_alive` | The most it may have alive at once, or `nil` for no limit |
| `stats` | The helpers' stats (a copy of the summon's own). The enemy's own are `api.enemies.stats(s.enemy)` |
| `corpse_lifetime` | Seconds until a helper's body goes after it dies, or `nil` (it stays) |

`number` must be a whole number from 0, `max_alive` a whole number from 1,
and `corpse_lifetime` above 0. A wrong value cancels the summon and shows the
red error line.

## A character

From `api.characters.get(pid)`. It's a copy: changing it changes nothing. Use
the [api.characters calls](api.md#apicharacters) for that.

| Field | What it is |
|---|---|
| `level` | Their level |
| `exp` | XP gathered towards the next level |
| `job` | Their vocation: `1` to `10`, or a custom vocation's id (see [set_vocation](api.md#apicharacters)) |
| `job_xp` | XP per vocation: `{ [job] = xp }` |
| `job_points` | Discipline Points they can spend |
| `unlocked` | The vocations they may switch to: `{ [vocation] = true }`, the game's by number (`[1]` the Fighter), yours and your libraries' by id |
| `gold`, `rift_crystals` | Their money |
| `items` | `{ arisen = { [item] = count }, warehouse = { [item] = count } }`: what they carry and what's in storage |
| `equipment` | What they wear: `{ [slot] = item }`. Slots: `0` weapon, `1` off-hand, `2` head, `3` body, `4` legs, `5` cloak, `6` and `7` the two rings |
| `custom_skills` | The weapon skills they know: `{ [skill] = level }` |
| `core_skills` | `{ [skill] = true }` |
| `augments` | `{ [augment] = true }` |
| `equipped_skills` | Per vocation, the skill in each of its 6 slots: `{ [job] = { skill, ... } }` |
| `equipped_augments` | Per vocation, the augment in each of its 7 slots |
| `bonus_stats` | What `add_bonus_stats` added: a list of `{ tag, stats }` |

Items are game item ids, and your own items their file names:
`{ [1003] = 1, greyfangs_fang = 1 }`. The same goes for `equipment`.

## A window event

The `event` in `api.ui.on(id, function(pid, event) ... end)`. `pid` is the
player who did it.

| Field | What it is |
|---|---|
| `element` | The `id` of the button, list, cards or tabs they used |
| `value` | For a list, cards or tabs: the `id` of the option, card or tab they picked |
| `closed` | `true` when they closed a `closable` window. It's already gone when you hear it |
