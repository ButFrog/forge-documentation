-- First Wave: goblins attack in waves. Every wave brings one more goblin,
-- every third wave their chief too. If everyone goes down, the run starts
-- over from wave 1.

local M = {}

-- Where the goblins appear (the arena south of the spawn).
local SPOTS = {
    { x = 703.90, y = 73.63, z = 2002.90 },
    { x = 693.58, y = 73.68, z = 1994.18 },
    { x = 682.74, y = 73.92, z = 1996.98 },
}
local GOBLIN = "ch220000_00"   -- the game's goblin
local CHIEF = "goblin_chief"   -- ours, made in Forge Studio: enemies/goblin_chief.json
local PAUSE = 5                -- seconds between waves

local wave = 0
local fighting = false
local pause = 0     -- seconds left until the next wave
local shown = nil   -- the number on screen right now

-- One line of text at the top of every player's screen.
local function status(api, text)
    api.ui.show("all", "status", {
        anchor = "top",
        input = "none",   -- just text, players keep control
        frame = false,
        { kind = "text", text = text },
    })
end

local function spawn(api, kind, spot)
    local id, reason = api.enemies.spawn(kind, spot, { tag = "wave", aggro = true, corpse_lifetime = 10 })
    if not id then
        api.log.info(kind .. " did not spawn: " .. tostring(reason))
    end
end

local function next_wave(api)
    wave = wave + 1
    local goblins = wave + 2
    for i = 1, goblins do
        spawn(api, GOBLIN, SPOTS[(i - 1) % #SPOTS + 1])
    end
    local text = "Wave " .. wave .. ": " .. goblins .. " goblins"
    if wave % 3 == 0 then
        spawn(api, CHIEF, SPOTS[1])
        text = text .. " and their chief"
    end
    fighting = true
    status(api, text)
end

function M.on_start(api)
    wave = 0
    fighting = false
    pause, shown = PAUSE, nil
    status(api, "Get ready...")
end

-- Runs every frame on the host; dt is the seconds since the last one.
function M.on_tick(api, dt)
    if pause > 0 then
        -- the countdown to the next wave
        pause = pause - dt
        local seconds = math.ceil(pause)
        if pause <= 0 then
            next_wave(api)
        elseif seconds ~= shown then
            shown = seconds
            local cleared = wave > 0 and ("Wave " .. wave .. " cleared! ") or ""
            status(api, cleared .. "Next wave in " .. seconds)
        end
    elseif fighting and api.enemies.count("wave", "alive") == 0 then
        fighting = false
        pause, shown = PAUSE, nil
    end
end

-- Everyone is down at once.
function M.on_wipe(api)
    fighting = false
    pause = 0   -- no countdown meanwhile: the restart below brings wave 1
    status(api, "Everyone fell in wave " .. wave .. ". Back to wave 1!")
    api.timer.after(PAUSE, function()
        for id in api.enemies.each("wave") do
            api.enemies.despawn(id)
        end
        api.players.revive("all")
        wave = 0
        next_wave(api)
    end)
end

-- A late joiner gets a status line too ("all" means everyone here now,
-- the new player included).
function M.on_player_join(api, player)
    status(api, "Welcome, " .. player.steam_name .. "! Your player ID is " .. player.pid)
end

return M
