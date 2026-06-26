--[[
    ULTIMATE MULTI-FUNCTIONAL HUB v3.4 (HITBOX HEAD + CAMERA AIM)
    Разработано с защитой от ошибок инжектора и универсальным обходом.
    Клавиша открытия/скрытия: RIGHT SHIFT или DELETE
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- Сохраняем оригинальные настройки игры
local OrigAmbient = Lighting.Ambient
local OrigOutdoorAmbient = Lighting.OutdoorAmbient
local OrigGravity = workspace.Gravity
local OrigFogEnd = Lighting.FogEnd

-- Таблица для сохранения оригинальных размеров головы
local OriginalSizes = {}

-- Хранилище настроек и состояний
local State = {
    CurrentTab = "Movement",
    Speed = 16,
    FlySpeed = 100, 
    JumpPower = 50,
    Fly = false,
    NoClip = false,
    InfiniteJump = false,
    Bhop = false, 
    ClickTP = false, 
    
    Aimbot = false,      -- Классический Аимбот (Наведение камеры)
    SilentAim = false,  
    TeamCheck = false, 
    AimbotFOV = 150,  
    ShowFOV = false, 
    HitboxSize = 5,    -- Размер увеличенной головы
    
    ESP = false,
    Fullbright = false,
    NoFog = false, 
    AutoClicker = false
}

local KeysHeld = {W = false, S = false, A = false, D = false, Space = false, LeftShift = false}

-- [БЕЗОПАСНЫЙ FOV КРУГ]
local FOVCircle = nil
pcall(function()
    if Drawing and Drawing.new then
        FOVCircle = Drawing.new("Circle")
        FOVCircle.Color = Color3.fromRGB(255, 40, 40)
        FOVCircle.Thickness = 1
        FOVCircle.NumSides = 64
        FOVCircle.Radius = State.AimbotFOV
        FOVCircle.Filled = false
        FOVCircle.Visible = false
    end
end)

-- Функция создания визуального трассера
local function CreateBulletTracer(targetPosition)
    pcall(function()
        local char = LocalPlayer.Character
        local startPos = char and (char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position or char:GetPivot().Position)
        
        local tracer = Instance.new("Part")
        tracer.Name = "BulletTracer"
        tracer.Anchored = true
        tracer.CanCollide = false
        tracer.Material = Enum.Material.Neon
        tracer.Color = Color3.fromRGB(255, 0, 0)
        
        local distance = (targetPosition - startPos).Magnitude
        tracer.Size = Vector3.new(0.1, 0.1, distance)
        tracer.CFrame = CFrame.lookAt(startPos, targetPosition) * CFrame.new(0, 0, -distance / 2)
        tracer.Parent = workspace
        
        task.spawn(function()
            for i = 1, 10 do
                task.wait(0.02)
                tracer.Transparency = i / 10
            end
            tracer:Destroy()
        end)
    end)
end

-- Функция поиска ближайшего врага
local function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge
    
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 and plr.Character:FindFirstChild("Head") then
            if State.TeamCheck and plr.Team == LocalPlayer.Team then continue end
            
            local pos, onScreen = Camera:WorldToViewportPoint(plr.Character.Head.Position)
            if onScreen then
                local mousePos = UIS:GetMouseLocation()
                local distance = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                
                if distance < shortestDistance and distance <= State.AimbotFOV then
                    closestPlayer = plr
                    shortestDistance = distance
                end
            end
        end
    end
    return closestPlayer
end

-- [СИЛЕНТ АИМ]
local SilentAimSupported = false
local HookSuccess, HookError = pcall(function()
    local MT = getrawmetatable(game)
    local OldIndex = MT.__index
    setreadonly(MT, false)

    MT.__index = newcclosure(function(self, idx)
        if State.SilentAim and not checkcaller() then
            if self == Mouse and (idx == "Hit" or idx == "Target") then
                local target = GetClosestPlayer()
                if target and target.Character and target.Character:FindFirstChild("Head") then
                    if idx == "Hit" and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                        CreateBulletTracer(target.Character.Head.Position)
                    end
                    if idx == "Hit" then
                        return target.Character.Head.CFrame
                    elseif idx == "Target" then
                        return target.Character.Head
                    end
                end
            end
        end
        return OldIndex(self, idx)
    end)
    setreadonly(MT, true)
    SilentAimSupported = true
end)

-- [СОЗДАНИЕ ИНТЕРФЕЙСА]
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UltimateAdminHub_v34"
ScreenGui.ResetOnSpawn = false

local UIParent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.Parent = UIParent

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 450, 0, 340)
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -170)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true

local UICorner = Instance.new("UICorner", MainFrame)
UICorner.CornerRadius = UDim.new(0, 8)

