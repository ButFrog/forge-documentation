# Characters and rewards

In a mode, every player has a character that belongs to **your mode**. It
starts as a level 1 Fighter with no gold, wearing the player's own looks. Your
rules decide everything after that.

The host's launcher keeps these characters between sessions. Players come back
to the level and gear they had. **Reset progress** on your mode's card in the
launcher starts everyone over.

What players do themselves stays too: gear they put on or take off in the
menu, items they use or combine, skills they set at a rest spot.

## Giving things

Everything goes through `api.characters`, with the player's id first:

```lua
for _, player in ipairs(api.players.all()) do
    api.characters.give_gold(player.pid, 500)
end
```

The ones you'll use most:

| Call | Does |
|---|---|
| `give_gold(pid, amount)` | Adds gold (negative takes it away) |
| `grant_xp(pid, amount)` | Adds XP, with level-ups |
| `set_level(pid, level)` | Jumps to a level |
| `set_vocation(pid, job)` | Changes vocation: `1` Fighter, `2` Archer... or a custom vocation's id |
| `give_item(pid, item, count)` | Adds items (negative takes them; taking the last one of something worn takes it off) |
| `equip(pid, slot, item)` | Puts an item on (and gives it, if they lack it). Slots: `0` weapon, `1` off-hand, `2` head, `3` body, `4` legs, `5` cloak |
| `learn_skill(pid, skill, level)` | Teaches a skill |
| `add_bonus_stats(pid, tag, stats)` | Extra stats, like `{ Attack = 10 }` |
| `remove_bonus_stats(pid, tag)` | Takes those away again |
| `reset(pid)` | Back to the start |

Each call returns `true`, or `nil` and the reason. The usual reason is that
the player's character hasn't loaded yet (right after they join).
`api.characters.ready(pid)` tells you when it has.

```lua
local ok, reason = api.characters.give_gold(pid, 500)
if not ok then
    api.log.info("no gold for " .. pid .. ": " .. reason)
end
```

The full list is in the [api reference](reference/api.md#apicharacters).

### A head start

A fresh character is a level 1 Fighter with the basics, which is weak for a
hard fight. Characters are kept between sessions, so set up only the fresh
ones and leave returning players alone:

```lua
if api.characters.ready(pid) and api.characters.get(pid).level < 20 then
    api.characters.set_level(pid, 20)
    api.characters.equip(pid, 0, 1003)   -- Broadsword
    api.characters.equip(pid, 1, 2202)   -- Feather-Light Pelta
end
```

Check each player once their character is ready, for example from `on_tick`.
The [wolf_arena](examples/example/wolf_arena) example does exactly that, with a
whole starter set.

## How levels work

Out of the box, levels work like the game's: the same XP for each level, the
same stats per vocation, and every enemy gives the XP it gives in the game.

To change that, return `progression` from `authority.lua`. Everything in it is
optional, so you can change one thing and keep the rest:

```lua
M.progression = {
    xp = { [2] = 100, [3] = 250 },   -- XP from the level below (the game: 200, 400)
    caps = { Hitpoint = 3000 },      -- the most HP levels can add (the game: 2100)
    kill_xp = {
        enemies = { ch223000_00 = 50, frost_wolf = 400 },
        share = "split",             -- split it between the players
        range = 40,                  -- only players within 40 m get any
    },
}
```

Enemies go by the id you spawn them with, like loot does. A `bounty` on one
spawn beats all of this for that enemy. Every field is in the
[api reference](reference/api.md#level-rules).

## Your own items

A weapon or armour piece of your own is a file in your package's `items/`
folder, say `items/ember_bow.json`. It borrows a game item's look and moveset
(`base`, a [game item's id](reference/items.md)) and gets your name and stats:

```json
{
    "base": 1700,
    "name": "Ember Bow",
    "stats": { "physical": 420, "poison": 100 }
}
```

- The file name is the item's name everywhere: `ember_bow`. Renaming the file
  makes it a new item, and players lose the old one, so pick it once.
- Copying a file makes a second item: change its name and stats, and that's it.
- A stat you leave out stays the base item's.

Give it by its file name: `api.characters.give_item(pid, "ember_bow", 1)` for
`items/ember_bow.json`. Or put it into a [loot table](3-enemies.md#loot) with
`{ item = "ember_bow" }`, and enemies drop it.

The [wolf_arena](examples/example/wolf_arena) example does both: everyone gets
a helmet when the pack leader falls, and each player finds a sword of their own
on his body.

You write item files by hand: Forge Studio doesn't make items.

**Stats** are the game's own numbers, whole numbers from -32768 to 32767. Each
replaces the base item's value:

| For | Stats |
|---|---|
| Attack | `physical`, `magic`, `slash`, `strike`, `strike_power`, `stagger`, `knockdown`, `stamina` |
| Status build-up | `poison`, `sleep`, `silence`, `petrify`, `drench`, `tar` |
| Shields | `shield_attack`, `shield_slash`, `shield_strike`, `shield_knockdown`, `stagger_guard`, `knockdown_guard` |
| Defence | `defence`, `slash_defence`, `strike_defence`, `magic_defence`, `fire_defence`, `ice_defence`, `thunder_defence`, `light_defence`, `dark_defence` |
| Resistance | `fire_resist`, `ice_resist`, `thunder_resist`, `stagger_resist`, `knockdown_resist`, `poison_resist`, `sleep_resist`, `silence_resist`, `petrify_resist`, `drench_resist`, `tar_resist`, `faint_resist`, `frostbite_resist` |
| Other | `weight` |

An element (fire, ice...) can't be given to an item: the game takes it from
elsewhere, and the hits stay plain.

**Who may wear armour.** An armour piece follows its base item's vocations.
To change that, list them in `vocations`:

```json
{
    "base": 6007,
    "name": "Guardian Leg Plates",
    "vocations": [ "warrior" ]
}
```

The list replaces the base's: these leg plates are Fighter only in the game,
and Warrior only here. The names: `fighter`, `archer`, `mage`, `thief`,
`warrior`, `sorcerer`, `mystic_spearhand`, `magick_archer`, `trickster`. Leave
`vocations` out and the piece keeps its base's vocations. A vocation of your
own wears it when its armour list names one of these vocations: for a piece
the [Demon Pack](examples/example/demon_pack)'s Demon Hunter (armour like a
Fighter) should wear, list `fighter`. That lets Fighters wear it too; a piece
for your own vocation alone isn't possible yet. Weapons always keep their base's vocations: their moves come from it.

A weapon of your own can also look like a model of yours: see
[Your own models](10-custom-models.md#a-weapon).

## Your own skills and vocations

Forge Studio makes those too: new weapon skills with their own moves, and
whole new vocations. They're saved into your package like enemies, and your
rules hand them out with `learn_skill` and `set_vocation`.

How to make them: the Forge Studio guide's chapters on
[skills](https://docs.google.com/document/d/1Hw52dlra94rCfEGDffJ2l74J6DGXqZ7eLCc0OgBEwPI#heading=h.aaup80kmipch) and
[vocations](https://docs.google.com/document/d/1Hw52dlra94rCfEGDffJ2l74J6DGXqZ7eLCc0OgBEwPI#heading=h.h5m8kk5a12u).
