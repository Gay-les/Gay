-- Cleaned and restructured Basta Hub
-- Removed obfuscation, junk loops, and anti-tamper. Restored core logic.
-- Theme: Yellow/Gold, Discord: https://discord.gg/yzSdzPyJc

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")
local VirtualUser = game:GetService("VirtualUser")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- WindUI Library (assumed loaded)
local WindUI = getgenv().WindUI
if not WindUI then
    WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
    getgenv().WindUI = WindUI
end

-- Feature states
local Features = {
    SelfReviveMethod = "Spawnpoint",
    AutoSelfRevive = false,
    EspPlayer = false,
    EspTicket = false,
    EspNextbot = false,
    TracerDowned = false,
    InfiniteSlide = false,
    AutoCarry = false,
    BhopEnabled = false,
    BhopMode = "Acceleration",
    BhopAccelValue = -0.1,
    SelectedEmote = nil,
    EmoteEnabled = false,
    LagSwitchEnabled = false,
    LagDuration = 0.5,
    InstantReviveEnabled = false,
    InstantReviveDelay = 0.15,
    FrontJumpEnabled = false,
    FrontJumpSpeed = 50,
    FrontAutoJumpEnabled = true,
    AutoTicketFarm = false,
    AutoMoneyFarm = false,
    AutoTrimpEnabled = false,
    AntiAFK = true,
    FixColaAnimation = false,
    FixColaHookEnabled = false,
    CameraStretchEnabled = false,
    CameraStretchVertical = 0.8,
    CameraStretchHorizontal = 0.8,
}

-- Utility: toggle GUI indicator (Yellow theme)
local featureToggles = {}
local function createToggleGui(name, state, yPos, callback)
    if featureToggles[name] and featureToggles[name].Gui then
        featureToggles[name].Gui:Destroy()
        featureToggles[name] = nil
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = name .. "ToggleGUI"
    gui.ResetOnSpawn = false
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Parent = gui
    frame.Size = UDim2.fromOffset(180, 60)
    frame.Position = UDim2.fromScale(0.5, yPos)
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.BackgroundColor3 = Color3.fromRGB(40, 35, 20) -- Dark gold background
    frame.BackgroundTransparency = 0.25
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

    local stroke = Instance.new("UIStroke")
    stroke.Parent = frame
    stroke.Thickness = 1.5
    stroke.Color = state and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(180, 150, 50) -- Gold
    stroke.Transparency = state and 0.2 or 0.35

    local label = Instance.new("TextLabel")
    label.Parent = frame
    label.Size = UDim2.new(1, -10, 0.4, -5)
    label.Position = UDim2.fromOffset(5, 5)
    label.BackgroundTransparency = 1
    label.Text = string.upper(name)
    label.TextColor3 = Color3.fromRGB(255, 215, 0) -- Gold text
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left

    local button = Instance.new("TextButton")
    button.Parent = frame
    button.Size = UDim2.new(1, -10, 0.6, -5)
    button.Position = UDim2.new(0, 5, 0.4, 0)
    button.BackgroundColor3 = state and Color3.fromRGB(200, 170, 30) or Color3.fromRGB(80, 70, 30)
    button.BackgroundTransparency = state and 0.3 or 0.35
    button.Text = state and "ON" or "OFF"
    button.TextColor3 = state and Color3.fromRGB(255, 255, 200) or Color3.fromRGB(200, 180, 100)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.BorderSizePixel = 0
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    local function updateUI(newState)
        button.Text = newState and "ON" or "OFF"
        button.BackgroundColor3 = newState and Color3.fromRGB(200, 170, 30) or Color3.fromRGB(80, 70, 30)
        button.BackgroundTransparency = newState and 0.3 or 0.35
        button.TextColor3 = newState and Color3.fromRGB(255, 255, 200) or Color3.fromRGB(200, 180, 100)
        stroke.Color = newState and Color3.fromRGB(255, 215, 0) or Color3.fromRGB(180, 150, 50)
        stroke.Transparency = newState and 0.2 or 0.35
    end

    button.MouseButton1Click:Connect(function()
        local newState = not state
        state = newState
        updateUI(newState)
        if callback then callback(newState) end
    end)

    featureToggles[name] = {
        Gui = gui,
        UpdateState = updateUI
    }
    return featureToggles[name]
end

-- Helper: gradient text (Gold theme)
local function gradientText(text, colorFrom, colorTo)
    local result = ""
    local len = #text
    for i = 1, len do
        local t = (i - 1) / math.max(len - 1, 1)
        local r = math.floor(colorFrom.R * 255 + (colorTo.R * 255 - colorFrom.R * 255) * t)
        local g = math.floor(colorFrom.G * 255 + (colorTo.G * 255 - colorFrom.G * 255) * t)
        local b = math.floor(colorFrom.B * 255 + (colorTo.B * 255 - colorFrom.B * 255) * t)
        result = result .. string.format('<font color="rgb(%d,%d,%d)">%s</font>', r, g, b, text:sub(i, i))
    end
    return result
end

-- Create main window with Yellow/Gold theme
local Window = WindUI.CreateWindow({
    Title = "Basta Hub",
    Icon = "star",
    Author = "Basta Team",
    IconThemed = true,
    Size = UDim2.fromOffset(600, 400),
    Folder = "BastaHub",
    Transparent = false
})

-- Apply Yellow/Gold theme (override WindUI theme)
WindUI.SetTheme("Yellow") -- Assuming WindUI has a Yellow theme, otherwise set manually
-- If no Yellow theme, we set colors manually via UI elements

