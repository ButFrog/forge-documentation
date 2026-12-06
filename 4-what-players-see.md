# What players see

Your rules run on the host, so everything players see goes through the api.
Show something once, and DD2gether puts it on every player's screen.

## Windows

A window is a table: a few settings, then its contents from top to bottom.

```lua
api.ui.show("all", "status", {
    anchor = "top",
    input = "none",
    frame = false,
    { kind = "text", text = "Wave 3 of 5" },
})
```

- The first argument is **who**: `"all"`, or one player's id.
- The second is the window's **id**. Show the same id again to change it,
  `api.ui.hide("all", "status")` to remove it.

### A status line

The window above is the most useful one there is: `frame = false` draws just
the text, `input = "none"` leaves everyone in control. Use it for wave
counters, timers, hints.

### Asking a question

```lua
api.ui.show(pid, "path", api.ui.choice("Which way?", {
    { id = "left",  label = "The cave",   detail = "More enemies, more gold" },
    { id = "right", label = "The bridge", detail = "A boss waits" },
}))

api.ui.on("path", function(pid, event)
    if event.value then
        api.log.info(pid .. " picked " .. event.value)
        api.ui.hide(pid, "path")
    end
end)
```

`api.ui.on` hears what players do in that window: a button press
(`event.element`), a pick from a list or cards (`event.value`), or closing it
(`event.closed`).

There are ready-made windows for the common cases:

| Helper | Shows |
|---|---|
| `api.ui.choice(title, options)` | A list to pick from |
| `api.ui.cards(title, cards)` | Cards side by side (rewards, upgrades) |
| `api.ui.confirm(text, yes, no)` | A yes/no question |

Want more? Windows can also hold buttons, bars, tabs and rows. See the
[api reference](reference/api.md#apiui). Tabs that carry their own content
switch at once, without asking your rules.

A window only one player looks at, like a help page or a bestiary, can also
come from your [client script](9-client-scripts.md#your-own-windows), on that
player's screen alone.

## Quests

Put a quest in the game's own journal, with the banner, compass and map
marker players already know:

```lua
api.quests.show("leader", {
    title = "The Pack Leader",
    summary = "The wolves' leader has come for you.",
    steps = { { text = "Defeat Old Greyfang", marker = { x = 704.2, y = 73.7, z = 1995.0 } } },
    state = "active",
})
```

Show it again with `state = "complete"` or `"failed"` when it's over, and
`api.quests.hide("leader")` to remove it. The quest only displays things: your
rules decide when it's done and what it pays.

## Circles on the ground

A glowing circle with a label, and a way to see who's standing in it. Great
for "ready" spots, shops and votes:

```lua
api.markers.show("start", {
    pos = { x = 685.1, y = 74.7, z = 2053.9 },
    radius = 4,
    label = "Stand here to start",
})

-- later, in on_tick:
local inside = #api.markers.inside("start")
if inside == api.players.count() then
    api.markers.hide("start")
    -- everyone's ready!
end
```

## Objects in the world

Furniture, decorations, a barricade across the road: place the game's own
objects where you want them. Every player sees them, also one who joins
later.

<!-- TODO (owner): placing needs the view (after the bridge look) and the list of objects (the census); until then spawn refuses every name. -->

```lua
api.gimmicks.spawn("Gm80_046", { x = 690.0, y = 74.6, z = 2050.0 }, { id = "camp_table", yaw = 1.57 })

-- later
api.gimmicks.despawn("camp_table")
```

With `persist = true` an object is still there the next time you host, until
you despawn it, so players can come back to the camp they built. For now you
can place objects that stay put; things that break or can be carried come
later. See the [api reference](reference/api.md#apigimmicks).

## Time and weather

Set them at the start in `package.json` (`world`), or change them while you
play:

```lua
api.world.set_time(21.5)            -- half past nine in the evening
api.world.set_weather("Downpour")
api.world.set_day_minutes(0)        -- stop the clock
```

## Helping players

```lua
api.players.revive("all")       -- stand the fallen up
api.players.heal("all")         -- full health
api.players.warp("all", { x = 685.1, y = 74.7, z = 2053.9 })
api.players.allow_revives(false)  -- no helping each other up
```

## Find a position

Need coordinates for a spawn point or a circle? Drop this into `on_start`
while you build. Walk to the spot and read your position off the screen:

```lua
api.timer.every(0.5, function()
    local me = api.players.me()
    if me and me.pos then
        api.ui.show(me.pid, "where", {
            anchor = "bottom", input = "none", frame = false,
            { kind = "text", text = string.format("x = %.2f, y = %.2f, z = %.2f", me.pos.x, me.pos.y, me.pos.z) },
        })
    end
end)
```

Remove it before you share your mode.
