--[[
    Sol's RNG System - Client Side Script
    Version: 2025.1.0
    Compatible with SolsRNGSystem.lua v2025.1.0
    Author: Claude Code Assistant
    Description: Client-side interface for the Sol's RNG system with GUI, animations, and user interactions

    Features:
    - Interactive GUI with modern design
    - Smooth animations and visual effects
    - Real-time inventory management
    - Statistics dashboard
    - Achievement notifications
    - Sound and particle effects
    - Responsive controls
]]

-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")

-- Configuration
local CLIENT_CONFIG = {
    UI_THEME = "Dark",
    ANIMATION_SPEED = 0.3,
    AUTO_CLOSE_NOTIFICATIONS = true,
    NOTIFICATION_DURATION = 5,
    SOUND_VOLUME = 0.5,
    PARTICLE_ENABLED = true,
    KEYBIND = Enum.KeyCode.R,
    DOUBLE_TAP_TIME = 0.5,
}

-- UI Themes
local UI_THEMES = {
    Dark = {
        Background = Color3.fromRGB(25, 25, 35),
        Primary = Color3.fromRGB(35, 35, 50),
        Secondary = Color3.fromRGB(45, 45, 65),
        Accent = Color3.fromRGB(100, 100, 255),
        Text = Color3.fromRGB(255, 255, 255),
        TextSecondary = Color3.fromRGB(180, 180, 180),
        Border = Color3.fromRGB(70, 70, 100),
        Success = Color3.fromRGB(76, 175, 80),
        Warning = Color3.fromRGB(255, 193, 7),
        Error = Color3.fromRGB(244, 67, 54)
    },
    Light = {
        Background = Color3.fromRGB(250, 250, 255),
        Primary = Color3.fromRGB(240, 240, 250),
        Secondary = Color3.fromRGB(230, 230, 245),
        Accent = Color3.fromRGB(100, 100, 255),
        Text = Color3.fromRGB(25, 25, 35),
        TextSecondary = Color3.fromRGB(80, 80, 100),
        Border = Color3.fromRGB(200, 200, 220),
        Success = Color3.fromRGB(76, 175, 80),
        Warning = Color3.fromRGB(255, 193, 7),
        Error = Color3.fromRGB(244, 67, 54)
    }
}

-- Rarity Colors (matching server)
local RARITY_COLORS = {
    Common = Color3.fromRGB(139, 139, 139),
    Uncommon = Color3.fromRGB(85, 255, 127),
    Rare = Color3.fromRGB(64, 156, 255),
    Epic = Color3.fromRGB(163, 53, 238),
    Legendary = Color3.fromRGB(255, 128, 0),
    Mythic = Color3.fromRGB(255, 215, 0)
}

local SolRNGClient = {}

function SolRNGClient.Initialize()
    print("[SolRNG Client] Initializing client-side system")

    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    -- Wait for remote events
    local remoteEvents = ReplicatedStorage:WaitForChild("SolRNG_Remotes", 10)
    if not remoteEvents then
        warn("[SolRNG Client] Could not find remote events")
        return false
    end

    -- Create main GUI
    SolRNGClient.CreateMainGUI(playerGui)

    -- Connect to remote events
    SolRNGClient.ConnectEvents(remoteEvents)

    -- Connect input handling
    SolRNGClient.ConnectInput()

    -- Load initial data
    SolRNGClient.LoadInitialData()

    print("[SolRNG Client] System initialized successfully")
    return true
end

function SolRNGClient.CreateMainGUI(playerGui)
    -- Create main ScreenGui
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "SolRNG_GUI"
    screenGui.ResetOnSpawn = false
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = playerGui

    SolRNGClient.GUI = screenGui
    SolRNGClient.Theme = UI_THEMES[CLIENT_CONFIG.UI_THEME]

    -- Create main window
    SolRNGClient.CreateMainWindow(screenGui)

    -- Create inventory display
    SolRNGClient.CreateInventoryDisplay(screenGui)

    -- Create statistics panel
    SolRNGClient.CreateStatisticsPanel(screenGui)

    -- Create roll result display
    SolRNGClient.CreateRollResultDisplay(screenGui)

    -- Create notification system
    SolRNGClient.CreateNotificationSystem(screenGui)

    -- Initially hide all panels
    screenGui.MainWindow.Visible = false
    screenGui.InventoryDisplay.Visible = false
    screenGui.StatisticsPanel.Visible = false
    screenGui.RollResultDisplay.Visible = false
