-- ============================================================================
-- MODULE IMPORTS
-- ============================================================================

local Constants = require("scripts.constants")
local Util = require("scripts.util")
local State = require("scripts.state")
local Visualization = require("scripts.visualization")
local GhostBuilder = require("scripts.ghost-builder")
local Deconstructor = require("scripts.deconstructor")
local GUI = require("scripts.gui")
local TickHandler = require("scripts.tick-handler")
local Commands = require("scripts.commands")

-- ============================================================================
-- MODULE WIRING
-- ============================================================================

-- Wire up cross-module dependencies
GUI.set_tick_handler(TickHandler.on_tick)

-- Local aliases
local COLORS = Constants.COLORS

-- ============================================================================
-- LIFECYCLE HOOKS
-- ============================================================================

script.on_init(function()
    storage.companion_state = storage.companion_state or {}
end)

script.on_load(function()
    -- Re-register tick handler if any player had mod enabled
    if State.should_register_tick_handler() then
        script.on_event(defines.events.on_tick, TickHandler.on_tick)
    end
end)

script.on_configuration_changed(function()
    if not storage.companion_state then
        storage.companion_state = {}
    end

    -- Sync shortcut states for all players
    GUI.sync_all_shortcuts()

    if State.any_player_enabled() then
        script.on_event(defines.events.on_tick, TickHandler.on_tick)
    end
end)

-- ============================================================================
-- EVENT HANDLERS
-- ============================================================================

-- Player lifecycle - sync shortcut state
script.on_event(defines.events.on_player_created, function(event)
    if not storage.companion_state then storage.companion_state = {} end
    local player = game.get_player(event.player_index)
    if player then
        GUI.update_shortcut(player)
    end
end)

script.on_event(defines.events.on_player_joined_game, function(event)
    if not storage.companion_state then storage.companion_state = {} end
    local player = game.get_player(event.player_index)
    if player then
        GUI.update_shortcut(player)
    end
end)

-- Shortcut interaction
script.on_event(defines.events.on_lua_shortcut, function(event)
    GUI.on_shortcut(event)
end)

-- Keyboard shortcut (Shift + C)
script.on_event("companion-toggle-input", function(event)
    local player = game.get_player(event.player_index)
    if player then
        GUI.toggle(player)
    end
end)

-- Inventory changes - refresh ghost visualizations
script.on_event(defines.events.on_player_main_inventory_changed, function(event)
    local player = game.get_player(event.player_index)
    if not player then return end

    local state = State.get_player_state(event.player_index)
    if state.enabled then
        Visualization.clear_ghost_visualizations(player)
    end
end)

-- Entity built - add visualization for new ghosts missing resources
script.on_event(defines.events.on_built_entity, function(event)
    local player = game.get_player(event.player_index)
    if not player then return end

    local state = State.get_player_state(event.player_index)
    if not state.enabled then return end

    if event.created_entity and event.created_entity.valid and event.created_entity.name == "entity-ghost" then
        if player.character then
            local ghost = event.created_entity
            local build_distance = player.character.build_distance

            if Util.distance(player.character.position, ghost.position) <= build_distance then
                local can_build = GhostBuilder.check_buildable(player, ghost)
                -- Only show indicator for ghosts we can't build (missing resources)
                if not can_build then
                    local rendering_id = Visualization.create_ghost_indicator(player, ghost)
                    if rendering_id then
                        state.ghost_visualizations[ghost.unit_number] = {
                            rendering_id = rendering_id
                        }
                    end
                end
            end
        end
    else
        Visualization.clear_ghost_visualizations(player)
    end
end)

-- Ghost deconstructed - cleanup visualization
script.on_event(defines.events.on_pre_ghost_deconstructed, function(event)
    local ghost = event.ghost
    if not ghost or not ghost.valid then return end

    for player_index, state in pairs(storage.companion_state or {}) do
        if state.enabled and state.ghost_visualizations then
            local vis_data = state.ghost_visualizations[ghost.unit_number]
            if vis_data and vis_data.rendering_id then
                vis_data.rendering_id.destroy()
                state.ghost_visualizations[ghost.unit_number] = nil
            end
        end
    end
end)

-- Entity mined - handle deconstruction completion
script.on_event(defines.events.on_player_mined_entity, function(event)
    local player = game.get_player(event.player_index)
    if not player then return end

    local state = State.get_player_state(event.player_index)
    if not state.enabled then return end

    local current = Deconstructor.get_current(player)
    if current then
        local mined_entity = event.entity

        if current == mined_entity or not current.valid then
            Deconstructor.record_completion(player, event.tick)

            -- Show flying text if enabled
            if Constants.show_flying_text() then
                player.create_local_flying_text {
                    text = Constants.SYMBOL_DECONSTRUCT_SUCCESS,
                    position = mined_entity.position,
                    color = COLORS.TEXT_DECONSTRUCT
                }
            end
        end
    end
end)

-- Runtime settings changed - refresh visualizations for all enabled players
script.on_event(defines.events.on_runtime_mod_setting_changed, function(event)
    if event.setting == "companion-show-build-radius" then
        -- Build radius setting affects all players
        for player_index, state in pairs(storage.companion_state or {}) do
            if state.enabled then
                local player = game.get_player(player_index)
                if player then
                    if Constants.show_build_radius() then
                        -- Setting turned ON - create circle
                        if not state.build_radius_circle and player.character then
                            state.build_radius_circle = Visualization.create_build_radius_circle(player)
                        end
                    else
                        -- Setting turned OFF - destroy circle
                        Visualization.destroy_build_radius_circle(player)
                    end
                end
            end
        end
    end
end)

-- ============================================================================
-- CONSOLE COMMANDS
-- ============================================================================

Commands.register()
