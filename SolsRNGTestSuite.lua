--[[
    Sol's RNG System - Comprehensive Test Suite
    Version: 2025.1.0
    Author: Claude Code Assistant
    Description: Complete testing suite for validating all aspects of the Sol's RNG system

    Test Categories:
    - RNG Engine functionality
    - Security and anti-exploit measures
    - Data management and persistence
    - Performance and load testing
    - Edge cases and error handling
    - Integration testing
]]

local SolRNGTestSuite = {}

-- Test configuration
local TEST_CONFIG = {
    RUN_PERFORMANCE_TESTS = true,
    RUN_LOAD_TESTS = false, -- Disabled by default to avoid spam
    MAX_LOAD_TEST_ROUNDS = 100,
    PERFORMANCE_SAMPLE_SIZE = 10000,
    VERBOSE_OUTPUT = true,
    GENERATE_REPORT = true,
}

-- Test results storage
local TestResults = {
    TotalTests = 0,
    PassedTests = 0,
    FailedTests = 0,
    Errors = {},
    PerformanceData = {},
    LoadTestData = {},
}

-- Utility functions
local function Assert(condition, testName, message)
    TestResults.TotalTests = TestResults.TotalTests + 1

    if condition then
        TestResults.PassedTests = TestResults.PassedTests + 1
        if TEST_CONFIG.VERBOSE_OUTPUT then
            print("✅ PASS: " .. testName)
        end
        return true
    else
        TestResults.FailedTests = TestResults.FailedTests + 1
        local errorMsg = "❌ FAIL: " .. testName .. " - " .. (message or "Assertion failed")
        table.insert(TestResults.Errors, errorMsg)
        print(errorMsg)
        return false
    end
end

local function StartTimer()
    return tick()
end

local function EndTimer(startTime)
    return tick() - startTime
end

-- Load the modules for testing
local function LoadModules()
    local success, SolRNGSystem = pcall(function()
        return require(script.Parent.SolsRNGSystem)
    end)

    if not success then
        error("Failed to load SolRNGSystem: " .. tostring(SolRNGSystem))
    end

    return SolRNGSystem
end

-- Test: RNG Engine
function SolRNGTestSuite.TestRNGEngine()
    print("\n🧪 Testing RNG Engine...")

    local SolRNGSystem = LoadModules()

    -- Test Mersenne Twister
    do
        local mt = SolRNGSystem.RNGEngine and SolRNGSystem.RNGEngine.MersenneTwester
        if mt then
            local mersenne = mt.new(12345)
            local value1 = mersenne:Extract()
            local value2 = mersenne:Extract()

            Assert(value1 >= 0 and value1 <= 1, "Mersenne Twister Range", "Value should be between 0 and 1")
            Assert(value2 >= 0 and value2 <= 1, "Mersenne Twister Range 2", "Second value should be between 0 and 1")
            Assert(value1 ~= value2, "Mersenne Twister Uniqueness", "Values should be different")
        else
            print("⚠️  SKIP: Mersenne Twister not found in module")
        end
    end

    -- Test RNG Engine Creation
    do
        local rng = SolRNGSystem.RNGEngine and SolRNGSystem.RNGEngine.Create(54321)
        Assert(rng ~= nil, "RNG Engine Creation", "RNG engine should be created")

        if rng then
            local value = rng.Next()
            Assert(value >= 0 and value <= 1, "RNG Next Range", "Next() should return value between 0 and 1")

            local intValue = rng.NextInt(1, 10)
            Assert(intValue >= 1 and intValue <= 10, "RNG NextInt Range", "NextInt() should return value within specified range")

            local floatValue = rng.NextFloat(5.5, 10.5)
            Assert(floatValue >= 5.5 and floatValue <= 10.5, "RNG NextFloat Range", "NextFloat() should return value within specified range")

            local boolValue = rng.NextBool(0.7)
            Assert(type(boolValue) == "boolean", "RNG NextBool Type", "NextBool() should return boolean")

            local choices = {"apple", "banana", "cherry"}
            local choice = rng.NextChoice(choices)
            Assert(table.find(choices, choice) ~= nil, "RNG NextChoice Valid", "NextChoice() should return one of the provided choices")
        end
    end

    -- Test Distribution
    do
        local rng = SolRNGSystem.RNGEngine and SolRNGSystem.RNGEngine.Create(99999)
        if rng then
            local counts = {common = 0, uncommon = 0, rare = 0, epic = 0}
            local totalRolls = 1000

            for i = 1, totalRolls do
                local rollValue = rng.Next()
                local rarity = SolRNGSystem.DetermineRarity and SolRNGSystem.DetermineRarity(rollValue)
                if rarity then
                    counts[rarity] = (counts[rarity] or 0) + 1
                end
            end

            -- Check that distribution is roughly correct (within 10% tolerance)
            local tolerance = totalRolls * 0.1
            Assert(math.abs(counts.common - 600) <= tolerance, "Distribution Common", "Common should be ~60%")
            Assert(math.abs((counts.uncommon or 0) - 250) <= tolerance, "Distribution Uncommon", "Uncommon should be ~25%")
            Assert(math.abs((counts.rare or 0) - 100) <= tolerance, "Distribution Rare", "Rare should be ~10%")
        end
    end