local TopBar = Instance.new("Frame", MainFrame)
TopBar.Size = UDim2.new(1, 0, 0, 35)
TopBar.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
TopBar.BorderSizePixel = 0

local TopCorner = Instance.new("UICorner", TopBar)
TopCorner.CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel", TopBar)
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.Text = "ULTIMATE HUB v3.4 (RShift / Delete)"
Title.TextColor3 = Color3.fromRGB(240, 240, 240)
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.BackgroundTransparency = 1

local CloseBtn = Instance.new("TextButton", TopBar)
CloseBtn.Size = UDim2.new(0, 35, 1, 0)
CloseBtn.Position = UDim2.new(1, -35, 0, 0)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.TextSize = 16
CloseBtn.BorderSizePixel = 0

local CloseCorner = Instance.new("UICorner", CloseBtn)
CloseCorner.CornerRadius = UDim.new(0, 8)

CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
end)

-- Драг интерфейса
local dragging, dragInput, dragStart, startPos
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)
UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local Sidebar = Instance.new("Frame", MainFrame)
Sidebar.Size = UDim2.new(0, 120, 1, -35)
Sidebar.Position = UDim2.new(0, 0, 0, 35)
Sidebar.BackgroundColor3 = Color3.fromRGB(32, 32, 32)
Sidebar.BorderSizePixel = 0

local SidebarCorner = Instance.new("UICorner", Sidebar)
SidebarCorner.CornerRadius = UDim.new(0, 8)

local SidebarList = Instance.new("UIListLayout", Sidebar)
SidebarList.Padding = UDim.new(0, 2)

local ContentFrame = Instance.new("Frame", MainFrame)
ContentFrame.Size = UDim2.new(1, -125, 1, -45)
ContentFrame.Position = UDim2.new(0, 125, 0, 40)
ContentFrame.BackgroundTransparency = 1

local Tabs = {}
local function CreateTabContainer(name)
    local c = Instance.new("ScrollingFrame", ContentFrame)
    c.Size = UDim2.new(1, 0, 1, 0)
    c.BackgroundTransparency = 1
    c.Visible = false
    c.CanvasSize = UDim2.new(0, 0, 0, 0)
    c.AutomaticCanvasSize = Enum.AutomaticSize.Y
    c.ScrollBarThickness = 4
    local list = Instance.new("UIListLayout", c)
    list.Padding = UDim.new(0, 6)
    Tabs[name] = c
    return c
end

local TabContainers = {
    Movement = CreateTabContainer("Movement"),
    Combat = CreateTabContainer("Combat"),
    Visuals = CreateTabContainer("Visuals"),
    World = CreateTabContainer("World")
}
Tabs[State.CurrentTab].Visible = true

local function AddTabBtn(name)
    local b = Instance.new("TextButton", Sidebar)
    b.Size = UDim2.new(1, 0, 0, 35)
    b.Text = name
    b.TextColor3 = Color3.fromRGB(180, 180, 180)
    b.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.SourceSans
    b.TextSize = 14

    b.MouseButton1Click:Connect(function()
        Tabs[State.CurrentTab].Visible = false
        State.CurrentTab = name
        Tabs[State.CurrentTab].Visible = true
    end)
end

AddTabBtn("Movement")
AddTabBtn("Combat")
AddTabBtn("Visuals")
AddTabBtn("World")

local function CreateToggle(parent, text, default, callback)
    local enabled = default
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(1, -10, 0, 35)
    btn.BackgroundColor3 = enabled and Color3.fromRGB(46, 117, 89) or Color3.fromRGB(50, 50, 50)
    btn.Text = text .. (enabled and ": ON" or ": OFF")
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 14
    
    local c = Instance.new("UICorner", btn)
    c.CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        enabled = not enabled
        btn.BackgroundColor3 = enabled and Color3.fromRGB(46, 117, 89) or Color3.fromRGB(50, 50, 50)
        btn.Text = text .. (enabled and ": ON" or ": OFF")
        callback(enabled)
    end)
end

local function CreateSlider(parent, text, min, max, default, callback)
    local container = Instance.new("Frame", parent)
    container.Size = UDim2.new(1, -10, 0, 45)
    container.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    
    local c = Instance.new("UICorner", container)
    c.CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel", container)
    lbl.Size = UDim2.new(1, 0, 0, 20)
    lbl.Text = text .. ": " .. default
    lbl.TextColor3 = Color3.new(1, 1, 1)
    lbl.BackgroundTransparency = 1
    lbl.TextSize = 12

    local trigger = Instance.new("TextButton", container)
    trigger.Size = UDim2.new(1, -20, 0, 15)
    trigger.Position = UDim2.new(0, 10, 0, 22)
    trigger.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    trigger.Text = ""

    local fill = Instance.new("Frame", trigger)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 160, 255)
    fill.BorderSizePixel = 0

    local function update(input)
        local rel = math.clamp((input.X - trigger.AbsolutePosition.X) / trigger.AbsoluteSize.X, 0, 1)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        local val = math.floor(min + (rel * (max - min)))
        lbl.Text = text .. ": " .. val
        callback(val)
    end

    trigger.MouseButton1Down:Connect(function()
        local moveLoop; moveLoop = RunService.RenderStepped:Connect(function()
            update(UIS:GetMouseLocation())
            if not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then moveLoop:Disconnect() end
        end)
    end)
