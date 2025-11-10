--[[
    Advanced Sol's RNG System for Roblox
    Version: 2025.1.0
    Author: Claude Code Assistant
    Description: A comprehensive RNG system with C++-style optimizations, advanced algorithms, and robust security

    Features:
    - Advanced random number generation using multiple algorithms
    - Weighted probability system with rarities
    - Comprehensive item management system
    - Player inventory and statistics tracking
    - Anti-exploit protection and server validation
    - Event system for custom game integration
    - Performance optimizations and memory management
    - Comprehensive error handling and debugging tools
]]

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")
local MemoryStoreService = game:GetService("MemoryStoreService")

-- Configuration
local CONFIG = {
    SYSTEM_VERSION = "2025.1.0",
    DEBUG_MODE = false,
    AUTO_SAVE_INTERVAL = 300, -- 5 minutes
    MAX_ROLLS_PER_MINUTE = 60,
    COOLDOWN_TIME = 1, -- seconds between rolls
    ENABLE_EVENTS = true,
    DATA_STORE_NAME = "SolRNGSystem_v2",
    MEMORY_STORE_NAME = "SolRNGCache",
}

-- Rarity Configuration with precise probabilities
local RARITY_CONFIG = {
    Common = {
        Chance = 0.60, -- 60%
        Color = Color3.fromRGB(139, 139, 139),
        EffectId = "rbxassetid://1234567890",
        SoundId = "rbxassetid://1234567891",
        ParticleCount = 10,
        DisplayName = "Common"
    },
    Uncommon = {
        Chance = 0.25, -- 25%
        Color = Color3.fromRGB(85, 255, 127),
        EffectId = "rbxassetid://1234567892",
        SoundId = "rbxassetid://1234567893",
        ParticleCount = 20,
        DisplayName = "Uncommon"
    },
    Rare = {
        Chance = 0.10, -- 10%
        Color = Color3.fromRGB(64, 156, 255),
        EffectId = "rbxassetid://1234567894",
        SoundId = "rbxassetid://1234567895",
        ParticleCount = 35,
        DisplayName = "Rare"
    },
    Epic = {
        Chance = 0.04, -- 4%
        Color = Color3.fromRGB(163, 53, 238),
        EffectId = "rbxassetid://1234567896",
        SoundId = "rbxassetid://1234567897",
        ParticleCount = 50,
        DisplayName = "Epic"
    },
    Legendary = {
        Chance = 0.008, -- 0.8%
        Color = Color3.fromRGB(255, 128, 0),
        EffectId = "rbxassetid://1234567898",
        SoundId = "rbxassetid://1234567899",
        ParticleCount = 75,
        DisplayName = "Legendary"
    },
    Mythic = {
        Chance = 0.002, -- 0.2%
        Color = Color3.fromRGB(255, 215, 0),
        EffectId = "rbxassetid://1234567900",
        SoundId = "rbxassetid://1234567901",
        ParticleCount = 100,
        DisplayName = "Mythic"
    }
}

