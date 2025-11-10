# Sol's RNG System - Installation Guide

## 🚀 Quick Installation (5 Minutes)

### Step 1: Download the Files
Copy these files to your Roblox game:

1. **`SolsRNGSystem.lua`** → Place in `ServerScriptService`
2. **`SolsRNGClient.lua`** → Place in `StarterPlayer/StarterPlayerScripts`
3. **`SolsRNGTestSuite.lua`** → Place in `ServerScriptService` (optional but recommended)

### Step 2: Enable Data Stores
1. Go to **Game Settings** in Roblox Studio
2. Click on **Services**
3. Ensure **Data Store Service** is **Enabled**
4. Set **Data Store Max Size** to at least **4 MB**

### Step 3: Test the System
1. **Start** your game in Roblox Studio
2. **Press R** to open the RNG interface
3. **Click "ROLL"** to test the system
4. **Check Output** for any errors

### Step 4: Customize (Optional)
Edit the configuration in the scripts to match your game's needs.

## 📋 Detailed Installation Instructions

### Prerequisites
- Roblox Studio (latest version)
- Basic understanding of Roblox scripting
- Owner or admin access to the game place

### File Placement Details

#### ServerScriptService
```
ServerScriptService/
├── SolsRNGSystem.lua     ⚠️ Required
└── SolsRNGTestSuite.lua  💡 Recommended
```

#### StarterPlayerScripts
```
StarterPlayer/
└── StarterPlayerScripts/
    └── SolsRNGClient.lua ⚠️ Required
```

### Configuration Settings

#### Server Configuration (SolsRNGSystem.lua)
```lua
local CONFIG = {
    DEBUG_MODE = false,                    -- Set to true for debugging
    AUTO_SAVE_INTERVAL = 300,            -- Auto-save every 5 minutes
    MAX_ROLLS_PER_MINUTE = 60,           -- Maximum rolls per player per minute
    COOLDOWN_TIME = 1,                   -- Seconds between rolls
    ENABLE_EVENTS = true,                -- Enable custom events
}
```

#### Client Configuration (SolsRNGClient.lua)
```lua
local CLIENT_CONFIG = {
    UI_THEME = "Dark",                   -- "Dark" or "Light"
    ANIMATION_SPEED = 0.3,              -- GUI animation speed
    KEYBIND = Enum.KeyCode.R,           -- Press R to open menu
    SOUND_VOLUME = 0.5,                 -- Sound volume (0-1)
    PARTICLE_ENABLED = true,            -- Show particle effects
}
```

## 🔧 Post-Installation Checklist

### ✅ Required Steps
- [ ] All files placed in correct locations
- [ ] Data Store Service enabled
- [ ] System initializes without errors
- [ ] Players can access the RNG interface
- [ ] Roll functionality works correctly

### ✅ Optional Steps
- [ ] Run the test suite to verify everything
- [ ] Customize items and rarities
- [ ] Adjust configuration settings
- [ ] Add custom effects and sounds
- [ ] Set up achievements and rewards

## 🧪 Testing Your Installation

### Quick Test
```lua
-- In the Command Bar or a test script:
local success = require(game.ServerScriptService.SolsRNGTestSuite).QuickValidation()
print("System Valid:", success)
```

### Full Test Suite
```lua
-- In the Command Bar or a test script:
local TestSuite = require(game.ServerScriptService.SolsRNGTestSuite)
TestSuite.RunAllTests()
```

## 🎮 Basic Usage for Players

1. **Open Interface**: Press the `R` key
2. **Roll for Items**: Click the "ROLL" button
3. **View Inventory**: Click the "Inventory" button
4. **Check Stats**: Click the "Statistics" button
5. **Close Window**: Press ESC or click the X button

## 🚨 Common Installation Issues

### Issue: "Could not find remote events"
**Solution**: Ensure both server and client scripts are properly placed

### Issue: "Data Store access denied"
**Solution**: Enable Data Store Service in Game Settings

### Issue: "GUI not appearing"
**Solution**: Check that client script is in StarterPlayerScripts

### Issue: "Rate limit errors"
**Solution**: Adjust MAX_ROLLS_PER_MINUTE in configuration

## 🔧 Advanced Customization

### Adding Custom Items
Edit the `ITEM_DATABASE` in `SolsRNGSystem.lua`:

```lua
local ITEM_DATABASE = {
    Common = {
        {Name = "Your Custom Item", Description = "Your description", Icon = "rbxassetid://12345"},
    },
}
```

### Changing Rarity Colors
Edit the `RARITY_CONFIG` in `SolsRNGSystem.lua`:

```lua
local RARITY_CONFIG = {
    Common = {
        Color = Color3.fromRGB(200, 200, 200), -- Custom color
    },
}
```

### Custom Keybinds
Edit the `KEYBIND` in `SolsRNGClient.lua`:

```lua
local CLIENT_CONFIG = {
    KEYBIND = Enum.KeyCode.E, -- Change to E key
}
```

## 📞 Support

If you encounter any issues during installation:

1. **Check the Output window** for error messages
2. **Run the test suite** to diagnose problems
3. **Review the main documentation** (README_SolsRNG.md)
4. **Verify all files are in correct locations**

## 🎉 You're Done!

Once installed, your game now has a fully-featured RNG system with:
- Advanced random number generation
- Secure player data management
- Professional GUI interface
- Comprehensive anti-exploit protection
- Achievement system
- Performance optimization

Happy coding and good luck with your RNG game! 🎮✨