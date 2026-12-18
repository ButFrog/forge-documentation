-- The Demon Hunter's own script. It runs on every player's game wherever the
-- vocation is played: in the story (together, or a campaign played alone) and
-- in game modes.
-- While this player has the vocation's core skill or augment, a line on
-- their screen says so.

local M = {}

local function show(api, id, text, y, has_it)
    if has_it then
        api.hud.text(id, text, 20, y, api.hud.GREEN)
    else
        api.hud.clear(id)
    end
end

function M.on_tick(api)
    local me = api.players.me()
    if not me then
        return
    end
    show(api, "hunters_focus", "Hunter's Focus", 240, api.characters.has_core(me.pid, "hunters_focus"))
    show(api, "demon_bane", "Demon Bane", 260, api.characters.has_augment(me.pid, "demon_bane"))
end

return M