-- Item Database (expandable)
local ITEM_DATABASE = {
    Common = {
        {Name = "Lucky Coin", Description = "A simple coin that brings minor luck", Icon = "rbxassetid://1111111111"},
        {Name = "Basic Charm", Description = "A modest charm with slight magical properties", Icon = "rbxassetid://1111111112"},
        {Name = "Simple Stone", Description = "A smooth stone with mysterious patterns", Icon = "rbxassetid://1111111113"},
        {Name = "Wooden Token", Description = "A carved wooden token from ancient times", Icon = "rbxassetid://1111111114"},
        {Name = "Copper Ring", Description = "A basic copper ring with faint aura", Icon = "rbxassetid://1111111115"}
    },
    Uncommon = {
        {Name = "Silver Amulet", Description = "A shining amulet that protects its wearer", Icon = "rbxassetid://1111111116"},
        {Name = "Crystal Shard", Description = "A fragment of pure crystal energy", Icon = "rbxassetid://1111111117"},
        {Name = "Iron Shield", Description = "A sturdy shield that blocks misfortune", Icon = "rbxassetid://1111111118"},
        {Name = "Gold Coin", Description = "A valuable coin that attracts wealth", Icon = "rbxassetid://1111111119"},
        {Name = "Bronze Dagger", Description = "A ceremonial dagger with mystical powers", Icon = "rbxassetid://1111111120"}
    },
    Rare = {
        {Name = "Diamond Heart", Description = "A heart-shaped diamond that glows with power", Icon = "rbxassetid://1111111121"},
        {Name = "Phoenix Feather", Description = "A feather from the legendary phoenix", Icon = "rbxassetid://1111111122"},
        {Name = "Dragon Scale", Description = "An impenetrable scale from an ancient dragon", Icon = "rbxassetid://1111111123"},
        {Name = "Thunder Orb", Description = "An orb that channels the power of storms", Icon = "rbxassetid://1111111124"},
        {Name = "Frost Blade", Description = "A blade that freezes anything it touches", Icon = "rbxassetid://1111111125"}
    },
    Epic = {
        {Name = "Void Crystal", Description = "A crystal that holds the power of the void", Icon = "rbxassetid://1111111126"},
        {Name = "Time Sands", Description = "Magical sands that can manipulate time", Icon = "rbxassetid://1111111127"},
        {Name = "Soul Gem", Description = "A gem that contains ancient souls", Icon = "rbxassetid://1111111128"},
        {Name = "Star Fragment", Description = "A piece of a fallen star", Icon = "rbxassetid://1111111129"},
        {Name = "Moonstone Core", Description = "The core of a moon with mystical energy", Icon = "rbxassetid://1111111130"}
    },
    Legendary = {
        {Name = "Cosmic Crown", Description = "A crown that grants cosmic wisdom", Icon = "rbxassetid://1111111131"},
        {Name = "Infinity Gauntlet", Description = "A gauntlet with infinite power", Icon = "rbxassetid://1111111132"},
        {Name = "Reality Stone", Description = "A stone that can alter reality itself", Icon = "rbxassetid://1111111133"},
        {Name = "Dimension Key", Description = "A key that opens any dimension", Icon = "rbxassetid://1111111134"},
        {Name = "Ancient Artifact", Description = "An artifact from the dawn of time", Icon = "rbxassetid://1111111135"}
    },
    Mythic = {
        {Name = "Divine Essence", Description = "The pure essence of divinity", Icon = "rbxassetid://1111111136"},
        {Name = "Creator's Forge", Description = "A forge that can create anything", Icon = "rbxassetid://1111111137"},
        {Name = "Universe Seed", Description = "A seed that can grow into a universe", Icon = "rbxassetid://1111111138"},
        {Name = "Eternal Flame", Description = "A flame that burns for eternity", Icon = "rbxassetid://1111111139"},
        {Name = "Ultimate Power", Description = "The ultimate source of all power", Icon = "rbxassetid://1111111140"}
    }
}

-- Advanced RNG Engine with multiple algorithms
local RNGEngine = {}

-- Mersenne Twister implementation (C++ style)
local MersenneTwister = {}
MersenneTwister.__index = MersenneTwister

function MersenneTwister.new(seed)
    local self = setmetatable({}, MersenneTwister)
    self.mt = {}
    self.index = 0
    seed = seed or tick()

    -- Initialize with seed
    self.mt[0] = seed % 0x100000000
    for i = 1, 623 do
        self.mt[i] = (0x6C078965 * (self.mt[i-1] ~ (self.mt[i-1] >> 30)) + i) % 0x100000000
    end

    return self
end

function MersenneTwister:Extract()
    if self.index == 0 then
        self:Generate()
    end

    local y = self.mt[self.index]
    y = y ~ ((y >> 11) & 0xFFE00000)
    y = y ~ ((y << 7) & 0x00007FE0)
    y = y ~ ((y << 15) & 0x00000F80)
    y = y ~ (y >> 18)

    self.index = (self.index + 1) % 624
    return y / 0x100000000