end

function SolRNGClient.CreateMainWindow(parent)
    local theme = SolRNGClient.Theme

    -- Main window frame
    local mainWindow = Instance.new("Frame")
    mainWindow.Name = "MainWindow"
    mainWindow.Size = UDim2.new(0, 400, 0, 600)
    mainWindow.Position = UDim2.new(0.5, -200, 0.5, -300)
    mainWindow.BackgroundColor3 = theme.Background
    mainWindow.BorderSizePixel = 2
    mainWindow.BorderColor3 = theme.Border
    mainWindow.Parent = parent

    -- Make it draggable
    SolRNGClient.MakeDraggable(mainWindow)

    -- Title bar
    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 50)
    titleBar.Position = UDim2.new(0, 0, 0, 0)
    titleBar.BackgroundColor3 = theme.Primary
    titleBar.BorderSizePixel = 0
    titleBar.Parent = mainWindow

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, -100, 1, 0)
    title.Position = UDim2.new(0, 10, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "Sol's RNG System v2025.1.0"
    title.TextColor3 = theme.Text
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = titleBar

    -- Close button
    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 40, 0, 40)
    closeButton.Position = UDim2.new(1, -45, 0, 5)
    closeButton.BackgroundColor3 = theme.Error
    closeButton.BorderSizePixel = 0
    closeButton.Text = "✕"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.TextScaled = true
    closeButton.Font = Enum.Font.SourceSansBold
    closeButton.Parent = titleBar

    closeButton.MouseEnter:Connect(function()
        closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    end)

    closeButton.MouseLeave:Connect(function()
        closeButton.BackgroundColor3 = theme.Error
    end)

    closeButton.MouseButton1Click:Connect(function()
        SolRNGClient.ToggleMainWindow()
    end)

    -- Roll button
    local rollButton = Instance.new("TextButton")
    rollButton.Name = "RollButton"
    rollButton.Size = UDim2.new(0, 300, 0, 60)
    rollButton.Position = UDim2.new(0.5, -150, 0, 80)
    rollButton.BackgroundColor3 = theme.Accent
    rollButton.BorderSizePixel = 0
    rollButton.Text = "ROLL FOR ITEM (R)"
    rollButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    rollButton.TextScaled = true
    rollButton.Font = Enum.Font.SourceSansBold
    rollButton.Parent = mainWindow

    -- Round corners
    SolRNGClient.CreateRoundedCorners(rollButton, 8)

    rollButton.MouseEnter:Connect(function()
        TweenService:Create(rollButton, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.new(theme.Accent.R * 1.2, theme.Accent.G * 1.2, theme.Accent.B * 1.2)
        }):Play()
    end)

    rollButton.MouseLeave:Connect(function()
        TweenService:Create(rollButton, TweenInfo.new(0.2), {
            BackgroundColor3 = theme.Accent
        }):Play()
    end)

    rollButton.MouseButton1Click:Connect(function()
        SolRNGClient.PerformRoll()
    end)

    -- Status label
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "StatusLabel"
    statusLabel.Size = UDim2.new(1, -20, 0, 30)
    statusLabel.Position = UDim2.new(0, 10, 0, 150)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Ready to roll! Press R or click the button."
    statusLabel.TextColor3 = theme.TextSecondary
    statusLabel.TextScaled = true
    statusLabel.Font = Enum.Font.SourceSans
    statusLabel.TextWrapped = true
    statusLabel.Parent = mainWindow

    -- Navigation buttons
    local navFrame = Instance.new("Frame")
    navFrame.Name = "Navigation"
    navFrame.Size = UDim2.new(1, -20, 0, 50)
    navFrame.Position = UDim2.new(0, 10, 1, -60)
    navFrame.BackgroundTransparency = 1
    navFrame.Parent = mainWindow

    local inventoryButton = SolRNGClient.CreateNavButton(navFrame, "Inventory", UDim2.new(0, 120, 1, 0))
    local statsButton = SolRNGClient.CreateNavButton(navFrame, "Statistics", UDim2.new(0, 120, 1, 0), UDim2.new(0, 130, 0, 0))
    local settingsButton = SolRNGClient.CreateNavButton(navFrame, "Settings", UDim2.new(0, 120, 1, 0), UDim2.new(0, 260, 0, 0))

    inventoryButton.MouseButton1Click:Connect(function()
        SolRNGClient.ShowInventory()
    end)

    statsButton.MouseButton1Click:Connect(function()
        SolRNGClient.ShowStatistics()
    end)

    settingsButton.MouseButton1Click:Connect(function()
        SolRNGClient.ShowSettings()
    end)

    SolRNGClient.MainWindow = mainWindow
    SolRNGClient.StatusLabel = statusLabel
    SolRNGClient.RollButton = rollButton
