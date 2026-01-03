-- Auto Player Control mod ghost building module
-- Handles ghost detection, buildability checking, and auto-building

local Util = require("scripts.util")

local GhostBuilder = {}

-- ============================================================================
-- GHOST DETECTION
-- ============================================================================

--- Find all ghost entities within the player's build range
--- @param player LuaPlayer The player to search around
--- @return LuaEntity[] Array of ghost entities in range
function GhostBuilder.find_ghosts_in_range(player)
    if not player.character then return {} end

    local character = player.character
    local build_distance = character.build_distance
    local char_pos = character.position
    local surface = character.surface

    local search_area = {
        { char_pos.x - build_distance, char_pos.y - build_distance },
        { char_pos.x + build_distance, char_pos.y + build_distance }
    }

    local all_ghosts = surface.find_entities_filtered {
        area = search_area,
        name = "entity-ghost"
    }

    local ghosts_in_range = {}
    for _, ghost in pairs(all_ghosts) do
        if ghost.valid and Util.distance(char_pos, ghost.position) <= build_distance then
            table.insert(ghosts_in_range, ghost)
        end
    end

    return ghosts_in_range
end

-- ============================================================================
-- BUILDABILITY CHECKING
-- ============================================================================

--- Check if a player can build a ghost (has required items)
--- @param player LuaPlayer The player to check inventory for
--- @param ghost LuaEntity The ghost entity to check
--- @return boolean can_build Whether the player can build this ghost
--- @return string|nil item_name The item name needed/used
--- @return number item_count How many of the item the player has
function GhostBuilder.check_buildable(player, ghost)
    if not ghost.valid or not ghost.ghost_prototype then
        return false, nil, 0
    end

    local items_to_place = ghost.ghost_prototype.items_to_place_this
    if not items_to_place or #items_to_place == 0 then
        return false, nil, 0
    end

    -- Check each possible item that can place this entity
    for _, item_to_place in pairs(items_to_place) do
        local item_name = item_to_place.name
        local required_count = item_to_place.count
        local player_count = player.get_item_count(item_name)

        if player_count >= required_count then
            return true, item_name, player_count
        end
    end

    -- Return info about the first item (for display purposes)
    local first_item = items_to_place[1]
    return false, first_item.name, player.get_item_count(first_item.name)
end

-- ============================================================================
-- AUTO-BUILD
-- ============================================================================

--- Attempt to build a ghost entity
--- @param player LuaPlayer The player building the ghost
--- @param ghost LuaEntity The ghost to build
--- @return boolean success Whether the build succeeded
--- @return string reason The result reason code
--- @return LuaEntity|nil entity The built entity if successful
function GhostBuilder.try_build(player, ghost)
    if not player or not player.valid or not player.character then
        return false, "no_character"
    end

    if not ghost or not ghost.valid then
        return false, "invalid_ghost"
    end

    local can_build, item_name = GhostBuilder.check_buildable(player, ghost)
    if not can_build then
        return false, "missing_items"
    end

    local items_to_place = ghost.ghost_prototype.items_to_place_this
    if not items_to_place or #items_to_place == 0 then
        return false, "no_items_to_place"
    end

    local item_to_use = items_to_place[1]
    local required_count = item_to_use.count

    -- Revive the ghost (convert to real entity)
    local _, revived_entity = ghost.revive({ raise_revive = false })

    if revived_entity and revived_entity.valid then
        -- Remove items from player inventory
        local removed = player.remove_item({ name = item_name, count = required_count })

        if removed ~= required_count then
            -- Failed to remove items, undo the build
            revived_entity.destroy()
            if removed > 0 then
                player.insert({ name = item_name, count = removed })
            end
            return false, "inventory_error"
        end

        return true, "success", revived_entity
    end

    return false, "revive_failed"
end

--- Get all buildable ghosts sorted by distance (closest first)
--- @param player LuaPlayer The player to check for
--- @return table[] Array of {ghost, distance, item_name} sorted by distance
function GhostBuilder.get_buildable_sorted(player)
    if not player.character then return {} end

    local ghosts = GhostBuilder.find_ghosts_in_range(player)
    local buildable = {}

    for _, ghost in pairs(ghosts) do
        if ghost.valid then
            local can_build, item_name, _ = GhostBuilder.check_buildable(player, ghost)
            if can_build then
                table.insert(buildable, {
                    ghost = ghost,
                    distance = Util.distance(player.character.position, ghost.position),
                    item_name = item_name
                })
            end
        end
    end

    table.sort(buildable, function(a, b)
        return a.distance < b.distance
    end)

    return buildable
end

return GhostBuilder