local tabInfo = Window:Tab({ Title = "Info", Icon = "info" })
local tabPlayer = Window:Tab({ Title = "Player", Icon = "user" })
local tabAuto = Window:Tab({ Title = "Auto", Icon = "settings" })
local tabFPS = Window:Tab({ Title = "FPS", Icon = "monitor" })
local tabEsp = Window:Tab({ Title = "Esp", Icon = "eye" })
local tabVisual = Window:Tab({ Title = "Visual", Icon = "palette" })
local tabSettings = Window:Tab({ Title = "Settings", Icon = "sliders" })

-- ===== INFO TAB =====
tabInfo:Section({ Title = "Join Our Discord Server", TextSize = 20 })
tabInfo:Divider()
tabInfo:Paragraph({
    Title = "Basta Hub Discord",
    Desc = "Join our Discord server for updates, support, and community!",
    Image = "https://cdn.discordapp.com/attachments/1203333550010200175/1281053540044574741/download.png",
    ImageSize = 48,
    Buttons = {
        {
            Title = "Copy Link",
            Icon = "link",
            Callback = function()
                setclipboard("https://discord.gg/yzSdzPyJc")
                WindUI.Notify({ Title = "Discord", Content = "Link copied!", Duration = 3 })
            end
        },
        {
            Title = "Join Server",
            Icon = "external-link",
            Callback = function()
                pcall(function()
                    local teleportService = game:GetService("TeleportService")
                    teleportService:Teleport(920587201) -- Server ID (keep as is or update)
                end)
            end
        }
    }
})
tabInfo:Section({ Title = "About", TextSize = 20 })
tabInfo:Divider()
tabInfo:Paragraph({
    Title = "Credits",
    Desc = "Script created by Basta Team\nUI: WindUI\nCleaned and themed.",
    Image = "https://cdn.discordapp.com/attachments/1203333550010200175/1281053540044574741/download.png",
    ImageSize = 48
})

-- ===== PLAYER TAB =====
-- Front Jump
local frontJumpVelocity = nil
local function toggleFrontJump(state)
    Features.FrontJumpEnabled = state
    if state then
        if frontJumpVelocity then frontJumpVelocity:Destroy() end
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        frontJumpVelocity = Instance.new("BodyVelocity")
        frontJumpVelocity.MaxForce = Vector3.new(400000, 0, 400000)
        frontJumpVelocity.P = 1250
        frontJumpVelocity.Velocity = Vector3.new(0,0,0)
        frontJumpVelocity.Parent = hrp
        task.spawn(function()
            while Features.FrontJumpEnabled and frontJumpVelocity and frontJumpVelocity.Parent do
                local cam = workspace.CurrentCamera
                if cam then
                    local look = cam.CFrame.LookVector
                    local dir = Vector3.new(look.X, 0, look.Z)
                    if dir.Magnitude > 0 then dir = dir.Unit end
                    frontJumpVelocity.Velocity = dir * Features.FrontJumpSpeed
                    if Features.FrontAutoJumpEnabled then
                        local humanoid = char:FindFirstChildOfClass("Humanoid")
                        if humanoid and humanoid.FloorMaterial ~= Enum.Material.Air then
                            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                        end
                    end
                end
                task.wait(0.016)
            end
        end)
    else
        if frontJumpVelocity then frontJumpVelocity:Destroy(); frontJumpVelocity = nil end
    end
end

tabPlayer:Toggle({
    Title = "Front Jump",
    Value = false,
    Callback = function(v)
        toggleFrontJump(v)
        if v and not featureToggles["Front Jump"] then
            featureToggles["Front Jump"] = createToggleGui("Front Jump", v, 0.1, toggleFrontJump)
        end
        if featureToggles["Front Jump"] then
            featureToggles["Front Jump"].Gui.Enabled = v
            featureToggles["Front Jump"]:UpdateState(v)
        end
    end
})
tabPlayer:Input({
    Title = "Front Jump Speed",
    Icon = "zap",
    Placeholder = "Default 50",
    Value = "50",
    Callback = function(val)
        local num = tonumber(val)
        if num and num > 0 and num <= 500 then
            Features.FrontJumpSpeed = num
        end
    end
})
tabPlayer:Toggle({
    Title = "Auto Jump with Front Jump",
    Value = true,
    Callback = function(v) Features.FrontAutoJumpEnabled = v end
})
tabPlayer:Divider()

-- Auto Self Revive
local reviveCooldown = false
local function doSelfRevive()
    if reviveCooldown then return end
    reviveCooldown = true
    task.wait(3)
    pcall(function()
        ReplicatedStorage.Events.Player.ChangePlayerMode:FireServer(true)
    end)
    task.delay(10, function() reviveCooldown = false end)
end

local function fakeRevive(char, hrp)
    if not hrp then return end
    local pos = hrp.Position
    task.wait(3)
    pcall(function()
        ReplicatedStorage.Events.Player.ChangePlayerMode:FireServer(true)
    end)
    task.wait(0.5)
    for i = 1, 20 do
        local newChar = LocalPlayer.Character
        if newChar and newChar:FindFirstChild("HumanoidRootPart") then
            newChar.HumanoidRootPart.CFrame = CFrame.new(pos)
            break
        end
        task.wait(0.1)
    end
end

local reviveConn = nil
local charAddedConn = nil

