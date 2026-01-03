-- Auto Player Control mod settings
-- User-configurable options accessible via Mod Settings menu

data:extend({
    -- ========================================================================
    -- RUNTIME GLOBAL SETTINGS (affect all players, changeable during gameplay)
    -- ========================================================================

    {
        type = "int-setting",
        name = "companion-auto-build-rate",
        setting_type = "runtime-global",
        default_value = 20,
        minimum_value = 1,
        maximum_value = 60,
        order = "a[rates]-a[build]"
    },
    {
        type = "int-setting",
        name = "companion-visualization-rate",
        setting_type = "runtime-global",
        default_value = 60,
        minimum_value = 10,
        maximum_value = 300,
        order = "a[rates]-b[visualization]"
    },
    {
        type = "int-setting",
        name = "companion-deconstruct-delay",
        setting_type = "runtime-global",
        default_value = 10,
        minimum_value = 0,
        maximum_value = 60,
        order = "a[rates]-c[deconstruct]"
    },

    -- ========================================================================
    -- RUNTIME GLOBAL SETTINGS - VISUALS (affect all players, changeable during gameplay)
    -- ========================================================================

    {
        type = "bool-setting",
        name = "companion-show-build-radius",
        setting_type = "runtime-global",
        default_value = true,
        order = "b[visuals]-a[radius]"
    },
    {
        type = "bool-setting",
        name = "companion-show-missing-indicators",
        setting_type = "runtime-global",
        default_value = true,
        order = "b[visuals]-b[indicators]"
    },
    {
        type = "bool-setting",
        name = "companion-show-flying-text",
        setting_type = "runtime-global",
        default_value = true,
        order = "b[visuals]-c[text]"
    }
})
