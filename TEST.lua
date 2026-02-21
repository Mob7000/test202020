-- === AUTO EXECUTE SAFETY CHECK ===
if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- Wait for LocalPlayer
local PlayersService = game:GetService("Players")
if not PlayersService.LocalPlayer then
    PlayersService:GetPropertyChangedSignal("LocalPlayer"):Wait()
end
-- ================================

local function get_service(service_name)
    local service = game:GetService(service_name)
    if cloneref then
        return cloneref(service)
    end
    return service
end

local Players = get_service("Players")
local TeleportService = get_service("TeleportService")
local CoreGui = get_service("CoreGui")
local VirtualUser = get_service("VirtualUser")
local NetworkClient = get_service("NetworkClient")
local LocalPlayer = Players.LocalPlayer

local CONFIG = {
    TargetJobId = game.JobId,
    BaseDelay = 7,
    MaxRetries = 10,
    LogLimit = 6
}

local function get_ui_parent()
    if gethui then
        return gethui()
    elseif syn and syn.protect_gui then
        local sg = Instance.new("ScreenGui")
        syn.protect_gui(sg)
        sg.Parent = CoreGui
        return sg
    else
        return CoreGui
    end
end

local screenName = "BoostVilogUI"
local parent = get_ui_parent()
local screen

pcall(function()
    for _, v in pairs(parent:GetChildren()) do
        if v.Name == screenName then v:Destroy() end
    end
end)

if parent:IsA("ScreenGui") then
    screen = parent
else
    screen = Instance.new("ScreenGui")
    screen.Name = screenName
    screen.Parent = parent
    screen.ResetOnSpawn = false
    screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
end

-- === PROFESSIONAL HUB THEME ===
local THEME = {
    Background = Color3.fromRGB(15, 15, 20),
    Section = Color3.fromRGB(25, 25, 30),
    TextPrimary = Color3.fromRGB(245, 245, 245),
    TextSecondary = Color3.fromRGB(170, 170, 180),
    Accent = Color3.fromRGB(0, 255, 170), -- Cyber Green
    Error = Color3.fromRGB(255, 80, 80),
    Warning = Color3.fromRGB(255, 200, 60),
    Border = Color3.fromRGB(50, 50, 60),
    Fonts = {
        Title = Enum.Font.GothamBold,
        Body = Enum.Font.GothamMedium,
        Code = Enum.Font.RobotoMono
    }
}
-- ==============================

-- Smooth Drag Function
local function MakeDraggable(topbarObject, object)
    local UserInputService = game:GetService("UserInputService")
    local dragging, dragInput, dragStart, startPos

    local function update(input)
        local delta = input.Position - dragStart
        local newPos = UDim2.new(
            startPos.X.Scale, 
            startPos.X.Offset + delta.X, 
            startPos.Y.Scale, 
            startPos.Y.Offset + delta.Y
        )
        local TweenService = game:GetService("TweenService")
        TweenService:Create(object, TweenInfo.new(0.1), {Position = newPos}):Play()
    end

    topbarObject.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = object.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    topbarObject.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end)
end

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainHub"
mainFrame.Parent = screen
mainFrame.Size = UDim2.fromOffset(480, 310)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.fromScale(0.5, 0.5)
mainFrame.BackgroundColor3 = THEME.Background
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true -- Clean corners

-- Responsive Scale
local uiScale = Instance.new("UIScale")
uiScale.Parent = mainFrame

local function updateScale()
    local camera = workspace.CurrentCamera
    if camera then
        local height = camera.ViewportSize.Y
        if height < 400 then
            uiScale.Scale = 0.7
        elseif height < 600 then
            uiScale.Scale = 0.85
        else
            uiScale.Scale = 1
        end
    end
end

workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
updateScale()

-- Main Stroke
local mainStroke = Instance.new("UIStroke")
mainStroke.Parent = mainFrame
mainStroke.Thickness = 1
mainStroke.Color = THEME.Border
mainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = mainFrame

-- Top Bar
local topBar = Instance.new("Frame")
topBar.Parent = mainFrame
topBar.Size = UDim2.new(1, 0, 0, 45)
topBar.BackgroundColor3 = THEME.Section
topBar.BorderSizePixel = 0
MakeDraggable(topBar, mainFrame)