tabPlayer:Toggle({
    Title = "Auto Self Revive",
    Value = false,
    Callback = function(v)
        Features.AutoSelfRevive = v
        if reviveConn then reviveConn:Disconnect(); reviveConn = nil end
        if charAddedConn then charAddedConn:Disconnect(); charAddedConn = nil end
        if not v then reviveCooldown = false; return end

        local function onCharacterAdded(char)
            task.wait(1)
            local attrSignal = char:GetAttributeChangedSignal("Downed")
            reviveConn = attrSignal:Connect(function()
                if not Features.AutoSelfRevive then return end
                if char:GetAttribute("Downed") then
                    if Features.SelfReviveMethod == "Spawnpoint" then
                        doSelfRevive()
                    elseif Features.SelfReviveMethod == "Fake Revive" then
                        fakeRevive(char, char:FindFirstChild("HumanoidRootPart"))
                    end
                end
            end)
        end
        local char = LocalPlayer.Character
        if char then onCharacterAdded(char) end
        charAddedConn = LocalPlayer.CharacterAdded:Connect(onCharacterAdded)
    end
})
tabPlayer:Dropdown({
    Title = "Self Revive Method",
    Values = {"Spawnpoint", "Fake Revive"},
    Value = "Spawnpoint",
    Callback = function(v) Features.SelfReviveMethod = v end
})
tabPlayer:Divider()

-- Speed and Jump settings (generic movement table finder)
local function findMovementTables()
    local results = {}
    for _, obj in ipairs(getgc(true)) do
        if typeof(obj) == "table" then
            local keys = {"Friction","AirStrafeAcceleration","JumpHeight","RunDeaccel","JumpSpeedMultiplier","JumpCap","SprintCap","WalkSpeedMultiplier","BhopEnabled","Speed","AirAcceleration","RunAccel","SprintAcceleration"}
            local valid = true
            for _, k in ipairs(keys) do
                if rawget(obj, k) == nil then valid = false; break end
            end
            if valid then table.insert(results, obj) end
        end
    end
    return results
end

tabPlayer:Input({
    Title = "Set Speed",
    Icon = "speedometer",
    Placeholder = "Default 1500",
    Value = "1500",
    Callback = function(val)
        local num = tonumber(val)
        if num and num >= 1450 and num <= 100008888 then
            for _, mt in ipairs(findMovementTables()) do
                pcall(function() mt.Speed = num end)
            end
        end
    end
})
tabPlayer:Input({
    Title = "Set Jump Cap",
    Icon = "chevrons-up",
    Placeholder = "Default 1",
    Value = "1",
    Callback = function(val)
        local num = tonumber(val)
        if num and num >= 0.1 and num <= 5088888 then
            for _, mt in ipairs(findMovementTables()) do
                pcall(function() mt.JumpCap = num end)
            end
        end
    end
})
tabPlayer:Input({
    Title = "Strafe Acceleration",
    Icon = "wind",
    Placeholder = "Default 187",
    Value = "187",
    Callback = function(val)
        local num = tonumber(val)
        if num and num >= 1 and num <= 1000888888 then
            for _, mt in ipairs(findMovementTables()) do
                pcall(function() mt.AirStrafeAcceleration = num end)
            end
        end
    end
})
tabPlayer:Divider()

-- Infinite Slide
local slideFrictionValue = -8
local movementTables = {}
local slideHeartbeat = nil
local slideCharConn = nil

local function updateMovementTables()
    movementTables = {}
    for _, obj in ipairs(getgc(true)) do
        if typeof(obj) == "table" then
            local keys = {"Friction","AirStrafeAcceleration","JumpHeight","RunDeaccel","JumpSpeedMultiplier","JumpCap","SprintCap","WalkSpeedMultiplier","BhopEnabled","Speed","AirAcceleration","RunAccel","SprintAcceleration"}
            local valid = true
            for _, k in ipairs(keys) do
                if rawget(obj, k) == nil then valid = false; break end
            end
            if valid then table.insert(movementTables, obj) end
        end
    end
    return #movementTables > 0
end

local function setFriction(val)
    for _, mt in ipairs(movementTables) do
        pcall(function() mt.Friction = val end)
    end
end

local function toggleInfiniteSlide(state)
    Features.InfiniteSlide = state
    if state then
        updateMovementTables()
        if not slideCharConn then
            slideCharConn = LocalPlayer.CharacterAdded:Connect(function()
                task.wait(0.5)
                updateMovementTables()
            end)
        end
        if LocalPlayer.Character then
            task.spawn(updateMovementTables)
        end
        if slideHeartbeat then slideHeartbeat:Disconnect() end
        slideHeartbeat = RunService.Heartbeat:Connect(function()
            if Features.InfiniteSlide then
                setFriction(slideFrictionValue)
            end
        end)
    else
        if slideHeartbeat then slideHeartbeat:Disconnect(); slideHeartbeat = nil end
        if slideCharConn then slideCharConn:Disconnect(); slideCharConn = nil end
        setFriction(5)
        movementTables = {}
    end
end

