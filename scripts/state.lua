-- Auto Player Control mod state management
-- Handles player state initialization and lifecycle hooks

local State = {}

--- Default state structure for a player
--- @return table Fresh player state with all fields initialized
local function create_default_player_state()
    return {
        enabled = false,
        build_radius_circle = nil,
        ghost_visualizations = {},
        currently_deconstructing = nil,
        last_deconstruct_complete_tick = 0
    }
end

--- Get or initialize player state
--- @param player_index number The player index
--- @return table Player state table
function State.get_player_state(player_index)
    if not storage.companion_state then
        storage.companion_state = {}
    end

    if not storage.companion_state[player_index] then
        storage.companion_state[player_index] = create_default_player_state()
    end

    -- Ensure all fields exist (migration safety)
    local state = storage.companion_state[player_index]
    if not state.ghost_visualizations then state.ghost_visualizations = {} end
    if not state.currently_deconstructing then state.currently_deconstructing = nil end
    if not state.last_deconstruct_complete_tick then state.last_deconstruct_complete_tick = 0 end

    return state
end

--- Check if any player has the companion mod enabled
--- @return boolean True if at least one player has the mod enabled
function State.any_player_enabled()
    if not storage.companion_state then return false end

    for _, state in pairs(storage.companion_state) do
        if state.enabled then
            return true
        end
    end

    return false
end

--- Initialize storage on first mod load
function State.on_init()
    storage.companion_state = storage.companion_state or {}
end

--- Called when a save is loaded (no storage access allowed here)
--- Returns true if tick handler should be registered
--- @return boolean Whether any player was enabled
function State.should_register_tick_handler()
    if storage.companion_state then
        for _, state in pairs(storage.companion_state) do
            if state.enabled then
                return true
            end
        end
    end
    return false
end

--- Handle mod configuration changes (mod updates, etc.)
--- @param on_player_setup function Callback to set up each player (GUI creation, etc.)
function State.on_configuration_changed(on_player_setup)
    if not storage.companion_state then
        storage.companion_state = {}
    end

    -- Re-setup all players
    for _, player in pairs(game.players) do
        if on_player_setup then
            on_player_setup(player)
        end
    end
end

return State