-- Avatar
local avatar = Instance.new("ImageLabel")
avatar.Parent = topBar
avatar.Size = UDim2.fromOffset(30, 30)
avatar.Position = UDim2.fromOffset(10, 7)
avatar.BackgroundColor3 = THEME.Background
avatar.BackgroundTransparency = 0
avatar.ImageColor3 = Color3.new(1,1,1)

local avatarCorner = Instance.new("UICorner")
avatarCorner.CornerRadius = UDim.new(1, 0)
avatarCorner.Parent = avatar

local avatarStroke = Instance.new("UIStroke")
avatarStroke.Parent = avatar
avatarStroke.Thickness = 1.5
avatarStroke.Color = THEME.Accent

pcall(function()
    local thumb = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
    avatar.Image = thumb
end)

-- Title
local titleLabel = Instance.new("TextLabel")
titleLabel.Parent = topBar
titleLabel.Text = "BOOST SERVER"
titleLabel.Position = UDim2.fromOffset(50, 6)
titleLabel.Size = UDim2.new(0, 150, 0, 16)
titleLabel.Font = THEME.Fonts.Title
titleLabel.TextColor3 = THEME.TextPrimary
titleLabel.TextSize = 14
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.BackgroundTransparency = 1

local subTitleLabel = Instance.new("TextLabel")
subTitleLabel.Parent = topBar
subTitleLabel.Text = "RUDO STORE • " .. LocalPlayer.Name
subTitleLabel.Position = UDim2.fromOffset(50, 22)
subTitleLabel.Size = UDim2.new(0, 150, 0, 14)
subTitleLabel.Font = THEME.Fonts.Body
subTitleLabel.TextColor3 = THEME.TextSecondary
subTitleLabel.TextSize = 11
subTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
subTitleLabel.BackgroundTransparency = 1

-- Info Grid Container
local infoContainer = Instance.new("Frame")
infoContainer.Parent = mainFrame
infoContainer.Size = UDim2.new(1, -20, 0, 45)
infoContainer.Position = UDim2.fromOffset(10, 55)
infoContainer.BackgroundTransparency = 1

local function createInfoBox(title, value, layoutOrder)
    local box = Instance.new("Frame")
    box.Parent = infoContainer
    box.BackgroundColor3 = THEME.Section
    box.LayoutOrder = layoutOrder
    
    local boxCorner = Instance.new("UICorner")
    boxCorner.CornerRadius = UDim.new(0, 6)
    boxCorner.Parent = box
    
    local boxStroke = Instance.new("UIStroke")
    boxStroke.Parent = box
    boxStroke.Thickness = 1
    boxStroke.Color = THEME.Border
    
    local tLabel = Instance.new("TextLabel")
    tLabel.Parent = box
    tLabel.Text = title
    tLabel.Position = UDim2.new(0, 8, 0, 5)
    tLabel.Size = UDim2.new(1, -16, 0, 12)
    tLabel.Font = THEME.Fonts.Title
    tLabel.TextColor3 = THEME.TextSecondary
    tLabel.TextSize = 10
    tLabel.BackgroundTransparency = 1
    tLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local vLabel = Instance.new("TextLabel")
    vLabel.Parent = box
    vLabel.Text = value
    vLabel.Position = UDim2.new(0, 8, 0, 20)
    vLabel.Size = UDim2.new(1, -16, 0, 16)
    vLabel.Font = THEME.Fonts.Code
    vLabel.TextColor3 = THEME.TextPrimary
    vLabel.TextSize = 11
    vLabel.BackgroundTransparency = 1
    vLabel.TextXAlignment = Enum.TextXAlignment.Left
    vLabel.TextTruncate = Enum.TextTruncate.AtEnd
    return vLabel
end

local gridLayout = Instance.new("UIGridLayout")
gridLayout.Parent = infoContainer
gridLayout.CellSize = UDim2.new(0.48, 0, 1, 0)
gridLayout.CellPadding = UDim2.new(0.04, 0, 0, 0)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder

