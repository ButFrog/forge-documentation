-- Demon Hunt: a mode built on the example/demon_pack library.
--
-- Everyone plays the library's Demon Hunter, with its core skill and its
-- augment (the guild doesn't sell during a mode). Players step into the circle;
-- each player's game counts a few seconds and tells these rules "ready"
-- (client/scripts/init.lua). Once everyone is ready, the Demon Caller comes
-- with its imps. Every demon slain counts for the party, on every screen.
-- The Caller's fall gives everyone a Demon Blade.

local M = {}

-- The library's content goes by its full name.
local PACK = "example/demon_pack/"
local CALLER = PACK .. "demon_caller"
local IMP = PACK .. "imp"
local BLADE = PACK .. "demon_blade"
local HUNTER = PACK .. "demon_hunter"
local FOCUS = PACK .. "hunters_focus"   -- the Demon Hunter's core skill
local BANE = PACK .. "demon_bane"       -- and its augment

-- The game's items by id (docs/mode_guide/reference/items.md).
local SWORD = 1000
local SHIELD = 2200

local IMPS = 3     -- imps at the start for one player (each extra player adds one)
local PAUSE = 5    -- seconds between steps

local CIRCLE = {
    pos = { x = 685.10, y = 74.70, z = 2053.89 },
    radius = 4,
    color = 0xFFFF4040,
    label = "Stand here when you're ready",
}
local CALLER_SPOT = { x = 704.23, y = 73.71, z = 1994.96 }
local IMP_SPOTS = {
    { x = 715.00, y = 73.52, z = 2002.84 },
    { x = 703.90, y = 73.63, z = 2002.90 },
    { x = 693.58, y = 73.68, z = 1994.18 },
    { x = 682.74, y = 73.92, z = 1996.98 },
}

local run = {}

-- ── small helpers ───────────────────────────────────────────────────────────

local function has(list, value)
    for _, item in ipairs(list) do
        if item == value then return true end
    end
    return false
end

-- Hunter's Focus and Demon Bane, the augment in the Demon Hunter's first slot.
local function give_focus_and_bane(api, player)
    local ok, reason = api.characters.learn_core(player.pid, FOCUS)
    if ok then ok, reason = api.characters.learn_augment(player.pid, BANE) end
    if ok then ok, reason = api.characters.equip_augment(player.pid, HUNTER, 0, BANE) end
    if not ok then
        api.log.info("no Hunter's Focus or Demon Bane for " .. player.steam_name .. ": " .. tostring(reason))
    end
end

-- Everyone a Demon Hunter with a sword and a shield, once their character has
-- loaded. A change of vocation takes the weapons off, so they go on after it.
local function prepare_characters(api)
    for _, player in ipairs(api.players.all()) do
        if not run.prepared[player.pid] and api.characters.ready(player.pid) then
            run.prepared[player.pid] = true
            local ok, reason = api.characters.set_vocation(player.pid, HUNTER)
            if not ok then
                api.log.info("no Demon Hunter for " .. player.steam_name .. ": " .. tostring(reason))
            else
                give_focus_and_bane(api, player)
                if not api.characters.get(player.pid).equipment[0] then
                    api.characters.equip(player.pid, 0, SWORD)
                    api.characters.equip(player.pid, 1, SHIELD)
                end
            end
        end
    end
end

local function clear_enemies(api)
    for _, tag in ipairs({ "caller", "demons" }) do
        for id in api.enemies.each(tag) do
            api.enemies.despawn(id)
        end
    end
end

-- ── the phases ──────────────────────────────────────────────────────────────
-- The client script shows each phase from the state table "hunt".

local function gather(api)
    run.hunt.phase = "gather"
    api.state.table("ready"):clear()
    api.markers.show("ready", CIRCLE)
end

local function start_hunt(api)
    api.markers.hide("ready")
    clear_enemies(api)   -- the bodies of the last round
    run.hunt.slain = 0
    run.hunt.phase = "hunt"
    -- what the Caller summons gets the tag "demons" too
    local id, reason = api.enemies.spawn(CALLER, CALLER_SPOT,
        { tag = "caller", summon_tag = "demons", aggro = true })
    if not id then api.log.info("the Demon Caller did not spawn: " .. tostring(reason)) end
    for i = 1, IMPS + api.players.count() - 1 do
        local spot = IMP_SPOTS[(i - 1) % #IMP_SPOTS + 1]
        id, reason = api.enemies.spawn(IMP, spot, { tag = "demons", aggro = true, corpse_lifetime = 15 })
        if not id then api.log.info("an imp did not spawn: " .. tostring(reason)) end
    end
end

local function win(api)
    run.hunt.phase = "won"
    for _, player in ipairs(api.players.all()) do
        local ok, reason = api.characters.give_item(player.pid, BLADE, 1)
        if not ok then
            api.log.info("no Demon Blade for " .. player.steam_name .. ": " .. tostring(reason))
        end
    end
    api.timer.after(PAUSE * 3, function() gather(api) end)
end

-- ── what the framework calls ────────────────────────────────────────────────

function M.on_start(api)
    -- prepared: the players already made Demon Hunters
    run = { prepared = {}, hunt = api.state.vars("hunt") }

    -- The client scripts' votes. A player can change their client script,
    -- so the rules check for themselves that the player stands in the circle.
    api.mailbox.on("ready", function(_, from)
        if run.hunt.phase ~= "gather" then return end
        if not has(api.markers.inside("ready"), from) then
            api.mailbox.send(from, "not_in_circle", {})
            return
        end
        local ok, reason = api.state.table("ready"):set(from, { ready = true })
        if not ok then api.log.info("no ready for " .. from .. ": " .. tostring(reason)) end
    end)
    api.mailbox.on("not_ready", function(_, from)
        api.state.table("ready"):remove(from)
    end)

    gather(api)
end

function M.on_tick(api)
    prepare_characters(api)
    if run.hunt.phase == "gather" then
        local ready = api.state.table("ready"):count()
        if ready > 0 and ready == api.players.count() then
            start_hunt(api)
        end
    elseif run.hunt.phase == "hunt" and api.enemies.count("caller", "alive") == 0 then
        win(api)
    end
end

function M.on_enemy_killed(api, kill)
    if run.hunt.phase == "hunt" and (kill.tag == "demons" or kill.tag == "caller") then
        run.hunt.slain = run.hunt.slain + 1
    end
end

function M.on_wipe(api)
    run.hunt.phase = "lost"
    api.timer.after(PAUSE, function()
        clear_enemies(api)
        api.players.revive("all")
        api.players.heal("all")
        gather(api)
    end)
end

function M.on_player_leave(api, player)
    api.state.table("ready"):remove(player.pid)
end

function M.on_stop(api)
    clear_enemies(api)
end

return M
