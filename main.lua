-- NEXUS HUB V1

local Nexus = {}

Nexus.Name = "NEXUS HUB"
Nexus.Version = "1.0"

Nexus.Settings = {
    ESP = false,
    Aimbot = false,
    Target = "Head",
    FOV = 120,
    Smoothness = 0.15,
    TeamCheck = true
}

print(Nexus.Name .. " V" .. Nexus.Version)
print("NEXUS HUB caricato!")

-- NEXUS HUB GUI

local Players = game:GetService("Players")
local Player = Players.LocalPlayer

local GUI = Instance.new("ScreenGui")
GUI.Name = "NEXUS_HUB"
GUI.ResetOnSpawn = false
GUI.Parent = Player:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 280, 0, 200)
Frame.Position = UDim2.new(0.5, -140, 0.5, -100)
Frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
Frame.Parent = GUI

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundTransparency = 1
Title.Text = "NEXUS HUB V1"
Title.TextColor3 = Color3.fromRGB(0, 140, 255)
Title.TextSize = 23
Title.Font = Enum.Font.GothamBold
Title.Parent = Frame

local function CreateButton(text, y)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0, 240, 0, 45)
    Button.Position = UDim2.new(0, 20, 0, y)
    Button.BackgroundColor3 = Color3.fromRGB(30, 90, 255)
   Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.TextTransparency = 0
Button.TextStrokeTransparency = 0
Button.TextSize = 18
Button.TextScaled = false
Button.Font = Enum.Font.GothamBold
Button.Text = text
Button.ZIndex = 10
    Button.Parent = Frame
    local Label = Instance.new("TextLabel")
Label.Name = "ButtonLabel"
Label.Size = UDim2.new(1, 0, 1, 0)
Label.Position = UDim2.new(0, 0, 0, 0)
Label.BackgroundTransparency = 1
Label.Text = text
Label.TextColor3 = Color3.fromRGB(255, 255, 255)
Label.TextSize = 20
Label.Font = Enum.Font.GothamBold
Label.TextTransparency = 0
Label.ZIndex = Button.ZIndex + 1
Label.Parent = Button
Label.Active = false
Label.Selectable = false

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 8)
    Corner.Parent = Button

    return Button
end

local ESPButton = CreateButton("ESP: OFF", 60)
local AimButton = CreateButton("AIMBOT: OFF", 120)

ESPButton.MouseButton1Click:Connect(function()
    Nexus.Settings.ESP = not Nexus.Settings.ESP

    local newText = Nexus.Settings.ESP and "ESP: ON" or "ESP: OFF"

    ESPButton.Text = newText

    local label = ESPButton:FindFirstChild("ButtonLabel")
    if label then
        label.Text = newText
    end

    print("NEXUS ESP:", Nexus.Settings.ESP)
end)
AimButton.MouseButton1Click:Connect(function()
    Nexus.Settings.Aimbot = not Nexus.Settings.Aimbot

    local newText = Nexus.Settings.Aimbot
        and "AIMBOT: ON" or "AIMBOT: OFF"

    AimButton.Text = newText

    local label = AimButton:FindFirstChild("ButtonLabel")

    if label then
        label.Text = newText
    end

    print("NEXUS AIMBOT:", Nexus.Settings.Aimbot)
end)
print("NEXUS HUB GUI READY")

print("NEXUS HUB GUI READY")
-- NEXUS HUB ESP + AIMBOT

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Camera = workspace.CurrentCamera
local Highlights = {}
local Aiming = false

-- CONTROLLO SQUADRE

local function IsEnemy(targetPlayer)
    if targetPlayer == Player then
        return false
    end

    if Nexus.Settings.TeamCheck then
        if not Player.Neutral
            and not targetPlayer.Neutral
            and Player.Team == targetPlayer.Team then
            return false
        end
    end

    return true
end

-- ESP

local function UpdateESP()
    for _, targetPlayer in ipairs(Players:GetPlayers()) do

        local character = targetPlayer.Character
        local humanoid = character
            and character:FindFirstChildOfClass("Humanoid")

        local valid = Nexus.Settings.ESP
            and IsEnemy(targetPlayer)
            and character
            and humanoid
            and humanoid.Health > 0

        if valid then

            if not Highlights[targetPlayer] then
                local highlight = Instance.new("Highlight")

                highlight.Name = "NexusESP"
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                highlight.FillTransparency = 0.6
                highlight.OutlineTransparency = 0

                highlight.DepthMode =
                    Enum.HighlightDepthMode.AlwaysOnTop

                highlight.Parent = GUI
                Highlights[targetPlayer] = highlight
            end

            Highlights[targetPlayer].Adornee = character

        elseif Highlights[targetPlayer] then

            Highlights[targetPlayer]:Destroy()
            Highlights[targetPlayer] = nil

        end
    end
end

-- RICERCA BERSAGLIO

local function GetClosestHead()

    Camera = workspace.CurrentCamera

    if not Camera then
        return nil
    end

    local closestHead = nil
    local closestDistance = Nexus.Settings.FOV

    local mousePosition =
        UserInputService:GetMouseLocation()

    for _, targetPlayer in ipairs(Players:GetPlayers()) do

        if IsEnemy(targetPlayer) then

            local character = targetPlayer.Character

            if character then

                local head = character:FindFirstChild("Head")
                local humanoid =
                    character:FindFirstChildOfClass("Humanoid")

                if head and humanoid and humanoid.Health > 0 then

                    local screenPosition, visible =
                        Camera:WorldToViewportPoint(head.Position)

                    if visible and screenPosition.Z > 0 then

                        local distance = (
                            Vector2.new(
                                screenPosition.X,
                                screenPosition.Y
                            ) - mousePosition
                        ).Magnitude

                        if distance < closestDistance then

                            closestDistance = distance
                            closestHead = head

                        end
                    end
                end
            end
        end
    end

    return closestHead
end

-- ATTIVAZIONE TASTO DESTRO

UserInputService.InputBegan:Connect(function(input, processed)

    if processed then
        return
    end

    if input.UserInputType ==
        Enum.UserInputType.MouseButton2 then

        Aiming = true

    end
end)

UserInputService.InputEnded:Connect(function(input)

    if input.UserInputType ==
        Enum.UserInputType.MouseButton2 then

        Aiming = false

    end
end)

-- AGGIORNAMENTO

RunService.Heartbeat:Connect(function()

    UpdateESP()

end)

RunService.RenderStepped:Connect(function()

    if not Nexus.Settings.Aimbot then
        return
    end

    if not Aiming then
        return
    end

    local target = GetClosestHead()

    if target and Camera then

        local desiredCamera = CFrame.lookAt(
            Camera.CFrame.Position,
            target.Position
        )

        Camera.CFrame = Camera.CFrame:Lerp(
            desiredCamera,
            Nexus.Settings.Smoothness
        )

    end
end)

Players.PlayerRemoving:Connect(function(targetPlayer)

    if Highlights[targetPlayer] then
        Highlights[targetPlayer]:Destroy()
        Highlights[targetPlayer] = nil
    end

end)

print("NEXUS HUB ESP + AIMBOT READY")
-- NEXUS HUB V2 - SHIFT TOGGLE

local UIS = game:GetService("UserInputService")

UIS.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then
        return
    end

    if input.KeyCode == Enum.KeyCode.LeftShift
        or input.KeyCode == Enum.KeyCode.RightShift then

        Frame.Visible = not Frame.Visible

        if not Frame.Visible then
            ESPSettings.Visible = false
        end

        print("NEXUS MENU:", Frame.Visible)
    end
end)

return Nexus