end

function SolRNGClient.CreateNavButton(parent, text, size, position)
    local theme = SolRNGClient.Theme

    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position or UDim2.new(0, 0, 0, 0)
    button.BackgroundColor3 = theme.Secondary
    button.BorderSizePixel = 1
    button.BorderColor3 = theme.Border
    button.Text = text
    button.TextColor3 = theme.Text
    button.TextScaled = true
    button.Font = Enum.Font.SourceSans
    button.Parent = parent

    SolRNGClient.CreateRoundedCorners(button, 4)

    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = theme.Primary
    end)

    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = theme.Secondary
    end)

    return button
end

function SolRNGClient.CreateInventoryDisplay(parent)
    local theme = SolRNGClient.Theme

    local inventoryFrame = Instance.new("Frame")
    inventoryFrame.Name = "InventoryDisplay"
    inventoryFrame.Size = UDim2.new(0, 500, 0, 700)
    inventoryFrame.Position = UDim2.new(0.5, -250, 0.5, -350)
    inventoryFrame.BackgroundColor3 = theme.Background
    inventoryFrame.BorderSizePixel = 2
    inventoryFrame.BorderColor3 = theme.Border
    inventoryFrame.Parent = parent

    -- Title bar
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 50)
    titleBar.BackgroundColor3 = theme.Primary
    titleBar.BorderSizePixel = 0
    titleBar.Parent = inventoryFrame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -100, 1, 0)
    title.Position = UDim2.new(0, 10, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "Inventory"
    title.TextColor3 = theme.Text
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = titleBar

    -- Close button
    local closeButton = Instance.new("TextButton")
    closeButton.Size = UDim2.new(0, 40, 0, 40)
    closeButton.Position = UDim2.new(1, -45, 0, 5)
    closeButton.BackgroundColor3 = theme.Error
    closeButton.BorderSizePixel = 0
    closeButton.Text = "✕"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.TextScaled = true
    closeButton.Font = Enum.Font.SourceSansBold
    closeButton.Parent = titleBar

    closeButton.MouseButton1Click:Connect(function()
        inventoryFrame.Visible = false
    end)

    -- Inventory scrolling frame
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size = UDim2.new(1, -20, 1, -60)
    scrollFrame.Position = UDim2.new(0, 10, 0, 60)
    scrollFrame.BackgroundColor3 = theme.Secondary
    scrollFrame.BorderSizePixel = 0
    scrollFrame.ScrollBarThickness = 10
    scrollFrame.Parent = inventoryFrame

    -- Item list layout
    local itemLayout = Instance.new("UIListLayout")
    itemLayout.SortOrder = Enum.SortOrder.LayoutOrder
    itemLayout.Padding = UDim.new(0, 5)
    itemLayout.Parent = scrollFrame

    inventoryFrame.ScrollFrame = scrollFrame
    SolRNGClient.InventoryDisplay = inventoryFrame
end

function SolRNGClient.CreateStatisticsPanel(parent)
    local theme = SolRNGClient.Theme

    local statsFrame = Instance.new("Frame")
    statsFrame.Name = "StatisticsPanel"
    statsFrame.Size = UDim2.new(0, 450, 0, 600)
    statsFrame.Position = UDim2.new(0.5, -225, 0.5, -300)
    statsFrame.BackgroundColor3 = theme.Background
    statsFrame.BorderSizePixel = 2
    statsFrame.BorderColor3 = theme.Border
    statsFrame.Parent = parent

    -- Similar structure to inventory but for statistics
    -- Title bar
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 50)
    titleBar.BackgroundColor3 = theme.Primary
    titleBar.BorderSizePixel = 0
    titleBar.Parent = statsFrame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -100, 1, 0)
    title.Position = UDim2.new(0, 10, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "Statistics"
    title.TextColor3 = theme.Text
    title.TextScaled = true
    title.Font = Enum.Font.SourceSansBold
    title.Parent = titleBar

    -- Close button
    local closeButton = Instance.new("TextButton")
    closeButton.Size = UDim2.new(0, 40, 0, 40)
    closeButton.Position = UDim2.new(1, -45, 0, 5)
    closeButton.BackgroundColor3 = theme.Error
    closeButton.BorderSizePixel = 0
    closeButton.Text = "✕"
    closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeButton.TextScaled = true
    closeButton.Font = Enum.Font.SourceSansBold
    closeButton.Parent = titleBar

    closeButton.MouseButton1Click:Connect(function()
        statsFrame.Visible = false
    end)

    -- Statistics content frame
    local contentFrame = Instance.new("Frame")
    contentFrame.Size = UDim2.new(1, -20, 1, -60)
    contentFrame.Position = UDim2.new(0, 10, 0, 60)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Parent = statsFrame

    statsFrame.ContentFrame = contentFrame
    SolRNGClient.StatisticsPanel = statsFrame
end

function SolRNGClient.CreateRollResultDisplay(parent)
    local theme = SolRNGClient.Theme

    local resultFrame = Instance.new("Frame")
    resultFrame.Name = "RollResultDisplay"
    resultFrame.Size = UDim2.new(0, 400, 0, 500)
    resultFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
    resultFrame.BackgroundColor3 = theme.Background
    resultFrame.BorderSizePixel = 3
    resultFrame.BorderColor3 = theme.Accent
    resultFrame.Parent = parent

    resultFrame.Visible = false

    -- Item display area
    local itemFrame = Instance.new("Frame")
    itemFrame.Size = UDim2.new(1, -40, 0, 300)
    itemFrame.Position = UDim2.new(0, 20, 0, 20)
    itemFrame.BackgroundColor3 = theme.Secondary
    itemFrame.BorderSizePixel = 0
    itemFrame.Parent = resultFrame

    -- Rarity label
    local rarityLabel = Instance.new("TextLabel")
    rarityLabel.Name = "RarityLabel"
    rarityLabel.Size = UDim2.new(1, 0, 0, 50)
    rarityLabel.Position = UDim2.new(0, 0, 0, 10)
    rarityLabel.BackgroundTransparency = 1
    rarityLabel.Text = "RARITY"
    rarityLabel.TextColor3 = theme.Text
    rarityLabel.TextScaled = true
    rarityLabel.Font = Enum.Font.SourceSansBold
    rarityLabel.Parent = itemFrame

    -- Item name
    local itemNameLabel = Instance.new("TextLabel")
    itemNameLabel.Name = "ItemNameLabel"
    itemNameLabel.Size = UDim2.new(1, -20, 0, 40)
    itemNameLabel.Position = UDim2.new(0, 10, 0, 70)
    itemNameLabel.BackgroundTransparency = 1
    itemNameLabel.Text = "Item Name"
    itemNameLabel.TextColor3 = theme.Text
    itemNameLabel.TextScaled = true
    itemNameLabel.Font = Enum.Font.SourceSans
    itemNameLabel.TextWrapped = true
    itemNameLabel.Parent = itemFrame

    -- Item description
    local itemDescLabel = Instance.new("TextLabel")
    itemDescLabel.Name = "ItemDescriptionLabel"
    itemDescLabel.Size = UDim2.new(1, -20, 0, 80)
    itemDescLabel.Position = UDim2.new(0, 10, 0, 120)
    itemDescLabel.BackgroundTransparency = 1
    itemDescLabel.Text = "Item description goes here"
    itemDescLabel.TextColor3 = theme.TextSecondary
    itemDescLabel.TextScaled = true
    itemDescLabel.Font = Enum.Font.SourceSans
    itemDescLabel.TextWrapped = true
    itemDescLabel.Parent = itemFrame

    -- Continue button
    local continueButton = Instance.new("TextButton")
    continueButton.Name = "ContinueButton"
    continueButton.Size = UDim2.new(0, 200, 0, 50)
    continueButton.Position = UDim2.new(0.5, -100, 1, -70)
    continueButton.BackgroundColor3 = theme.Success
    continueButton.BorderSizePixel = 0
    continueButton.Text = "Continue"
    continueButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    continueButton.TextScaled = true
    continueButton.Font = Enum.Font.SourceSansBold
    continueButton.Parent = resultFrame

    SolRNGClient.CreateRoundedCorners(continueButton, 6)

    continueButton.MouseButton1Click:Connect(function()
        resultFrame.Visible = false
        SolRNGClient.RollButton.Enabled = true
    end)

    SolRNGClient.RollResultDisplay = resultFrame
end

function SolRNGClient.CreateNotificationSystem(parent)
    local notificationFrame = Instance.new("Frame")
    notificationFrame.Name = "NotificationSystem"
    notificationFrame.Size = UDim2.new(0, 350, 1, 0)
    notificationFrame.Position = UDim2.new(1, -350, 0, 0)
    notificationFrame.BackgroundTransparency = 1
    notificationFrame.Parent = parent

    local notificationLayout = Instance.new("UIListLayout")
    notificationLayout.SortOrder = Enum.SortOrder.LayoutOrder
    notificationLayout.Padding = UDim.new(0, 10)
    notificationLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    notificationLayout.Parent = notificationFrame

    SolRNGClient.NotificationSystem = notificationFrame
end

function SolRNGClient.ConnectEvents(remoteEvents)
    local rollEvent = remoteEvents:WaitForChild("RequestRoll")
    local inventoryEvent = remoteEvents:WaitForChild("GetInventory")
    local statsEvent = remoteEvents:WaitForChild("GetStatistics")

    -- Create roll completed event listener
    local rollCompletedEvent = Instance.new("RemoteEvent")
    rollCompletedEvent.Name = "RollCompleted"
    rollCompletedEvent.Parent = remoteEvents

    rollCompletedEvent.OnClientEvent:Connect(function(result)
        SolRNGClient.OnRollCompleted(result)
    end)

    SolRNGClient.RollEvent = rollEvent
    SolRNGClient.InventoryEvent = inventoryEvent
    SolRNGClient.StatsEvent = statsEvent
end

function SolRNGClient.ConnectInput()
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end

        if input.KeyCode == CLIENT_CONFIG.KEYBIND then
            local currentTime = tick()
            if not SolRNGClient.LastKeyPress or (currentTime - SolRNGClient.LastKeyPress) > CLIENT_CONFIG.DOUBLE_TAP_TIME then
                SolRNGClient.LastKeyPress = currentTime
                return
            end

            SolRNGClient.ToggleMainWindow()
        elseif input.KeyCode == Enum.KeyCode.Escape then
            if SolRNGClient.GUI.MainWindow.Visible then
                SolRNGClient.GUI.MainWindow.Visible = false
            end
        end
    end)
