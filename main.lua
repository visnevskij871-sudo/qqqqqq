- Apocalypse Rising 2 PRO
-- Discord: https://discord.gg/9zV9Mr24

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

-- 🛡️ МОЩНЫЙ АНТИБАН
local AntiBan = {
    _lastUpdate = tick(),
    _safeActions = 0,
    _randomDelays = true,
    _protectionEnabled = true
}

function AntiBan:SimulateHumanBehavior()
    if not self._protectionEnabled then return end
    
    if self._randomDelays and math.random(1, 100) < 30 then
        wait(math.random(0.1, 0.3))
    end
    
    local currentTime = tick()
    if currentTime - self._lastUpdate < 0.1 then
        self._safeActions = self._safeActions + 1
        if self._safeActions > 8 then
            wait(0.2)
        end
    else
        self._safeActions = 0
    end
    self._lastUpdate = currentTime
end

function AntiBan:ProtectScript()
    pcall(function()
        script.Name = HttpService:GenerateGUID(false)
        getfenv(0).debug = nil
    end)
end

-- 🎯 ОСНОВНЫЕ ФУНКЦИИ
local AR2Pro = {
    HitBoxEnabled = false,
    AimBotEnabled = false,
    NoRecoilEnabled = false,
    NoReloadEnabled = false,
    
    HitBoxColor = Color3.fromRGB(255, 0, 0),
    HitBoxTransparency = 0.7,
    MaxHitBoxDistance = 500,
    
    HitBoxes = {},
    AimTarget = nil,
    Connections = {},
    UIMinimized = false,
    CurrentTab = "visual"
}

-- 🔴 HITBOX СИСТЕМА
function AR2Pro:ToggleHitBox()
    self.HitBoxEnabled = not self.HitBoxEnabled
    
    if self.HitBoxEnabled then
        self.Connections.hitbox = RunService.Heartbeat:Connect(function()
            AntiBan:SimulateHumanBehavior()
            self:UpdateHitBox()
        end)
    else
        if self.Connections.hitbox then
            self.Connections.hitbox:Disconnect()
            self.Connections.hitbox = nil
        end
        self:ClearHitBox()
    end
end

function AR2Pro:UpdateHitBox()
    local playerCharacter = player.Character
    if not playerCharacter then return end
    
    local playerRoot = playerCharacter:FindFirstChild("HumanoidRootPart")
    if not playerRoot then return end
    
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            local character = otherPlayer.Character
            if character then
                self:CreateOrUpdateHitBox(otherPlayer, character, playerRoot)
            end
        end
    end
end

function AR2Pro:CreateOrUpdateHitBox(otherPlayer, character, playerRoot)
    local hitBox = self.HitBoxes[otherPlayer]
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChild("Humanoid")
    
    if not rootPart or not humanoid then
        if hitBox then
            hitBox:Destroy()
            self.HitBoxes[otherPlayer] = nil
        end
        return
    end
    
    local distance = (playerRoot.Position - rootPart.Position).Magnitude
    if distance > self.MaxHitBoxDistance then
        if hitBox then
            hitBox:Destroy()
            self.HitBoxes[otherPlayer] = nil
        end
        return
    end
    
    if not hitBox then
        local highlight = Instance.new("Highlight")
        highlight.Name = "PlayerHitBox"
        highlight.FillColor = self.HitBoxColor
        highlight.FillTransparency = self.HitBoxTransparency
        highlight.OutlineColor = Color3.fromRGB(255, 50, 50)
        highlight.OutlineTransparency = 0.2
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.Adornee = character
        highlight.Parent = character
        
        self.HitBoxes[otherPlayer] = highlight
    end
    
    local hitBox = self.HitBoxes[otherPlayer]
    if hitBox then
        hitBox.FillColor = self.HitBoxColor
        hitBox.FillTransparency = self.HitBoxTransparency
        
        -- Добавляем информацию о здоровье и расстоянии
        local health = math.floor(humanoid.Health)
        local billboard = hitBox:FindFirstChild("InfoBillboard")
        
        if not billboard then
            billboard = Instance.new("BillboardGui")
            billboard.Name = "InfoBillboard"
            billboard.Size = UDim2.new(0, 150, 0, 50)
            billboard.StudsOffset = Vector3.new(0, 4, 0)
            billboard.AlwaysOnTop = true
            billboard.Adornee = rootPart
            billboard.Parent = hitBox
            
            local background = Instance.new("Frame")
            background.Size = UDim2.new(1, 0, 1, 0)
            background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            background.BackgroundTransparency = 0.4
            background.BorderSizePixel = 0
            background.Parent = billboard
            
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 4)
            corner.Parent = background
            
            local nameLabel = Instance.new("TextLabel")
            nameLabel.Size = UDim2.new(1, 0, 0, 20)
            nameLabel.Position = UDim2.new(0, 0, 0, 0)
            nameLabel.BackgroundTransparency = 1
            nameLabel.Text = otherPlayer.Name
            nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            nameLabel.TextSize = 10
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.Parent = billboard
            
            local infoLabel = Instance.new("TextLabel")
            infoLabel.Size = UDim2.new(1, 0, 0, 20)
            infoLabel.Position = UDim2.new(0, 0, 0, 20)
            infoLabel.BackgroundTransparency = 1
            infoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
            infoLabel.TextSize = 9
            infoLabel.Font = Enum.Font.Gotham
            infoLabel.Parent = billboard
        end
        
        local infoLabel = billboard:FindFirstChild("TextLabel")
        if infoLabel then
            infoLabel.Text = string.format("❤️ %dHP | 📏 %dm", health, math.floor(distance))
            infoLabel.TextColor3 = health < 30 and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(50, 255, 50)
        end
    end
