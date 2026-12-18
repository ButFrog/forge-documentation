# package.json

Every package has one, at the top of its folder. The folder is always
`reframework/data/dd2gether-v2/packages/<author>/<name>/`.

## A full example

```json
{
    "id": "frog/wolf_arena",
    "version": "1.2.0",
    "name": { "en": "Wolf Arena" },
    "description": { "en": "Three waves of wolves, then the pack leader." },
    "authors": [ "frog" ],
    "thumbnail": "thumbnail.png",
    "credits": [ { "name": "Mia", "for": "testing", "url": "https://..." } ],
    "licenses": [
        { "for": "the howls", "license": "CC BY 4.0", "author": "Some Musician", "url": "https://..." },
        { "for": "scripts", "license": "MIT", "author": "frog" }
    ],
    "repo": "https://github.com/frog/wolf-arena",
    "distribution": "closed",
    "requires": [ { "package": "someone/creature_models" } ],
    "mode": {
        "max_players": 4,
        "placement": { "spawn": { "x": 685.10, "y": 74.70, "z": 2053.89 }, "restore": false },
        "world": { "start_hour": 20, "day_minutes": 0, "start_weather": "Cloudy" },
        "gimmicks": { "disable_loot": true }
    }
}
```

## The fields

| Field | Needed | What it is |
|---|---|---|
| `id` | yes | `author/name`, the same as the folder. Only `a-z`, `0-9` and `_`, up to 32 each |
| `version` | yes | Any text, like `"1.0.0"`. Change it for every release |
| `name` | yes | A text, or texts by language: `{ "en": "...", "de": "..." }` (needs `en`) |
| `description` | | Same format as `name`. Shown on the mode's card |
| `authors` | | A list of names. Without it, the author part of the id is shown |
| `thumbnail` | | A PNG or JPG file inside the package (`.png` or `.jpg`) |
| `credits` | | The people who helped: a list of `{ name, for, url }` (`for` and `url` optional) |
| `licenses` | | What you use under someone's terms (bought assets, CC files), and your own license if you like: a list of `{ license, for, author, url }` (only `license` needed) |
| `repo` | | A link to your source. A GitHub repository link adds **Download from GitHub** for players who miss your game files |
| `nexus` | | Your Nexus Mods page: `https://www.nexusmods.com/dragonsdogma2/mods/<number>` |
| `distribution` | | `"closed"` (default): only people who installed it can host it. `"open"`: guests may keep it and host it too |
| `requires` | | The [libraries](../8-libraries.md) yours builds on: `[ { "package": "author/name" } ]`. Each is a copy inside your package (`requires/<author>/<name>/`, put there by **Update libraries**) |
| `mode` | | Makes the package a game mode (below). Without it, the package only holds content |

## The `mode` section

| Field | What it is |
|---|---|
| `max_players` | Lobby size, 2 to 250 (Steam's limit; a new package starts at 8). Needed |
| `vocations` | Your libraries' vocations your mode plays, by full name: `[ "frog/demon_pack/demon_hunter" ]`. Your own are always in |
| `maps` | Your [maps](api.md#apimaps) placed when the mode starts: `[ "colosseum" ]` (a library's by full name). Each needs its place in `maps/<id>.json` |
| `placement.spawn` | `{ x, y, z }` where players start, or a marker of one of your maps: `{ "map": "colosseum", "marker": "Start" }` |
| `placement.restore` | `true` (default): returning players start where they left. `false`: always at the spawn |
| `world.start_hour` | The time of day at the start, from `0` up to (not including) `24`. `13.5` is half past one |
| `world.day_minutes` | Real minutes per game day. `0` stops the clock. The game's own is 48 |
| `world.start_weather` | `Sunny`, `SlightlyCloudy`, `Cloudy`, `Drizzle`, `Downpour`, `PowderSnow`, `Blizzard` or `WhiteOut` |
| `world.monsters_allied` | `true`: monsters don't fight each other (handy when you mix kinds) |
| `gimmicks.disable_loot` | `true` (default): barrels, crates and pots drop nothing. `false`: they drop their contents |
| `gimmicks.hide` | Objects of the world to leave out, by their game id: `[ "Gm50_000_13" ]` |

## The folder

```
<author>/<name>/
    package.json
    thumbnail.png        (if you name it in package.json)
    scripts/
        authority.lua    your rules (needed for a game mode)
        settings.lua     anything else: require("settings") loads it
    enemies/             your Forge Studio enemies
    skills/              your Forge Studio skills
    vocations/           your Forge Studio vocations
    items/               your own items (one .json each)
    maps/                your maps: <id>.json (name and place) and <id>/ (built by ue2re)
    client/              optional: game files and client scripts
        pak/
        scripts/init.lua
    requires/            your libraries, each a package folder (Update libraries fills it)
        <author>/<name>/
```

In a mode with maps, players always load at the game's own start for the
session and are moved to their place (the spawn, or where they left) once
their game has loaded the maps: a map only exists once the world runs.

The launcher writes a `content.json` next to `package.json`. Leave it alone:
it's rebuilt whenever the game starts through the launcher.

Outside `client/`, a package holds only `.json`, `.lua`, `.png` and `.jpg`
files (lower-case endings). The launcher refuses a zip with anything else.