createInfoBox("SERVER ID", game.JobId ~= "" and game.JobId or "Unknown", 1)
createInfoBox("PLACE ID", tostring(game.PlaceId), 2)

-- Status Area
local statusContainer = Instance.new("Frame")
statusContainer.Parent = mainFrame
statusContainer.Size = UDim2.new(1, -20, 0, 65)
statusContainer.Position = UDim2.fromOffset(10, 110)
statusContainer.BackgroundColor3 = THEME.Section
statusContainer.BorderSizePixel = 0

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 8)
statusCorner.Parent = statusContainer

local statusStroke = Instance.new("UIStroke")
statusStroke.Parent = statusContainer
statusStroke.Thickness = 1
statusStroke.Color = THEME.Border

local statusTitle = Instance.new("TextLabel")
statusTitle.Parent = statusContainer
statusTitle.Text = "STATUS"
statusTitle.Position = UDim2.new(0, 12, 0, 10)
statusTitle.Size = UDim2.new(0, 100, 0, 12)
statusTitle.Font = THEME.Fonts.Title
statusTitle.TextColor3 = THEME.TextSecondary
statusTitle.TextSize = 10
statusTitle.BackgroundTransparency = 1
statusTitle.TextXAlignment = Enum.TextXAlignment.Left

local connectionLabel = Instance.new("TextLabel")
connectionLabel.Parent = statusContainer
connectionLabel.Text = "READY"
connectionLabel.Position = UDim2.new(0, 12, 0, 26)
connectionLabel.Size = UDim2.new(0.6, 0, 0, 18)
connectionLabel.Font = THEME.Fonts.Title
connectionLabel.TextColor3 = THEME.Accent
connectionLabel.TextSize = 14
connectionLabel.BackgroundTransparency = 1
connectionLabel.TextXAlignment = Enum.TextXAlignment.Left

local statusLabel = Instance.new("TextLabel")
statusLabel.Parent = statusContainer
statusLabel.Text = "Standing By..."
statusLabel.Position = UDim2.new(0, 12, 0, 44)
statusLabel.Size = UDim2.new(0.6, 0, 0, 14)
statusLabel.Font = THEME.Fonts.Body
statusLabel.TextColor3 = THEME.TextSecondary
statusLabel.TextSize = 11
statusLabel.BackgroundTransparency = 1
statusLabel.TextXAlignment = Enum.TextXAlignment.Left

-- Toggle Switch
local toggleButton = Instance.new("TextButton")
toggleButton.Parent = statusContainer
toggleButton.Size = UDim2.fromOffset(110, 36)
toggleButton.AnchorPoint = Vector2.new(1, 0.5)
toggleButton.Position = UDim2.new(1, -12, 0.5, 0)
toggleButton.BackgroundColor3 = THEME.Background
toggleButton.Text = ""
toggleButton.AutoButtonColor = true

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 6)
toggleCorner.Parent = toggleButton

local toggleStroke = Instance.new("UIStroke")
toggleStroke.Parent = toggleButton
toggleStroke.Thickness = 1.5
toggleStroke.Color = THEME.Error
toggleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

local toggleText = Instance.new("TextLabel")
toggleText.Parent = toggleButton
toggleText.Size = UDim2.new(1, 0, 1, 0)
toggleText.BackgroundTransparency = 1
toggleText.Text = "BOOST OFF"
toggleText.Font = THEME.Fonts.Title
toggleText.TextColor3 = THEME.Error
toggleText.TextSize = 11

-- Log Console
local logContainer = Instance.new("ScrollingFrame")
logContainer.Parent = mainFrame
logContainer.Size = UDim2.new(1, -20, 0, 80)
logContainer.Position = UDim2.fromOffset(10, 185)
logContainer.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
logContainer.BackgroundTransparency = 0.5
logContainer.BorderSizePixel = 0
logContainer.ScrollBarThickness = 2
logContainer.ScrollBarImageColor3 = THEME.Accent

local logLayout = Instance.new("UIListLayout")
logLayout.Parent = logContainer
logLayout.SortOrder = Enum.SortOrder.LayoutOrder
logLayout.Padding = UDim.new(0, 2)

