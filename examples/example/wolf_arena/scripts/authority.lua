-- Wolf Arena: new characters start at level 20 in a Fighter's starter set.
-- Everyone steps into the circle, then three waves of wolves come, then the
-- pack leader. Each cleared wave pays gold. The leader pays
-- more, gives everyone a Packhunter's Helm and leaves a Greyfang's Fang on
-- his body for each player. If the whole party goes down, it's back to the
-- circle.

local settings = require("settings")   -- scripts/settings.lua

local M = {}

-- Our loot tables (DD2gether reads them from here when the mode starts).
M.loot = settings.LOOT

local run = {}   -- what is going on right now

-- ── small helpers ───────────────────────────────────────────────────────────

local function status(api, text)
    run.status = text
    api.ui.show("all", "status", {
        anchor = "top", input = "none", frame = false,
        { kind = "text", text = text },
    })
end

local function pay(api, gold)
    for _, player in ipairs(api.players.all()) do
        local ok, reason = api.characters.give_gold(player.pid, gold)
        if not ok then
            api.log.info("no gold for " .. player.steam_name .. ": " .. tostring(reason))
        end
    end
end

-- One of our items for every player, by its file name.
local function give_everyone(api, item)
    for _, player in ipairs(api.players.all()) do
        local ok, reason = api.characters.give_item(player.pid, item, 1)
        if not ok then
            api.log.info("no " .. item .. " for " .. player.steam_name .. ": " .. tostring(reason))
        end
    end
end

local function clear_enemies(api)
    for _, tag in ipairs({ "wolves", "leader" }) do
        for id in api.enemies.each(tag) do
            api.enemies.despawn(id)
        end
    end
end

local function leader_quest(api, state)
    api.quests.show("leader", {
        title = "The Pack Leader",
        summary = "The wolves' leader has come for you.",
        steps = { { text = "Defeat " .. settings.LEADER_NAME } },
        state = state,
    })
end

-- A character below START_LEVEL (new, or after Reset progress) gets that
-- level and the starter gear, once its record has loaded (api.characters
-- answers only then). A returning player keeps what they earned.
local function prepare_characters(api)
    for _, player in ipairs(api.players.all()) do
        if not run.prepared[player.pid] and api.characters.ready(player.pid) then
            run.prepared[player.pid] = true
            local character = api.characters.get(player.pid)
            if character.level < settings.START_LEVEL then
                local ok, reason = api.characters.set_level(player.pid, settings.START_LEVEL)
                if not ok then
                    api.log.info("no level for " .. player.steam_name .. ": " .. tostring(reason))
                end
                -- equip gives the item too when the character lacks it
                for slot, item in pairs(settings.STARTER_GEAR) do
                    ok, reason = api.characters.equip(player.pid, slot, item)
                    if not ok then
                        api.log.info("no gear in slot " .. slot .. " for " .. player.steam_name
                            .. ": " .. tostring(reason))
                    end
                end
            end
        end
    end
end

-- ── the phases ──────────────────────────────────────────────────────────────

-- The leader's body stays until the next round starts, so everyone can
-- search it for their fang.
local function wait_in_circle(api)
    api.quests.hide("leader")
    run.phase = "circle"
    api.markers.show("start", settings.CIRCLE)
    status(api, "Everyone into the circle to begin")
end

local function spawn_wave(api)
    run.phase = "wave"
    -- one more wolf for every player after the first
    local count = settings.WAVES[run.wave] + api.players.count() - 1
    for i = 1, count do
        local spot = settings.SPOTS[(i - 1) % #settings.SPOTS + 1]
        local id, reason = api.enemies.spawn(settings.WOLF, spot,
            { tag = "wolves", aggro = true, corpse_lifetime = 15 })
        if not id then api.log.info("a wolf did not spawn: " .. tostring(reason)) end
    end
    status(api, "Wave " .. run.wave .. " of " .. #settings.WAVES)
end

local function spawn_leader(api)
    run.phase = "leader"
    local id, reason = api.enemies.spawn(settings.WOLF, settings.LEADER_SPOT, {
        tag = "leader",
        aggro = true,
        loot = "leader",   -- the loot table in settings.LOOT
        -- tougher with more players
        stats = { hp = settings.LEADER_HP * api.players.count(), attack = settings.LEADER_ATTACK },
    })
    if not id then api.log.info("the leader did not spawn: " .. tostring(reason)) end
    leader_quest(api, "active")
    status(api, settings.LEADER_NAME .. " is here!")
end

-- A short break, then `next_step`.
local function pause(api, text, next_step)
    run.phase = "pause"
    status(api, text)
    api.timer.after(settings.PAUSE, function() next_step(api) end)
end

-- ── what the framework calls ────────────────────────────────────────────────

function M.on_start(api)
    run = { prepared = {} }   -- prepared: the players whose character was checked
    wait_in_circle(api)
end

function M.on_tick(api, dt)
    prepare_characters(api)
    if run.phase == "circle" then
        local inside = #api.markers.inside("start")
        if inside > 0 and inside == api.players.count() then
            api.markers.hide("start")
            clear_enemies(api)   -- the bodies of the last round
            run.wave = 1
            pause(api, "Here they come...", spawn_wave)
        end
    elseif run.phase == "wave" and api.enemies.count("wolves", "alive") == 0 then
        pay(api, settings.WAVE_GOLD)
        if run.wave < #settings.WAVES then
            run.wave = run.wave + 1
            pause(api, "Wave cleared! +" .. settings.WAVE_GOLD .. " gold", spawn_wave)
        else
            pause(api, "Something big is coming...", spawn_leader)
        end
    elseif run.phase == "leader" and api.enemies.count("leader", "alive") == 0 then
        pay(api, settings.LEADER_GOLD)
        give_everyone(api, settings.HELM)
        leader_quest(api, "complete")
        run.phase = "won"
        status(api, "Victory! +" .. settings.LEADER_GOLD .. " gold and a Packhunter's Helm."
            .. " Search " .. settings.LEADER_NAME .. " for his fang!")
        api.timer.after(settings.PAUSE * 3, function() wait_in_circle(api) end)
    end
end

function M.on_wipe(api)
    if run.phase == "leader" then leader_quest(api, "failed") end
    run.phase = "lost"
    status(api, "The pack wins this time...")
    api.timer.after(settings.PAUSE, function()
        clear_enemies(api)   -- the wolves still standing
        api.players.revive("all")
        api.players.heal("all")
        wait_in_circle(api)
    end)
end

function M.on_player_join(api, player)
    if run.status then status(api, run.status) end
end

function M.on_stop(api)
    clear_enemies(api)
end

return M
