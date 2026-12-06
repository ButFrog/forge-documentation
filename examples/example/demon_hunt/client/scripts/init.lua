-- Demon Hunt's client script. It runs on every player's game, the host's
-- too. It opens the library's bestiary, shows the hunt from the rules'
-- state, counts down while its own player stands in the circle, then tells
-- the rules "ready" (the mailbox).

local M = {}

local HOLD = 3          -- seconds in the circle before this player is ready
local X, Y = 20, 200    -- where the line goes on the screen

local demons            -- the demon_pack library's client script
local held = 0          -- seconds this player has stood in the circle
local sent = false      -- whether this player told the rules "ready"
local last_phase

local function in_circle(api)
    local me = api.players.me()
    if not me then return false end
    for _, pid in ipairs(api.markers.inside("ready")) do
        if pid == me.pid then return true end
    end
    return false
end

local function tell_rules(api, kind)
    api.mailbox.send(api.authority.pid(), kind, {})
end

local function gather(api, dt)
    if in_circle(api) then
        held = held + dt
        if not sent and held >= HOLD then
            sent = true
            tell_rules(api, "ready")
        end
    else
        held = 0
        if sent then
            sent = false
            tell_rules(api, "not_ready")
        end
    end

    local ready = api.state.table("ready")
    local line = "Ready: " .. ready:count() .. " of " .. api.players.count()
    local me = api.players.me()
    if me and ready:get(me.pid) then
        line = line .. "  (you're ready)"
    elseif held > 0 then
        line = line .. "  (you in " .. math.ceil(HOLD - held) .. ")"
    end
    api.hud.text("line", line, X, Y, api.hud.WHITE)
end

function M.on_start(api)
    demons = api.library("example/demon_pack")
    demons.show_bestiary()   -- know your enemy (a window on this screen only)
    -- the rules didn't see this player in the circle: count again
    api.mailbox.on("not_in_circle", function()
        held, sent = 0, false
    end)
end

function M.on_tick(api, dt)
    local hunt = api.state.vars("hunt")
    if hunt.phase ~= last_phase then
        last_phase = hunt.phase
        held, sent = 0, false   -- every round asks again
        if hunt.phase == "hunt" then
            demons.hide_bestiary()
            demons.warn("The Demon Caller is here!", 4)
        end
    end

    if hunt.phase == "gather" then
        gather(api, dt)
    elseif hunt.phase == "hunt" then
        api.hud.text("line", "Demons slain: " .. hunt.slain, X, Y, api.hud.YELLOW)
    elseif hunt.phase == "won" then
        api.hud.text("line", "Victory! Demons slain: " .. hunt.slain .. ". A Demon Blade for everyone.",
            X, Y, api.hud.GREEN)
    elseif hunt.phase == "lost" then
        api.hud.text("line", "The demons win this time...", X, Y, api.hud.RED)
    end
end

return M