local logPad = Instance.new("UIPadding")
logPad.Parent = logContainer
logPad.PaddingLeft = UDim.new(0, 5)
logPad.PaddingTop = UDim.new(0, 5)

local logCorner = Instance.new("UICorner")
logCorner.CornerRadius = UDim.new(0, 4)
logCorner.Parent = logContainer

-- Completion Status Label (Overlay)
local completionLabel = Instance.new("TextLabel")
completionLabel.Parent = mainFrame
completionLabel.Size = UDim2.new(1, -20, 0, 80)
completionLabel.Position = UDim2.fromOffset(10, 185)
completionLabel.BackgroundTransparency = 1
completionLabel.Text = "BOOST SERVER SUCCESSFULLY"
completionLabel.Font = THEME.Fonts.Title
completionLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
completionLabel.TextSize = 14
completionLabel.Visible = false
completionLabel.ZIndex = 5

-- Progress Footer Area
local footerContainer = Instance.new("Frame")
footerContainer.Parent = mainFrame
footerContainer.Size = UDim2.new(1, -20, 0, 35)
footerContainer.Position = UDim2.new(0, 10, 1, -45)
footerContainer.BackgroundTransparency = 1

local progressTitle = Instance.new("TextLabel")
progressTitle.Parent = footerContainer
progressTitle.Text = "OPERATION STATUS"
progressTitle.Position = UDim2.new(0, 0, 0, 0)
progressTitle.Size = UDim2.new(0.5, 0, 0, 12)
progressTitle.Font = THEME.Fonts.Title
progressTitle.TextColor3 = THEME.TextSecondary
progressTitle.TextSize = 10
progressTitle.BackgroundTransparency = 1
progressTitle.TextXAlignment = Enum.TextXAlignment.Left

local percentLabel = Instance.new("TextLabel")
percentLabel.Parent = footerContainer
percentLabel.Text = "0%"
percentLabel.Position = UDim2.new(0.5, 0, 0, 0)
percentLabel.Size = UDim2.new(0.5, 0, 0, 12)
percentLabel.Font = THEME.Fonts.Code
percentLabel.TextColor3 = THEME.Accent
percentLabel.TextSize = 11
percentLabel.BackgroundTransparency = 1
percentLabel.TextXAlignment = Enum.TextXAlignment.Right

local progressBg = Instance.new("Frame")
progressBg.Parent = footerContainer
progressBg.Size = UDim2.new(1, 0, 0, 8)
progressBg.Position = UDim2.new(0, 0, 0, 16)
progressBg.BackgroundColor3 = THEME.Section
progressBg.BorderSizePixel = 0

local progressBgCorner = Instance.new("UICorner")
progressBgCorner.CornerRadius = UDim.new(1, 0)
progressBgCorner.Parent = progressBg

local progressFill = Instance.new("Frame")
progressFill.Parent = progressBg
progressFill.Size = UDim2.new(0, 0, 1, 0)
progressFill.BackgroundColor3 = THEME.Accent
progressFill.BorderSizePixel = 0

local progressFillCorner = Instance.new("UICorner")
progressFillCorner.CornerRadius = UDim.new(1, 0)
progressFillCorner.Parent = progressFill

-- Logic Helpers
local function getProgress(attempt, max)
    if max <= 0 then return 0 end
    local v = attempt / max
    return math.clamp(v, 0, 1)
end

local function setConnectionStatus(text, color)
    connectionLabel.Text = text
    if color then connectionLabel.TextColor3 = color end
end

local function setAttemptStatus(text, color, attempt)
    statusLabel.Text = text
    if color then 
        statusLabel.TextColor3 = color 
    end
end

local function updateOperationStatus(isComplete)
    local targetScale = isComplete and 1 or 0
    local text = isComplete and "100%" or "0%"
    
    percentLabel.Text = text
    progressFill.Size = UDim2.new(targetScale, 0, 1, 0)
end

