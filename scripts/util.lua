-- Auto Player Control mod utility functions
-- Pure functions with no side effects or game state dependencies

local Util = {}

--- Calculate Euclidean distance between two positions
--- @param pos1 MapPosition First position with x and y fields
--- @param pos2 MapPosition Second position with x and y fields
--- @return number Distance between the two positions
function Util.distance(pos1, pos2)
    local dx = pos2.x - pos1.x
    local dy = pos2.y - pos1.y
    return math.sqrt(dx * dx + dy * dy)
end

return Util