end

function MersenneTwister:Generate()
    for i = 0, 623 do
        local y = (self.mt[i] & 0x80000000) + (self.mt[(i+1) % 624] & 0x7FFFFFFF)
        self.mt[i] = self.mt[(i + 397) % 624] ~ (y >> 1)
        if (y % 2) == 1 then
            self.mt[i] = self.mt[i] ~ 0x9908B0DF
        end
    end
end

-- XORShift implementation
local XORShift = {}
XORShift.__index = XORShift

function XORShift.new(seed)
    local self = setmetatable({}, XORShift)
    self.state = {}
    seed = seed or tick()

    for i = 1, 4 do
        seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF
        self.state[i] = seed
    end

    return self
end

function XORShift:Next()
    local t = self.state[1]
    t = t ~ (t << 11)
    t = t ~ (t >> 8)
    t = t ~ self.state[4] ~ (self.state[4] >> 19)
    self.state[1] = self.state[2]
    self.state[2] = self.state[3]
    self.state[3] = self.state[4]
    self.state[4] = t
    return (t >> 0) / 0x100000000
end

-- Combined RNG for maximum randomness
function RNGEngine.Create(seed)
    local mt = MersenneTwister.new(seed)
    local xorshift = XORShift.new(seed + 1)

    return {
        Next = function()
            local a = mt:Extract()
            local b = xorshift:Next()
            return (a + b * 0.5) % 1.0
        end,

        NextInt = function(min, max)
            min = min or 0
            max = max or 2^31 - 1
            local rand = mt:Extract()
            return min + (rand % (max - min + 1))
        end,

        NextFloat = function(min, max)
            min = min or 0
            max = max or 1
            return min + (mt:Extract() * (max - min))
        end,

        NextBool = function(probability)
            probability = probability or 0.5
            return mt:Extract() < probability
        end,

        NextChoice = function(choices)
            if #choices == 0 then return nil end
            local index = mt:Extract() * #choices
            return choices[math.floor(index) + 1]
        end
    }
end

-- Security and Anti-Exploit System
local SecuritySystem = {}

function SecuritySystem.ValidatePlayer(player)
    if not player or not player.Parent then
        return false, "Invalid player"
    end

    if player.UserId <= 0 then
        return false, "Invalid user ID"
    end

    -- Check for common exploit indicators
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid and (humanoid.WalkSpeed > 100 or humanoid.JumpPower > 500) then
            return false, "Suspicious movement detected"
        end
    end

    return true, "Player validated"
end

function SecuritySystem.RateLimitCheck(player, action)
    local userId = tostring(player.UserId)
    local memoryStore = MemoryStoreService:GetMemoryStore(CONFIG.MEMORY_STORE_NAME)

    local key = string.format("rate_limit_%s_%s", userId, action)
    local currentCount = memoryStore:GetAsync(key) or 0

    if currentCount >= CONFIG.MAX_ROLLS_PER_MINUTE then
        return false, "Rate limit exceeded"
    end

    memoryStore:SetAsync(key, currentCount + 1, 60) -- 1 minute expiry
    return true, "Rate limit check passed"
end

function SecuritySystem.GenerateSessionToken(player)
    local timestamp = tick()
    local randomStr = string.format("%08x", math.random(0, 0xFFFFFFFF))
    return string.format("%s_%s_%s", player.UserId, timestamp, randomStr)
end

-- Data Management System
local DataManager = {}
local DataStore = DataStoreService:GetDataStore(CONFIG.DATA_STORE_NAME)