tabPlayer:Toggle({
    Title = "Infinite Slide",
    Value = false,
    Callback = function(v)
        toggleInfiniteSlide(v)
        if v and not featureToggles["Inf Slide"] then
            featureToggles["Inf Slide"] = createToggleGui("Inf Slide", v, 0.25, toggleInfiniteSlide)
        end
        if featureToggles["Inf Slide"] then
            featureToggles["Inf Slide"].Gui.Enabled = v
            featureToggles["Inf Slide"]:UpdateState(v)
        end
    end
})
tabPlayer:Input({
    Title = "Slide Friction (Negative)",
    Desc = "Negative = faster slide",
    Placeholder = "-8",
    NumbersOnly = true,
    Value = "-8",
    Callback = function(val)
        local num = tonumber(val)
        if num and num < 0 then
            slideFrictionValue = num
            if Features.InfiniteSlide then setFriction(slideFrictionValue) end
        end
    end
})
tabPlayer:Divider()

-- AutoTrimp
local autoTrimpEnabled = false
local autoTrimpSpeed = 50
local maxExtraSpeed = 100
local minSpeedOffset = 0
local lastTick = tick()
local airAccumulator = 0
local airTotalTime = 0
local wasAir = false
local activeBV = nil
local currentSpeed = autoTrimpSpeed
local trimpConn = nil

local function formatSpeed(v) return math.floor(v * 10) / 10 end

local function getSpeedometer()
    local success, result = pcall(function()
        return LocalPlayer.PlayerGui.Shared.HUD.Overlay.Default.CharacterInfo.Item.Speedometer.Players
    end)
    return success and result or nil
end

local function trimpLoop()
    local dt = tick() - lastTick
    lastTick = tick()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not humanoid then return end

    local isAir = humanoid.FloorMaterial == Enum.Material.Air
    if wasAir and not isAir then
        currentSpeed = math.max(autoTrimpSpeed - minSpeedOffset, currentSpeed - 10)
        airTotalTime = 0
    end
    wasAir = isAir

    if autoTrimpEnabled then
        if isAir then
            airAccumulator = airAccumulator + dt
            airTotalTime = airTotalTime + dt
            while airAccumulator >= 0.04 do
                airAccumulator = airAccumulator - 0.04
                currentSpeed = math.min(autoTrimpSpeed + maxExtraSpeed, currentSpeed + 0.1)
            end
        else
            airAccumulator = 0
            currentSpeed = math.max(autoTrimpSpeed - minSpeedOffset, currentSpeed - 4 * dt)
            airTotalTime = 0
        end

        if activeBV then activeBV:Destroy(); activeBV = nil end
        local look = Camera.CFrame.LookVector
        local dir = Vector3.new(look.X, 0, look.Z)
        if dir.Magnitude > 0 then dir = dir.Unit end
        local bv = Instance.new("BodyVelocity")
        bv.Velocity = dir * currentSpeed
        bv.MaxForce = Vector3.new(400000, 0, 400000)
        bv.P = 1250
        bv.Parent = hrp
        Debris:AddItem(bv, 0.1)
        activeBV = bv

        local speedo = getSpeedometer()
        if speedo then speedo.Text = tostring(formatSpeed(currentSpeed)) end
    else
        if activeBV then activeBV:Destroy(); activeBV = nil end
        currentSpeed = autoTrimpSpeed
        airAccumulator = 0
        airTotalTime = 0
        wasAir = false
    end
end

local function toggleAutoTrimp(state)
    autoTrimpEnabled = state
    if state then
        if trimpConn then trimpConn:Disconnect() end
        trimpConn = RunService.RenderStepped:Connect(trimpLoop)
        if not featureToggles.AutoTrimp then
            featureToggles.AutoTrimp = createToggleGui("AutoTrimp", state, 0.15, toggleAutoTrimp)
        end
    else
        if trimpConn then trimpConn:Disconnect(); trimpConn = nil end
        if activeBV then activeBV:Destroy(); activeBV = nil end
        currentSpeed = autoTrimpSpeed
        airAccumulator = 0
        airTotalTime = 0
        wasAir = false
    end
    if featureToggles.AutoTrimp then
        featureToggles.AutoTrimp.Gui.Enabled = state
        featureToggles.AutoTrimp:UpdateState(state)
    end
end

tabPlayer:Toggle({
    Title = "AutoTrimp",
    Value = false,
    Callback = toggleAutoTrimp
})
tabPlayer:Input({
    Title = "AutoTrimp Speed",
    Placeholder = "Default 50",
    Value = "50",
    Callback = function(val)
        local num = tonumber(val)
        if num and num > 0 then
            autoTrimpSpeed = num
            currentSpeed = num
        end
    end
})
tabPlayer:Divider()

-- Bhop
local bhopHoldActive = false
local bhopEnabled = false
local bhopAccel = -0.1
local bhopMode = "Acceleration"
local bhopConn = nil
local lastJumpTime = 0
local bhopCooldown = 0
local bhopRayDist = 4
local bhopMaxAngle = 45

local function canBhop()
    local char = LocalPlayer.Character
    if not char then return false end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not humanoid then return false end
    local state = humanoid:GetState()
    if state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Swimming then
        return false
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Blacklist
    params.FilterDescendantsInstances = {char}
    params.IgnoreWater = true
    local hit = workspace:Raycast(hrp.Position, Vector3.new(0, -bhopRayDist, 0), params)
    if not hit then return false end
    local normal = hit.Normal
    return math.deg(math.acos(normal:Dot(Vector3.new(0,1,0)))) <= bhopMaxAngle
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Space then bhopHoldActive = true end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Space then bhopHoldActive = false end
end)

