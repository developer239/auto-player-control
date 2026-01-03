-- Auto Player Control mod deconstruction module
-- Handles detection and execution of entity deconstruction

local Util = require("scripts.util")
local State = require("scripts.state")

local Deconstructor = {}

-- ============================================================================
-- DETECTION
-- ============================================================================

--- Find all entities marked for deconstruction within player's build range
--- @param player LuaPlayer The player to search around
--- @return LuaEntity[] Array of entities marked for deconstruction
function Deconstructor.find_marked_in_range(player)
    if not player.character then return {} end

    local character = player.character
    local build_distance = character.build_distance
    local char_pos = character.position
    local surface = character.surface

    local search_area = {
        { char_pos.x - build_distance, char_pos.y - build_distance },
        { char_pos.x + build_distance, char_pos.y + build_distance }
    }

    local all_entities = surface.find_entities_filtered { area = search_area }
    local marked_entities = {}

    for _, entity in pairs(all_entities) do
        if entity.valid and entity.to_be_deconstructed() then
            -- Exclude ghosts (they're handled by ghost builder)
            if entity.name ~= "entity-ghost" and entity.name ~= "tile-ghost" then
                if Util.distance(char_pos, entity.position) <= build_distance then
                    table.insert(marked_entities, entity)
                end
            end
        end
    end

    return marked_entities
end

--- Check if there are any entities marked for deconstruction in range
--- @param player LuaPlayer The player to check for
--- @return boolean Whether any entities are marked
function Deconstructor.has_marked_entities(player)
    return #Deconstructor.find_marked_in_range(player) > 0
end

--- Get entities marked for deconstruction sorted by distance (closest first)
--- @param player LuaPlayer The player to check for
--- @return LuaEntity[] Sorted array of marked entities
function Deconstructor.get_marked_sorted(player)
    if not player.character then return {} end

    local marked = Deconstructor.find_marked_in_range(player)

    table.sort(marked, function(a, b)
        return Util.distance(player.character.position, a.position) <
               Util.distance(player.character.position, b.position)
    end)

    return marked
end

-- ============================================================================
-- MINING CONTROL
-- ============================================================================

--- Start deconstructing an entity
--- @param player LuaPlayer The player to start mining
--- @param entity LuaEntity The entity to deconstruct
--- @return boolean success Whether mining started successfully
function Deconstructor.start(player, entity)
    if not player or not player.valid or not player.character then
        return false
    end

    if not entity or not entity.valid then
        return false
    end

    player.selected = entity
    player.mining_state = { mining = true, position = entity.position }

    local state = State.get_player_state(player.index)
    state.currently_deconstructing = entity

    return true
end

--- Stop deconstructing (cancel mining)
--- @param player LuaPlayer The player to stop mining
function Deconstructor.stop(player)
    if not player or not player.valid then return end

    player.mining_state = { mining = false }

    local state = State.get_player_state(player.index)
    state.currently_deconstructing = nil
end

--- Keep mining state active (must be called every tick while mining)
--- @param player LuaPlayer The player who is mining
--- @param entity LuaEntity The entity being mined
function Deconstructor.continue_mining(player, entity)
    if not player or not player.valid then return end
    if not entity or not entity.valid then return end

    player.selected = entity
    player.mining_state = { mining = true, position = entity.position }
end

--- Check if the currently deconstructing entity is still valid and in range
--- @param player LuaPlayer The player to check
--- @return boolean is_valid Whether deconstruction should continue
function Deconstructor.is_current_valid(player)
    if not player or not player.character then return false end

    local state = State.get_player_state(player.index)
    if not state.currently_deconstructing then return false end

    local entity = state.currently_deconstructing

    -- Check if entity is still valid, marked, and in range
    if not entity.valid then return false end
    if not entity.to_be_deconstructed() then return false end

    local dist = Util.distance(player.character.position, entity.position)
    if dist > player.character.build_distance then return false end

    return true
end

--- Get the entity currently being deconstructed
--- @param player LuaPlayer The player to check
--- @return LuaEntity|nil The entity being deconstructed, or nil
function Deconstructor.get_current(player)
    local state = State.get_player_state(player.index)
    return state.currently_deconstructing
end

--- Record that deconstruction completed (for delay timing)
--- @param player LuaPlayer The player who completed deconstruction
--- @param tick number The current game tick
function Deconstructor.record_completion(player, tick)
    local state = State.get_player_state(player.index)
    state.last_deconstruct_complete_tick = tick
    state.currently_deconstructing = nil
end

--- Check if enough time has passed since last deconstruction
--- @param player LuaPlayer The player to check
--- @param current_tick number The current game tick
--- @param delay_ticks number The required delay in ticks
--- @return boolean Whether the delay has passed
function Deconstructor.delay_passed(player, current_tick, delay_ticks)
    local state = State.get_player_state(player.index)
    return (current_tick - state.last_deconstruct_complete_tick) >= delay_ticks
end

return Deconstructor