end

function SolRNGClient.LoadInitialData()
    -- Load inventory and stats in the background
    spawn(function()
        SolRNGClient.RefreshInventory()
        SolRNGClient.RefreshStatistics()
    end)
end

function SolRNGClient.ToggleMainWindow()
    local mainWindow = SolRNGClient.MainWindow
    mainWindow.Visible = not mainWindow.Visible

    if mainWindow.Visible then
        -- Animate in
        mainWindow.Position = UDim2.new(0.5, -200, 0.5, -300)
        TweenService:Create(mainWindow, TweenInfo.new(CLIENT_CONFIG.ANIMATION_SPEED, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, -200, 0.5, -300)
        }):Play()
    end
end

function SolRNGClient.PerformRoll()
    if not SolRNGClient.RollButton.Enabled then
        SolRNGClient.ShowNotification("Please wait before rolling again!", "warning")
        return
    end

    SolRNGClient.RollButton.Enabled = false
    SolRNGClient.StatusLabel.Text = "Rolling..."

    -- Add rolling animation
    local rollAnimation = TweenService:Create(SolRNGClient.RollButton, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
        Size = UDim2.new(0, 280, 0, 56)
    })

    for i = 1, 3 do
        rollAnimation:Play()
        rollAnimation:Play()
        wait(0.1)
    end

    rollAnimation:Play()

    -- Perform the roll
    spawn(function()
        local success, result = pcall(function()
            return SolRNGClient.RollEvent:InvokeServer({})
        end)

        if success then
            if result.Success then
                SolRNGClient.OnRollCompleted(result)
            else
                SolRNGClient.ShowNotification("Roll failed: " .. result.Error, "error")
                SolRNGClient.StatusLabel.Text = "Roll failed: " .. result.Error
                SolRNGClient.RollButton.Enabled = true
            end
        else
            SolRNGClient.ShowNotification("Network error occurred", "error")
            SolRNGClient.StatusLabel.Text = "Network error. Please try again."
            SolRNGClient.RollButton.Enabled = true
        end
    end)
