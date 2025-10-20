local player = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local flying = false
local superSpeedOn = false
local noclipOn = false
local noclipConnection

local normalSpeed = 50
local superSpeed = 200
local flySpeed = normalSpeed

-- Create GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Abilities"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Fly Button
local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(0, 140, 0, 40)
flyButton.Position = UDim2.new(0, 10, 1, -210)
flyButton.Text = "Fly: OFF (Toggle)"
flyButton.Font = Enum.Font.SciFi
flyButton.TextSize = 18
flyButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
flyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
flyButton.Parent = screenGui

-- Super Speed Button
local speedButton = Instance.new("TextButton")
speedButton.Size = UDim2.new(0, 140, 0, 40)
speedButton.Position = UDim2.new(0, 10, 1, -160)
speedButton.Text = "Super Speed: OFF"
speedButton.Font = Enum.Font.SciFi
speedButton.TextSize = 18
speedButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
speedButton.TextColor3 = Color3.fromRGB(255, 255, 255)
speedButton.Parent = screenGui

-- Noclip Button
local noclipButton = Instance.new("TextButton")
noclipButton.Size = UDim2.new(0, 140, 0, 40)
noclipButton.Position = UDim2.new(0, 10, 1, -110)
noclipButton.Text = "Noclip: OFF"
noclipButton.Font = Enum.Font.SciFi
noclipButton.TextSize = 18
noclipButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
noclipButton.TextColor3 = Color3.fromRGB(255, 255, 255)
noclipButton.Parent = screenGui

-- Max Health Button
local maxHealthButton = Instance.new("TextButton")
maxHealthButton.Size = UDim2.new(0, 140, 0, 40)
maxHealthButton.Position = UDim2.new(0, 10, 1, -60)
maxHealthButton.Text = "Max Health"
maxHealthButton.Font = Enum.Font.SciFi
maxHealthButton.TextSize = 18
maxHealthButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
maxHealthButton.TextColor3 = Color3.fromRGB(255, 255, 255)
maxHealthButton.Parent = screenGui

local flyConnection

-- Noclip logic
local function noclipLoop()
    local character = player.Character
    if not character then return end
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            part.CanCollide = false
        end
    end
end

local function toggleNoclip()
    noclipOn = not noclipOn
    if noclipOn then
        noclipButton.Text = "Noclip: ON"
        noclipConnection = RunService.Stepped:Connect(noclipLoop)
    else
        noclipButton.Text = "Noclip: OFF"
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        local character = player.Character
        if character then
            for _, part in pairs(character:GetChildren()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.CanCollide = true
                end
            end
        end
    end
end

-- Fly logic
local function startFly()
    local character = player.Character or player.CharacterAdded:Wait()
    local hrp = character:WaitForChild("HumanoidRootPart")

    local bg = Instance.new("BodyGyro", hrp)
    bg.P = 9e4
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.CFrame = hrp.CFrame

    local bv = Instance.new("BodyVelocity", hrp)
    bv.Velocity = Vector3.new(0, 0, 0)
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)

    flyConnection = RunService.RenderStepped:Connect(function()
        if not flying then
            flyConnection:Disconnect()
            bg:Destroy()
            bv:Destroy()
            return
        end

        local cam = workspace.CurrentCamera
        local moveDir = Vector3.new()

        if UIS:IsKeyDown(Enum.KeyCode.W) then
            moveDir += cam.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.S) then
            moveDir -= cam.CFrame.LookVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.A) then
            moveDir -= cam.CFrame.RightVector
        end
        if UIS:IsKeyDown(Enum.KeyCode.D) then
            moveDir += cam.CFrame.RightVector
        end

        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            moveDir += Vector3.new(0, 1, 0)
        end

        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift) then
            moveDir -= Vector3.new(0, 1, 0)
        end

        flySpeed = superSpeedOn and superSpeed or normalSpeed

        if moveDir.Magnitude > 0 then
            bv.Velocity = moveDir.Unit * flySpeed
        else
            bv.Velocity = Vector3.new(0, 0, 0)
        end

        bg.CFrame = cam.CFrame
    end)
end

local function toggleFly()
    flying = not flying
    if flying then
        startFly()
        flyButton.Text = "Fly: ON (Toggle)"
    else
        flyButton.Text = "Fly: OFF (Toggle)"
    end
end

local function toggleSuperSpeed()
    superSpeedOn = not superSpeedOn
    speedButton.Text = superSpeedOn and "Super Speed: ON" or "Super Speed: OFF"
end

local function setMaxHealth()
    local character = player.Character
    if not character then return end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.MaxHealth = math.huge
        humanoid.Health = math.huge
    end
end

flyButton.MouseButton1Click:Connect(toggleFly)
speedButton.MouseButton1Click:Connect(toggleSuperSpeed)
noclipButton.MouseButton1Click:Connect(toggleNoclip)
maxHealthButton.MouseButton1Click:Connect(setMaxHealth)

player.CharacterRemoving:Connect(function()
    if noclipOn then
        noclipOn = false
        noclipButton.Text = "Noclip: OFF"
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
    end
end)
