# Your first mode

We'll build **First Wave**: goblins attack, and when you've beaten them, a
bigger group comes. It takes about 15 minutes, and you'll touch every part a
mode needs.

The finished version is in [examples/example/first_wave](examples/example/first_wave)
if you want to peek.

## 1. Make a package

Everything a mode needs lives in one folder, called a **package**.

1. Open the DD2gether launcher and go to the **Forge Studio** tab.
2. Find the **New package** card.
3. Type your author handle (like `frog`) and a name (`First Wave`).
4. Click **Create**.

The launcher makes this folder for you:

```
reframework/data/dd2gether-v2/packages/frog/first_wave/
    package.json          what your mode is called, how many can play
    scripts/
        authority.lua     your rules
    enemies/  skills/  items/  vocations/
```

Click **Open package folder** to jump there.

## 2. Tell the game where to start

Open `package.json`. The launcher filled in the basics. Add a `placement` and
a `world` to the `mode` section, so it looks like this:

```json
{
    "id": "frog/first_wave",
    "version": "0.1.0",
    "name": { "en": "First Wave" },
    "description": { "en": "Goblins attack in waves. Every wave brings one more." },
    "authors": [ "frog" ],
    "mode": {
        "max_players": 4,
        "placement": {
            "spawn": { "x": 685.10, "y": 74.70, "z": 2053.89 },
            "restore": false
        },
        "world": { "start_hour": 12, "day_minutes": 0, "start_weather": "Sunny" }
    }
}
```

- `spawn` is where everyone appears: here, the arena Otherworld Trials uses.
- `restore: false` puts everyone back there every time, instead of where they left.
- `day_minutes: 0` stops the clock, so it stays noon.

## 3. Write the rules

Open `scripts/authority.lua`. This file is your mode. It returns a table of
functions, and DD2gether calls them when things happen.

### Say hello

```lua
local M = {}

-- One line of text at the top of every player's screen.
local function status(api, text)
    api.ui.show("all", "status", {
        anchor = "top", input = "none", frame = false,
        { kind = "text", text = text },
    })
end

function M.on_start(api)
    status(api, "Get ready...")
end

return M
```

`on_start` runs once when the mode begins. `api.ui.show` puts a window on
every player's screen. This one is just a line of text at the top
(`frame = false` hides the panel, `input = "none"` keeps everyone moving).
You'll change that line a lot, so `status` wraps it in one short call.

### Bring the goblins

Add a function that spawns a wave, and call it five seconds after the start:

```lua
local SPOTS = {
    { x = 703.90, y = 73.63, z = 2002.90 },
    { x = 693.58, y = 73.68, z = 1994.18 },
    { x = 682.74, y = 73.92, z = 1996.98 },
}

local wave = 0
local fighting = false

local function next_wave(api)
    wave = wave + 1
    for i = 1, wave + 2 do
        local spot = SPOTS[(i - 1) % #SPOTS + 1]
        api.enemies.spawn("ch220000_00", spot, { tag = "wave", aggro = true })
    end
    fighting = true
    status(api, "Wave " .. wave)
end

function M.on_start(api)
    status(api, "Get ready...")
    api.timer.after(5, function() next_wave(api) end)
end
```

- `"ch220000_00"` is the game's goblin.
- `tag = "wave"` labels them, so you can count them later.
- `aggro = true` makes them come for the players right away.

### Next wave when they're down

`on_tick` runs every frame on the host. Check whether the wave is gone:

```lua
function M.on_tick(api, dt)
    if fighting and api.enemies.count("wave", "alive") == 0 then
        fighting = false
        api.timer.after(5, function() next_wave(api) end)
    end
end
```

### Optional: count down to the next wave

`on_tick` gets a second value, `dt`: the seconds since the last frame (about
0.016 at 60 fps). Take it off a number every frame and you have a countdown.

Let's show the pause between waves on screen. Add two variables next to `wave`
and `fighting`:

```lua
local pause = 0     -- seconds left until the next wave
local shown = nil   -- the number on screen right now
```