end

function SolRNGClient.OnRollCompleted(result)
    local resultDisplay = SolRNGClient.RollResultDisplay
    local theme = SolRNGClient.Theme

    -- Update result display
    local rarityLabel = resultDisplay.ItemFrame.RarityLabel
    local itemNameLabel = resultDisplay.ItemFrame.ItemNameLabel
    local itemDescLabel = resultDisplay.ItemFrame.ItemDescriptionLabel

    rarityLabel.Text = result.Rarity:upper()
    rarityLabel.TextColor3 = RARITY_COLORS[result.Rarity] or theme.Text
    itemNameLabel.Text = result.Item.Name
    itemDescLabel.Text = result.Item.Description

    -- Update border color based on rarity
    resultDisplay.BorderColor3 = RARITY_COLORS[result.Rarity] or theme.Accent

    -- Show result
    resultDisplay.Visible = true

    -- Update status
    SolRNGClient.StatusLabel.Text = string.format("You got a %s %s!", result.Rarity, result.Item.Name)

    -- Refresh inventory
    SolRNGClient.RefreshInventory()

    -- Show notification
    SolRNGClient.ShowNotification(string.format("Obtained %s %s!", result.Rarity, result.Item.Name), "success")

    -- Play sound effect (if settings allow)
    if CLIENT_CONFIG.SOUND_VOLUME > 0 then
        SolRNGClient.PlayRollSound(result.Rarity)
    end