end

function AR2Pro:ClearHitBox()
    for _, hitBox in pairs(self.HitBoxes) do
        hitBox:Destroy()
    end
    self.HitBoxes = {}
end

function AR2Pro:SetHitBoxColor(color)
    self.HitBoxColor = color
    for _, hitBox in pairs(self.HitBoxes) do
        hitBox.FillColor = color
    end
end

function AR2Pro:SetHitBoxTransparency(transparency)
    self.HitBoxTransparency = transparency
    for _, hitBox in pairs(self.HitBoxes) do
        hitBox.FillTransparency = transparency
    end
end

-- 🎯 AIMBOT СИСТЕМА
function AR2Pro:ToggleAimBot()
    self.AimBotEnabled = not self.AimBotEnabled
    
    if self.AimBotEnabled then
        self.Connections.aimbot = RunService.Heartbeat:Connect(function()
            AntiBan:SimulateHumanBehavior()
            self:UpdateAimBot()
        end)
    else
        if self.Connections.aimbot then
            self.Connections.aimbot:Disconnect()
            self.Connections.aimbot = nil
        end
        self.AimTarget = nil
    end
end

function AR2Pro:UpdateAimBot()
    local closestPlayer = nil
    local closestDistance = math.huge
    local character = player.Character
    if not character then return end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player then
            local targetCharacter = otherPlayer.Character
            if targetCharacter then
                local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
                local targetHead = targetCharacter:FindFirstChild("Head")
                
                if targetRoot and targetHead then
                    local distance = (rootPart.Position - targetRoot.Position).Magnitude
                    if distance < closestDistance and distance < 200 then
                        closestDistance = distance
                        closestPlayer = otherPlayer
                    end
                end
            end
        end
    end
    
    self.AimTarget = closestPlayer
    
    if self.AimTarget and self.AimBotEnabled then
        self:AimAtTarget()
    end
end

function AR2Pro:AimAtTarget()
    if not self.AimTarget then return end
    
    local character = self.AimTarget.Character
    if not character then return end
    
    local targetHead = character:FindFirstChild("Head")
    if not targetHead then return end
    
    local camera = workspace.CurrentCamera
    if camera then
        camera.CFrame = CFrame.new(camera.CFrame.Position, targetHead.Position)
    end
end

-- 🔫 СИСТЕМА ОРУЖИЯ
function AR2Pro:ToggleNoRecoil()
    self.NoRecoilEnabled = not self.NoRecoilEnabled
    
    if self.NoRecoilEnabled then
        self.Connections.norecoil = RunService.Heartbeat:Connect(function()
            AntiBan:SimulateHumanBehavior()
            self:RemoveRecoil()
        end)
    else
        if self.Connections.norecoil then
            self.Connections.norecoil:Disconnect()
            self.Connections.norecoil = nil
        end
    end
