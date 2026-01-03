-- Auto Player Control mod constants and configuration
-- Reads from mod settings when available, falls back to defaults

local Constants = {}

-- ============================================================================
-- DEFAULT VALUES (used before settings are available)
-- ============================================================================

local DEFAULTS = {
    AUTO_BUILD_TICKS = 20,
    VISUALIZATION_UPDATE_TICKS = 60,
    DECONSTRUCT_DELAY_TICKS = 10,
}

-- ============================================================================
-- DYNAMIC SETTINGS ACCESSORS
-- ============================================================================

--- Get the auto-build rate in ticks
--- @return number Ticks between build attempts
function Constants.get_auto_build_ticks()
    if settings and settings.global and settings.global["companion-auto-build-rate"] then
        return settings.global["companion-auto-build-rate"].value
    end
    return DEFAULTS.AUTO_BUILD_TICKS
end

--- Get the visualization update rate in ticks
--- @return number Ticks between visualization updates
function Constants.get_visualization_ticks()
    if settings and settings.global and settings.global["companion-visualization-rate"] then
        return settings.global["companion-visualization-rate"].value
    end
    return DEFAULTS.VISUALIZATION_UPDATE_TICKS
end

--- Get the deconstruction delay in ticks
--- @return number Ticks to wait between deconstructions
function Constants.get_deconstruct_delay_ticks()
    if settings and settings.global and settings.global["companion-deconstruct-delay"] then
        return settings.global["companion-deconstruct-delay"].value
    end
    return DEFAULTS.DECONSTRUCT_DELAY_TICKS
end

--- Check if build radius should be shown
--- @return boolean Whether to show build radius
function Constants.show_build_radius()
    if settings and settings.global and settings.global["companion-show-build-radius"] then
        return settings.global["companion-show-build-radius"].value
    end
    return true
end

--- Check if missing material indicators should be shown
--- @return boolean Whether to show missing material indicators
function Constants.show_missing_indicators()
    if settings and settings.global and settings.global["companion-show-missing-indicators"] then
        return settings.global["companion-show-missing-indicators"].value
    end
    return true
end

--- Check if flying text should be shown
--- @return boolean Whether to show flying text
function Constants.show_flying_text()
    if settings and settings.global and settings.global["companion-show-flying-text"] then
        return settings.global["companion-show-flying-text"].value
    end
    return true
end

-- ============================================================================
-- COLORS (RGBA format)
-- ============================================================================

Constants.COLORS = {
    -- Build radius circle (greenish, like personal roboport area)
    BUILD_RADIUS = { r = 0, g = 0.2, b = 0, a = 0.1 },

    -- Missing material indicator overlay (semi-transparent red)
    GHOST_MISSING = { r = 0.6, g = 0, b = 0, a = 0.4 },

    -- Flying text colors
    TEXT_SUCCESS = { r = 0, g = 1, b = 0 },                -- Green: build success
    TEXT_DECONSTRUCT = { r = 0, g = 1, b = 0 },            -- Green: deconstruct success
    TEXT_ENABLED = { r = 0, g = 1, b = 0 },                -- Green: mod enabled
    TEXT_DISABLED = { r = 1, g = 0.5, b = 0 },             -- Orange: mod disabled
}

-- ============================================================================
-- SYMBOLS
-- ============================================================================

Constants.SYMBOL_BUILD_SUCCESS = {"companion.build-success"}
Constants.SYMBOL_DECONSTRUCT_SUCCESS = {"companion.deconstruct-success"}

return Constants
