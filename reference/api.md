# The api

Every function in your `authority.lua` gets `api` as its first argument. This
page lists everything in it. Anything not listed here is part of DD2gether's
insides and may change between versions.

Your client scripts get a smaller `api` on every player's game: see
[the client half](#the-client-half).

Calls that can fail return `nil` and a reason, so you can log what went wrong.
The tables the api gives you (a player, an enemy, a kill...) are on
[What the api hands you](objects.md).

- [Callbacks](#callbacks)
- [Loot tables](#loot-tables)
- [Level rules](#level-rules)
- [api.enemies](#apienemies)
- [api.loot](#apiloot)
- [api.players](#apiplayers)
- [api.characters](#apicharacters)
- [api.ui](#apiui)
- [api.quests](#apiquests)
- [api.markers](#apimarkers)
- [api.sounds](#apisounds)
- [api.maps](#apimaps)
- [api.gimmicks](#apigimmicks)
- [api.world](#apiworld)
- [api.timer](#apitimer)
- [api.data](#apidata)
- [api.state](#apistate)
- [api.net](#apinet)
- [api.mailbox](#apimailbox)
- [api.hud](#apihud)
- [api.log, api.session, api.authority](#odds-and-ends)
- [The client half](#the-client-half)

## Callbacks

Your `authority.lua` returns a table with any of these:

| Function | When |
|---|---|
| `on_start(api)` | The mode begins. Players already there are in `api.players.all()` |
| `on_tick(api, dt)` | Every frame. `dt` = seconds since the last one |
| `on_player_join(api, player)` | A player joined. `player` is [a player](objects.md#a-player) |
| `on_player_leave(api, player)` | A player left |
| `on_enemy_killed(api, kill)` | An enemy died. See [a kill](objects.md#a-kill) |
| `on_wipe(api)` | Every player has been down for 2 seconds. Runs once, then again only after someone stood up |
| `on_summon(api, s)` | A Forge enemy is about to summon. Change `s.number`, `s.max_alive`, `s.stats` or `s.corpse_lifetime` ([a summon](objects.md#a-summon)) |
| `on_stop(api)` | The mode ends |
| `on_ui(api)` | Draws inside the REFramework menu's **Game Modes** section (with `imgui`), for your own test buttons |

Without `on_wipe`, everyone just stays down.

The same table can hold two settings: `loot` (below) and `progression`
([level rules](#level-rules)).

## Loot tables

```lua
M.loot = {
    categories = {
        potions = { { item = 1, weight = 3, count = { 1, 2 } }, { item = 2 } },
    },
    tables = {
        wolf = { min = 0, max = 2, chance = 0.5,
                 pool = { { category = "potions", weight = 3 }, { item = "ember_bow" } } },
    },
    enemies = { ch223000_00 = "wolf", frost_wolf = "wolf" },
}
```

| Part | What it is |
|---|---|
| `tables` | Your tables by name |
| `min`, `max` | Items a roll gives: `min` always (default 0), then more up to `max` (default: `min`) |
| `chance` | 0 to 1: the odds of each item after `min`. The first miss ends the roll |
| `per_player` | `true`: one roll for each player, each gets their own |
| `pool` | What a pick can be: an `item` or a `category`, each with a `weight` (default 1) |
| `item` | A game item id, or one of your items by its file name (`"ember_bow"`), or a [library's](../8-libraries.md) by its full name (`"frog/demon_pack/hellblade"`) |
| `count` | A stack: `3`, or `{ 1, 3 }` for 1 to 3 (default 1) |
| `categories` | Named lists of items (each with `weight` and `count`) that several tables can share |
| `enemies` | Which table each kind of enemy drops, by the id you spawn it with |

An enemy spawned with the `loot` option drops that table instead.

## Level rules

```lua
M.progression = {
    xp = { [2] = 100 },
    growth = { [2] = { Hitpoint = 30 } },
    multipliers = { [5] = { Hitpoint = 1.8 } },
    caps = { Hitpoint = 3000 },
    kill_xp = { enemies = { ch223000_00 = 50 }, default = 30, vanilla = true, share = "each", range = 40 },
}
```

Each part is optional. What you leave out stays the game's.

| Part | What it is |
|---|---|
| `xp` | XP each level needs from the one below, by level (the game: 200 for level 2) |
| `growth` | The base stats a level gives, by level (the game's level 2: `Hitpoint = 18`, `Stamina = 9`...) |
| `multipliers` | How much of that each vocation gets, by vocation number (the game's Fighter: `Hitpoint = 1.4`) |
| `caps` | The most each stat can gain from levels in all (the game: `Hitpoint = 2100`) |
| `kill_xp.enemies` | XP for each kind of enemy, by the id you spawn it with |
| `kill_xp.default` | XP for an enemy the game has no amount for (the game: 30) |
| `kill_xp.vanilla` | `false`: forget the game's per-enemy amounts; only yours and `default` count (`default` is then 0 unless you set it) |
| `kill_xp.share` | `"each"` (default): everyone in range gets it all. `"split"`: they share it |
| `kill_xp.range` | Only players within this many metres get XP (default: everyone alive) |

Stat names: `Hitpoint`, `Stamina`, `Attack`, `Defence`, `MagicAttack`,
`MagicDefence`, `Blow`, `Weight`.

A spawn's `bounty` beats `kill_xp` for that one enemy. A Forge enemy without
its own `kill_xp` line gives what its base body gives in the game.

If `loot` or `progression` has a mistake, the red error line says what it is
when the mode starts. The mode then runs without loot, or with the game's
level rules.

## api.enemies

| Call | Returns |
|---|---|
| `spawn(type, pos, opts)` | The new enemy's id, or `nil, reason` |
| `despawn(id)` | Removes it, alive or dead |
| `get(id)` | [The enemy](objects.md#an-enemy), or `nil` |
| `each(tag)` | Loop over every enemy with that tag: `for id, row in api.enemies.each("wave") do` |
| `count(tag, state)` | How many. `state` is `"alive"` or `"dead"`; leave either out to count all |
| `stats(type)` | The stats a spawn would start with (the game's, then your Forge enemy's) |

`type` is a game enemy id (`"ch220000_00"`, from the
[list of game enemies](enemies.md)), one of your package's Forge enemies
(`"frost_wolf"`), or a library's by its full name (`"frog/demon_pack/imp"`).
`pos` is `{ x, y, z }` in world coordinates.

**Spawn options** (all optional):

| Option | What it does |
|---|---|
| `tag` | A label for `count`, `each` and `on_enemy_killed` |
| `aggro` | `true`: hunts the players at once, from any distance |
| `stats` | Its own numbers (below) |
| `name` | The name on its boss bar, for enemies that have one |
| `bounty` | XP for the kill. `0` gives none |
| `yaw` | The way it faces when it appears, in radians |
| `opening` | One of its Forge moves, played when it appears |
| `lifetime` | Seconds until it dies on its own |
| `corpse_lifetime` | Seconds from its death until the body goes |
| `summon_tag` | The tag its summoned helpers get (default: its own) |
| `loot` | One of your [loot tables](#loot-tables), dropped by this enemy instead of its kind's |
| `id` | Your own name for it (`"gate_ogre"`). A named enemy is remembered between sessions: killed once, it stays dead |
| `persist` | `true`: remembered between sessions like a named one |

**Stats** (each optional): `hp`, `attack`, `magic_attack`, `defence`,
`magic_defence`, `stagger_power`, `stamina_damage`, `speed`; rates where `1` is
the game's: `damage_dealt`, `damage_taken`, `stagger_dealt`, `knockdown`,
`flinch`, `weak_flinch`; `element = { Fire = 0.5 }` and
`status = { Poison = 0 }`.

## api.players

| Call | Returns |
|---|---|
| `all()` | Every player, a list of rows |
| `get(pid)` | One player's row |
| `me()` | The host's own row |
| `count()` | How many are playing |
| `revive(pid or "all")` | Stands the fallen up (with half health) |
| `heal(pid or "all")` | Full health |
| `warp(pid or "all", pos)` | Moves them to `{ x, y, z }`. A position from [api.maps](#apimaps) waits until that player's game has loaded the map |
| `allow_revives(true or false)` | Whether players can help each other up |

Each player is a table with their `pid`, `steam_name`, health, position and
more: see [a player](objects.md#a-player).

## api.characters

Each player's character in your mode. Every call takes the player's id first
and returns `true`, or `nil` and the reason.

| Call | Does |
|---|---|
| `ready(pid)` | `true` once the character has loaded |
| `get(pid)` | [The character](objects.md#a-character) as it is now |
| `grant_xp(pid, amount)` | Adds XP |
| `set_level(pid, level)` | Sets the level |
| `set_vocation(pid, job)` | `1` Fighter, `2` Archer, `3` Mage, `4` Thief, `5` Warrior, `6` Sorcerer, `7` Mystic Spearhand, `8` Magick Archer, `9` Trickster, `10` Warfarer, or a custom vocation's id (a library's by its full name). A change takes the weapons off, so `equip` the new vocation's after it; the vocation they already have changes nothing |
| `unlock_vocation(pid, job, unlocked)` | Makes a vocation available (or not); a character's `unlocked` lists them |
| `learn_skill(pid, id, level)` | A skill at a level. `0` forgets it |
| `learn_core(pid, id, learned)` | A core skill: a game id, or [one of your own](../12-core-skills-and-augments.md) by name |
| `learn_augment(pid, id, learned)` | An augment, the same way |
| `equip_skill(pid, job, slot, id)` | Puts a skill in a slot |
| `equip_augment(pid, job, slot, id)` | Puts an augment in a slot (one of your own goes in any vocation's) |
| `has_core(pid, name)` | `true` when the player learned your core skill and plays its vocation |
| `has_augment(pid, name)` | `true` when your augment sits in a slot of the vocation they play |
| `equip(pid, slot, item)` | Wears an item in a slot, and gives it first if they lack it. Item `0` takes it off |
| `give_item(pid, item, count)` | Gives items (negative takes them) |
| `give_gold(pid, amount)` | Gives gold (negative takes it) |
| `give_rift_crystals(pid, amount)` | Gives Rift Crystals |
| `set_job_xp(pid, job, value)`, `set_job_points(pid, value)` | Vocation progress |
| `add_bonus_stats(pid, tag, stats)` | Extra stats under a tag: `{ Attack = 10, Hitpoint = -50 }` |
| `remove_bonus_stats(pid, tag)` | Removes every bonus with that tag |
| `reset(pid)` | Back to the start |

`item` is a game item id (the [list of game items](items.md)), one of your
package's items by its file name (`"ember_bow"`), or a library's by its full
name (`"frog/demon_pack/hellblade"`).

`add_bonus_stats` takes the stat names of the [level rules](#level-rules), in whole points.

Equipment slots: `0` weapon, `1` off-hand, `2` head, `3` body, `4` legs, `5` cloak,
`6` and `7` the two rings.

## api.loot

| Call | Does |
|---|---|
| `drop(pos, table)` | Rolls one of your [loot tables](#loot-tables) onto the ground at `{ x, y, z }`, no body needed. Returns `true` and how many items, or `nil, reason` |
| `has_table(name)` | Whether you have a table of that name |
| `clear()` | Everything lying on the ground goes, for everyone (dropped loot and what players threw away) |

## api.ui

| Call | Does |
|---|---|
| `show(pid or "all", id, window)` | Shows a window. Again with the same id to change it |
| `hide(pid or "all", id)` | Removes it |
| `on(id, function(pid, event) end)` | Hears what players do in window `id` |
| `choice(title, options)` | A ready-made list window |
| `cards(title, cards)` | A ready-made cards window |
| `confirm(text, yes, no)` | A ready-made yes/no window |
| `game_text(kind, id, level)` | The game's own text (shown in each player's language): `vocation`, `skill`, `skill_detail`, `core`, `core_detail`, `augment`, `augment_detail` |

**A window** is a table of settings plus its elements in order:

| Setting | Values |
|---|---|
| `title` | Text at the top |
| `anchor` | `center` (default), `top`, `bottom`, `left`, `right`, `top_left`... |
| `size` | `{ w = 0.6, h = 0.7 }`, a share of the screen |
| `input` | `hold` (player stands still, default with buttons or lists), `walk` (can walk), `none` (just to look at) |
| `frame` | `false` draws only the contents, without the panel |
| `closable` | `true`: Back closes it |
| `confirm_hold` | Seconds Confirm must be held, so nothing gets picked by accident |
| `z` | Which window gets the controls when several are open (highest wins) |

**Elements**:

| `kind` | Fields |
|---|---|
| `text` | `text`, `color`, `big` |
| `button` | `id`, `label`, `disabled` |
| `list` | `id`, `options` (each `{ id, label, detail, disabled, muted, color, info }`), `rows` |
| `cards` | `id`, `cards` (each `{ id, title, text, tag, footer, color, disabled }`) |
| `tabs` | `id`, `tabs` (each `{ id, label, color, content }`), `value` (the tab shown) |
| `bar` | `value` (0 to 1), `label` |
| `row` | Other elements, side by side |

Colours are ARGB numbers: `0xFFFF4040` is red.

**Tabs with content**: give every tab its own elements in `content`, and the
window shows the chosen tab's elements right after the tabs. Players switch
tabs at once, on their own game: you hear nothing about the switch. A pick in
any tab reaches you as usual. Without `content`, you hear the switch and show
the window again with that tab's elements and `value`.

```lua
{ kind = "tabs", id = "shop", value = "weapons", tabs = {
    { id = "weapons", label = "Weapons", content = { weapons_list } },
    { id = "armor", label = "Armor", content = { armor_list } },
} }
```

A player stays on their tab when you show the window again, unless you
change `value`.

**Events**: your `on` function gets the player's id and
[a window event](objects.md#a-window-event): which button, list or tab they
used, and what they picked.

## api.quests

| Call | Does |
|---|---|
| `show(id, quest)` | Shows a quest in the journal. Again with the same id to change it |
| `hide(id)` | Removes it |

A quest: `{ title, summary, steps, step, state, complete, fail, track, players }`.

- `steps`: a list of `{ text, marker = { x, y, z }, done = { "..." } }`. `marker` puts it on the map and compass.
- `step`: which step is current (default 1).
- `state`: `"active"` (default), `"complete"` or `"failed"`.
- `players`: only these player ids see it (default: everyone).

## api.markers

| Call | Does |
|---|---|
| `show(id, marker)` | A circle on the ground: `{ pos = { x, y, z }, radius, color, label }` |
| `hide(id)` | Removes it |
| `inside(id)` | The ids of the players standing in it |

## api.sounds

Your package's own sounds: sound files in its `sounds/<bank>/` folder,
converted on the launcher's Sounds card, named `"<bank>/<file name>"`. Every
player near hears them like the game's enemy sounds: from that place, quieter
with distance, at their effects volume. Authority only.

| Call | Does |
|---|---|
| `play(name, { at = { x, y, z } })` | Plays it at a place; returns a handle |
| `play(name, { enemy = id })` | Plays it on an enemy (the id `api.enemies.spawn` gave); it moves with the enemy |
| `play(name, { ..., loop = true })` | Plays it again and again until `stop` |
| `stop(handle)` | Ends it |

```lua
local roar = api.sounds.play("roars/big", { enemy = boss_id })
api.sounds.play("ambience/wind", { at = { x = 704.2, y = 73.7, z = 1995.0 }, loop = true })
```

## api.maps

Your own levels, built from Unreal with [ue2re](../../../tools/ue2re/README.md).
Put the pak it writes into your package's `client/pak` folder and press Convert
in the launcher's Models… window: the map is then one of the package's maps. Every
player's game places its own copy; a player who joins later gets them too.

| Call | Does |
|---|---|
| `place(map, opts)` | Puts the map into the world, where its `maps/<map>.json` says. `opts.origin = { x, y, z }` puts it somewhere else. One copy of a map at a time |
| `remove(map)` | Takes it away. Move the players off it first |
| `marker(map, name)` | A marker's place in the world: `{ x, y, z, facing, map }` |
| `position(map, x, y, z)` | A point of the map (metres from its origin) as a place in the world: `{ x, y, z, map }` |
| `ready(map)` | `true` once every player's game has loaded it |

`map` is the map's id (its file name in `maps/`), or
`"<author>/<name>/<id>"` for a library's.

Markers come from your Unreal level: the Player Start is `"Start"`, Target
Points are markers by their names, and every map also has `"Centre"`. What `marker` and `position` return goes straight into
`api.players.warp`: the player arrives once their game has the map, so you
don't have to wait for `ready` yourself.

```lua
function M.on_player_join(api, player)
    api.players.warp(player.pid, api.maps.marker("colosseum", "Start"))
end
```

The maps you list in `package.json` (`mode.maps`) are placed when the mode
starts. When it stops, every game takes its maps away; a player standing on
one is first moved back to where they stood when the mode started.

## api.gimmicks

Objects you place in the world: furniture, decorations, barricades. Every
player sees them, also one who joins later.

| Call | Does |
|---|---|
| `spawn(gimmick, pos, opts)` | Places one. Returns its id, or `nil, reason` |
| `despawn(id)` | Removes it. Returns `true`, or `nil, reason` |
| `get(id)` | The object: `{ id, gimmick, pos, yaw, tag, persist }`, or `nil` |
| `each(tag)` | Loop over every object with that tag (leave it out for all): `for id, object in api.gimmicks.each("camp") do` |

`gimmick` is the game's name for an object, like `"Gm05_042"` (a plank
table), from the [list of objects you can place](placeable-objects.md). `pos`
is `{ x, y, z }` in world coordinates.

**Options** (all optional):

| Option | What it does |
|---|---|
| `yaw` | The way it faces, in radians |
| `tag` | A label for `each` |
| `id` | Your own name for it (`"camp_table"`); without one you get `"#1"`, `"#2"`... |
| `persist` | `true`: it's still there next session, until you despawn it |

For now the list has only objects that stay put: they don't break, and
nobody can pick them up.

## api.world

| Call | Does |
|---|---|
| `set_time(hour)` | `0` up to `24`; `21.5` is half past nine |
| `set_day_minutes(minutes)` | Real minutes per game day, `0` stops the clock |
| `set_weather(name)` | One of the names under [package.json](package-json.md#the-mode-section) |
| `time()`, `day_minutes()` | The current values |

## api.timer

| Call | Does |
|---|---|
| `after(seconds, fn)` | Runs `fn` once, later. Returns a handle |
| `every(seconds, fn)` | Runs `fn` again and again. Returns a handle |
| `cancel(handle)` | Stops it |
| `now()` | The current time in seconds |

## api.data

`api.data(name)` gives you a table only the host has, saved between sessions
by the host's launcher.

| Call | Does |
|---|---|
| `:get(key)` | The value, or `nil` |
| `:set(key, value)` | Stores a value (use a table: `{ wave = 5 }`) |
| `:remove(key)` | Deletes it |
| `:each()` | Loop over everything: `for key, value in records:each() do` |

## api.state

Tables every player's game has a copy of. Your rules write them, and the copies
catch up on their own, also for a player who joins late. Use them for what *is*:
a score, the wave, a timer, someone's gold.

| Call | Gives |
|---|---|
| `table(name, opts)` | A table: the same one for the same name |
| `vars(name, opts)` | The same table as plain values: `vars.wave = 3`, then `vars.wave` anywhere |

A table:

| Call | Does |
|---|---|
| `:set(key, value)` | Stores a value (a table: `{ gold = 120 }`) |
| `:get(key)` | A copy of the value, or `nil` |
| `:remove(key)` | Deletes it |
| `:clear()` | Deletes every key |
| `:each()` | Loop over everything: `for key, value in t:each() do` |
| `:count()` | How many keys |
| `:on_change(fn)` | `fn(key, new, old)` after every change |

`vars` takes text, numbers and `true`/`false`.

**Options**:

| Option | What it does |
|---|---|
| `to = pid` | That player's own table: only their game gets a copy. Your client scripts read it by the plain name, so `api.state.vars("wallet")` is each player's own wallet |
| `persist = true` | The host's launcher keeps it between sessions (not with `to`: keep lasting values in [api.data](#apidata) and show them here) |

A name is either one shared table or one table per player, never both.

## api.net

Messages with your own names. They can get lost, so send again what matters
(or use [api.state](#apistate)).

| Call | Does |
|---|---|
| `send(name, data, { to = pid })` | Sends `data` (a table). Without `to`: to everyone, your own game included |
| `on(name, function(data, meta) end)` | Hears them. `meta.pid` is who sent it. Returns a function that stops listening |

A message with `to` reaches only that player. Names starting with `_` belong
to DD2gether.

## api.mailbox

Messages that arrive exactly once, in the order they were sent: for things
that *happen*, like a purchase, a trade or a vote. They are resent until they
arrive.

| Call | Does |
|---|---|
| `send(pid, kind, data)` | Sends `data` (a table) to one player |
| `on(kind, function(data, from) end)` | Hears them. `from` is the sender's id |

Your rules can send to any player. Client scripts send to the host only
(`api.authority.pid()`).

## api.hud

Text and bars drawn on the screen of the game that calls them.

| Call | Does |
|---|---|
| `text(id, text, x, y, color)` | A line of text at `x`, `y` (pixels) |
| `bar(id, fraction, x, y, width, height, color, background)` | A bar, `fraction` from 0 to 1 |
| `label(id, pos, text, color)` | Text floating at `{ x, y, z }` in the world |
| `clear(id)` | Removes it |

Calling again with the same `id` changes it. Colours: `api.hud.WHITE`,
`YELLOW`, `RED`, `GREEN`, or any ARGB number.

## Odds and ends

| Call | Gives |
|---|---|
| `api.log.info(text)` | A line in `re2_framework_log.txt` |
| `api.session.kind` | `"mode"` in a game mode, `"studio"` in the Forge Studio, `"story"` for a [vocation's own script](../12-core-skills-and-augments.md#the-vocations-script) in story co-op or a campaign played alone |
| `api.session.version` | Your package's version |
| `api.session.max_players` | Your lobby size |
| `api.session.items` | Your package's items, by file name |
| `api.authority.pid()` | The host's player id |
| `api.authority.is_me()` | `true` on the host |

## The client half

What your `client/scripts/init.lua` returns runs on every player's game, the
host's too ([client scripts](../9-client-scripts.md)):

| Function | When |
|---|---|
| `on_start(api)` | The mode begins on this game |
| `on_tick(api, dt)` | Every frame |
| `on_stop(api)` | The mode ends |
| `on_ui(api)` | Draws inside the REFramework menu's **Game Modes** section |

Its `api` has:

| Part | What it can do there |
|---|---|
| `session`, `authority`, `log`, `timer`, `hud` | The same as above |
| `players` | `all`, `get`, `me`, `count` |
| `characters` | `mine()`: this player's [character](objects.md#a-character); `has_core`, `has_augment` for any player ([your own core skills and augments](../12-core-skills-and-augments.md)) |
| `state` | Read only: `table(name)`, `vars(name)`, `:get`, `:each`, `:count`, `:on_change` |
| `net` | `send`, `on` |
| `mailbox` | `send` to the host only, `on` |
| `markers` | `inside(id)` |
| `maps` | `marker`, `position`, `ready` |
| `gimmicks` | `get(id)`, `each(tag)` |
| `ui` | Windows on this player's screen only (below) |
| `library(id)` | What a [library's](../8-libraries.md) client script offers: `api.library("frog/demon_pack")` |

The rest (`enemies`, `characters` changes, `world`, `quests`, `loot`,
`data`, and the windows your rules show) belongs to your rules on the host.

**Its windows** are the same as [api.ui](#apiui)'s, with the same helpers,
but only on this player's screen, and nothing is sent:

| Call | Does |
|---|---|
| `show(id, window)` | Shows it here. Again with the same id to change it; showing it unchanged every tick is fine |
| `hide(id)` | Removes it |
| `on(id, function(event) end)` | Hears what this player does in it: the same [event](objects.md#a-window-event), without a player id |

Its ids are its own: a client script's `"shop"` and your rules' `"shop"` are
two windows. With the same `z`, your rules' window is on top.