end

function AR2Pro:RemoveRecoil()
    -- Убираем отдачу оружия
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            -- Сбрасываем любые эффекты отдачи
            humanoid.CameraOffset = Vector3.new(0, 0, 0)
        end
    end
end

function AR2Pro:ToggleNoReload()
    self.NoReloadEnabled = not self.NoReloadEnabled
    
    if self.NoReloadEnabled then
        self.Connections.noreload = RunService.Heartbeat:Connect(function()
            AntiBan:SimulateHumanBehavior()
            self:InfiniteAmmo()
        end)
    else
        if self.Connections.noreload then
            self.Connections.noreload:Disconnect()
            self.Connections.noreload = nil
        end
    end
end

function AR2Pro:InfiniteAmmo()
    -- Бесконечные патроны и отключение перезарядки
    local character = player.Character
    if character then
        for _, tool in pairs(character:GetChildren()) do
            if tool:IsA("Tool") then
                -- Предотвращаем уменьшение патронов
                for _, descendant in pairs(tool:GetDescendants()) do
                    if descendant:IsA("NumberValue") and string.find(descendant.Name:lower(), "ammo") then
                        if descendant.Value < 100 then
                            descendant.Value = 100
                        end
                    end
                end
            end
        end
    end
end

-- 🎨 ГОРИЗОНТАЛЬНЫЙ ИНТЕРФЕЙС С ТАБАМИ
function AR2Pro:CreateModernUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "AR2ProUI"
    screenGui.Parent = player.PlayerGui
    screenGui.ResetOnSpawn = false

    -- Основной контейнер
    local mainContainer = Instance.new("Frame")
    mainContainer.Size = UDim2.new(0, 600, 0, 250)
    mainContainer.Position = UDim2.new(0.5, -300, 0.02, 0)
    mainContainer.BackgroundColor3 = Color3.fromRGB(20, 25, 35)
    mainContainer.BackgroundTransparency = 0.05
    mainContainer.BorderSizePixel = 0
    mainContainer.ClipsDescendants = true
    mainContainer.Parent = screenGui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = mainContainer

    -- Верхняя панель управления
    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 35)
    topBar.Position = UDim2.new(0, 0, 0, 0)
    topBar.BackgroundColor3 = Color3.fromRGB(30, 35, 45)
    topBar.BorderSizePixel = 0
    topBar.Parent = mainContainer

    local topBarCorner = Instance.new("UICorner")
    topBarCorner.CornerRadius = UDim.new(0, 10)
    topBarCorner.Parent = topBar

    -- Логотип и заголовок
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0, 200, 1, 0)
    title.Position = UDim2.new(0, 10, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "🔴 AR2 PRO"
    title.TextColor3 = Color3.fromRGB(255, 60, 60)
    title.TextSize = 16
    title.Font = Enum.Font.GothamBlack
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = topBar

    -- Discord ссылка
    local discordLabel = Instance.new("TextLabel")
    discordLabel.Size = UDim2.new(0, 200, 1, 0)
    discordLabel.Position = UDim2.new(0.5, -100, 0, 0)
    discordLabel.BackgroundTransparency = 1
    discordLabel.Text = "📢 discord.gg/9zV9Mr24"
    discordLabel.TextColor3 = Color3.fromRGB(100, 150, 255)
    discordLabel.TextSize = 12
    discordLabel.Font = Enum.Font.GothamBold
    discordLabel.Parent = topBar

    -- Кнопки управления
    local minimizeBtn = Instance.new("TextButton")
    minimizeBtn.Size = UDim2.new(0, 25, 0, 20)
    minimizeBtn.Position = UDim2.new(1, -55, 0.5, -10)
    minimizeBtn.Text = "─"
    minimizeBtn.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
    minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    minimizeBtn.TextSize = 14
    minimizeBtn.Font = Enum.Font.GothamBold
    minimizeBtn.Parent = topBar

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 25, 0, 20)
    closeBtn.Position = UDim2.new(1, -25, 0.5, -10)
    closeBtn.Text = "×"
    closeBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.TextSize = 16
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = topBar

    -- Табы
    local tabContainer = Instance.new("Frame")
    tabContainer.Size = UDim2.new(1, -20, 0, 30)
    tabContainer.Position = UDim2.new(0, 10, 0, 40)
    tabContainer.BackgroundTransparency = 1
    tabContainer.Parent = mainContainer

    -- Контент табов
    local contentContainer = Instance.new("Frame")
    contentContainer.Size = UDim2.new(1, -20, 0, 165)
    contentContainer.Position = UDim2.new(0, 10, 0, 75)
    contentContainer.BackgroundTransparency = 1
    contentContainer.Parent = mainContainer

    -- Создаем табы
    local visualTab = self:CreateTab("ВИЗУАЛ", 0, tabContainer, true)
    local combatTab = self:CreateTab("БОЙ", 1, tabContainer, false)
    local settingsTab = self:CreateTab("НАСТРОЙКИ", 2, tabContainer, false)

    -- Создаем контент для табов
    local visualContent = self:CreateVisualTab(contentContainer)
    local combatContent = self:CreateCombatTab(contentContainer)
    local settingsContent = self:CreateSettingsTab(contentContainer)

    visualContent.Visible = true
    combatContent.Visible = false
    settingsContent.Visible = false

    -- Функции для кнопок управления
    local function setupControlButton(button)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 4)
        corner.Parent = button
        
        button.MouseEnter:Connect(function()
            button.BackgroundColor3 = Color3.fromRGB(
                math.min(button.BackgroundColor3.R * 255 + 20, 255),
                math.min(button.BackgroundColor3.G * 255 + 20, 255),
                math.min(button.BackgroundColor3.B * 255 + 20, 255)
            )
        end)
        
        button.MouseLeave:Connect(function()
            if button == minimizeBtn then
                button.BackgroundColor3 = Color3.fromRGB(60, 70, 90)
            else
                button.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
            end
        end)
    end

    setupControlButton(minimizeBtn)
    setupControlButton(closeBtn)

    -- Обработчики табов
    visualTab.MouseButton1Click:Connect(function()
        self:SwitchTab(visualTab, visualContent, {combatTab, settingsTab}, {combatContent, settingsContent})
        self.CurrentTab = "visual"
    end)

    combatTab.MouseButton1Click:Connect(function()
        self:SwitchTab(combatTab, combatContent, {visualTab, settingsTab}, {visualContent, settingsContent})
        self.CurrentTab = "combat"
    end)

    settingsTab.MouseButton1Click:Connect(function()
        self:SwitchTab(settingsTab, settingsContent, {visualTab, combatTab}, {visualContent, combatContent})
        self.CurrentTab = "settings"
    end)

    -- Управление окном
    minimizeBtn.MouseButton1Click:Connect(function()
        self.UIMinimized = not self.UIMinimized
        if self.UIMinimized then
            mainContainer.Size = UDim2.new(0, 600, 0, 35)
            TweenService:Create(mainContainer, TweenInfo.new(0.3), {
                Position = UDim2.new(0.5, -300, 0.02, 0)
            }):Play()
        else
            mainContainer.Size = UDim2.new(0, 600, 0, 250)
            TweenService:Create(mainContainer, TweenInfo.new(0.3), {
                Position = UDim2.new(0.5, -300, 0.02, 0)
            }):Play()
        end
    end)

    closeBtn.MouseButton1Click:Connect(function()
        screenGui:Destroy()
    end)

    -- Горячие клавиши
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.Insert then
            mainContainer.Visible = not mainContainer.Visible
        elseif input.KeyCode == Enum.KeyCode.F1 then
            self:ToggleHitBox()
        elseif input.KeyCode == Enum.KeyCode.F2 then
            self:ToggleAimBot()
        elseif input.KeyCode == Enum.KeyCode.F3 then
            self.UIMinimized = not self.UIMinimized
            minimizeBtn.MouseButton1Click:Fire()
        end
    end)

    self.MainContainer = mainContainer