end

function SolRNGClient.ShowInventory()
    SolRNGClient.InventoryDisplay.Visible = true
    SolRNGClient.RefreshInventory()
end

function SolRNGClient.ShowStatistics()
    SolRNGClient.StatisticsPanel.Visible = true
    SolRNGClient.RefreshStatistics()
end

function SolRNGClient.ShowSettings()
    SolRNGClient.ShowNotification("Settings panel coming soon!", "info")
end

function SolRNGClient.RefreshInventory()
    local success, inventory = pcall(function()
        return SolRNGClient.InventoryEvent:InvokeServer()
    end)

    if not success then
        warn("[SolRNG Client] Failed to load inventory")
        return
    end

    -- Clear existing items
    local scrollFrame = SolRNGClient.InventoryDisplay.ScrollFrame
    for _, child in pairs(scrollFrame:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end

    -- Display items
    local itemIndex = 0
    for itemKey, itemData in pairs(inventory) do
        itemIndex = itemIndex + 1
        SolRNGClient.CreateInventoryItem(scrollFrame, itemData, itemIndex)
    end

    -- Update canvas size
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, itemIndex * 80)
end

function SolRNGClient.CreateInventoryItem(parent, itemData, layoutOrder)
    local theme = SolRNGClient.Theme
    local rarityColor = RARITY_COLORS[itemData.Rarity] or theme.Text

    local itemFrame = Instance.new("Frame")
    itemFrame.Size = UDim2.new(1, 0, 0, 70)
    itemFrame.BackgroundColor3 = theme.Primary
    itemFrame.BorderSizePixel = 1
    itemFrame.BorderColor3 = rarityColor
    itemFrame.LayoutOrder = layoutOrder
    itemFrame.Parent = parent

    SolRNGClient.CreateRoundedCorners(itemFrame, 4)

    -- Rarity badge
    local rarityBadge = Instance.new("Frame")
    rarityBadge.Size = UDim2.new(0, 80, 0, 25)
    rarityBadge.Position = UDim2.new(0, 10, 0, 10)
    rarityBadge.BackgroundColor3 = rarityColor
    rarityBadge.BorderSizePixel = 0
    rarityBadge.Parent = itemFrame

    SolRNGClient.CreateRoundedCorners(rarityBadge, 4)

    local rarityText = Instance.new("TextLabel")
    rarityText.Size = UDim2.new(1, 0, 1, 0)
    rarityText.BackgroundTransparency = 1
    rarityText.Text = itemData.Rarity:upper()
    rarityText.TextColor3 = Color3.fromRGB(255, 255, 255)
    rarityText.TextScaled = true
    rarityText.Font = Enum.Font.SourceSansBold
    rarityText.Parent = rarityBadge

    -- Item name
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, -200, 0, 25)
    nameLabel.Position = UDim2.new(0, 100, 0, 10)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = itemData.Item.Name
    nameLabel.TextColor3 = theme.Text
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.SourceSansBold
    nameLabel.Parent = itemFrame

    -- Count
    local countLabel = Instance.new("TextLabel")
    countLabel.Size = UDim2.new(0, 80, 0, 25)
    countLabel.Position = UDim2.new(1, -90, 0, 10)
    countLabel.BackgroundTransparency = 1
    countLabel.Text = "x" .. itemData.Count
    countLabel.TextColor3 = theme.TextSecondary
    countLabel.TextScaled = true
    countLabel.Font = Enum.Font.SourceSans
    countLabel.Parent = itemFrame

    -- Description
    local descLabel = Instance.new("TextLabel")
    descLabel.Size = UDim2.new(1, -20, 0, 35)
    descLabel.Position = UDim2.new(0, 10, 0, 35)
    descLabel.BackgroundTransparency = 1
    descLabel.Text = itemData.Item.Description
    descLabel.TextColor3 = theme.TextSecondary
    descLabel.TextScaled = true
    descLabel.Font = Enum.Font.SourceSans
    descLabel.TextWrapped = true
    descLabel.Parent = itemFrame