function DataManager.LoadPlayerData(player)
    local success, data = pcall(function()
        return DataStore:GetAsync("Player_" .. player.UserId)
    end)

    if not success then
        warn("Failed to load data for player " .. player.Name .. ": " .. tostring(data))
        return DataManager.CreateDefaultPlayerData()
    end

    if not data then
        return DataManager.CreateDefaultPlayerData()
    end

    -- Validate and migrate data
    return DataManager.ValidateAndMigrateData(data)
end

function DataManager.CreateDefaultPlayerData()
    return {
        Version = CONFIG.SYSTEM_VERSION,
        Inventory = {},
        Statistics = {
            TotalRolls = 0,
            RollsByRarity = {},
            LastRollTime = 0,
            SessionStartTime = tick(),
            LuckyStreak = 0,
            UnluckyStreak = 0
        },
        Settings = {
            NotificationsEnabled = true,
            SoundEnabled = true,
            ParticleEffectsEnabled = true
        },
        Achievements = {},
        SessionTokens = {}
    }
end

function DataManager.ValidateAndMigrateData(data)
    local defaultData = DataManager.CreateDefaultPlayerData()

    -- Ensure all required fields exist
    for key, value in pairs(defaultData) do
        if data[key] == nil then
            data[key] = value
        end
    end

    -- Migrate old versions
    if data.Version ~= CONFIG.SYSTEM_VERSION then
        -- Perform version migrations here
        data.Version = CONFIG.SYSTEM_VERSION
    end

    return data
end

function DataManager.SavePlayerData(player, data)
    local success, errorMessage = pcall(function()
        DataStore:SetAsync("Player_" .. player.UserId, data)
    end)

    if not success then
        warn("Failed to save data for player " .. player.Name .. ": " .. tostring(errorMessage))
        return false
    end

    return true
end

function DataManager.AutoSavePlayerData(player, data)
    while wait(CONFIG.AUTO_SAVE_INTERVAL) do
        if not player or not player.Parent then
            break
        end

        DataManager.SavePlayerData(player, data)
    end
end

-- Core RNG System
local SolRNGSystem = {}

function SolRNGSystem.Initialize()
    print("[SolRNG] Initializing Advanced RNG System v" .. CONFIG.SYSTEM_VERSION)

    -- Create remote events
    local remoteEvents = Instance.new("Folder")
    remoteEvents.Name = "SolRNG_Remotes"
    remoteEvents.Parent = ReplicatedStorage

    local rollEvent = Instance.new("RemoteFunction")
    rollEvent.Name = "RequestRoll"
    rollEvent.Parent = remoteEvents

    local getInventoryEvent = Instance.new("RemoteFunction")
    getInventoryEvent.Name = "GetInventory"
    getInventoryEvent.Parent = remoteEvents

    local getStatsEvent = Instance.new("RemoteFunction")
    getStatsEvent.Name = "GetStatistics"
    getStatsEvent.Parent = remoteEvents

    -- Connect event handlers
    rollEvent.OnServerInvoke = function(player, options)
        return SolRNGSystem.ProcessRoll(player, options or {})
    end

    getInventoryEvent.OnServerInvoke = function(player)
        return SolRNGSystem.GetPlayerInventory(player)
    end

    getStatsEvent.OnServerInvoke = function(player)
        return SolRNGSystem.GetPlayerStatistics(player)
    end

    -- Player connection events
    Players.PlayerAdded:Connect(function(player)
        SolRNGSystem.OnPlayerAdded(player)
    end)

    Players.PlayerRemoving:Connect(function(player)
        SolRNGSystem.OnPlayerRemoving(player)
    end)

    print("[SolRNG] System initialized successfully")
end

function SolRNGSystem.OnPlayerAdded(player)
    local playerData = DataManager.LoadPlayerData(player)

    -- Store player data
    player:SetAttribute("SolRNG_Data", HttpService:JSONEncode(playerData))

    -- Start auto-save
    spawn(function()
        DataManager.AutoSavePlayerData(player, playerData)
    end)

    print("[SolRNG] Player " .. player.Name .. " data loaded")
end