local function toggleBhop(state)
    bhopEnabled = state
    if state and not featureToggles.Bhop then
        featureToggles.Bhop = createToggleGui("Bhop", state, 0.3, function(s)
            bhopEnabled = s
            Features.BhopEnabled = s
        end)
    end
    if featureToggles.Bhop then
        featureToggles.Bhop.Gui.Enabled = state
        featureToggles.Bhop:UpdateState(state)
    end
    Features.BhopEnabled = state
end

bhopConn = RunService.Heartbeat:Connect(function()
    if not (bhopEnabled or bhopHoldActive) then return end
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    if canBhop() and tick() - lastJumpTime > bhopCooldown then
        if bhopMode == "Acceleration" then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        else
            pcall(function()
                LocalPlayer.PlayerScripts.Events.temporary_events.JumpReact:Fire()
                task.wait(0.05)
                LocalPlayer.PlayerScripts.Events.temporary_events.EndJump:Fire()
            end)
        end
        lastJumpTime = tick()
    end
end)

tabPlayer:Toggle({
    Title = "Bhop",
    Value = false,
    Callback = toggleBhop
})
tabPlayer:Dropdown({
    Title = "Bhop Mode",
    Values = {"Acceleration", "No Acceleration"},
    Multi = false,
    Default = 1,
    Callback = function(v) bhopMode = v; Features.BhopMode = v end
})
tabPlayer:Input({
    Title = "Bhop Acceleration (Negative Only)",
    Placeholder = "-0.5",
    Numeric = true,
    Callback = function(val)
        local num = tonumber(val)
        if num and num < 0 then
            bhopAccel = num
            Features.BhopAccelValue = num
        end
    end
})
tabPlayer:Divider()

-- Emotes
local emoteList = {}
local emoteFolder = ReplicatedStorage:FindFirstChild("Items") and ReplicatedStorage.Items:FindFirstChild("Emotes")
if emoteFolder then
    for _, child in ipairs(emoteFolder:GetChildren()) do
        if child:IsA("ModuleScript") or child:IsA("LocalScript") or child:IsA("Script") then
            table.insert(emoteList, child.Name)
        end
    end
    table.sort(emoteList)
end

tabPlayer:Dropdown({
    Title = "Select Emote",
    Values = emoteList,
    Multi = false,
    Callback = function(v) Features.SelectedEmote = v end
})
tabPlayer:Toggle({
    Title = "Enable Emote (Hold Crouch)",
    Default = false,
    Callback = function(v) Features.EmoteEnabled = v end
})

-- ===== AUTO TAB =====
-- Auto Carry
local autoCarryConn = nil
local function toggleAutoCarry(state)
    Features.AutoCarry = state
    if state then
        if autoCarryConn then autoCarryConn:Disconnect() end
        autoCarryConn = RunService.Heartbeat:Connect(function()
            if not Features.AutoCarry then return end
            local char = LocalPlayer.Character
            if not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    local targetHrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    if targetHrp and (hrp.Position - targetHrp.Position).Magnitude <= 20 then
                        pcall(function()
                            ReplicatedStorage.Events.Character.Interact:FireServer("Carry", true, plr.Name)
                        end)
                        task.wait(0.01)
                    end
                end
            end
        end)
        if not featureToggles["Auto Carry"] then
            featureToggles["Auto Carry"] = createToggleGui("Auto Carry", state, 0.2, toggleAutoCarry)
        end
    else
        if autoCarryConn then autoCarryConn:Disconnect(); autoCarryConn = nil end
    end
    if featureToggles["Auto Carry"] then
        featureToggles["Auto Carry"].Gui.Enabled = state
        featureToggles["Auto Carry"]:UpdateState(state)
    end
end

tabAuto:Toggle({
    Title = "Auto Carry",
    Value = false,
    Callback = toggleAutoCarry
})
tabAuto:Divider()

-- Instant Revive
local instantReviveConn = nil
local function toggleInstantRevive(state)
    Features.InstantReviveEnabled = state
    if state then
        if instantReviveConn then instantReviveConn:Disconnect() end
        instantReviveConn = RunService.Heartbeat:Connect(function()
            if not Features.InstantReviveEnabled then return end
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local hrp = char.HumanoidRootPart
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:GetAttribute("Downed") == true then
                    local targetHrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    if targetHrp and (hrp.Position - targetHrp.Position).Magnitude <= 15 then
                        pcall(function()
                            ReplicatedStorage.Events.Character.Interact:FireServer("Revive", true, plr.Name)
                        end)
                        task.wait(Features.InstantReviveDelay)
                    end
                end
            end
        end)
    else
        if instantReviveConn then instantReviveConn:Disconnect(); instantReviveConn = nil end
    end
end

tabAuto:Toggle({
    Title = "Instant Revive While Emoting",
    Value = false,
    Callback = toggleInstantRevive
})
tabAuto:Slider({
    Title = "Revive Delay",
    Desc = "Delay between revives",
    Value = { Min = 0, Max = 1, Default = 0.15 },
    Callback = function(v) Features.InstantReviveDelay = v end
})
tabAuto:Divider()

-- Anti AFK
local antiAFKConn = nil
local function toggleAntiAFK(state)
    Features.AntiAFK = state
    if state then
        if antiAFKConn then antiAFKConn:Disconnect() end
        antiAFKConn = LocalPlayer.Idled:Connect(function()
            VirtualUser:Button2Down(Vector2.new(0,0), Camera.CFrame)
            task.wait(1)
            VirtualUser:Button2Up(Vector2.new(0,0), Camera.CFrame)
        end)
    else
        if antiAFKConn then antiAFKConn:Disconnect(); antiAFKConn = nil end
    end
