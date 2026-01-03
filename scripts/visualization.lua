-- Auto Player Control mod visualization module
-- Handles rendering: build radius circle and missing resource indicators

local Constants = require("scripts.constants")
local State = require("scripts.state")

local Visualization = {}

-- ============================================================================
-- BUILD RADIUS CIRCLE
-- ============================================================================

--- Create the build radius circle around the player's character
--- @param player LuaPlayer The player to create the circle for
--- @return LuaRenderObject|nil The rendering object or nil if no character or disabled
function Visualization.create_build_radius_circle(player)
    if not player.character then return nil end
    if not Constants.show_build_radius() then return nil end

    local character = player.character

    return rendering.draw_circle {
        color = Constants.COLORS.BUILD_RADIUS,
        radius = character.build_distance,
        filled = true,
        target = character,
        surface = character.surface,
        players = { player },
        draw_on_ground = true,
        visible = true
    }
end

--- Destroy the build radius circle for a player
--- @param player LuaPlayer The player whose circle to destroy
function Visualization.destroy_build_radius_circle(player)
    local state = State.get_player_state(player.index)
    if state.build_radius_circle then
        state.build_radius_circle.destroy()
        state.build_radius_circle = nil
    end
end

-- ============================================================================
-- MISSING RESOURCE INDICATORS
-- ============================================================================

--- Create a visualization overlay for a ghost entity missing resources
--- @param player LuaPlayer The player to show the visualization to
--- @param ghost LuaEntity The ghost entity
--- @return LuaRenderObject|nil The rendering object or nil if ghost invalid
function Visualization.create_ghost_indicator(player, ghost)
    if not ghost.valid then return nil end
    if not ghost.ghost_prototype then return nil end

    local selection_box = ghost.ghost_prototype.selection_box
    if not selection_box then return nil end

    return rendering.draw_rectangle {
        color = Constants.COLORS.GHOST_MISSING,
        filled = true,
        left_top = {
            entity = ghost,
            offset = selection_box.left_top
        },
        right_bottom = {
            entity = ghost,
            offset = selection_box.right_bottom
        },
        surface = ghost.surface,
        players = { player },
        draw_on_ground = false,
        visible = true
    }
end

--- Clear all ghost visualizations for a player
--- @param player LuaPlayer The player whose visualizations to clear
function Visualization.clear_ghost_visualizations(player)
    local state = State.get_player_state(player.index)
    if not state.ghost_visualizations then
        state.ghost_visualizations = {}
        return
    end

    for _, vis_data in pairs(state.ghost_visualizations) do
        if vis_data.rendering_id then
            vis_data.rendering_id.destroy()
        end
    end
    state.ghost_visualizations = {}
end

-- ============================================================================
-- COMBINED CLEANUP
-- ============================================================================

--- Clear all visualizations for a player (radius, ghosts)
--- @param player LuaPlayer The player whose visualizations to clear
function Visualization.clear_all(player)
    Visualization.destroy_build_radius_circle(player)
    Visualization.clear_ghost_visualizations(player)
end

return Visualization