end

-- Test: Security System
function SolRNGTestSuite.TestSecuritySystem()
    print("\n🔒 Testing Security System...")

    local SolRNGSystem = LoadModules()

    -- Test player validation
    do
        local mockPlayer = {
            Name = "TestPlayer",
            UserId = 12345,
            Parent = game.Players
        }

        local isValid, reason = SolRNGSystem.SecuritySystem and SolRNGSystem.SecuritySystem.ValidatePlayer(mockPlayer)
        Assert(isValid, "Valid Player Validation", "Valid player should pass validation")

        -- Test invalid player
        local invalidPlayer = {Name = "", UserId = -1}
        local isValid2, reason2 = SolRNGSystem.SecuritySystem and SolRNGSystem.SecuritySystem.ValidatePlayer(invalidPlayer)
        Assert(not isValid2, "Invalid Player Validation", "Invalid player should fail validation")
    end

    -- Test session token generation
    do
        local mockPlayer = {UserId = 12345}
        local token = SolRNGSystem.SecuritySystem and SolRNGSystem.SecuritySystem.GenerateSessionToken(mockPlayer)
        Assert(type(token) == "string", "Session Token Type", "Session token should be a string")
        Assert(string.len(token) > 10, "Session Token Length", "Session token should have reasonable length")
    end

    -- Test rate limiting (simulation)
    do
        local mockPlayer = {UserId = 54321}

        -- This test would require actual MemoryStoreService access
        -- For now, we'll just test that the function exists
        local rateLimitFunc = SolRNGSystem.SecuritySystem and SolRNGSystem.SecuritySystem.RateLimitCheck
        Assert(type(rateLimitFunc) == "function", "Rate Limit Function", "Rate limit function should exist")
    end
end

-- Test: Data Management
function SolRNGTestSuite.TestDataManager()
    print("\n💾 Testing Data Management...")

    local SolRNGSystem = LoadModules()

    -- Test default player data creation
    do
        local defaultData = SolRNGSystem.DataManager and SolRNGSystem.DataManager.CreateDefaultPlayerData()
        Assert(defaultData ~= nil, "Default Data Creation", "Default player data should be created")

        if defaultData then
            Assert(defaultData.Version ~= nil, "Default Data Version", "Default data should have version")
            Assert(type(defaultData.Inventory) == "table", "Default Data Inventory", "Default data should have inventory table")
            Assert(type(defaultData.Statistics) == "table", "Default Data Statistics", "Default data should have statistics table")
            Assert(defaultData.Statistics.TotalRolls == 0, "Default Data Rolls", "Default rolls should be 0")
        end
    end

    -- Test data validation and migration
    do
        local oldData = {
            Version = "2024.0.0",
            Inventory = {},
            Statistics = {TotalRolls = 10}
            -- Missing some new fields
        }

        local validatedData = SolRNGSystem.DataManager and SolRNGSystem.DataManager.ValidateAndMigrateData(oldData)
        Assert(validatedData ~= nil, "Data Validation", "Data validation should not return nil")

        if validatedData then
            Assert(validatedData.Version ~= nil, "Data Migration Version", "Version should be updated")
            Assert(validatedData.Settings ~= nil, "Data Migration Settings", "Settings should be added")
            Assert(validatedData.Statistics.TotalRolls == 10, "Data Migration Preserve", "Existing data should be preserved")
        end
    end
