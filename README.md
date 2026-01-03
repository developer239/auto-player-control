# Auto Player Control

Auto Player Control automates the tedious clicking involved in manual construction and deconstruction. If you've spent hundreds of hours in Factorio and your wrist is starting to complain, this mod is for you.

The mod simulates player actions 1:1. It doesn't make anything faster or easier — it just saves your hands. Build range is unchanged. Deconstruction takes the same time as manual mining. Items are consumed from your inventory exactly as they would be if you placed them yourself.

When enabled, Auto Player Control will:
- Automatically place buildings for any ghost within your reach (if you have the items)
- Automatically mine entities marked for deconstruction within your reach
- Show a green circle indicating your build range
- Highlight unbuildable ghosts with a red overlay (missing materials)

---

## How to Use

Toggle Auto Player Control on/off using the construction robot icon in your shortcut bar, or press `Shift + C`.

When enabled, a green circle shows your build range (can be disabled in settings). Any ghost inside this area will be built automatically if you have the required items. Ghosts you can't build show a red overlay.

Auto Player Control also deconstructs trees, rocks, fish, and marked entities when you get close enough.

---

## Keyboard Shortcuts

| Action | Default | Customizable |
|--------|---------|--------------|
| Toggle Auto Player Control | `Shift + C` | Settings → Controls → Mods |

---

## Settings

| Setting | Default | Description |
|---------|---------|-------------|
| Auto-build rate | 20 ticks | How often to attempt building |
| Visualization update rate | 60 ticks | How often to refresh visual indicators |
| Deconstruction delay | 10 ticks | Delay between deconstructions |
| Show build radius | Yes | Green circle around player |
| Show missing material indicators | Yes | Red overlay on unbuildable ghosts |
| Show flying text | Yes | "Constructed" / "Deconstructed" messages |

---

## Links

- [Factorio Mod Portal](https://mods.factorio.com/mod/auto-player-control)

---

## Development & Deployment

### Deploying to Factorio Mod Portal

**Prerequisites:**
- Ensure `thumbnail.png` (144x144px) exists in project root
- Update version in `info.json`
- Update `changelog.txt` with new version entry

**Steps:**

1. **Create versioned folder:**
   ```bash
   # In project root, create a folder named: auto-player-control_X.Y.Z
   # Example for version 0.2.0:
   mkdir auto-player-control_0.2.0
   ```

2. **Copy mod files:**
   ```bash
   # Copy all files EXCEPT:
   # - .git/
   # - .gitignore
   # - .idea/
   # - LICENSE
   # - Any other development-only files
   
   # Copy these files into the versioned folder:
   # - control.lua
   # - data.lua
   # - settings.lua
   # - info.json
   # - thumbnail.png
   # - changelog.txt
   # - README.md (optional)
   # - locale/ (entire directory)
   # - scripts/ (entire directory)
   ```

3. **Create the zip package:**
   ```bash
   # From parent directory of the versioned folder:
   zip -r auto-player-control_0.2.0.zip auto-player-control_0.2.0
   ```

4. **Verify the package:**
   ```bash
   # Check the zip structure:
   unzip -l auto-player-control_0.2.0.zip | head -20
   
   # Should show:
   # auto-player-control_0.2.0/info.json
   # auto-player-control_0.2.0/control.lua
   # auto-player-control_0.2.0/thumbnail.png
   # etc.
   ```

5. **Upload to Factorio Mod Portal:**
   - Login at https://mods.factorio.com/
   - Click "Upload mod" (or "Upload new version" for updates)
   - Select the zip file
   - Fill in mod details (category, tags, license)
   - Paste BBCode description from `mod-portal-description.txt`
   - Add screenshots (recommended)
   - Publish

6. **Cleanup:**
   ```bash
   # Remove temporary files:
   rm -rf auto-player-control_0.2.0
   ```

**Important Notes:**
- Zip filename MUST match pattern: `modname_version.zip`
- Folder inside zip MUST match pattern: `modname_version/`
- Version in `info.json` MUST match the zip/folder names
- Thumbnail must be exactly `thumbnail.png` (case-sensitive)

### Mod Portal Description

The file `mod-portal-description.txt` contains the BBCode-formatted description for the Factorio Mod Portal. This file is for reference only and should not be included in the mod package.
