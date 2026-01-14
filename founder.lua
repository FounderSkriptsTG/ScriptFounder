-- [[ FOUNDER HUB - TOTAL FIX 2026 ]] --
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

-- Настройки функций
local Settings = {
    Aim = false,
    Esp = false,
    Bodycam = false,
    Bright = false,
    AimPart = "Head",
    FieldOfView = 110
}

-- СОЗДАНИЕ ИНТЕРФЕЙСА
local ScreenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
ScreenGui.Name = "FounderFinal"

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.new(0, 200, 0, 260)
Main.Position = UDim2.new(0.5, -100, 0.4, 0)
Main.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true

local Corner = Instance.new("UICorner", Main)

local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "FOUNDER HUB"
Title.BackgroundColor3 = Color3.fromRGB(180, 0, 0)
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 18
Instance.new("UICorner", Title)

local function CreateBtn(name, pos, flag)
    local btn = Instance.new("TextButton", Main)
    btn.Size = UDim2.new(0, 180, 0, 40)
    btn.Position = UDim2.new(0, 10, 0, pos)
    btn.Text = name .. ": OFF"
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 16
    Instance.new("UICorner", btn)
    
    btn.MouseButton1Click:Connect(function()
        Settings[flag] = not Settings[flag]
        btn.Text = name .. ": " .. (Settings[flag] and "ON" or "OFF")
        btn.BackgroundColor3 = Settings[flag] and Color3.fromRGB(0, 120, 0) or Color3.fromRGB(45, 45, 45)
    end)
end

CreateBtn("Bodycam Effect", 50, "Bodycam")
CreateBtn("Enemy ESP", 100, "Esp")
CreateBtn("Auto-Aim (RMB)", 150, "Aim")
CreateBtn("FullBright", 200, "Bright")

-- ЛОГИКА РАБОТЫ (RENDER STEPPED)
RunService.RenderStepped:Connect(function()
    -- 1. ЯРКОСТЬ
    if Settings.Bright then
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        Lighting.Brightness = 2
        Lighting.GlobalShadows = false
    end

    -- 2. BODYCAM
    if Settings.Bodycam and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        local move = LocalPlayer.Character.Humanoid.MoveDirection.Magnitude
        Camera.FieldOfView = Settings.FieldOfView
        Camera.CFrame = Camera.CFrame * CFrame.Angles(0, 0, math.sin(tick() * 8) * 0.03 * move)
    end

    -- 3. ESP И АИМ
    local closestTarget = nil
    local shortestDist = 1000

    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj:FindFirstChild("Head") then
            -- Проверка, что это не союзник и не ты
            local p = Players:GetPlayerFromCharacter(obj)
            if not p or (p ~= LocalPlayer and p.Team ~= LocalPlayer.Team) then
                
                -- ESP логика
                local h = obj:FindFirstChild("FounderHighlight")
                if Settings.Esp then
                    if not h then
                        h = Instance.new("Highlight", obj)
                        h.Name = "FounderHighlight"
                        h.FillColor = Color3.fromRGB(255, 0, 0)
                        h.OutlineColor = Color3.new(1, 1, 1)
                    end
                elseif h then h:Destroy() end

                -- AIM логика (только если живой)
                if Settings.Aim and obj.Humanoid.Health > 0 and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(obj.Head.Position)
                    if onScreen then
                        -- Проверка на стены
                        local ray = Ray.new(Camera.CFrame.Position, (obj.Head.Position - Camera.CFrame.Position).Unit * 1000)
                        local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character, obj})
                        
                        if not hit then
                            local mag = (Vector2.new(screenPos.X, screenPos.Y) - UIS:GetMouseLocation()).Magnitude
                            if mag < shortestDist then
                                closestTarget = obj.Head
                                shortestDist = mag
                            end
                        end
                    end
                end
            end
        end
    end

    -- ПРИМЕНЕНИЕ АИМА
    if closestTarget then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, closestTarget.Position)
    end
end)

print("FOUNDER HUB LOADED SUCCESSFULLY")