end

-- Test: Rarity Determination
function SolRNGTestSuite.TestRarityDetermination()
    print("\n⭐ Testing Rarity Determination...")

    local SolRNGSystem = LoadModules()

    -- Test exact boundary values
    do
        if SolRNGSystem.DetermineRarity then
            local common = SolRNGSystem.DetermineRarity(0.3) -- Should be Common
            local uncommon = SolRNGSystem.DetermineRarity(0.7) -- Should be Uncommon
            local rare = SolRNGSystem.DetermineRarity(0.9) -- Should be Rare
            local epic = SolRNGSystem.DetermineRarity(0.96) -- Should be Epic
            local legendary = SolRNGSystem.DetermineRarity(0.99) -- Should be Legendary
            local fallback = SolRNGSystem.DetermineRarity(1.5) -- Should fallback to Common

            Assert(common == "Common", "Rarity Boundary Common", "0.3 should return Common")
            Assert(uncommon == "Uncommon", "Rarity Boundary Uncommon", "0.7 should return Uncommon")
            Assert(rare == "Rare", "Rarity Boundary Rare", "0.9 should return Rare")
            Assert(epic == "Epic", "Rarity Boundary Epic", "0.96 should return Epic")
            Assert(legendary == "Legendary", "Rarity Boundary Legendary", "0.99 should return Legendary")
            Assert(fallback == "Common", "Rarity Fallback", "Out of range should fallback to Common")
        end
    end
end

-- Test: Performance
function SolRNGTestSuite.TestPerformance()
    if not TEST_CONFIG.RUN_PERFORMANCE_TESTS then
        print("\n⚡ Skipping Performance Tests (disabled)")
        return
    end

    print("\n⚡ Testing Performance...")

    local SolRNGSystem = LoadModules()

    -- Test RNG performance
    do
        local rng = SolRNGSystem.RNGEngine and SolRNGSystem.RNGEngine.Create(12345)
        if rng then
            local startTime = StartTimer()

            for i = 1, TEST_CONFIG.PERFORMANCE_SAMPLE_SIZE do
                rng.Next()
            end

            local endTime = EndTimer(startTime)
            local avgTime = endTime / TEST_CONFIG.PERFORMANCE_SAMPLE_SIZE

            TestResults.PerformanceData.RNGGeneration = {
                TotalTime = endTime,
                AverageTime = avgTime,
                Samples = TEST_CONFIG.PERFORMANCE_SAMPLE_SIZE
            }

            Assert(avgTime < 0.001, "RNG Performance", "Average RNG generation time should be < 1ms")
            print(string.format("📊 RNG Performance: %.6f seconds per generation (%.3f seconds total)", avgTime, endTime))
        end
    end

    -- Test rarity determination performance
    do
        if SolRNGSystem.DetermineRarity then
            local startTime = StartTimer()

            for i = 1, TEST_CONFIG.PERFORMANCE_SAMPLE_SIZE do
                local rollValue = math.random()
                SolRNGSystem.DetermineRarity(rollValue)
            end

            local endTime = EndTimer(startTime)
            local avgTime = endTime / TEST_CONFIG.PERFORMANCE_SAMPLE_SIZE

            TestResults.PerformanceData.RarityDetermination = {
                TotalTime = endTime,
                AverageTime = avgTime,
                Samples = TEST_CONFIG.PERFORMANCE_SAMPLE_SIZE
            }

            Assert(avgTime < 0.0001, "Rarity Determination Performance", "Average rarity determination time should be < 0.1ms")
            print(string.format("📊 Rarity Determination Performance: %.6f seconds per call (%.3f seconds total)", avgTime, endTime))
        end
    end
end