end

tabAuto:Toggle({
    Title = "Anti AFK",
    Desc = "Prevents getting kicked",
    Value = true,
    Callback = toggleAntiAFK
})

-- Auto Ticket Farm
local ticketFarmConn = nil
local function toggleTicketFarm(state)
    Features.AutoTicketFarm = state
    if state then
        if ticketFarmConn then ticketFarmConn:Disconnect() end
        local securityPart = workspace:FindFirstChild("SecurityPart")
        if not securityPart then print("SecurityPart not found"); return end
        ticketFarmConn = RunService.Heartbeat:Connect(function()
            if not Features.AutoTicketFarm then return end
            local char = LocalPlayer.Character
            if not char then return end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            if char:GetAttribute("Downed") then
                ReplicatedStorage.Events.Player.ChangePlayerMode:FireServer(true)
                hrp.CFrame = securityPart.CFrame
                return
            end
            local effects = workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Effects")
            if effects and #effects:GetChildren() > 0 then
                local first = effects:GetChildren()[1]
                local targetHrp = first:FindFirstChild("HumanoidRootPart")
                if targetHrp then
                    hrp.CFrame = targetHrp.CFrame
                end
            else
                hrp.CFrame = securityPart.CFrame + Vector3.new(0, 3, 0)
            end
        end)
    else
        if ticketFarmConn then ticketFarmConn:Disconnect(); ticketFarmConn = nil end
    end
end

tabAuto:Toggle({
    Title = "Auto Ticket Farm",
    Value = false,
    Callback = toggleTicketFarm
})

-- Auto Money Farm
local moneyFarmConn = nil
local function toggleMoneyFarm(state)
    Features.AutoMoneyFarm = state
    if state then
        if moneyFarmConn then moneyFarmConn:Disconnect() end
        local securityPart = workspace:FindFirstChild("SecurityPart")
        if not securityPart then print("SecurityPart not found"); return end
        moneyFarmConn = RunService.Heartbeat:Connect(function()
            if not Features.AutoMoneyFarm then return end
            local char = LocalPlayer.Character
            if not char or not char:FindFirstChild("HumanoidRootPart") then return end
            local hrp = char.HumanoidRootPart
            if char:GetAttribute("Downed") then
                ReplicatedStorage.Events.Player.ChangePlayerMode:FireServer(true)
                task.wait(2)
                return
            end
            local foundDowned = false
            local gamePlayers = workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Players")
            if gamePlayers then
                for _, plr in ipairs(gamePlayers:GetChildren()) do
                    if plr:IsA("Model") and plr.Name ~= LocalPlayer.Name and plr:GetAttribute("Downed") == true then
                        local targetHrp = plr:FindFirstChild("HumanoidRootPart")
                        if targetHrp then
                            if (hrp.Position - targetHrp.Position).Magnitude > 50 then
                                hrp.CFrame = targetHrp.CFrame + Vector3.new(0, 3, 0)
                                task.wait(0.5)
                            end
                            pcall(function()
                                ReplicatedStorage.Events.Character.Interact:FireServer("Revive", true, plr.Name)
                            end)
                            foundDowned = true
                            break
                        end
                    end
                end
            end
            if not foundDowned then
                if (hrp.Position - securityPart.Position).Magnitude > 10 then
                    hrp.CFrame = securityPart.CFrame + Vector3.new(0, 3, 0)
                end
            end
        end)
    else
        if moneyFarmConn then moneyFarmConn:Disconnect(); moneyFarmConn = nil end
    end
end

tabAuto:Toggle({
    Title = "Auto Money Farm",
    Value = false,
    Callback = toggleMoneyFarm
})

-- ===== FPS TAB =====
tabFPS:Button({
    Title = "Low Graphics Mode",
    Callback = function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 10000000000
        Lighting.Brightness = 1
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 1
        end
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.Material = Enum.Material.Plastic
                obj.Reflectance = 0
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                obj:Destroy()
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
                obj:Destroy()
            elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
                obj:Destroy()
            end
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character then
                for _, child in ipairs(plr.Character:GetDescendants()) do
                    if child:IsA("Accessory") or child:IsA("Clothing") then
                        child:Destroy()
                    end
                end
            end
        end
    end
})

tabFPS:Button({
    Title = "Optimize Parts",
    Callback = function()
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
                obj.Enabled = false
            end
        end
    end
})

tabFPS:Button({
    Title = "Optimize Graphics V2",
    Callback = function()
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                pcall(function()
                    obj.Material = Enum.Material.SmoothPlastic
                    obj.Reflectance = 0
                    obj.CastShadow = false
                end)
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
                pcall(function() obj.Enabled = false end)
            elseif obj:IsA("Decal") then
                pcall(function() obj.Transparency = 1 end)
            elseif obj:IsA("MeshPart") then
                pcall(function() obj.RenderFidelity = Enum.RenderFidelity.Performance end)
            end
        end
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 100000
        Lighting.Brightness = 2
        Lighting.Outlines = false
        Lighting.Technology = Enum.Technology.Voxel
        workspace.DescendantAdded:Connect(function(child)
            if child:IsA("ParticleEmitter") or child:IsA("Trail") then
                task.wait(0.1)
                pcall(function() child.Enabled = false end)
            end
        end)
        WindUI.Notify({ Title = "Optimized", Content = "V2 optimization applied", Duration = 3 })
    end
})

-- ===== ESP TAB =====
local espObjects = {}
local espThreads = {}