Then swap both timers for the countdown. `on_start` and `on_tick` become:

```lua
function M.on_start(api)
    status(api, "Get ready...")
    pause = 5
end

function M.on_tick(api, dt)
    if pause > 0 then
        pause = pause - dt
        local seconds = math.ceil(pause)   -- 4.3 seconds left shows as 5
        if pause <= 0 then
            next_wave(api)
        elseif seconds ~= shown then
            shown = seconds
            status(api, "Next wave in " .. seconds)
        end
    elseif fighting and api.enemies.count("wave", "alive") == 0 then
        fighting = false
        pause, shown = 5, nil
    end
end
```

Why `shown`? Each `status` call rebuilds the window and queues it for every
player. Checking `shown` means that happens once a second, when the number
changes, not on every frame.

### When everyone falls

`on_wipe` runs when every player has been down for 2 seconds. Without it,
everyone just stays down. Let's clear the field and start over:

```lua
function M.on_wipe(api)
    fighting = false
    status(api, "Everyone fell in wave " .. wave .. ". Back to wave 1!")
    api.timer.after(5, function()
        for id in api.enemies.each("wave") do
            api.enemies.despawn(id)
        end
        api.players.revive("all")
        wave = 0
        next_wave(api)
    end)
end
```

- `api.enemies.each("wave")` goes through every goblin with that tag,
  alive or dead, and `despawn` removes it.
- `api.players.revive("all")` stands everyone up with half their health.

### Friends who join late

`"all"` means the players who are there right now. Someone who joins later
sees no status line until it changes. `on_player_join` fixes that. It gets the
new player, so everyone can greet them:

```lua
function M.on_player_join(api, player)
    status(api, "Welcome, " .. player.steam_name .. "! Your player ID is " .. player.pid)
end
```

- `player.steam_name` is their Steam name. Every player has one.
- `player.pid` is their player id. Keep anything that belongs to one player
  under it, or show a window to them alone with `api.ui.show(player.pid, ...)`.
- The welcome stays on everyone's screen until the next `status` call.