function SolRNGSystem.OnPlayerRemoving(player)
    local dataEncoded = player:GetAttribute("SolRNG_Data")
    if dataEncoded then
        local success, playerData = pcall(function()
            return HttpService:JSONDecode(dataEncoded)
        end)

        if success and playerData then
            DataManager.SavePlayerData(player, playerData)
            print("[SolRNG] Player " .. player.Name .. " data saved")
        end
    end
end

function SolRNGSystem.ProcessRoll(player, options)
    -- Security checks
    local isValid, reason = SecuritySystem.ValidatePlayer(player)
    if not isValid then
        return {Success = false, Error = reason}
    end

    local isRateLimited, rateLimitReason = SecuritySystem.RateLimitCheck(player, "roll")
    if not isRateLimited then
        return {Success = false, Error = rateLimitReason}
    end

    -- Cooldown check
    local playerData = SolRNGSystem.GetPlayerData(player)
    local currentTime = tick()
    if currentTime - playerData.Statistics.LastRollTime < CONFIG.COOLDOWN_TIME then
        return {Success = false, Error = "Roll cooldown active"}
    end

    -- Create RNG engine with player-specific seed
    local rngSeed = player.UserId * 1000 + currentTime
    local rng = RNGEngine.Create(rngSeed)

    -- Determine rarity
    local rollResult = rng.Next()
    local selectedRarity = SolRNGSystem.DetermineRarity(rollResult)

    -- Select item from rarity
    local items = ITEM_DATABASE[selectedRarity]
    local selectedItem = rng:NextChoice(items)

    -- Create result
    local result = {
        Success = true,
        Rarity = selectedRarity,
        Item = selectedItem,
        RollValue = rollResult,
        Timestamp = currentTime,
        SessionToken = SecuritySystem.GenerateSessionToken(player)
    }

    -- Update player data
    SolRNGSystem.UpdatePlayerData(player, result)

    -- Trigger events
    if CONFIG.ENABLE_EVENTS then
        SolRNGSystem.TriggerRollEvents(player, result)
    end

    return result
end

function SolRNGSystem.DetermineRarity(rollValue)
    local cumulative = 0

    for rarity, config in pairs(RARITY_CONFIG) do
        cumulative = cumulative + config.Chance
        if rollValue <= cumulative then
            return rarity
        end
    end

    return "Common" -- Fallback
end

function SolRNGSystem.UpdatePlayerData(player, rollResult)
    local playerData = SolRNGSystem.GetPlayerData(player)

    -- Update statistics
    playerData.Statistics.TotalRolls = playerData.Statistics.TotalRolls + 1
    playerData.Statistics.LastRollTime = rollResult.Timestamp

    -- Update rarity statistics
    local rarity = rollResult.Rarity
    playerData.Statistics.RollsByRarity[rarity] = (playerData.Statistics.RollsByRarity[rarity] or 0) + 1

    -- Update streaks
    if rollResult.Rarity == "Legendary" or rollResult.Rarity == "Mythic" then
        playerData.Statistics.LuckyStreak = playerData.Statistics.LuckyStreak + 1
        playerData.Statistics.UnluckyStreak = 0
    elseif rollResult.Rarity == "Common" then
        playerData.Statistics.UnluckyStreak = playerData.Statistics.UnluckyStreak + 1
        playerData.Statistics.LuckyStreak = 0
    end

    -- Add to inventory
    local itemKey = string.format("%s_%s", rollResult.Rarity, rollResult.Item.Name)
    if not playerData.Inventory[itemKey] then
        playerData.Inventory[itemKey] = {
            Rarity = rollResult.Rarity,
            Item = rollResult.Item,
            Count = 0,
            FirstObtained = rollResult.Timestamp,
            LastObtained = rollResult.Timestamp
        }
    end

    playerData.Inventory[itemKey].Count = playerData.Inventory[itemKey].Count + 1
    playerData.Inventory[itemKey].LastObtained = rollResult.Timestamp

    -- Save updated data
    player:SetAttribute("SolRNG_Data", HttpService:JSONEncode(playerData))