end

function SolRNGClient.RefreshStatistics()
    local success, statistics = pcall(function()
        return SolRNGClient.StatsEvent:InvokeServer()
    end)

    if not success then
        warn("[SolRNG Client] Failed to load statistics")
        return
    end

    -- Clear existing content
    local contentFrame = SolRNGClient.StatisticsPanel.ContentFrame
    for _, child in pairs(contentFrame:GetChildren()) do
        child:Destroy()
    end

    -- Create stat items
    local stats = {
        {"Total Rolls", statistics.TotalRolls or 0},
        {"Lucky Streak", statistics.LuckyStreak or 0},
        {"Unlucky Streak", statistics.UnluckyStreak or 0},
        {"Last Roll", statistics.LastRollTime > 0 and os.date("%Y-%m-%d %H:%M:%S", statistics.LastRollTime) or "Never"}
    }

    local yOffset = 0
    for _, stat in ipairs(stats) do
        local statLabel = Instance.new("TextLabel")
        statLabel.Size = UDim2.new(1, 0, 0, 40)
        statLabel.Position = UDim2.new(0, 0, 0, yOffset)
        statLabel.BackgroundTransparency = 1
        statLabel.Text = string.format("%s: %s", stat[1], stat[2])
        statLabel.TextColor3 = SolRNGClient.Theme.Text
        statLabel.TextScaled = true
        statLabel.Font = Enum.Font.SourceSans
        statLabel.Parent = contentFrame

        yOffset = yOffset + 50
    end

    -- Add rarity breakdown
    local breakdownLabel = Instance.new("TextLabel")
    breakdownLabel.Size = UDim2.new(1, 0, 0, 30)
    breakdownLabel.Position = UDim2.new(0, 0, 0, yOffset)
    breakdownLabel.BackgroundTransparency = 1
    breakdownLabel.Text = "Rarity Breakdown:"
    breakdownLabel.TextColor3 = SolRNGClient.Theme.Accent
    breakdownLabel.TextScaled = true
    breakdownLabel.Font = Enum.Font.SourceSansBold
    breakdownLabel.Parent = contentFrame

    yOffset = yOffset + 40

    for rarity, count in pairs(statistics.RollsByRarity or {}) do
        local rarityLabel = Instance.new("TextLabel")
        rarityLabel.Size = UDim2.new(1, 0, 0, 30)
        rarityLabel.Position = UDim2.new(0, 20, 0, yOffset)
        rarityLabel.BackgroundTransparency = 1
        rarityLabel.Text = string.format("%s: %d", rarity, count)
        rarityLabel.TextColor3 = RARITY_COLORS[rarity] or SolRNGClient.Theme.Text
        rarityLabel.TextScaled = true
        rarityLabel.Font = Enum.Font.SourceSans
        rarityLabel.Parent = contentFrame

        yOffset = yOffset + 35
    end