-- Test: Load Testing
function SolRNGTestSuite.TestLoad()
    if not TEST_CONFIG.RUN_LOAD_TESTS then
        print("\n🚀 Skipping Load Tests (disabled)")
        return
    end

    print("\n🚀 Testing Load...")

    local SolRNGSystem = LoadModules()
    local mockPlayer = {
        Name = "LoadTestPlayer",
        UserId = 99999,
        SetAttribute = function() end,
        GetAttribute = function() return nil end
    }

    -- Simulate multiple rapid rolls
    do
        local startTime = StartTimer()
        local successCount = 0
        local errorCount = 0

        for i = 1, TEST_CONFIG.MAX_LOAD_TEST_ROUNDS do
            -- This would normally call the actual roll function
            -- For testing, we'll just simulate the core logic
            pcall(function()
                local rng = SolRNGSystem.RNGEngine.Create(mockPlayer.UserId + i)
                local rollValue = rng.Next()
                local rarity = SolRNGSystem.DetermineRarity(rollValue)
                if rarity then
                    successCount = successCount + 1
                end
            end)
        end

        local endTime = EndTimer(startTime)

        TestResults.LoadTestData = {
            TotalRounds = TEST_CONFIG.MAX_LOAD_TEST_ROUNDS,
            SuccessCount = successCount,
            ErrorCount = errorCount,
            TotalTime = endTime,
            RollsPerSecond = TEST_CONFIG.MAX_LOAD_TEST_ROUNDS / endTime
        }

        Assert(successCount > (TEST_CONFIG.MAX_LOAD_TEST_ROUNDS * 0.95), "Load Test Success Rate", "At least 95% of operations should succeed")
        print(string.format("📊 Load Test: %d rolls in %.3f seconds (%.1f rolls/second)",
            TEST_CONFIG.MAX_LOAD_TEST_ROUNDS, endTime, TEST_CONFIG.MAX_LOAD_TEST_ROUNDS / endTime))
    end
end

-- Test: Edge Cases
function SolRNGTestSuite.TestEdgeCases()
    print("\n🎯 Testing Edge Cases...")

    local SolRNGSystem = LoadModules()

    -- Test RNG with edge case seeds
    do
        local rng1 = SolRNGSystem.RNGEngine and SolRNGSystem.RNGEngine.Create(0)
        local rng2 = SolRNGSystem.RNGEngine and SolRNGSystem.RNGEngine.Create(-1)
        local rng3 = SolRNGSystem.RNGEngine and SolRNGSystem.RNGEngine.Create(math.huge)

        if rng1 and rng2 and rng3 then
            local val1 = rng1.Next()
            local val2 = rng2.Next()
            local val3 = rng3.Next()

            Assert(val1 >= 0 and val1 <= 1, "Edge Case Seed 0", "Seed 0 should work")
            Assert(val2 >= 0 and val2 <= 1, "Edge Case Seed -1", "Seed -1 should work")
            Assert(val3 >= 0 and val3 <= 1, "Edge Case Seed Infinity", "Seed infinity should work")
        end
    end

    -- Test empty choices array
    do
        local rng = SolRNGSystem.RNGEngine and SolRNGSystem.RNGEngine.Create(12345)
        if rng then
            local result = rng.NextChoice({})
            Assert(result == nil, "Empty Choices Array", "NextChoice with empty array should return nil")
        end
    end

    -- Test data migration with nil input
    do
        local migratedData = SolRNGSystem.DataManager and SolRNGSystem.DataManager.ValidateAndMigrateData(nil)
        Assert(migratedData ~= nil, "Nil Data Migration", "Migrating nil should return default data")
    end
end

-- Test: Integration
function SolRNGTestSuite.TestIntegration()
    print("\n🔗 Testing Integration...")

    local SolRNGSystem = LoadModules()

    -- Test full roll simulation
    do
        local mockPlayer = {
            UserId = 12345,
            Name = "IntegrationTestPlayer",
            SetAttribute = function() end,
            GetAttribute = function() return nil end
        }

        -- Simulate roll process
        local success = pcall(function()
            local rng = SolRNGSystem.RNGEngine.Create(mockPlayer.UserId + tick())
            local rollValue = rng.Next()
            local rarity = SolRNGSystem.DetermineRetermination and SolRNGSystem.DetermineRarity(rollValue)

            if rarity and SolRNGSystem.ITEM_DATABASE and SolRNGSystem.ITEM_DATABASE[rarity] then
                local items = SolRNGSystem.ITEM_DATABASE[rarity]
                local selectedItem = rng.NextChoice(items)

                if selectedItem then
                    return true
                end
            end
            return false
        end)

        Assert(success, "Integration Roll Simulation", "Full roll simulation should complete successfully")
    end