local function createEsp(part, espType, color)
    if espObjects[part] then return espObjects[part] end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = espType .. "ESP"
    billboard.Adornee = part
    billboard.Size = UDim2.new(0, 180, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3.5, 0)
    billboard.AlwaysOnTop = true
    billboard.LightInfluence = 0
    billboard.MaxDistance = 500
    billboard.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local label = Instance.new("TextLabel")
    label.Name = "Label"
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextStrokeTransparency = 0.25
    label.TextSize = 14
    label.Font = Enum.Font.GothamSemibold
    label.Text = ""
    label.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    label.Parent = billboard

    espObjects[part] = { billboard = billboard, label = label, type = espType }
    return espObjects[part]
end

local function removeEsp(part)
    if espObjects[part] then
        espObjects[part].billboard:Destroy()
        espObjects[part] = nil
    end
end

local function clearEsp()
    for _, data in pairs(espObjects) do
        if data and data.billboard then data.billboard:Destroy() end
    end
    espObjects = {}
    for _, thread in pairs(espThreads) do
        if thread then coroutine.close(thread) end
    end
    espThreads = {}
end

-- Player ESP
tabEsp:Toggle({
    Title = "Player ESP",
    Value = false,
    Callback = function(state)
        Features.EspPlayer = state
        if espThreads.player then coroutine.close(espThreads.player); espThreads.player = nil end
        for part, data in pairs(espObjects) do
            if data.type == "Player" then removeEsp(part) end
        end
        if not state then return end
        espThreads.player = coroutine.create(function()
            while Features.EspPlayer do
                local gamePlayers = workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Players")
                if gamePlayers then
                    for _, plr in ipairs(gamePlayers:GetChildren()) do
                        if plr:IsA("Model") and plr.Name ~= LocalPlayer.Name and plr:GetAttribute("Team") ~= "Nextbot" then
                            local hrp = plr:FindFirstChild("HumanoidRootPart")
                            if hrp then
                                local esp = espObjects[hrp]
                                if not esp then
                                    esp = createEsp(hrp, "Player", Color3.fromRGB(255, 215, 0)) -- Gold
                                end
                                if esp and esp.billboard and esp.billboard.Parent then
                                    local dist = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and (hrp.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude) or 0
                                    esp.label.Text = string.format("%s\n%.0f studs", plr.Name, dist)
                                else
                                    espObjects[hrp] = nil
                                end
                            end
                        end
                    end
                end
                task.wait(0.3)
            end
        end)
        coroutine.resume(espThreads.player)
    end
})

-- Ticket ESP
tabEsp:Toggle({
    Title = "Ticket ESP",
    Value = false,
    Callback = function(state)
        Features.EspTicket = state
        if espThreads.ticket then coroutine.close(espThreads.ticket); espThreads.ticket = nil end
        for part, data in pairs(espObjects) do
            if data.type == "Ticket" then removeEsp(part) end
        end
        if not state then return end
        espThreads.ticket = coroutine.create(function()
            while Features.EspTicket do
                local effects = workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Effects")
                if effects then
                    for _, child in ipairs(effects:GetChildren()) do
                        if child:IsA("Model") then
                            local basePart = child:FindFirstChildWhichIsA("BasePart")
                            if basePart then
                                local esp = espObjects[basePart]
                                if not esp then
                                    esp = createEsp(basePart, "Ticket", Color3.fromRGB(255, 215, 0)) -- Gold
                                end
                                if esp and esp.billboard and esp.billboard.Parent then
                                    local dist = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and (basePart.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude) or 0
                                    esp.label.Text = string.format("%s\n%.0f studs", child.Name, dist)
                                else
                                    espObjects[basePart] = nil
                                end
                            end
                        end
                    end
                end
                task.wait(0.3)
            end
        end)
        coroutine.resume(espThreads.ticket)
    end
})

-- Nextbot ESP
tabEsp:Toggle({
    Title = "Nextbot ESP",
    Value = false,
    Callback = function(state)
        Features.EspNextbot = state
        if espThreads.nextbot then coroutine.close(espThreads.nextbot); espThreads.nextbot = nil end
        for part, data in pairs(espObjects) do
            if data.type == "Nextbot" then removeEsp(part) end
        end
        if not state then return end
        espThreads.nextbot = coroutine.create(function()
            while Features.EspNextbot do
                local gamePlayers = workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Players")
                if gamePlayers then
                    for _, plr in ipairs(gamePlayers:GetChildren()) do
                        if plr:IsA("Model") and plr:GetAttribute("Team") == "Nextbot" then
                            local root = plr:FindFirstChild("Root") or plr:FindFirstChild("Head") or plr:FindFirstChild("HumanoidRootPart") or plr:FindFirstChildWhichIsA("BasePart")
                            if root then
                                local esp = espObjects[root]
                                if not esp then
                                    esp = createEsp(root, "Nextbot", Color3.fromRGB(255, 215, 0)) -- Gold
                                end
                                if esp and esp.billboard and esp.billboard.Parent then
                                    local dist = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and (root.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude) or 0
                                    esp.label.Text = string.format("%s\n%.0f studs", plr.Name, dist)
                                    if dist <= 60 then
                                        esp.label.TextColor3 = Color3.fromRGB(255, 215, 0)
                                    end
                                else
                                    espObjects[root] = nil
                                end
                            end
                        end
                    end
                end
                task.wait(0.3)
            end
        end)
        coroutine.resume(espThreads.nextbot)
    end
})

