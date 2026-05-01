-- // ============================================
-- // CHURKA HUB V1.0 - Universal Script
-- // GitHub: github.com/ТВОЙ_НИК/ТВОЙ_РЕПО
-- // ============================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

-- ============================================
-- ЧАСТЬ 1: КЛИЕНТСКИЙ КОД
-- ============================================
if RunService:IsClient() then
    local player = Players.LocalPlayer
    local mouse = player:GetMouse()
    local camera = workspace.CurrentCamera
    local UserInputService = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")
    local HttpService = game:GetService("HttpService")
    local TeleportService = game:GetService("TeleportService")
    local VirtualUser = game:GetService("VirtualUser")

    -- Защита от повторного запуска
    if game.CoreGui:FindFirstChild("ChurkaHub") then
        game.CoreGui:FindFirstChild("ChurkaHub"):Destroy()
    end

    -- Ждём персонажа
    if not player.Character then
        player.CharacterAdded:Wait()
    end

    -- // ==================== UI LIBRARY ====================
    local UI = {}
    local UIConfig = {
        Accent = Color3.fromRGB(255, 100, 0),
        Background = Color3.fromRGB(25, 25, 25),
        TabColor = Color3.fromRGB(35, 35, 35),
        TextColor = Color3.fromRGB(255, 255, 255),
        TitleBarColor = Color3.fromRGB(255, 70, 0)
    }

    function UI:CreateWindow(title)
        local ScreenGui = Instance.new("ScreenGui")
        ScreenGui.Name = "ChurkaHub"
        ScreenGui.Parent = game.CoreGui
        ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        
        local MainFrame = Instance.new("Frame")
        MainFrame.Name = "Main"
        MainFrame.Parent = ScreenGui
        MainFrame.BackgroundColor3 = UIConfig.Background
        MainFrame.BorderSizePixel = 0
        MainFrame.Position = UDim2.new(0.5, -280, 0.5, -200)
        MainFrame.Size = UDim2.new(0, 560, 0, 400)
        MainFrame.Active = true
        MainFrame.Draggable = true
        
        local UICorner = Instance.new("UICorner")
        UICorner.CornerRadius = UDim.new(0, 10)
        UICorner.Parent = MainFrame
        
        -- Градиентная рамка
        local UIStroke = Instance.new("UIStroke")
        UIStroke.Color = UIConfig.Accent
        UIStroke.Thickness = 2
        UIStroke.Parent = MainFrame
        
        local TitleBar = Instance.new("Frame")
        TitleBar.Parent = MainFrame
        TitleBar.BackgroundColor3 = UIConfig.TitleBarColor
        TitleBar.BorderSizePixel = 0
        TitleBar.Size = UDim2.new(1, 0, 0, 35)
        
        local TitleCorner = Instance.new("UICorner")
        TitleCorner.CornerRadius = UDim.new(0, 10)
        TitleCorner.Parent = TitleBar
        
        local TitleText = Instance.new("TextLabel")
        TitleText.Parent = TitleBar
        TitleText.BackgroundTransparency = 1
        TitleText.Size = UDim2.new(1, -100, 1, 0)
        TitleText.Position = UDim2.new(0, 15, 0, 0)
        TitleText.Font = Enum.Font.SourceSansBold
        TitleText.Text = title
        TitleText.TextColor3 = Color3.new(1, 1, 1)
        TitleText.TextSize = 18
        TitleText.TextXAlignment = Enum.TextXAlignment.Left
        
        -- Версия
        local VersionText = Instance.new("TextLabel")
        VersionText.Parent = TitleBar
        VersionText.BackgroundTransparency = 1
        VersionText.Position = UDim2.new(0.45, 0, 0, 0)
        VersionText.Size = UDim2.new(0.3, 0, 1, 0)
        VersionText.Font = Enum.Font.SourceSansBold
        VersionText.Text = "V1.0"
        VersionText.TextColor3 = Color3.fromRGB(255, 200, 150)
        VersionText.TextSize = 12
        
        local CloseButton = Instance.new("TextButton")
        CloseButton.Parent = TitleBar
        CloseButton.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
        CloseButton.BorderSizePixel = 0
        CloseButton.Position = UDim2.new(0.93, 0, 0, 7)
        CloseButton.Size = UDim2.new(0, 22, 0, 22)
        CloseButton.Font = Enum.Font.SourceSansBold
        CloseButton.Text = "X"
        CloseButton.TextColor3 = Color3.new(1, 1, 1)
        CloseButton.TextSize = 14
        CloseButton.AutoButtonColor = false
        
        local CloseCorner = Instance.new("UICorner")
        CloseCorner.CornerRadius = UDim.new(0, 11)
        CloseCorner.Parent = CloseButton
        
        local TabContainer = Instance.new("Frame")
        TabContainer.Name = "Tabs"
        TabContainer.Parent = MainFrame
        TabContainer.BackgroundColor3 = UIConfig.TabColor
        TabContainer.BorderSizePixel = 0
        TabContainer.Position = UDim2.new(0, 0, 0, 35)
        TabContainer.Size = UDim2.new(0, 130, 1, -35)
        
        local TabStroke = Instance.new("UIStroke")
        TabStroke.Color = Color3.fromRGB(60, 60, 60)
        TabStroke.Thickness = 1
        TabStroke.Parent = TabContainer
        
        local ContentContainer = Instance.new("Frame")
        ContentContainer.Name = "Content"
        ContentContainer.Parent = MainFrame
        ContentContainer.BackgroundColor3 = UIConfig.Background
        ContentContainer.BorderSizePixel = 0
        ContentContainer.Position = UDim2.new(0, 135, 0, 40)
        ContentContainer.Size = UDim2.new(1, -140, 1, -45)
        
        local window = {
            Gui = ScreenGui,
            Main = MainFrame,
            Tabs = {},
            CurrentTab = nil
        }
        
        function window:CreateTab(name, icon)
            local tabButton = Instance.new("TextButton")
            tabButton.Parent = TabContainer
            tabButton.BackgroundColor3 = UIConfig.TabColor
            tabButton.BorderSizePixel = 0
            tabButton.Position = UDim2.new(0, 0, 0, #self.Tabs * 38)
            tabButton.Size = UDim2.new(1, 0, 0, 38)
            tabButton.Font = Enum.Font.SourceSansBold
            tabButton.Text = (icon or "") .. "  " .. name
            tabButton.TextColor3 = UIConfig.TextColor
            tabButton.TextSize = 14
            tabButton.TextXAlignment = Enum.TextXAlignment.Left
            tabButton.AutoButtonColor = false
            
            local tabContent = Instance.new("ScrollingFrame")
            tabContent.Parent = ContentContainer
            tabContent.BackgroundTransparency = 1
            tabContent.Size = UDim2.new(1, 0, 1, 0)
            tabContent.CanvasSize = UDim2.new(0, 0, 0, 0)
            tabContent.ScrollBarThickness = 4
            tabContent.Visible = false
            tabContent.ScrollBarImageColor3 = UIConfig.Accent
            
            local UIListLayout = Instance.new("UIListLayout")
            UIListLayout.Parent = tabContent
            UIListLayout.Padding = UDim.new(0, 8)
            UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
            
            local UIPadding = Instance.new("UIPadding")
            UIPadding.Parent = tabContent
            UIPadding.PaddingTop = UDim.new(0, 10)
            UIPadding.PaddingLeft = UDim.new(0, 10)
            UIPadding.PaddingRight = UDim.new(0, 10)
            
            local tab = {
                Button = tabButton,
                Content = tabContent,
                Elements = {}
            }
            
            tabButton.MouseButton1Click:Connect(function()
                for _, t in pairs(self.Tabs) do
                    t.Content.Visible = false
                    t.Button.BackgroundColor3 = UIConfig.TabColor
                end
                tabContent.Visible = true
                tabButton.BackgroundColor3 = UIConfig.Accent
                self.CurrentTab = tab
            end)
            
            table.insert(self.Tabs, tab)
            
            if #self.Tabs == 1 then
                tabContent.Visible = true
                tabButton.BackgroundColor3 = UIConfig.Accent
                self.CurrentTab = tab
            end
            
            function tab:CreateButton(name, callback)
                local btn = Instance.new("TextButton")
                btn.Parent = self.Content
                btn.BackgroundColor3 = UIConfig.Accent
                btn.BorderSizePixel = 0
                btn.Size = UDim2.new(1, -20, 0, 36)
                btn.Font = Enum.Font.SourceSansBold
                btn.Text = name
                btn.TextColor3 = Color3.new(1, 1, 1)
                btn.TextSize = 14
                btn.AutoButtonColor = false
                
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 6)
                corner.Parent = btn
                
                btn.MouseButton1Click:Connect(callback)
                btn.MouseEnter:Connect(function()
                    TweenService:Create(btn, TweenInfo.new(0.2), {
                        BackgroundColor3 = UIConfig.Accent:lerp(Color3.new(1,1,1), 0.2)
                    }):Play()
                end)
                btn.MouseLeave:Connect(function()
                    TweenService:Create(btn, TweenInfo.new(0.2), {
                        BackgroundColor3 = UIConfig.Accent
                    }):Play()
                end)
                
                self.Content.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 20)
                return btn
            end
            
            function tab:CreateToggle(name, default, callback)
                local enabled = default or false
                
                local frame = Instance.new("Frame")
                frame.Parent = self.Content
                frame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
                frame.BorderSizePixel = 0
                frame.Size = UDim2.new(1, -20, 0, 42)
                
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 6)
                corner.Parent = frame
                
                local label = Instance.new("TextLabel")
                label.Parent = frame
                label.BackgroundTransparency = 1
                label.Position = UDim2.new(0, 15, 0, 0)
                label.Size = UDim2.new(0.7, 0, 1, 0)
                label.Font = Enum.Font.SourceSansBold
                label.Text = name
                label.TextColor3 = UIConfig.TextColor
                label.TextSize = 14
                label.TextXAlignment = Enum.TextXAlignment.Left
                
                local toggle = Instance.new("TextButton")
                toggle.Parent = frame
                toggle.BackgroundColor3 = enabled and UIConfig.Accent or Color3.fromRGB(70, 70, 70)
                toggle.BorderSizePixel = 0
                toggle.Position = UDim2.new(0.84, 0, 0, 11)
                toggle.Size = UDim2.new(0, 42, 0, 22)
                toggle.Text = ""
                toggle.AutoButtonColor = false
                
                local toggleCorner = Instance.new("UICorner")
                toggleCorner.CornerRadius = UDim.new(0, 11)
                toggleCorner.Parent = toggle
                
                toggle.MouseButton1Click:Connect(function()
                    enabled = not enabled
                    toggle.BackgroundColor3 = enabled and UIConfig.Accent or Color3.fromRGB(70, 70, 70)
                    callback(enabled)
                end)
                
                self.Content.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 20)
                return toggle
            end
            
            function tab:CreateSlider(name, min, max, default, callback)
                local value = default or min
                
                local frame = Instance.new("Frame")
                frame.Parent = self.Content
                frame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
                frame.BorderSizePixel = 0
                frame.Size = UDim2.new(1, -20, 0, 58)
                
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 6)
                corner.Parent = frame
                
                local label = Instance.new("TextLabel")
                label.Parent = frame
                label.BackgroundTransparency = 1
                label.Position = UDim2.new(0, 15, 0, 5)
                label.Size = UDim2.new(1, -30, 0, 18)
                label.Font = Enum.Font.SourceSansBold
                label.Text = name .. ": " .. value
                label.TextColor3 = UIConfig.TextColor
                label.TextSize = 13
                label.TextXAlignment = Enum.TextXAlignment.Left
                
                local bar = Instance.new("Frame")
                bar.Parent = frame
                bar.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
                bar.BorderSizePixel = 0
                bar.Position = UDim2.new(0, 15, 0, 28)
                bar.Size = UDim2.new(1, -50, 0, 8)
                
                local barCorner = Instance.new("UICorner")
                barCorner.CornerRadius = UDim.new(0, 4)
                barCorner.Parent = bar
                
                local fill = Instance.new("Frame")
                fill.Parent = bar
                fill.BackgroundColor3 = UIConfig.Accent
                fill.BorderSizePixel = 0
                fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
                
                local fillCorner = Instance.new("UICorner")
                fillCorner.CornerRadius = UDim.new(0, 4)
                fillCorner.Parent = fill
                
                local knob = Instance.new("TextButton")
                knob.Parent = bar
                knob.BackgroundColor3 = Color3.new(1, 1, 1)
                knob.BorderSizePixel = 0
                knob.Position = UDim2.new((value - min) / (max - min), -9, 0, -6)
                knob.Size = UDim2.new(0, 18, 0, 20)
                knob.Text = ""
                knob.AutoButtonColor = false
                
                local knobCorner = Instance.new("UICorner")
                knobCorner.CornerRadius = UDim.new(0, 10)
                knobCorner.Parent = knob
                
                local dragging = false
                
                knob.MouseButton1Down:Connect(function()
                    dragging = true
                end)
                
                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        dragging = false
                    end
                end)
                
                UserInputService.InputChanged:Connect(function(input)
                    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                        local mousePos = UserInputService:GetMouseLocation()
                        local barPos = bar.AbsolutePosition
                        local barSize = bar.AbsoluteSize
                        local percent = math.clamp((mousePos.X - barPos.X) / barSize.X, 0, 1)
                        value = math.floor(min + (max - min) * percent)
                        fill.Size = UDim2.new(percent, 0, 1, 0)
                        knob.Position = UDim2.new(percent, -9, 0, -6)
                        label.Text = name .. ": " .. value
                        callback(value)
                    end
                end)
                
                callback(value)
                self.Content.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 20)
            end
            
            function tab:CreateLabel(text)
                local lbl = Instance.new("TextLabel")
                lbl.Parent = self.Content
                lbl.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
                lbl.BorderSizePixel = 0
                lbl.Size = UDim2.new(1, -20, 0, 30)
                lbl.Font = Enum.Font.SourceSansBold
                lbl.Text = text
                lbl.TextColor3 = UIConfig.Accent
                lbl.TextSize = 14
                
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 6)
                corner.Parent = lbl
                
                self.Content.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 20)
                return lbl
            end
            
            function tab:CreateKeybind(name, default, callback)
                local key = default or Enum.KeyCode.Unknown
                local waiting = false
                
                local frame = Instance.new("Frame")
                frame.Parent = self.Content
                frame.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
                frame.BorderSizePixel = 0
                frame.Size = UDim2.new(1, -20, 0, 42)
                
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 6)
                corner.Parent = frame
                
                local label = Instance.new("TextLabel")
                label.Parent = frame
                label.BackgroundTransparency = 1
                label.Position = UDim2.new(0, 15, 0, 0)
                label.Size = UDim2.new(0.6, 0, 1, 0)
                label.Font = Enum.Font.SourceSansBold
                label.Text = name
                label.TextColor3 = UIConfig.TextColor
                label.TextSize = 14
                label.TextXAlignment = Enum.TextXAlignment.Left
                
                local keyButton = Instance.new("TextButton")
                keyButton.Parent = frame
                keyButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
                keyButton.BorderSizePixel = 0
                keyButton.Position = UDim2.new(0.65, 0, 0, 9)
                keyButton.Size = UDim2.new(0.3, 0, 0, 24)
                keyButton.Font = Enum.Font.SourceSansBold
                keyButton.Text = key.Name
                keyButton.TextColor3 = Color3.new(1, 1, 1)
                keyButton.TextSize = 12
                keyButton.AutoButtonColor = false
                
                local keyCorner = Instance.new("UICorner")
                keyCorner.CornerRadius = UDim.new(0, 4)
                keyCorner.Parent = keyButton
                
                keyButton.MouseButton1Click:Connect(function()
                    waiting = true
                    keyButton.Text = "..."
                end)
                
                UserInputService.InputBegan:Connect(function(input, gpe)
                    if waiting and not gpe then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            key = input.KeyCode
                            keyButton.Text = key.Name
                            waiting = false
                            callback(key)
                        end
                    end
                end)
                
                self.Content.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 20)
                return {Frame = frame, Key = key}
            end
            
            return tab
        end
        
        -- Закрытие окна
        CloseButton.MouseButton1Click:Connect(function()
            ScreenGui:Destroy()
        end)
        
        return window
    end

    -- // ==================== FUNCTIONS ====================

    -- Flight
    local flying = false
    local flySpeed = 50
    local bodyGyro, bodyVelocity, flyConnection

    local function startFly()
        if flying then return end
        flying = true
        local char = player.Character
        if not char then flying = false; return end
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then flying = false; return end
        local hum = char:FindFirstChild("Humanoid")
        
        if bodyGyro then bodyGyro:Destroy() end
        if bodyVelocity then bodyVelocity:Destroy() end
        
        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.Parent = root
        bodyGyro.MaxTorque = Vector3.new(100000, 100000, 100000)
        bodyGyro.D = 50
        bodyGyro.P = 10000
        
        bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Parent = root
        bodyVelocity.MaxForce = Vector3.new(100000, 100000, 100000)
        bodyVelocity.P = 10000
        
        flyConnection = RunService.RenderStepped:Connect(function()
            if not flying or not bodyVelocity or not bodyGyro then return end
            local cf = camera.CFrame
            bodyGyro.CFrame = bodyGyro.CFrame:Lerp(cf, 0.2)
            
            local moveDir = Vector3.new()
            if hum and hum.MoveDirection.Magnitude > 0 then
                local fwd = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit
                local rgt = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z).Unit
                moveDir = (fwd * (-hum.MoveDirection.Z) + rgt * hum.MoveDirection.X).Unit * flySpeed
            end
            
            local vert = 0
            local ly = cf.LookVector.Y
            if ly > 0.3 then vert = flySpeed * math.clamp(ly, 0, 1)
            elseif ly < -0.3 then vert = flySpeed * math.clamp(ly, -1, 0) end
            
            bodyVelocity.Velocity = bodyVelocity.Velocity:Lerp(Vector3.new(moveDir.X, vert, moveDir.Z), 0.3)
        end)
    end

    local function stopFly()
        flying = false
        if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
        if bodyVelocity then bodyVelocity:Destroy(); bodyVelocity = nil end
        if flyConnection then flyConnection:Disconnect(); flyConnection = nil end
    end

    -- Click Teleport
    local clickTP = false
    mouse.Button1Down:Connect(function()
        if clickTP and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            player.Character.HumanoidRootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 5, 0))
        end
    end)

    -- Server Hop
    local function serverHop()
        local gameId = game.PlaceId
        local servers = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. gameId .. "/servers/Public?limit=100"))
        if #servers.data > 0 then
            TeleportService:TeleportToPlaceInstance(gameId, servers.data[math.random(1, #servers.data)].id)
        end
    end

    -- ESP
    local espEnabled = false
    local highlights = {}

    local function createESP(plr)
        if not plr.Character then return end
        local hl = Instance.new("Highlight")
        hl.FillTransparency = 0.5
        hl.OutlineColor = Color3.new(1, 0, 0)
        hl.Adornee = plr.Character
        hl.Parent = plr.Character
        highlights[plr.UserId] = hl
    end

    local function toggleESP(state)
        espEnabled = state
        if state then
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= player then
                    if plr.Character then createESP(plr) end
                    plr.CharacterAdded:Connect(function() task.wait(0.5); if espEnabled then createESP(plr) end end)
                end
            end
        else
            for _, h in pairs(highlights) do
                if h then h:Destroy() end
            end
            highlights = {}
        end
    end

    -- Aimbot
    local aimEnabled = false
    local aimSmooth = 0.15
    local aimFOV = 200

    RunService.RenderStepped:Connect(function()
        if not aimEnabled then return end
        local closest, minDist = nil, aimFOV
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= player and plr.Character and plr.Character:FindFirstChild("Head") and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
                local pos, onScreen = camera:WorldToViewportPoint(plr.Character.Head.Position)
                if onScreen then
                    local dist = (Vector2.new(pos.X, pos.Y) - camera.ViewportSize/2).Magnitude
                    if dist < minDist then minDist = dist; closest = plr.Character.Head end
                end
            end
        end
        if closest then
            camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, closest.Position), aimSmooth)
        end
    end)

    -- Auto Clicker
    local clickerEnabled = false
    local clickerCPS = 15
    task.spawn(function()
        while task.wait(1/clickerCPS) do
            if clickerEnabled then mouse1click() end
        end
    end)

    -- Invisibility
    local invisEnabled = false
    local function setInvis(char, state)
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") or v:IsA("Decal") then
                v.Transparency = state and 0.95 or 0
            end
        end
    end

    -- God Mode
    local godEnabled = false
    local function setGod(char, state)
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = not state
                v.Massless = state
            end
        end
    end

    -- Auto Farm Blox Fruits
    local farmEnabled = false
    task.spawn(function()
        while task.wait() do
            if farmEnabled and player.Character then
                local nearest, min = nil, math.huge
                for _, v in pairs(workspace.Enemies:GetChildren()) do
                    if v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 and v:FindFirstChild("HumanoidRootPart") then
                        local dist = (player.Character.HumanoidRootPart.Position - v.HumanoidRootPart.Position).Magnitude
                        if dist < min then min = dist; nearest = v end
                    end
                end
                if nearest then
                    player.Character.HumanoidRootPart.CFrame = nearest.HumanoidRootPart.CFrame * CFrame.new(0, 0, 2)
                    pcall(function()
                        game:GetService("ReplicatedStorage").Remotes.Combat:FireServer("M1")
                    end)
                end
            end
        end
    end)

    -- Wall Hack
    local wallhackEnabled = false

    -- Speed Hack
    local speedEnabled = false
    local speedValue = 50

    -- Noclip
    local noclipEnabled = false

    -- Character handlers
    player.CharacterAdded:Connect(function(char)
        if invisEnabled then task.wait(0.5); setInvis(char, true) end
        if godEnabled then task.wait(0.5); setGod(char, true) end
        if flying then stopFly() end
        if speedEnabled then
            local hum = char:WaitForChild("Humanoid")
            hum.WalkSpeed = speedValue
        end
        if noclipEnabled then
            task.wait(0.5)
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
    end)

    -- Anti-AFK
    player.Idled:Connect(function()
        VirtualUser:Button2Down(Vector2.new(0,0), camera.CFrame)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.new(0,0), camera.CFrame)
    end)

    -- // ==================== CREATE UI ====================
    local Window = UI:CreateWindow("CHURKA HUB V1.0")

    -- Movement Tab
    local movementTab = Window:CreateTab("🏃 Movement")
    movementTab:CreateLabel("FLIGHT SYSTEM")
    movementTab:CreateToggle("Enable Fly [J]", false, function(v) if v then startFly() else stopFly() end end)
    movementTab:CreateSlider("Fly Speed", 10, 500, 50, function(v) flySpeed = v end)
    movementTab:CreateLabel("TELEPORT")
    movementTab:CreateToggle("Click Teleport [T]", false, function(v) clickTP = v end)
    movementTab:CreateButton("Teleport to Mouse", function()
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            player.Character.HumanoidRootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 5, 0))
        end
    end)
    movementTab:CreateButton("Server Hop [L]", serverHop)
    movementTab:CreateLabel("SPEED & NOCLIP")
    movementTab:CreateToggle("Speed Hack", false, function(v)
        speedEnabled = v
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = v and speedValue or 16
        end
    end)
    movementTab:CreateSlider("Speed Value", 16, 200, 50, function(v)
        speedValue = v
        if speedEnabled and player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = v
        end
    end)
    movementTab:CreateToggle("Noclip", false, function(v)
        noclipEnabled = v
        if player.Character then
            for _, part in pairs(player.Character:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = not v end
            end
        end
    end)

    -- Combat Tab
    local combatTab = Window:CreateTab("⚔️ Combat")
    combatTab:CreateLabel("AIMBOT")
    combatTab:CreateToggle("Enable Aimbot", false, function(v) aimEnabled = v end)
    combatTab:CreateSlider("Smoothness", 0.01, 1, 0.15, function(v) aimSmooth = v end)
    combatTab:CreateSlider("FOV Radius", 50, 500, 200, function(v) aimFOV = v end)
    combatTab:CreateLabel("AUTO CLICKER")
    combatTab:CreateToggle("Enable Auto Clicker", false, function(v) clickerEnabled = v end)
    combatTab:CreateSlider("CPS (Clicks/sec)", 1, 30, 15, function(v) clickerCPS = v end)
    combatTab:CreateLabel("BLOX FRUITS FARM")
    combatTab:CreateToggle("Auto Farm", false, function(v) farmEnabled = v end)

    -- Visuals Tab
    local visualsTab = Window:CreateTab("👁️ Visuals")
    visualsTab:CreateLabel("ESP / WALLHACK")
    visualsTab:CreateToggle("Enable ESP", false, function(v) toggleESP(v) end)
    visualsTab:CreateToggle("Wall Hack (X-Ray)", false, function(v)
        wallhackEnabled = v
        for _, part in pairs(workspace:GetDescendants()) do
            if part:IsA("BasePart") and not part.Parent:FindFirstChild("Humanoid") then
                part.LocalTransparencyModifier = v and 0.7 or 0
            end
        end
    end)
    visualsTab:CreateLabel("PLAYER MODS")
    visualsTab:CreateToggle("Invisibility", false, function(v)
        invisEnabled = v
        if player.Character then setInvis(player.Character, v) end
    end)
    visualsTab:CreateToggle("God Mode", false, function(v)
        godEnabled = v
        if player.Character then setGod(player.Character, v) end
    end)
    visualsTab:CreateButton("Full Bright", function()
        if not game.Lighting:FindFirstChild("Brightness") then
            local b = Instance.new("ColorCorrectionEffect")
            b.Name = "Brightness"
            b.Brightness = 0.2
            b.Contrast = 0.1
            b.Saturation = 0
            b.Parent = game.Lighting
        end
    end)

    -- Misc Tab
    local miscTab = Window:CreateTab("⚙️ Misc")
    miscTab:CreateButton("Rejoin Server", function()
        TeleportService:Teleport(game.PlaceId, player)
    end)
    miscTab:CreateButton("Reset Character", function()
        if player.Character then player.Character:BreakJoints() end
    end)
    miscTab:CreateButton("Copy Game Link", function()
        setclipboard("https://www.roblox.com/games/" .. game.PlaceId)
    end)
    miscTab:CreateButton("Infinite Yield (CMD)", function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
    end)
    miscTab:CreateButton("Dex Explorer", function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/infyiff/backup/main/dex.lua"))()
    end)
    miscTab:CreateLabel("DESTROY")
    miscTab:CreateButton("Destroy GUI", function()
        Window.Gui:Destroy()
    end)
    miscTab:CreateButton("Unload All Scripts", function()
        farmEnabled = false; aimEnabled = false; espEnabled = false
        invisEnabled = false; godEnabled = false; clickerEnabled = false
        clickTP = false; wallhackEnabled = false; speedEnabled = false
        noclipEnabled = false
        stopFly()
        Window.Gui:Destroy()
    end)

    -- Бинды клавиш
    UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == Enum.KeyCode.J then
            if flying then stopFly() else startFly() end
        elseif input.KeyCode == Enum.KeyCode.T then
            clickTP = not clickTP
        elseif input.KeyCode == Enum.KeyCode.L then
            serverHop()
        end
    end)

    -- Уведомление
    game.StarterGui:SetCore("SendNotification", {
        Title = "CHURKA HUB",
        Text = "✅ V1.0 Loaded! Enjoy hacking!",
        Duration = 5,
        Icon = "rbxassetid://6031082533"
    })

    print("✅ CHURKA HUB V1.0 - Loaded Successfully!")
    print("Commands: J=Fly T=ClickTP L=ServerHop")