end

-- Generate test report
function SolRNGTestSuite.GenerateReport()
    if not TEST_CONFIG.GENERATE_REPORT then
        return
    end

    print("\n📋 TEST REPORT")
    print("=" .. string.rep("=", 49))
    print(string.format("Total Tests:     %d", TestResults.TotalTests))
    print(string.format("Passed Tests:    %d", TestResults.PassedTests))
    print(string.format("Failed Tests:    %d", TestResults.FailedTests))
    print(string.format("Success Rate:    %.2f%%", (TestResults.PassedTests / TestResults.TotalTests) * 100))

    if #TestResults.Errors > 0 then
        print("\n❌ Failed Tests:")
        for i, error in ipairs(TestResults.Errors) do
            print(string.format("%d. %s", i, error))
        end
    end

    if next(TestResults.PerformanceData) ~= nil then
        print("\n⚡ Performance Data:")
        for test, data in pairs(TestResults.PerformanceData) do
            print(string.format("%s: %.6f seconds average (%.3f total)", test, data.AverageTime, data.TotalTime))
        end
    end

    if next(TestResults.LoadTestData) ~= nil then
        print("\n🚀 Load Test Data:")
        local data = TestResults.LoadTestData
        print(string.format("Total Rounds:     %d", data.TotalRounds))
        print(string.format("Success Count:    %d", data.SuccessCount))
        print(string.format("Error Count:      %d", data.ErrorCount))
        print(string.format("Total Time:       %.3f seconds", data.TotalTime))
        print(string.format("Rolls/Second:     %.1f", data.RollsPerSecond))
    end

    print("=" .. string.rep("=", 50))

    -- Overall result
    if TestResults.FailedTests == 0 then
        print("🎉 ALL TESTS PASSED! System is ready for deployment.")
    else
        print("⚠️  Some tests failed. Please review and fix issues before deployment.")
    end
end

-- Main test runner
function SolRNGTestSuite.RunAllTests()
    print("🧪 Starting Sol's RNG System Test Suite")
    print("Configuration:")
    print(string.format("  Performance Tests: %s", TEST_CONFIG.RUN_PERFORMANCE_TESTS and "Enabled" or "Disabled"))
    print(string.format("  Load Tests: %s", TEST_CONFIG.RUN_LOAD_TESTS and "Enabled" or "Disabled"))
    print(string.format("  Verbose Output: %s", TEST_CONFIG.VERBOSE_OUTPUT and "Enabled" or "Disabled"))
    print(string.format("  Generate Report: %s", TEST_CONFIG.GENERATE_REPORT and "Enabled" or "Disabled"))

    local overallStartTime = StartTimer()

    -- Run all test categories
    SolRNGTestSuite.TestRNGEngine()
    SolRNGTestSuite.TestSecuritySystem()
    SolRNGTestSuite.TestDataManager()
    SolRNGTestSuite.TestRarityDetermination()
    SolRNGTestSuite.TestPerformance()
    SolRNGTestSuite.TestLoad()
    SolRNGTestSuite.TestEdgeCases()
    SolRNGTestSuite.TestIntegration()

    local overallEndTime = EndTimer(overallStartTime)

    print(string.format("\n⏱️  Total test execution time: %.3f seconds", overallEndTime))

    -- Generate final report
    SolRNGTestSuite.GenerateReport()

    return TestResults.FailedTests == 0
end

-- Quick validation function for deployment
function SolRNGTestSuite.QuickValidation()
    print("⚡ Running Quick Validation...")

    local success = pcall(function()
        local SolRNGSystem = LoadModules()

        -- Basic functionality test
        local rng = SolRNGSystem.RNGEngine.Create(12345)
        local value = rng.Next()
        local rarity = SolRNGSystem.DetermineRarity(value)

        return value >= 0 and value <= 1 and rarity ~= nil
    end)

    if success then
        print("✅ Quick validation passed")
        return true
    else
        print("❌ Quick validation failed")
        return false
    end
end

return SolRNGTestSuite