The player has more in it, like `hp` and `pos`: see
[a player](reference/objects.md#a-player).

### Optional: a boss of your own

Goblins get old. Let's make a **Goblin Chief** in Forge Studio and send it in
every third wave.

**Make it** (about five minutes):

1. In the launcher's **Forge Studio** tab, pick your package and click
   **Open in Forge Studio**. The game starts in the Forge, a place for
   building and testing.
2. Press **F2**. Your package has no enemies yet, so the Studio opens on
   **New enemy**.
3. **Id:** `goblin_chief`. That's the name your mode will use for it.
   **Name:** `Goblin Chief`, shown above its boss bar (step 6 gives it one).
4. **Built on:** type `goblin` into the search and pick one. Your enemy gets
   its body, animations and AI.
5. Click **Create**. It's saved into your package right away
   (`enemies/goblin_chief.json`), and a test body appears in front of you.
6. Make it a chief:
   - **Stats**, **HP**: `3000` (a goblin has 650).
   - **Stats**, **Boss HP bars**: `2`. A goblin has none, so this gives the
     chief a boss bar with its name.
   - **Look**, **Size**: about `1.5x`.

   The test body changes as you go.
7. Click **Save** (or Ctrl+S), then **F2** to close the Studio.

Want to fight it first? With the Studio closed, press **F3**, pick
`goblin_chief` under **Enemies** and click **Spawn**.

**Use it**: in `next_wave`, spawn it by its id like any game enemy:

```lua
local function next_wave(api)
    wave = wave + 1
    for i = 1, wave + 2 do
        local spot = SPOTS[(i - 1) % #SPOTS + 1]
        api.enemies.spawn("ch220000_00", spot, { tag = "wave", aggro = true })
    end
    if wave % 3 == 0 then
        api.enemies.spawn("goblin_chief", SPOTS[1], { tag = "wave", aggro = true })
    end
    fighting = true
    status(api, "Wave " .. wave)
end
```

- `wave % 3 == 0` is true in waves 3, 6, 9...
- The chief gets the `"wave"` tag too, so the next wave waits for it like
  for any goblin.

Your enemies are part of your package: friends who join get them with the
rest, with nothing to install. More on what Forge enemies can do is in
[Enemies](3-enemies.md#your-own-enemies).

That's a whole game mode. The [finished version](examples/example/first_wave)
has both optional steps (the Goblin Chief's file too) and a few touches, like
a "Wave cleared!" line and bodies that disappear after a while.

## 4. Give it a card

When you pick a mode to host on the Play tab, the launcher shows its card: a
picture, the description, who made it, the credits and the licenses. All of
it comes from `package.json`. Add these next to `name` and `authors`:

```json
"thumbnail": "thumbnail.png",
"credits": [
    { "name": "Mia", "for": "testing every wave" }
],
"licenses": [
    { "for": "the wolf model", "license": "Standard License (purchased)",
      "author": "Some Artist", "url": "https://..." }
],
```

The entry above shows what one looks like once your mode uses a bought model.
The [finished First Wave](examples/example/first_wave) has one too: its
picture, painted by [that.darn.maria](https://www.instagram.com/that.darn.maria)
and only licensed for that example.

### A picture

Put a PNG or JPG into your package folder and name it in `thumbnail`. A file
alone isn't picked up. Make it square: the launcher shows it in a square and
fits the whole picture in.

### Credits

Thank the people who helped: testers, a friend who drew your picture,
someone whose code you were allowed to borrow. `name` is needed; `for` and
`url` (a link to their page) are optional. The card shows
`Mia - testing every wave`.

### Licenses

List everything in your mode that you use under someone else's terms: a model
you bought, a sound under CC BY, a font. `license` is the license's name and
is needed; `for`, `author` and `url` (a link to the license or the store page)
are optional. The card shows
`the wolf model: Standard License (purchased) by Some Artist (https://...)`.

The entry already names the author, so a licensed asset needs no credits line
as well.

> **Check that you may share it.** Listing a license doesn't make sharing
> allowed. Many bought assets forbid handing out the files themselves, and a
> package does exactly that: everyone who installs your mode gets them. Before
> you share, check that the asset's license allows putting it into a mod
> others download.

Your own license is optional. One entry like
`{ "for": "scripts", "license": "MIT", "author": "frog" }` tells others what
they may do with your work. [choosealicense.com](https://choosealicense.com)
explains the common ones in plain words.

A license's full text can't go into the package: outside `client/`, a package
only holds `.json`, `.lua`, `.png` and `.jpg` files. Link to it with `url`
instead. If your mode has a GitHub repository, keep the texts there.

The card shows three lines of credits and three of licenses, so keep them
short.

> **A typo here counts.** A picture that isn't there or a credit without a
> `name` marks the whole package as broken. The launcher says what's wrong
> and won't host it until you fix it.

## 5. Play it

1. Go to the **Play** tab and click **Forge**.
2. Click **Play alone**, pick **First Wave** in the list, and click **Play alone**
   at the bottom.

Playing alone needs no lobby and no internet, so it's the quickest way to test.
Everyone plays a throwaway copy of their character, so nothing in your story
save changes.

> **Changed a script?** Your scripts are read when the mode starts. Start the
> game again from the launcher to see the change.

## 6. When something goes wrong

Mistakes don't crash the game. Instead:

- A **red line** appears at the top of the host's screen, with a count if it
  keeps happening.
- In the REFramework menu (Insert key), the **Game Modes** section shows your
  mode, the players and the error.
- The full error with its line number is in `re2_framework_log.txt` in the
  game folder. `api.log.info("...")` writes your own lines there too.

## 7. Invite your friends

To play together, choose **Host a game** instead of Play alone, click **Create
lobby**, and **Start game** once your friends are in. Friends go to **Play**, **Forge**, **Join a
game** and paste your lobby code. The launcher downloads your mode for them
when they join, so for a mode like this one they don't have to install
anything.

**Next:** [How a mode works](2-how-it-works.md)
