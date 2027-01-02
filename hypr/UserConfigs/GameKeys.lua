-- Disable Caps Lock while a listed game is focused.
--
-- keyd turns Caps Lock into Escape and physical Escape into backtick before
-- Hyprland sees them. So, only while a listed game is focused:
--   Caps Lock (arrives as Escape)   -> ignored
--   Escape    (arrives as backtick) -> Escape, so the game can still be paused
--
-- To add a game, focus it and use the "class" from `hyprctl activewindow`.

local games = {
    ["steam_app_960170"] = true, -- DJMAX RESPECT V
    ["steam_app_1761390"] = true, -- Hatsune Miku: Project DIVA Mega Mix+
}

-- code:9 is the physical Escape position. The name "Escape" would resolve to the
-- Caps Lock position here because of the caps:escape option in KeyRemap.lua.
local function escape(state)
    return hl.dsp.send_key_state({ mods = "", key = "code:9", state = state, window = "activewindow" })
end

local binds = {
    hl.bind("Escape", hl.dsp.no_op(), { ignore_mods = true, description = "Game: ignore Caps Lock" }),
    hl.bind("grave", escape("down"), { description = "Game: Escape press" }),
    hl.bind("grave", escape("up"), { release = true, description = "Game: Escape release" }),
}

local function update()
    local window = hl.get_active_window()
    local in_game = window ~= nil and games[window.class] == true
    for _, bind in ipairs(binds) do
        bind:set_enabled(in_game)
    end
end

hl.on("window.active", update)
update()