end

-- 🎨 ФУНКЦИИ ДЛЯ СОЗДАНИЯ ТАБОВ
function AR2Pro:CreateTab(name, index, parent, active)
    local tab = Instance.new("TextButton")
    tab.Size = UDim2.new(0.32, -5, 1, 0)
    tab.Position = UDim2.new(0.33 * index, 0, 0, 0)
    tab.Text = name
    tab.BackgroundColor3 = active and Color3.fromRGB(60, 70, 100) or Color3.fromRGB(40, 45, 60)
    tab.TextColor3 = Color3.fromRGB(255, 255, 255)
    tab.TextSize = 12
    tab.Font = Enum.Font.GothamBold
    tab.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = tab

    tab.MouseEnter:Connect(function()
        if tab.BackgroundColor3 ~= Color3.fromRGB(60, 70, 100) then
            tab.BackgroundColor3 = Color3.fromRGB(50, 55, 75)
        end
    end)

    tab.MouseLeave:Connect(function()
        if tab.BackgroundColor3 ~= Color3.fromRGB(60, 70, 100) then
            tab.BackgroundColor3 = Color3.fromRGB(40, 45, 60)
        end
    end)

    return tab
end

function AR2Pro:SwitchTab(activeTab, activeContent, otherTabs, otherContents)
    activeTab.BackgroundColor3 = Color3.fromRGB(60, 70, 100)
    activeContent.Visible = true
    
    for i, tab in ipairs(otherTabs) do
        tab.BackgroundColor3 = Color3.fromRGB(40, 45, 60)
        otherContents[i].Visible = false
    end
