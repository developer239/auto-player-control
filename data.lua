-- Auto Player Control mod data stage
-- Defines prototypes for shortcuts and custom inputs

data:extend({
    -- Custom input (keyboard shortcut)
    {
        type = "custom-input",
        name = "companion-toggle-input",
        key_sequence = "SHIFT + C",
        action = "lua",
        consuming = "none"
    },

    -- Shortcut button
    {
        type = "shortcut",
        name = "companion-toggle",
        action = "lua",
        toggleable = true,
        localised_name = {"shortcut.companion-toggle"},
        associated_control_input = "companion-toggle-input",
        icon = "__base__/graphics/icons/construction-robot.png",
        icon_size = 64,
        small_icon = "__base__/graphics/icons/construction-robot.png",
        small_icon_size = 64,
        order = "c[companion]"
    }
})
