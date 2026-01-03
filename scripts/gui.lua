-- Auto Player Control mod GUI module
-- Handles shortcut toggle logic

local Constants = require("scripts.constants")
local State = require("scripts.state")
local Visualization = require("scripts.visualization")
local Deconstructor = require("scripts.deconstructor")

local SHORTCUT_NAME = "companion-toggle"
local COLORS = Constants.COLORS

local GUI = {}

-- Store reference to tick handler (set by control.lua)
local tick_handler_ref = nil

--- Set the tick handler function reference
--- @param handler function The on_tick handler function
function GUI.set_tick_handler(handler)
    tick_handler_ref = handler
end

-- ============================================================================
-- SHORTCUT STATE
-- ============================================================================

--- Update the shortcut toggled state for a player
--- @param player LuaPlayer The player whose shortcut to update
function GUI.update_shortcut(player)
    local state = State.get_player_state(player.index)
    player.set_shortcut_toggled(SHORTCUT_NAME, state.enabled)
end

--- Sync shortcut state for all players (used on load/config change)
function GUI.sync_all_shortcuts()
    for _, player in pairs(game.players) do
        GUI.update_shortcut(player)
    end
end

-- ============================================================================
-- TOGGLE LOGIC
-- ============================================================================

--- Toggle the companion mod for a player
--- @param player LuaPlayer The player to toggle for
function GUI.toggle(player)
    local state = State.get_player_state(player.index)
    state.enabled = not state.enabled

    GUI.update_shortcut(player)

    if state.enabled then
        -- Create build radius circle
        state.build_radius_circle = Visualization.create_build_radius_circle(player)

        player.print({"companion-messages.enabled"}, COLORS.TEXT_ENABLED)

        -- Register tick handler
        if tick_handler_ref then
            script.on_event(defines.events.on_tick, tick_handler_ref)
        end
    else
        Deconstructor.stop(player)
        Visualization.clear_all(player)

        player.print({"companion-messages.disabled"}, COLORS.TEXT_DISABLED)

        -- Unregister only if no players have mod enabled
        if not State.any_player_enabled() then
            script.on_event(defines.events.on_tick, nil)
        end
    end
end

--- Handle shortcut click events
--- @param event EventData.on_lua_shortcut The shortcut event
function GUI.on_shortcut(event)
    if event.prototype_name == SHORTCUT_NAME then
        local player = game.get_player(event.player_index)
        if player then
            GUI.toggle(player)
        end
    end
end

return GUI