end

-- Наполнение вкладок
CreateSlider(TabContainers.Movement, "WalkSpeed", 16, 250, 16, function(v) State.Speed = v end)
CreateSlider(TabContainers.Movement, "Fly Speed", 16, 500, 100, function(v) State.FlySpeed = v end) 
CreateSlider(TabContainers.Movement, "JumpPower", 50, 350, 50, function(v) State.JumpPower = v end)
CreateToggle(TabContainers.Movement, "Flight Mode", false, function(v) State.Fly = v end)
CreateToggle(TabContainers.Movement, "Noclip System", false, function(v) State.NoClip = v end)
CreateToggle(TabContainers.Movement, "Infinite Jump", false, function(v) State.InfiniteJump = v end)
CreateToggle(TabContainers.Movement, "Bhop (Auto-Jump)", false, function(v) State.Bhop = v end) 
CreateToggle(TabContainers.Movement, "Click TP (Ctrl+LKM)", false, function(v) State.ClickTP = v end) 

-- [ВКЛАДКА COMBAT С ОБНОВЛЕННЫМ АИМОМ]
CreateToggle(TabContainers.Combat, "Camera Aimbot (Наведение)", false, function(v) State.Aimbot = v end)
local AimText = SilentAimSupported and "Silent Aim" or "Silent Aim (Не подерж.)"
CreateToggle(TabContainers.Combat, AimText, false, function(v) State.SilentAim = v end) 
CreateToggle(TabContainers.Combat, "Anti Check Team", false, function(v) State.TeamCheck = v end) 
CreateToggle(TabContainers.Combat, "Show FOV Circle", false, function(v) State.ShowFOV = v end) 
CreateSlider(TabContainers.Combat, "Aimbot FOV Radius", 10, 500, 150, function(v) 
    State.AimbotFOV = v 
    if FOVCircle then FOVCircle.Radius = v end
end) 
CreateToggle(TabContainers.Combat, "Auto Clicker", false, function(v) State.AutoClicker = v end)
CreateSlider(TabContainers.Combat, "Head Hitbox Size", 2, 20, 5, function(v) State.HitboxSize = v end)
CreateToggle(TabContainers.Combat, "Expand HEAD (Все кроме меня)", false, function(v) _G.HitboxActive = v end)

CreateToggle(TabContainers.Visuals, "Player ESP (Chams)", false, function(v) State.ESP = v end)
CreateToggle(TabContainers.Visuals, "Fullbright", false, function(v) State.Fullbright = v end)
CreateSlider(TabContainers.Visuals, "Field Of View", 70, 120, 70, function(v) Camera.FieldOfView = v end)

CreateToggle(TabContainers.World, "No Fog (Clear Sky)", false, function(v) State.NoFog = v end) 
CreateSlider(TabContainers.World, "World Gravity", 0, 196, 196, function(v) workspace.Gravity = v end)
CreateSlider(TabContainers.World, "Time Control", 0, 24, 12, function(v) Lighting.ClockTime = v end)

-- Обработка клавиш
UIS.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.W then KeysHeld.W = true end
    if input.KeyCode == Enum.KeyCode.S then KeysHeld.S = true end
    if input.KeyCode == Enum.KeyCode.A then KeysHeld.A = true end
    if input.KeyCode == Enum.KeyCode.D then KeysHeld.D = true end
    if input.KeyCode == Enum.KeyCode.Space then KeysHeld.Space = true end
    if input.KeyCode == Enum.KeyCode.LeftShift then KeysHeld.LeftShift = true end
    
    if State.ClickTP and input.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
        pcall(function()
            local character = LocalPlayer.Character
            if character and character:FindFirstChild("HumanoidRootPart") then
                character.HumanoidRootPart.CFrame = CFrame.new(Mouse.Hit.Position + Vector3.new(0, 3, 0))
            end
        end)
    end

    if input.KeyCode == Enum.KeyCode.RightShift or input.KeyCode == Enum.KeyCode.Delete then
        ScreenGui.Enabled = not ScreenGui.Enabled
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then KeysHeld.W = false end
    if input.KeyCode == Enum.KeyCode.S then KeysHeld.S = false end
    if input.KeyCode == Enum.KeyCode.A then KeysHeld.A = false end
    if input.KeyCode == Enum.KeyCode.D then KeysHeld.D = false end
    if input.KeyCode == Enum.KeyCode.Space then KeysHeld.Space = false end
    if input.KeyCode == Enum.KeyCode.LeftShift then KeysHeld.LeftShift = false end