end

-- ============================================
-- ЧАСТЬ 2: СЕРВЕРНЫЙ КОД (ROBLOX STUDIO)
-- ============================================
if RunService:IsServer() then
    print("⚠️ CHURKA HUB: Server-side detected!")
    print("💡 Use this script in Xeno executor OR put client code in StarterPlayerScripts!")
    
    -- Авто-инжект для студии (опционально)
    local Players = game:GetService("Players")
    
    -- Функция создания клиентского скрипта
    local function injectToPlayer(plr)
        local gui = plr:WaitForChild("PlayerGui")
        
        -- Проверяем, не загружен ли уже
        if gui:FindFirstChild("ChurkaHub_Client") then return end
        
        -- Создаём LocalScript из клиентской части
        local ls = Instance.new("LocalScript")
        ls.Name = "ChurkaHub_Client"
        ls.Source = [[
            -- Вся клиентская часть дублируется здесь для студии
            -- (Можно скопировать код из ЧАСТИ 1)
            print("Loaded from Server injection!")
        ]]
        ls.Parent = gui
        print("✅ Injected to " .. plr.Name)
    end
    
    -- Инжект текущим игрокам
    for _, plr in pairs(Players:GetPlayers()) do
        task.spawn(function() injectToPlayer(plr) end)
    end
    
    -- Инжект новым игрокам
    Players.PlayerAdded:Connect(function(plr)
        task.spawn(function() injectToPlayer(plr) end)
    end) 
end

print("🔧 CHURKA HUB V1.0 - Script End Reached")
