-- VHACK Tool Menu by LongNoob92

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Create Main GUI
local screenGui = Instance.new("ScreenGui", PlayerGui)
screenGui.Name = "VHACK_Menu"
screenGui.ResetOnSpawn = false

-- Welcome Animation
local welcomeLabel = Instance.new("TextLabel", screenGui)
welcomeLabel.Size = UDim2.new(0, 250, 0, 60)
welcomeLabel.Position = UDim2.new(0.5, -125, 0.4, 0)
welcomeLabel.Text = "Welcome to VHACK"
welcomeLabel.TextColor3 = Color3.new(1, 1, 1)
welcomeLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
welcomeLabel.Font = Enum.Font.GothamBold
welcomeLabel.TextSize = 24
welcomeLabel.BackgroundTransparency = 0.3

TweenService:Create(welcomeLabel, TweenInfo.new(2), {TextTransparency = 1, BackgroundTransparency = 1}):Play()
task.delay(3, function()
    welcomeLabel:Destroy()
end)

-- Create draggable circular button to toggle menu
local toggleButton = Instance.new("TextButton", screenGui)
toggleButton.Name = "VHACK_Toggle"
toggleButton.Size = UDim2.new(0, 60, 0, 60)
toggleButton.Position = UDim2.new(0, 20, 0.5, -30)
toggleButton.Text = "VHACK"
toggleButton.TextColor3 = Color3.new(1, 1, 1)
toggleButton.BackgroundColor3 = Color3.new(0, 0, 0)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 16

local corner = Instance.new("UICorner", toggleButton)
corner.CornerRadius = UDim.new(1, 0)

-- Draggable support
local dragging, dragInput, dragStart, startPos

toggleButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = toggleButton.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

toggleButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        toggleButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Main Menu
local mainMenu = Instance.new("Frame", screenGui)
mainMenu.Size = UDim2.new(0, 300, 0, 200)
mainMenu.Position = UDim2.new(0.5, -150, 0.5, -100)
mainMenu.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
mainMenu.Visible = false
Instance.new("UICorner", mainMenu).CornerRadius = UDim.new(0, 8)

-- Close button
local closeBtn = Instance.new("TextButton", mainMenu)
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -35, 0, 5)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18

-- Tabs
local tabs = {"Fly Around", "Freeze Self", "Teleport To"}
local currentY = 50
local activeTasks = {}

for i, tab in pairs(tabs) do
    local label = Instance.new("TextLabel", mainMenu)
    label.Text = tab
    label.Position = UDim2.new(0, 10, 0, currentY)
    label.Size = UDim2.new(0, 120, 0, 25)
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 16
    label.BackgroundTransparency = 1

    local inputBox = Instance.new("TextBox", mainMenu)
    inputBox.PlaceholderText = "Enter username"
    inputBox.Size = UDim2.new(0, 100, 0, 25)
    inputBox.Position = UDim2.new(0, 140, 0, currentY)
    inputBox.Visible = (tab ~= "Freeze Self")
    inputBox.Text = ""

    local confirmBtn = Instance.new("TextButton", mainMenu)
    confirmBtn.Size = UDim2.new(0, 50, 0, 25)
    confirmBtn.Position = UDim2.new(0, 250, 0, currentY)
    confirmBtn.Text = "OK"
    confirmBtn.TextSize = 14
    confirmBtn.Font = Enum.Font.GothamBold
    confirmBtn.BackgroundColor3 = Color3.fromRGB(70, 120, 255)
    confirmBtn.TextColor3 = Color3.new(1,1,1)
    confirmBtn.Visible = false

    local cancelBtn = Instance.new("TextButton", mainMenu)
    cancelBtn.Size = UDim2.new(0, 50, 0, 25)
    cancelBtn.Position = UDim2.new(0, 250, 0, currentY)
    cancelBtn.Text = "Cancel"
    cancelBtn.TextSize = 14
    cancelBtn.Font = Enum.Font.GothamBold
    cancelBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
    cancelBtn.TextColor3 = Color3.new(1,1,1)
    cancelBtn.Visible = false

    if tab == "Freeze Self" then
        confirmBtn.Visible = true
    else
        inputBox:GetPropertyChangedSignal("Text"):Connect(function()
            local target = Players:FindFirstChild(inputBox.Text)
            confirmBtn.Visible = target ~= nil
        end)
    end

    confirmBtn.MouseButton1Click:Connect(function()
        if tab == "Fly Around" and Players:FindFirstChild(inputBox.Text) then
            local target = Players[inputBox.Text]
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local t_hrp = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
            if hrp and t_hrp then
                local orbiting = true
                activeTasks["fly"] = orbiting
                task.spawn(function()
                    while activeTasks["fly"] do
                        hrp.CFrame = t_hrp.CFrame * CFrame.new(math.sin(tick()) * 5, 3, math.cos(tick()) * 5)
                        task.wait(0.03)
                    end
                end)
                confirmBtn.Visible = false
                cancelBtn.Visible = true
            end
        elseif tab == "Freeze Self" then
            local humanoid = LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = 0
                humanoid.JumpPower = 0
                cancelBtn.Visible = true
                confirmBtn.Visible = false
            end
        elseif tab == "Teleport To" and Players:FindFirstChild(inputBox.Text) then
            local target = Players[inputBox.Text]
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local t_hrp = target.Character and target.Character:FindFirstChild("HumanoidRootPart")
            if hrp and t_hrp then
                hrp.CFrame = t_hrp.CFrame + Vector3.new(2, 0, 2)
            end
        end
    end)

    cancelBtn.MouseButton1Click:Connect(function()
        if tab == "Fly Around" then
            activeTasks["fly"] = false
        elseif tab == "Freeze Self" then
            local humanoid = LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = 16
                humanoid.JumpPower = 50
            end
        end
        cancelBtn.Visible = false
        confirmBtn.Visible = true
    end)

    confirmBtn.Parent = mainMenu
    cancelBtn.Parent = mainMenu
    currentY += 40
end

-- Toggle Logic
toggleButton.MouseButton1Click:Connect(function()
    toggleButton.Visible = false
    mainMenu.Position = UDim2.new(0.5, -150, 0.5, -300)
    mainMenu.Visible = true
    TweenService:Create(mainMenu, TweenInfo.new(0.5), {
        Position = UDim2.new(0.5, -150, 0.5, -100)
    }):Play()
end)

closeBtn.MouseButton1Click:Connect(function()
    TweenService:Create(mainMenu, TweenInfo.new(0.5), {
        Position = UDim2.new(0.5, -150, 0.5, -300)
    }):Play()
    task.wait(0.5)
    mainMenu.Visible = false
    toggleButton.Visible = true
end)
