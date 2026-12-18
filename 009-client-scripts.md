# Client scripts

Your rules (`scripts/authority.lua`) run on the host only. A **client script**
runs on every player's game during your mode, the host's too. Use one when
every player should see or do something on their own screen: a line of text
that's always there, a name floating over an enemy, your own menu.

Players install it with your package. It's never sent over a lobby, so a
guest needs your package installed (the [GitHub download](7-github-releases.md)
does that for them).

## Your first one

Put a file at `client/scripts/init.lua` in your package. What it returns is
your mode's **client half**: callbacks like your rules have.

Say your rules count waves. Write the wave where every game can read it:

```lua
-- scripts/authority.lua
api.state.vars("match").wave = wave
```

And show it on every screen:

```lua
-- client/scripts/init.lua
local M = {}

function M.on_tick(api)
    local wave = api.state.vars("match").wave or 1
    api.hud.text("wave", "Wave " .. wave, 20, 200, api.hud.YELLOW)
end

return M
```

The callbacks are `on_start`, `on_tick`, `on_stop` and `on_ui`. Each gets the
**client api**: a smaller `api` than your rules have. It reads, shows and
talks, but changes nothing in the game for everyone. The full list is in the
[api reference](reference/api.md#the-client-half).

## Three ways to talk

Your rules and your client scripts are on different machines. They have three
ways to reach each other:

| | Use it for | Arrives |
|---|---|---|
| [`api.state`](reference/api.md#apistate) | What *is*: the wave, a score, a timer | Every game ends up with the latest value, also a player who joins late |
| [`api.net`](reference/api.md#apinet) | What changes all the time, or doesn't matter much: a position, an emote | Maybe. Send it again if it matters |
| [`api.mailbox`](reference/api.md#apimailbox) | What *happens* once: a purchase, a vote, "I'm ready" | Exactly once, in order |

Only your rules write state. A client script reads it.

## Asking the rules for something

A client script can't hand out gold or spawn an enemy. It asks the rules, and
the rules decide:

```lua
-- client/scripts/init.lua: the player wants to buy
api.mailbox.send(api.authority.pid(), "buy", { item = "ember_bow" })
```

```lua
-- scripts/authority.lua
api.mailbox.on("buy", function(data, from)
    local price = 300
    local character = api.characters.get(from)
    if not character or character.gold < price then
        api.mailbox.send(from, "buy_refused", { reason = "not enough gold" })
        return
    end
    api.characters.give_gold(from, -price)
    api.characters.give_item(from, data.item, 1)
end)
```

A client script's mailbox goes to the host only. Something between two
players, like a trade offer, goes through your rules, which pass it on.

**Check every request.** A player can change the client script on their own
PC, so your rules never take a client's word for what it has or may do. They
look it up themselves, as above.

## Your own windows

A client script can show windows too, in the same format as your rules'
[windows](4-what-players-see.md). They show on this player's screen only, and
nothing is sent, so they suit what only this player looks at: a help page, a
bestiary, a settings page, a list of live numbers.

```lua
-- client/scripts/init.lua
function M.on_start(api)
    api.ui.on("help", function(event)
        if event.element == "close" then api.ui.hide("help") end
    end)
    api.ui.show("help", {
        title = "How to play",
        { kind = "text", text = "Stand in the circle until you're ready." },
        { kind = "button", id = "close", label = "Close" },
    })
end
```

Showing a window again every tick is fine, so it can show state as it
changes. Tabs that carry their own content switch at once.

A decision still goes to your rules. A "Buy" button in your own window sends
the request by mailbox, and the rules check it, as above. Your rules' windows
check a pick themselves, so they're the better place for a vote or a reward
pick.

## Each player's own

Some things belong to one player: their gold in your shop, their quest log.
Give each player their own table with `to`:

```lua
-- scripts/authority.lua
api.state.vars("wallet", { to = player.pid }).gold = 120
```

Only that player's game gets it, and your client script reads it by the plain
name, so on every game it's that player's own:

```lua
-- client/scripts/init.lua
local gold = api.state.vars("wallet").gold or 0
api.hud.text("gold", gold .. " G", 20, 220)
```

These tables last for the session. To keep a value longer, store it in
[`api.data`](reference/api.md#apidata) and copy it into the player's table when
the mode starts.

## The host runs it too

The host is a player as well, so your client script runs there in exactly the
same way. Its messages to the host reach your rules on the same machine, and it
reads state like everyone else. Write it once, for every player.

## Outside game modes

Your client script belongs to your game mode and runs only there
(`api.session.kind` is `"mode"`, or `"studio"` in the Forge Studio).

A vocation can have a script of its own, which runs wherever the vocation is
played, the story included (together, or a campaign played alone). That's where
[your own core skills and augments](12-core-skills-and-augments.md) get their
effect.

## Libraries

A [library](8-libraries.md) can bring a client script of its own. It runs
before yours, and its names (message names, HUD ids) never meet yours. What
it returns besides its callbacks is yours to use:

```lua
local demons = api.library("frog/demon_pack")
demons.warn("The Demon Caller is here!", 4)
```

## A whole one

[demon_hunt](examples/example/demon_hunt) has a client script that does all of
the above. Players vote they're ready by standing in a circle: each player's
game counts down on its own screen and then tells the rules over the mailbox.
The rules check it, keep the votes and the kills in state, and every screen
shows them. Its library, [demon_pack](examples/example/demon_pack), brings the
warning line and a bestiary window with a tab for each demon.

## Plain REFramework

A client script can still use all of REFramework, as any script can.