end

-- 🎨 СОЗДАНИЕ КОНТЕНТА ТАБОВ
function AR2Pro:CreateVisualTab(parent)
    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, 0, 1, 0)
    content.BackgroundTransparency = 1
    content.Parent = parent

    -- HitBox переключатель
    local hitBoxToggle = self:CreateToggle("HitBox игроков", 10, content, function(enabled)
        self:ToggleHitBox()
    end)

    -- Цвет HitBox
    local colorLabel = Instance.new("TextLabel")
    colorLabel.Size = UDim2.new(0, 150, 0, 20)
    colorLabel.Position = UDim2.new(0, 10, 0, 50)
    colorLabel.BackgroundTransparency = 1
    colorLabel.Text = "Цвет HitBox:"
    colorLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    colorLabel.TextSize = 11
    colorLabel.Font = Enum.Font.Gotham
    colorLabel.TextXAlignment = Enum.TextXAlignment.Left
    colorLabel.Parent = content

    local colorButtons = {
        {color = Color3.fromRGB(255, 0, 0), text = "🔴", x = 160},
        {color = Color3.fromRGB(0, 255, 0), text = "🟢", x = 200},
        {color = Color3.fromRGB(0, 0, 255), text = "🔵", x = 240},
        {color = Color3.fromRGB(255, 255, 0), text = "🟡", x = 280}
    }

    for _, btn in pairs(colorButtons) do
        local colorBtn = Instance.new("TextButton")
        colorBtn.Size = UDim2.new(0, 30, 0, 25)
        colorBtn.Position = UDim2.new(0, btn.x, 0, 50)
        colorBtn.Text = btn.text
        colorBtn.BackgroundColor3 = btn.color
        colorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        colorBtn.TextSize = 12
        colorBtn.Font = Enum.Font.GothamBold
        colorBtn.Parent = content

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 4)
        corner.Parent = colorBtn

        colorBtn.MouseButton1Click:Connect(function()
            self:SetHitBoxColor(btn.color)
        end)
    end

    -- Прозрачность HitBox
    local transparencyLabel = Instance.new("TextLabel")
    transparencyLabel.Size = UDim2.new(0, 150, 0, 20)
    transparencyLabel.Position = UDim2.new(0, 10, 0, 85)
    transparencyLabel.BackgroundTransparency = 1
    transparencyLabel.Text = "Прозрачность:"
    transparencyLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    transparencyLabel.TextSize = 11
    transparencyLabel.Font = Enum.Font.Gotham
    transparencyLabel.TextXAlignment = Enum.TextXAlignment.Left
    transparencyLabel.Parent = content

    local transparencySlider = Instance.new("TextBox")
    transparencySlider.Size = UDim2.new(0, 50, 0, 20)
    transparencySlider.Position = UDim2.new(0, 160, 0, 85)
    transparencySlider.Text = "0.7"
    transparencySlider.BackgroundColor3 = Color3.fromRGB(50, 55, 70)
    transparencySlider.TextColor3 = Color3.fromRGB(255, 255, 255)
    transparencySlider.TextSize = 11
    transparencySlider.Font = Enum.Font.Gotham
    transparencySlider.Parent = content

    local transparencyCorner = Instance.new("UICorner")
    transparencyCorner.CornerRadius = UDim.new(0, 4)
    transparencyCorner.Parent = transparencySlider

    transparencySlider.FocusLost:Connect(function()
        local value = tonumber(transparencySlider.Text)
        if value and value >= 0 and value <= 1 then
            self:SetHitBoxTransparency(value)
        else
            transparencySlider.Text = "0.7"
        end
    end)

    return content
