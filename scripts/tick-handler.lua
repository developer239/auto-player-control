-- Auto Player Control mod tick handler module
-- Main game loop for auto-building and deconstruction

local Constants = require("scripts.constants")
local Visualization = require("scripts.visualization")
local GhostBuilder = require("scripts.ghost-builder")
local Deconstructor = require("scripts.deconstructor")

local COLORS = Constants.COLORS

local TickHandler = {}

-- ============================================================================
-- VISUALIZATION UPDATE HELPER
-- ============================================================================

--- Update all visualizations for a player (missing resource indicators)
--- @param player LuaPlayer The player to update visualizations for
--- @param state table The player's companion state
function TickHandler.update_visualizations(player, state)
    -- Recreate build radius circle if missing and enabled
    if not state.build_radius_circle and Constants.show_build_radius() then
        state.build_radius_circle = Visualization.create_build_radius_circle(player)
    end

    -- Missing material indicators for ghosts that can't be built
    local show_indicators = Constants.show_missing_indicators()

    -- If indicators are disabled, clear all and return
    if not show_indicators then
        Visualization.clear_ghost_visualizations(player)
        return
    end

    local ghosts_in_range = GhostBuilder.find_ghosts_in_range(player)
    local unbuildable_ghosts = {}
    for _, ghost in pairs(ghosts_in_range) do
        if ghost.valid then
            local can_build = GhostBuilder.check_buildable(player, ghost)
            if not can_build then
                unbuildable_ghosts[ghost.unit_number] = ghost
            end
        end
    end

    -- Remove visualizations for ghosts that are no longer unbuildable or in range
    if state.ghost_visualizations then
        for entity_number, vis_data in pairs(state.ghost_visualizations) do
            if not unbuildable_ghosts[entity_number] then
                if vis_data.rendering_id then
                    vis_data.rendering_id.destroy()
                end
                state.ghost_visualizations[entity_number] = nil
            end
        end
    else
        state.ghost_visualizations = {}
    end

    -- Add visualizations for new unbuildable ghosts
    for entity_number, ghost in pairs(unbuildable_ghosts) do
        if not state.ghost_visualizations[entity_number] then
            local rendering_id = Visualization.create_ghost_indicator(player, ghost)
            if rendering_id then
                state.ghost_visualizations[entity_number] = {
                    rendering_id = rendering_id
                }
            end
        end
    end
end

-- ============================================================================
-- MAIN TICK HANDLER
-- ============================================================================

--- Main tick handler - processes all enabled players
--- @param event EventData.on_tick The tick event
function TickHandler.on_tick(event)
    -- Get current settings values
    local auto_build_ticks = Constants.get_auto_build_ticks()
    local visualization_ticks = Constants.get_visualization_ticks()
    local deconstruct_delay_ticks = Constants.get_deconstruct_delay_ticks()

    for player_index, state in pairs(storage.companion_state or {}) do
        if state.enabled then
            local player = game.get_player(player_index)

            if player and player.connected and player.character then
                -- ===== DECONSTRUCTION (every tick for continuous mining) =====
                local marked_entities = Deconstructor.get_marked_sorted(player)

                if #marked_entities > 0 then
                    if Deconstructor.get_current(player) then
                        if Deconstructor.is_current_valid(player) then
                            -- Continue mining
                            Deconstructor.continue_mining(player, Deconstructor.get_current(player))
                        else
                            -- Entity no longer valid, stop
                            Deconstructor.stop(player)
                        end
                    else
                        -- Start new deconstruction if delay has passed
                        if Deconstructor.delay_passed(player, event.tick, deconstruct_delay_ticks) then
                            Deconstructor.start(player, marked_entities[1])
                        end
                    end
                else
                    if Deconstructor.get_current(player) then
                        Deconstructor.stop(player)
                    end
                end

                -- ===== AUTO-BUILD (rate limited) =====
                if event.tick % auto_build_ticks == 0 then
                    if not Deconstructor.has_marked_entities(player) then
                        local buildable = GhostBuilder.get_buildable_sorted(player)

                        if #buildable > 0 then
                            local ghost_data = buildable[1]
                            local ghost_unit_number = ghost_data.ghost.unit_number
                            local ghost_position = ghost_data.ghost.position

                            local success = GhostBuilder.try_build(player, ghost_data.ghost)

                            if success then
                                -- Show flying text if enabled
                                if Constants.show_flying_text() then
                                    player.create_local_flying_text {
                                        text = Constants.SYMBOL_BUILD_SUCCESS,
                                        position = ghost_position,
                                        color = COLORS.TEXT_SUCCESS
                                    }
                                end

                                -- Remove visualization for built ghost
                                if state.ghost_visualizations[ghost_unit_number] then
                                    local vis_data = state.ghost_visualizations[ghost_unit_number]
                                    if vis_data.rendering_id then
                                        vis_data.rendering_id.destroy()
                                    end
                                    state.ghost_visualizations[ghost_unit_number] = nil
                                end
                            end
                        end
                    end
                end

                -- ===== VISUALIZATION UPDATES (rate limited) =====
                if event.tick % visualization_ticks == 0 then
                    TickHandler.update_visualizations(player, state)
                end

            elseif state.build_radius_circle or
                    (state.ghost_visualizations and next(state.ghost_visualizations)) then
                -- Player disconnected or lost character, cleanup
                Visualization.clear_all(player)
            end
        end
    end
end

return TickHandler