end)

-- Главный цикл физики и Хитбоксов
RunService.Stepped:Connect(function()
    pcall(function()
        local character = LocalPlayer.Character
        if not character then return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = character:FindFirstChild("HumanoidRootPart")
        
        if humanoid and not State.Fly then
            humanoid.WalkSpeed = State.Speed
            humanoid.UseJumpPower = true
            humanoid.JumpPower = State.JumpPower
        end
        
        if State.Bhop and UIS:IsKeyDown(Enum.KeyCode.Space) and humanoid and root then
            if root.Velocity.Y == 0 then
                humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
        
        if State.NoClip then
            for _, part in pairs(character:GetChildren()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end

        if State.Fly and root and humanoid then
            humanoid.PlatformStand = true
            local moveDirection = Vector3.new(0, 0, 0)
            
            if KeysHeld.W then moveDirection = moveDirection + Camera.CFrame.LookVector end
            if KeysHeld.S then moveDirection = moveDirection - Camera.CFrame.LookVector end
            if KeysHeld.A then moveDirection = moveDirection - Camera.CFrame.RightVector end
            if KeysHeld.D then moveDirection = moveDirection + Camera.CFrame.RightVector end
            if KeysHeld.Space then moveDirection = moveDirection + Vector3.new(0, 1, 0) end
            if KeysHeld.LeftShift then moveDirection = moveDirection - Vector3.new(0, 1, 0) end
            
            if moveDirection.Magnitude > 0 then
                root.Velocity = moveDirection.Unit * State.FlySpeed 
            else
                root.Velocity = Vector3.new(0, 0.1, 0)
            end
        elseif humanoid and humanoid.PlatformStand and not State.Fly then
            humanoid.PlatformStand = false
        end
        
        -- [ОБНОВЛЕННОЕ УПРАВЛЕНИЕ ХИТБОКСАМИ ГОЛОВЫ]
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Head") then
                local targetHead = plr.Character.Head
                if _G.HitboxActive then
                    -- Сохраняем оригинальный размер перед изменением
                    if not OriginalSizes[plr.Name] then
                        OriginalSizes[plr.Name] = targetHead.Size
                    end
                    targetHead.Size = Vector3.new(State.HitboxSize, State.HitboxSize, State.HitboxSize)
                    targetHead.Transparency = 0.6
                    targetHead.Color = Color3.fromRGB(255, 0, 0)
                    targetHead.CanCollide = false
                else
                    -- Возвращаем исходный размер, если функция выключена
                    if OriginalSizes[plr.Name] then
                        targetHead.Size = OriginalSizes[plr.Name]
                        targetHead.Transparency = 0
                        OriginalSizes[plr.Name] = nil
                    end
                end
            end
        end
    end)
end)

UIS.JumpRequest:Connect(function()
    if State.InfiniteJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
        LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Рендер-цикл
RunService.RenderStepped:Connect(function()
    -- [РАБОТА КЛАССИЧЕСКОГО АИМБОТА]
    if State.Aimbot then
        local target = GetClosestPlayer()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            -- Мгновенно направляем взгляд камеры на голову цели
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, target.Character.Head.Position)
        end
    end

    if FOVCircle then
        if State.ShowFOV and (State.SilentAim or State.Aimbot) and ScreenGui.Enabled then
            FOVCircle.Visible = true
            FOVCircle.Position = UIS:GetMouseLocation()
        else
            FOVCircle.Visible = false
        end
    end

    if State.Fullbright then
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    else
        Lighting.Ambient = OrigAmbient
        Lighting.OutdoorAmbient = OrigOutdoorAmbient
    end

    if State.NoFog then
        Lighting.FogEnd = 999999
    else
        Lighting.FogEnd = OrigFogEnd
    end

    if State.ESP then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local hl = plr.Character:FindFirstChild("ESPHighlight")
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "ESPHighlight"
                    hl.Parent = plr.Character
                    hl.FillColor = Color3.fromRGB(255, 40, 40)
                    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                    hl.FillTransparency = 0.5
                end
            end
        end
    else
        for _, plr in pairs(Players:GetPlayers()) do
            if plr.Character and plr.Character:FindFirstChild("ESPHighlight") then
                plr.Character.ESPHighlight:Destroy()
            end
        end
    end
    
    if State.AutoClicker and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        pcall(function()
            local virtualUser = game:GetService("VirtualUser")
            virtualUser:CaptureController()
            virtualUser:ClickButton1(Vector2.new(0,0))
        end)
    end
end)

print("Ultimate Modular Hub v3.4 successfully loaded!")