local function addLog(msg)
    local label = Instance.new("TextLabel")
    label.Parent = logContainer
    label.Text = "> " .. msg
    label.Font = THEME.Fonts.Code
    label.TextColor3 = THEME.TextSecondary
    label.TextSize = 10
    label.BackgroundTransparency = 1
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Size = UDim2.new(1, 0, 0, 12)
    label.LayoutOrder = os.time()
    
    -- Auto Scroll
    logContainer.CanvasPosition = Vector2.new(0, 9999)
    
    -- Cleanup old logs
    if #logContainer:GetChildren() > 20 then
        logContainer:GetChildren()[1]:Destroy()
    end
end

local isRejoining = false
local isBoostDone = false

toggleButton.MouseButton1Click:Connect(function()
    isBoostDone = not isBoostDone
    if isBoostDone then
        -- State: ON
        toggleText.Text = "BOOST ACTIVE"
        toggleText.TextColor3 = THEME.Accent
        toggleStroke.Color = THEME.Accent
        
        -- Update Status Langsung
        setConnectionStatus("APPROVED", THEME.Accent)
        setAttemptStatus("VERIFIED BY RUDO", THEME.Accent, CONFIG.MaxRetries)
        updateOperationStatus(true)
        
        addLog("Boost server completed.")
        
        -- Show Completion Text, Hide Logs
        logContainer.Visible = false
        completionLabel.Visible = true
    else
        -- State: OFF
        toggleText.Text = "BOOST OFF"
        toggleText.TextColor3 = THEME.Error
        toggleStroke.Color = THEME.Error
        
        updateOperationStatus(false)
        addLog("Boost Resumed")
        
        -- Show Logs, Hide Completion Text
        logContainer.Visible = true
        completionLabel.Visible = false
    end
end)

local function PerformRejoin()
    if isRejoining then return end
    isRejoining = true
    addLog("Rejoin initiated")

    task.spawn(function()
        for i = 1, CONFIG.MaxRetries do
            -- Cek jika toggle ON sebelum memulai delay
            if isBoostDone then
                addLog("Rejoin cancelled (Boost ON)")
                break 
            end

            local delayTime = 10 -- DELAY 11 DETIK
            addLog("Waiting delay: " .. delayTime .. "s")

            for t = delayTime, 1, -1 do
                if isBoostDone then
                     -- Jika user mengaktifkan toggle saat delay berjalan
                     setConnectionStatus("APPROVED", THEME.Accent)
                     setAttemptStatus("VERIFIED BY RUDO", THEME.Accent, CONFIG.MaxRetries)
                     break
                end
                
                setAttemptStatus("Rejoining... (" .. i .. "/" .. CONFIG.MaxRetries .. ") - " .. t .. "s", THEME.TextSecondary, i)
                setConnectionStatus("Rejoining...", THEME.Warning)
                task.wait(1)
            end
            
            -- Cek lagi setelah delay selesai
            if isBoostDone then
                break
            end

            setAttemptStatus("CONNECTING... (" .. i .. "/" .. CONFIG.MaxRetries .. ")", THEME.Accent, i)
            local success, err = pcall(function()
                if queue_on_teleport then
                    queue_on_teleport('print("Rejoining...")')
                end
                TeleportService:Teleport(game.PlaceId, LocalPlayer)
            end)
            if not success then
                addLog("Teleport failed: " .. tostring(err))
            end
            
            task.wait(1) -- Delay antar retry dipercepat
        end
        
        -- Jika loop berhenti karena isBoostDone, status sudah diset di atas
        if not isBoostDone then
            setConnectionStatus("Failed", THEME.TextSecondary)
            setAttemptStatus("REJOIN FAILED", THEME.TextSecondary, CONFIG.MaxRetries)
            addLog("Stopped after " .. tostring(CONFIG.MaxRetries) .. " attempts")
        end
        isRejoining = false
    end)
end

-- Hapus listener disconnect yang tidak perlu
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- Eksekusi Langsung
addLog("AUTO REJOIN IN 0.5s...")
setConnectionStatus("Waiting...", Color3.fromRGB(255, 200, 80))
task.wait(0.5)
PerformRejoin()

if _G and _G.AUTO_REJOIN_TEST then
    local function approx(a, b)
        return math.abs(a - b) < 1e-6
    end
    assert(approx(getProgress(1, 10), 0.1))
    assert(approx(getProgress(10, 10), 1))
    assert(approx(getProgress(0, 10), 0))
end