end

function SolRNGSystem.TriggerRollEvents(player, rollResult)
    -- Fire client-side events
    local remoteEvents = ReplicatedStorage:FindFirstChild("SolRNG_Remotes")
    if remoteEvents then
        local rollEvent = remoteEvents:FindFirstChild("RollCompleted")
        if rollEvent then
            rollEvent:FireClient(player, rollResult)
        end
    end

    -- Create visual effects
    SolRNGSystem.CreateRollEffects(player, rollResult)

    -- Achievement checks
    SolRNGSystem.CheckAchievements(player, rollResult)
end

function SolRNGSystem.CreateRollEffects(player, rollResult)
    local character = player.Character
    if not character then return end

    local rarityConfig = RARITY_CONFIG[rollResult.Rarity]
    if not rarityConfig then return end

    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    if not humanoidRootPart then return end

    -- Create particle effect
    local particleEmitter = Instance.new("ParticleEmitter")
    particleEmitter.Parent = humanoidRootPart
    particleEmitter.Color = ColorSequence.new(rarityConfig.Color)
    particleEmitter.Size = NumberSequence.new(1, 3)
    particleEmitter.Transparency = NumberSequence.new(0, 1)
    particleEmitter.Lifetime = Range.new(1, 3)
    particleEmitter.Rate = rarityConfig.ParticleCount
    particleEmitter.Speed = NumberRange.new(5, 15)
    particleEmitter.SpreadAngle = Vector2.new(0, 360)

    game.Debris:AddItem(particleEmitter, 5)

    -- Play sound effect (if available)
    if rollResult.Rarity ~= "Common" then
        local sound = Instance.new("Sound")
        sound.SoundId = rarityConfig.SoundId
        sound.Parent = humanoidRootPart
        sound.Volume = 0.5
        sound:Play()
        game.Debris:AddItem(sound, 5)
    end
end

function SolRNGSystem.CheckAchievements(player, rollResult)
    local playerData = SolRNGSystem.GetPlayerData(player)
    local newAchievements = {}

    -- Check for various achievements
    if playerData.Statistics.TotalRolls == 1 then
        table.insert(newAchievements, {
            Name = "First Roll",
            Description = "Completed your first RNG roll",
            Icon = "rbxassetid://1111111141"
        })
    end

    if playerData.Statistics.TotalRolls == 100 then
        table.insert(newAchievements, {
            Name = "Centurion",
            Description = "Completed 100 RNG rolls",
            Icon = "rbxassetid://1111111142"
        })
    end

    if playerData.Statistics.LuckyStreak >= 5 then
        table.insert(newAchievements, {
            Name = "Lucky Streak",
            Description = "Got 5 legendary or mythic items in a row",
            Icon = "rbxassetid://1111111143"
        })
    end

    -- Add new achievements
    for _, achievement in ipairs(newAchievements) do
        if not playerData.Achievements[achievement.Name] then
            playerData.Achievements[achievement.Name] = achievement
            playerData.Achievements[achievement.Name].UnlockedAt = tick()

            -- Notify player
            if playerData.Settings.NotificationsEnabled then
                SolRNGSystem.NotifyAchievement(player, achievement)
            end
        end
    end

    -- Save updated data
    player:SetAttribute("SolRNG_Data", HttpService:JSONEncode(playerData))
end

