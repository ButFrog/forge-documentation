# Your own core skills and augments

A vocation can bring core skills and augments of its own. Players buy them at
the Vocation Guild for Discipline, in the game's own window. An augment goes
into one of the game's augment slots, in any vocation.

What one *does* is up to you: the vocation gets a script of its own, which
asks whether a player has it and acts on the answer.

## Add them to a vocation

Open the vocation's file in your package (`vocations/demon_hunter.json`) and
add two lists next to `skills`:

```json
"core_skills": [
    { "id": "hunters_focus", "name": "Hunter's Focus",
      "description": "Shows Hunter's Focus on your screen.", "usage": "Always on.",
      "icon": 5, "cost": 300, "rank": 2 }
],
"augments": [
    { "id": "demon_bane", "name": "Demon Bane",
      "description": "Shows Demon Bane on your screen.",
      "icon": 24, "cost": 500, "rank": 4 }
]
```

| Field | What it is |
|---|---|
| `id` | Its name in your package: lower-case letters, digits and `_` |
| `name` | What players read. A text, or texts by language: `{ "en": "Demon Bane", "de": "Dämonenbann" }` |
| `description` | The text in the guild's info window (optional) |
| `usage` | The "how to use" line under it (optional, core skills only) |
| `icon` | A game core skill (or augment) whose icon it borrows, by its id |
| `cost` | Its price in Discipline. `0` is free |
| `rank` | The vocation rank that unlocks it. `0` or `1`: from the start |

`cost` and `rank` are both needed: nothing is free by accident.

A file that adds skills to a game vocation (`"extends": 1` for the Fighter) can
carry the same two lists. Then the Fighter's guild page offers your core skill
next to the game's.

The Forge Studio has no form for the two lists yet, so for now they're written
by hand.

Everywhere else it goes by `"<author>/<package>/<id>"`, for example
`"frog/demon_pack/hunters_focus"`. Inside your own package the bare `id` is
enough.

## Make it do something

Give the vocation a script, named as the vocation's file, in your package's
`client/scripts/vocations/` folder:

```
vocations/demon_hunter.json                  the vocation, with the two lists
client/scripts/vocations/demon_hunter.lua    what they do
```

It runs on every player's game, wherever the vocation is played: in the story
(together, or a campaign played alone) and in game modes. Ask in it:

```lua
-- client/scripts/vocations/demon_hunter.lua
local M = {}

function M.on_tick(api)
    local me = api.players.me()
    if api.characters.has_augment(me.pid, "demon_bane") then
        api.hud.text("demon_bane", "Demon Bane", 20, 260, api.hud.GREEN)
    else
        api.hud.clear("demon_bane")
    end
end

return M
```

The [demon_pack](examples/example/demon_pack) example has both: the two
lists in `vocations/demon_hunter.json`, and a line for each in
`client/scripts/vocations/demon_hunter.lua`.

| Call | True when |
|---|---|
| `api.characters.has_core(pid, name)` | The player learned it **and** plays its vocation now |
| `api.characters.has_augment(pid, name)` | It sits in a slot of the vocation the player plays now |

The answer is always `true` or `false`, and asking costs next to nothing, so
ask right where you need it. A name your session doesn't have is a mistake in
the script: you get a red line and `false`.

Every game knows what every player has, so you can ask about anyone in
`api.players.all()`. A player who just joined counts as having nothing for a
moment, until their game has told yours.

## The vocation's script

It's separate from your package's [client script](9-client-scripts.md)
(`client/scripts/init.lua`), which belongs to your game mode and runs only
there. So a mode's windows and messages never start up in the story just
because someone plays your vocation.

A vocation's script gets the same small `api` everywhere: `session`, `log`,
`timer`, `hud`, `players` and `characters` (the questions above).
`api.session.kind` tells you where you are:

| `api.session.kind` | Where |
|---|---|
| `"story"` | Story co-op, or a campaign played alone |
| `"mode"` | A game mode |
| `"studio"` | The Forge Studio |

`on_start` runs each time a world is ready (in a mode: when the mode starts),
`on_tick` every frame, `on_stop` at the title screen (or the mode's end);
there is no `on_ui`. It runs while the session has the vocation, also while the player is on another
one: an augment can sit in any vocation's slots.

A file that adds to a game vocation gets its script the same way, under its
own file's name.

Code never travels. A player who joins a session with your vocation needs your
package installed.

### Anything beyond the screen

The `api` shows things and answers questions. For an effect in the game itself
(more damage, a mage that flies for a few seconds) your script uses REFramework
directly: it's ordinary Lua with `sdk` and `re`. Three things to keep in mind:

- **It runs on every player's game.** Act only on this game's own player, or
  the effect happens once per player.
- **A hook stays** until the game closes. Add it once, when the script runs,
  and ask `has_core` or `has_augment` inside it each time.
- **A script that only adds hooks** needs no `on_start` or `on_tick`, and
  returns nothing.

## In your mode's rules

Rules hand them out by name, like skills:

```lua
api.characters.learn_core(pid, "hunters_focus")
api.characters.learn_augment(pid, "demon_bane")
api.characters.equip_augment(pid, 1, 0, "demon_bane")   -- the Fighter's first slot
```

and can ask at once:

```lua
if api.characters.has_core(pid, "hunters_focus") then ... end
```

The guild doesn't sell during a mode: what a character has is what your rules
gave it. The [demon_hunt](examples/example/demon_hunt) example gives both to
every player, by their full names, with the augment in the Demon Hunter's
first slot (`equip_augment(pid, "example/demon_pack/demon_hunter", 0, ...)`).

## Good to know

- **Pawns get none.** Core skills and augments from packages are for players.
- **No refunds.** As in the game, what's bought stays bought.
- **Without your package** a character keeps what it paid for. It just isn't
  learned in that session, and the player gets a red line saying so. It's back
  when the package is.
- **A custom vocation keeps the weapon's core skills.** A Demon Hunter with a
  duospear uses the Mystic Spearhand's learned core skills, as the Warfarer
  does. Yours come on top.
