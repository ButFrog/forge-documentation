-- Demon Pack's client script. It runs on every player's game in each mode
-- that has this library, before the mode's own client script. Its HUD ids,
-- window ids and message names get "example/demon_pack:" in front, so they
-- never meet the mode's.
--
-- What it returns besides its callbacks is for modes to use:
--   local demons = api.library("example/demon_pack")
--   demons.warn("The Demon Caller is here!", 4)
--   demons.show_bestiary()

local M = {}

local own          -- this library's client api, while a mode with it runs
local take_down    -- the timer that clears the warning

-- The bestiary: a window on this player's screen only. Each tab holds its own
-- lines, so switching tabs needs no one else.
local BESTIARY = {
    title = "Bestiary",
    closable = true,
    { kind = "tabs", id = "demon", value = "imp", tabs = {
        { id = "imp", label = "Imp", content = {
            { kind = "text", text = "Small, red and never alone." },
            { kind = "text", text = "The Demon Caller calls them three at a time." },
        } },
        { id = "caller", label = "Demon Caller", content = {
            { kind = "text", text = "Calls imps out of the dark." },
            { kind = "text", text = "When it falls, the imps it called go with it." },
        } },
    } },
    { kind = "button", id = "close", label = "Close" },
}

function M.on_start(api)
    own = api
    api.ui.on("bestiary", function(event)
        if event.element == "close" then
            api.ui.hide("bestiary")
        end
    end)
end

function M.on_stop()
    own = nil
    take_down = nil
end

-- A red warning near the top of the screen, for `seconds` (3 if left out).
-- A new warning replaces the one showing.
function M.warn(text, seconds)
    own.hud.text("warning", text, 20, 160, own.hud.RED)
    if take_down then
        own.timer.cancel(take_down)
    end
    take_down = own.timer.after(seconds or 3, function()
        take_down = nil
        own.hud.clear("warning")
    end)
end

-- Opens the bestiary on this player's screen. Close (or Back) shuts it.
function M.show_bestiary()
    own.ui.show("bestiary", BESTIARY)
end

function M.hide_bestiary()
    own.ui.hide("bestiary")
end

return M