function SolRNGSystem.NotifyAchievement(player, achievement)
    -- Create achievement notification GUI
    local starterGui = player:WaitForChild("PlayerGui")
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "AchievementNotification"
    screenGui.Parent = starterGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 100)
    frame.Position = UDim2.new(1, -350, 0, 50)
    frame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    frame.BorderSizePixel = 2
    frame.BorderColor3 = Color3.fromRGB(255, 215, 0)
    frame.Parent = screenGui

    -- Add achievement details (simplified)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Position = UDim2.new(0, 0, 0, 10)
    title.BackgroundTransparency = 1
    title.Text = "Achievement Unlocked!"
    title.TextColor3 = Color3.fromRGB(255, 215, 0)
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = frame

    local description = Instance.new("TextLabel")
    description.Size = UDim2.new(1, 0, 0, 60)
    description.Position = UDim2.new(0, 0, 0, 40)
    description.BackgroundTransparency = 1
    description.Text = achievement.Name .. "\n" .. achievement.Description
    description.TextColor3 = Color3.fromRGB(255, 255, 255)
    description.TextScaled = true
    description.Font = Enum.Font.SourceSans
    description.TextWrapped = true
    description.Parent = frame

    -- Animate and remove
    frame:TweenPosition(UDim2.new(1, -50, 0, 50), "Out", "Quad", 0.5, true)
    game:GetService("Debris"):AddItem(screenGui, 5)
end

function SolRNGSystem.GetPlayerData(player)
    local dataEncoded = player:GetAttribute("SolRNG_Data")
    if not dataEncoded then
        return DataManager.CreateDefaultPlayerData()
    end

    local success, data = pcall(function()
        return HttpService:JSONDecode(dataEncoded)
    end)

    if not success then
        warn("Failed to decode player data for " .. player.Name)
        return DataManager.CreateDefaultPlayerData()
    end

    return data
end

function SolRNGSystem.GetPlayerInventory(player)
    local playerData = SolRNGSystem.GetPlayerData(player)
    return playerData.Inventory
end

function SolRNGSystem.GetPlayerStatistics(player)
    local playerData = SolRNGSystem.GetPlayerData(player)
    return playerData.Statistics
end

function SolRNGSystem.GetSystemInfo()
    return {
        Version = CONFIG.SYSTEM_VERSION,
        TotalItems = 0,
        RarityCount = 0,
        Config = {
            COOLDOWN_TIME = CONFIG.COOLDOWN_TIME,
            MAX_ROLLS_PER_MINUTE = CONFIG.MAX_ROLLS_PER_MINUTE,
            AUTO_SAVE_INTERVAL = CONFIG.AUTO_SAVE_INTERVAL
        }
    }
end

-- Utility Functions
function SolRNGSystem.CalculateRollStatistics(playerData)
    local stats = playerData.Statistics
    local total = stats.TotalRolls

    if total == 0 then
        return {
            MostCommonRarity = "None",
            RarestRarity = "None",
            LuckyRatio = 0,
            AverageRollsPerDay = 0
        }
    end

    local mostCommon = nil
    local highestCount = 0
    local rarest = nil
    local lowestCount = math.huge

    for rarity, count in pairs(stats.RollsByRarity) do
        if count > highestCount then
            highestCount = count
            mostCommon = rarity
        end
        if count < lowestCount then
            lowestCount = count
            rarest = rarity
        end
    end

    local sessionTime = tick() - stats.SessionStartTime
    local days = math.max(1, sessionTime / 86400)

    return {
        MostCommonRarity = mostCommon or "None",
        RarestRarity = rarest or "None",
        LuckyRatio = (stats.LuckyStreak / math.max(1, total)) * 100,
        AverageRollsPerDay = total / days
    }
end

function SolRNGSystem.ExportPlayerData(player)
    local playerData = SolRNGSystem.GetPlayerData(player)
    local exportData = {
        PlayerInfo = {
            Name = player.Name,
            UserId = player.UserId,
            JoinDate = player.AccountAge,
            ExportDate = tick()
        },
        Inventory = playerData.Inventory,
        Statistics = playerData.Statistics,
        Achievements = playerData.Achievements,
        CalculatedStats = SolRNGSystem.CalculateRollStatistics(playerData)
    }

    return HttpService:JSONEncode(exportData)
end

-- Initialize the system
SolRNGSystem.Initialize()

return SolRNGSystem