-- Tracer (simplified)
local tracerLines = {}
local tracerThread = nil
tabEsp:Toggle({
    Title = "Tracer Downed",
    Value = false,
    Callback = function(state)
        Features.TracerDowned = state
        if tracerThread then coroutine.close(tracerThread); tracerThread = nil end
        for _, line in pairs(tracerLines) do
            pcall(function() line:Remove() end)
        end
        tracerLines = {}
        if not state then return end
        tracerThread = coroutine.create(function()
            while Features.TracerDowned do
                for _, line in pairs(tracerLines) do
                    pcall(function() line:Remove() end)
                end
                tracerLines = {}
                local gamePlayers = workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Players")
                if gamePlayers then
                    for _, plr in ipairs(gamePlayers:GetChildren()) do
                        if plr:IsA("Model") and plr.Name ~= LocalPlayer.Name and plr:GetAttribute("Team") ~= "Nextbot" and plr:GetAttribute("Downed") == true then
                            local hrp = plr:FindFirstChild("HumanoidRootPart")
                            if hrp and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                                local line = Instance.new("Part")
                                line.Name = "Tracer"
                                line.Anchored = true
                                line.CanCollide = false
                                line.Material = Enum.Material.Neon
                                line.Color = Color3.fromRGB(255, 215, 0) -- Gold
                                line.Size = Vector3.new(0.1, 0.1, (hrp.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude)
                                line.CFrame = CFrame.lookAt(LocalPlayer.Character.HumanoidRootPart.Position, hrp.Position) * CFrame.new(0, 0, -line.Size.Z/2)
                                line.Parent = workspace
                                table.insert(tracerLines, line)
                            end
                        end
                    end
                end
                task.wait(0.1)
            end
        end)
        coroutine.resume(tracerThread)
    end
})

-- ===== VISUAL TAB =====
-- Camera Stretch
tabVisual:Input({
    Title = "Stretch Vertical",
    Placeholder = "0.8",
    Value = "0.8",
    Callback = function(val)
        local num = tonumber(val)
        if num then Features.CameraStretchVertical = num end
    end
})
tabVisual:Input({
    Title = "Stretch Horizontal",
    Placeholder = "0.8",
    Value = "0.8",
    Callback = function(val)
        local num = tonumber(val)
        if num then Features.CameraStretchHorizontal = num end
    end
})
tabVisual:Toggle({
    Title = "Camera Stretch",
    Value = false,
    Callback = function(state)
        Features.CameraStretchEnabled = state
        if state then
            if not getgenv().ScreenStretchConn then
                getgenv().ScreenStretchConn = RunService.RenderStepped:Connect(function()
                    if Camera and Features.CameraStretchEnabled then
                        Camera.CFrame = Camera.CFrame * CFrame.new(0,0,0, 1,0,0, 0,Features.CameraStretchVertical,0, 0,0,1)
                    end
                end)
            end
        else
            if getgenv().ScreenStretchConn then
                getgenv().ScreenStretchConn:Disconnect()
                getgenv().ScreenStretchConn = nil
            end
        end
    end
})
tabVisual:Divider()

-- Brightness
tabVisual:Toggle({
    Title = "Full Bright",
    Value = false,
    Callback = function(state)
        if state then
            Lighting.Ambient = Color3.new(1,1,1)
            Lighting.OutdoorAmbient = Color3.new(1,1,1)
            Lighting.Brightness = 3
            Lighting.ExposureCompensation = 1
            Lighting.GlobalShadows = false
            for _, child in ipairs(Lighting:GetChildren()) do
                if child:IsA("ColorCorrectionEffect") or child:IsA("DepthOfFieldEffect") or child:IsA("BloomEffect") or child:IsA("SunRaysEffect") or child:IsA("Atmosphere") or child:IsA("Sky") then
                    child:Destroy()
                end
            end
        else
            -- Reset to default (approximate)
            Lighting.Ambient = Color3.new(0,0,0)
            Lighting.OutdoorAmbient = Color3.new(0.5,0.5,0.5)
            Lighting.Brightness = 1
            Lighting.ExposureCompensation = 0
            Lighting.GlobalShadows = true
        end
    end
})

-- ===== SETTINGS TAB =====
tabSettings:Button({
    Title = "Unload Script",
    Callback = function()
        Window:Destroy()
        clearEsp()
        if autoCarryConn then autoCarryConn:Disconnect() end
        if instantReviveConn then instantReviveConn:Disconnect() end
        if antiAFKConn then antiAFKConn:Disconnect() end
        if ticketFarmConn then ticketFarmConn:Disconnect() end
        if moneyFarmConn then moneyFarmConn:Disconnect() end
        if slideHeartbeat then slideHeartbeat:Disconnect() end
        if slideCharConn then slideCharConn:Disconnect() end
        if trimpConn then trimpConn:Disconnect() end
        if bhopConn then bhopConn:Disconnect() end
        if frontJumpVelocity then frontJumpVelocity:Destroy() end
        if activeBV then activeBV:Destroy() end
        if getgenv().ScreenStretchConn then getgenv().ScreenStretchConn:Disconnect() end
        for _, gui in pairs(featureToggles) do
            if gui and gui.Gui then gui.Gui:Destroy() end
        end
        print("Basta Hub unloaded.")
    end
})

print("Basta Hub loaded successfully!")
print("Discord: https://discord.gg/yzSdzPyJc")