-- Auto Player Control mod console commands
-- Utility commands for the mod

local Commands = {}

-- ============================================================================
-- COMMAND HANDLERS
-- ============================================================================

local function cmd_companion_reload()
    game.print({"companion-messages.reloading-mods"})
    game.reload_script()
end

-- ============================================================================
-- REGISTRATION
-- ============================================================================

--- Register all console commands
function Commands.register()
    commands.add_command("companion_reload", {"companion-commands.companion_reload"}, cmd_companion_reload)
end

return Commands