end

function AR2Pro:CreateCombatTab(parent)
    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, 0, 1, 0)
    content.BackgroundTransparency = 1
    content.Parent = parent

    -- Aimbot переключатель
    local aimbotToggle = self:CreateToggle("Aimbot", 10, content, function(enabled)
        self:ToggleAimBot()
    end)

    -- Нет отдачи
    local noRecoilToggle = self:CreateToggle("Нет отдачи", 50, content, function(enabled)
        self:ToggleNoRecoil()
    end)

    -- Нет перезарядки
    local noReloadToggle = self:CreateToggle("Нет перезарядки", 90, content, function(enabled)
        self:ToggleNoReload()
    end)

    return content
end

function AR2Pro:CreateSettingsTab(parent)
    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, 0, 1, 0)
    content.BackgroundTransparency = 1
    content.Parent = parent

    -- Информация
    local infoLabel = Instance.new("TextLabel")
    infoLabel.Size = UDim2.new(1, -20, 1, -20)
    infoLabel.Position = UDim2.new(0, 10, 0, 10)
    infoLabel.BackgroundTransparency = 1
    infoLabel.Text = "🎮 Apocalypse Rising 2 PRO\n\n📢 Discord: discord.gg/9zV9Mr24\n\n⚡ Функции:\n• HitBox игроков сквозь стены\n• Aimbot автоматический\n• Нет отдачи оружия\n• Бесконечные патроны\n\n🛡️ Антибан система активна\n\n📋 Горячие клавиши:\nInsert - Меню\nF1 - HitBox\nF2 - Aimbot\nF3 - Свернуть"
    infoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    infoLabel.TextSize = 11
    infoLabel.Font = Enum.Font.Gotham
    infoLabel.TextXAlignment = Enum.TextXAlignment.Left
    infoLabel.TextYAlignment = Enum.TextYAlignment.Top
    infoLabel.Parent = content

    return content
end

function AR2Pro:CreateToggle(name, yPos, parent, callback)
    local toggleFrame = Instance.new("Frame")
    toggleFrame.Size = UDim2.new(1, -20, 0, 30)
    toggleFrame.Position = UDim2.new(0, 10, 0, yPos)
    toggleFrame.BackgroundTransparency = 1
    toggleFrame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 12
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = toggleFrame
    
    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 60, 0, 25)
    toggle.Position = UDim2.new(1, -60, 0, 2)
    toggle.Text = "ВЫКЛ"
    toggle.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggle.TextSize = 10
    toggle.Font = Enum.Font.GothamBold
    toggle.Parent = toggleFrame
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = toggle
    
    toggle.MouseButton1Click:Connect(function()
        local enabled = toggle.Text == "ВКЛ"
        toggle.Text = enabled and "ВЫКЛ" or "ВКЛ"
        toggle.BackgroundColor3 = enabled and Color3.fromRGB(150, 0, 0) or Color3.fromRGB(0, 150, 0)
        callback(not enabled)
    end)
    
    return toggle
end

-- 🚀 ИНИЦИАЛИЗАЦИЯ
AntiBan:ProtectScript()
AR2Pro:CreateModernUI()

print("🔴 AR2 PRO загружен!")
print("📢 Discord: https://discord.gg/9zV9Mr24")
print("⚡ Функции: HitBox, Aimbot, Нет отдачи, Бесконечные патроны")
print("🛡️ Антибан система активирована")
print("📋 Горячие клавиши: Insert, F1, F2, F3")