end

function SolRNGClient.ShowNotification(message, type)
    local theme = SolRNGClient.Theme
    local colors = {
        success = theme.Success,
        warning = theme.Warning,
        error = theme.Error,
        info = theme.Accent
    }

    local notificationFrame = Instance.new("Frame")
    notificationFrame.Size = UDim2.new(0, 320, 0, 80)
    notificationFrame.BackgroundColor3 = theme.Background
    notificationFrame.BorderSizePixel = 2
    notificationFrame.BorderColor3 = colors[type] or theme.Accent
    notificationFrame.Parent = SolRNGClient.NotificationSystem

    SolRNGClient.CreateRoundedCorners(notificationFrame, 6)

    local messageLabel = Instance.new("TextLabel")
    messageLabel.Size = UDim2.new(1, -20, 1, -20)
    messageLabel.Position = UDim2.new(0, 10, 0, 10)
    messageLabel.BackgroundTransparency = 1
    messageLabel.Text = message
    messageLabel.TextColor3 = theme.Text
    messageLabel.TextScaled = true
    messageLabel.Font = Enum.Font.SourceSans
    messageLabel.TextWrapped = true
    messageLabel.Parent = notificationFrame

    -- Animate in
    notificationFrame.Position = UDim2.new(1, 350, 0, 0)
    TweenService:Create(notificationFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(1, -30, 0, 0)
    }):Play()

    -- Auto remove
    if CLIENT_CONFIG.AUTO_CLOSE_NOTIFICATIONS then
        game:GetService("Debris"):AddItem(notificationFrame, CLIENT_CONFIG.NOTIFICATION_DURATION)
    end
end

function SolRNGClient.PlayRollSound(rarity)
    -- This would play different sounds based on rarity
    -- For now, just a simple implementation
    local sound = Instance.new("Sound")
    sound.SoundId = "rbxasset://sounds/uuhhh.mp3" -- Placeholder
    sound.Volume = CLIENT_CONFIG.SOUND_VOLUME
    sound.Parent = workspace
    sound:Play()
    sound.Ended:Connect(function()
        sound:Destroy()
    end)
end

function SolRNGClient.MakeDraggable(frame)
    local UserInputService = game:GetService("UserInputService")
    local dragging = false
    local dragStart = nil
    local startPos = nil

    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
end

function SolRNGClient.CreateRoundedCorners(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = object
end

-- Initialize the client system
spawn(function()
    SolRNGClient.Initialize()
end)

return SolRNGClient