-- NEXUS HUB | SAFE DEVELOPER EDITION
-- ESP e Aim soltanto per partecipanti autorizzati
-- Richiede Player:GetAttribute("NexusDebugOptIn") == true

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local TS = game:GetService("TweenService")

local me = Players.LocalPlayer
local pg = me:WaitForChild("PlayerGui")

if _G.NexusCleanup then
    pcall(_G.NexusCleanup)
end

local old = pg:FindFirstChild("NEXUS_SAFE_GUI")
if old then old:Destroy() end

local S = {
    ESP = false,
    Aim = false,
    Names = true,
    Distance = true,
    Health = true,
    Skeleton = false,
    FOV = 180,
    Smooth = 0.25
}

local connections = {}
local marks = {}
local running = true
local aiming = false

local function connect(c)
    table.insert(connections, c)
    return c
end

local function authorized(player)
    return player ~= me
        and player:GetAttribute("NexusDebugOptIn") == true
end

local function getCharacter(player)
    if not player then
        return nil, "INVALID_PLAYER"
    end

    local character = player.Character

    if not character then
        return nil, "CHARACTER_MISSING"
    end

    if not character:IsDescendantOf(workspace) then
        return nil, "NOT_IN_WORKSPACE"
    end

    local head = character:FindFirstChild("Head")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if not head then
        return nil, "HEAD_MISSING"
    end

    if not humanoid then
        return nil, "HUMANOID_MISSING"
    end

    return character, "READY"
end

local gui = Instance.new("ScreenGui")
gui.Name = "NEXUS_SAFE_GUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 80
gui.Parent = pg

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(620, 440)
main.Position = UDim2.new(0.5, -310, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(12, 18, 31)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -30, 0, 55)
title.Position = UDim2.fromOffset(15, 5)
title.BackgroundTransparency = 1
title.Text = "NEXUS HUB | SAFE EDITION"
title.TextColor3 = Color3.fromRGB(65, 150, 255)
title.TextSize = 23
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local content = Instance.new("ScrollingFrame")
content.Position = UDim2.fromOffset(20, 70)
content.Size = UDim2.new(1, -40, 1, -90)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 4
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.CanvasSize = UDim2.new()
content.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 10)
layout.Parent = content

local function createToggle(name, key)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -10, 0, 45)
    button.BackgroundColor3 = Color3.fromRGB(32, 45, 68)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 15
    button.Parent = content

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 9)
    c.Parent = button

    local function refresh()
        button.Text = name .. ": " .. (S[key] and "ON" or "OFF")
        button.BackgroundColor3 = S[key]
            and Color3.fromRGB(38, 117, 233)
            or Color3.fromRGB(32, 45, 68)
    end

    refresh()

    connect(button.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        refresh()
    end))
end

createToggle("ESP", "ESP")
createToggle("Aim", "Aim")
createToggle("Names", "Names")
createToggle("Distance", "Distance")
createToggle("Health", "Health")

local diagnostic = Instance.new("TextLabel")
diagnostic.Size = UDim2.new(1, -10, 0, 130)
diagnostic.BackgroundColor3 = Color3.fromRGB(25, 37, 59)
diagnostic.TextColor3 = Color3.fromRGB(230, 240, 255)
diagnostic.TextSize = 14
diagnostic.Font = Enum.Font.Gotham
diagnostic.TextWrapped = true
diagnostic.TextXAlignment = Enum.TextXAlignment.Left
diagnostic.TextYAlignment = Enum.TextYAlignment.Top
diagnostic.Parent = content

local function clear(player)
    local m = marks[player]
    if not m then return end

    if m.highlight then m.highlight:Destroy() end
    if m.billboard then m.billboard:Destroy() end

    marks[player] = nil
end

local function updateESP()
    local total = 0
    local ready = 0
    local missing = 0
    local authorizedCount = 0

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= me then
            total += 1

            local character = getCharacter(player)

            if character then
                ready += 1
            else
                missing += 1
            end

            if authorized(player) then
                authorizedCount += 1
            end

            if not S.ESP or not authorized(player) or not character then
                clear(player)
            else
                local m = marks[player]

                if not m or m.character ~= character then
                    clear(player)

                    m = {character = character}

                    m.highlight = Instance.new("Highlight")
                    m.highlight.Adornee = character
                    m.highlight.FillColor = Color3.fromRGB(255, 70, 70)
                    m.highlight.OutlineColor = Color3.fromRGB(255, 70, 70)
                    m.highlight.FillTransparency = 0.8
                    m.highlight.DepthMode =
                        Enum.HighlightDepthMode.AlwaysOnTop
                    m.highlight.Parent = character

                    m.billboard = Instance.new("BillboardGui")
                    m.billboard.Adornee = character:FindFirstChild("Head")
                    m.billboard.Size = UDim2.fromOffset(220, 65)
                    m.billboard.StudsOffsetWorldSpace =
                        Vector3.new(0, 2.5, 0)
                    m.billboard.AlwaysOnTop = true
                    m.billboard.Parent = gui

                    m.label = Instance.new("TextLabel")
                    m.label.Size = UDim2.fromScale(1, 1)
                    m.label.BackgroundTransparency = 1
                    m.label.TextColor3 = Color3.fromRGB(255, 80, 80)
                    m.label.TextStrokeTransparency = 0.2
                    m.label.Font = Enum.Font.GothamBold
                    m.label.TextSize = 14
                    m.label.Parent = m.billboard

                    marks[player] = m
                end

                local info = {}

                if S.Names then
                    table.insert(info, player.DisplayName)
                end

                local root = me.Character
                    and me.Character:FindFirstChild("HumanoidRootPart")

                local targetRoot =
                    character:FindFirstChild("HumanoidRootPart")

                if S.Distance and root and targetRoot then
                    local distance =
                        (root.Position - targetRoot.Position).Magnitude

                    table.insert(info, math.floor(distance) .. " studs")
                end

                local humanoid =
                    character:FindFirstChildOfClass("Humanoid")

                if S.Health and humanoid then
                    table.insert(
                        info,
                        "HP " .. math.ceil(humanoid.Health)
                    )
                end

                m.label.Text = table.concat(info, " | ")
                m.billboard.Enabled = #info > 0
            end
        end
    end

    diagnostic.Text = string.format(
        "DIAGNOSTICA\nGiocatori: %d\nModelli pronti: %d\nModelli mancanti: %d\nPartecipanti autorizzati: %d",
        total,
        ready,
        missing,
        authorizedCount
    )
end

local function nearestTarget(camera)
    local center = camera.ViewportSize / 2
    local best = nil
    local bestDistance = S.FOV

    for _, player in ipairs(Players:GetPlayers()) do
        if authorized(player) then
            local character = getCharacter(player)

            if character then
                local head = character:FindFirstChild("Head")
                local humanoid =
                    character:FindFirstChildOfClass("Humanoid")

                if head and humanoid and humanoid.Health > 0 then
                    local point, visible =
                        camera:WorldToViewportPoint(head.Position)

                    if visible and point.Z > 0 then
                        local distance = (
                            Vector2.new(point.X, point.Y) - center
                        ).Magnitude

                        if distance < bestDistance then
                            best = head
                            bestDistance = distance
                        end
                    end
                end
            end
        end
    end

    return best
end

connect(UIS.InputBegan:Connect(function(input, processed)
    if processed then return end

    if input.KeyCode == Enum.KeyCode.F12 then
        main.Visible = not main.Visible
    elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = true
    end
end))

connect(UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = false
    end
end))

local elapsed = 0

connect(RS.Heartbeat:Connect(function(dt)
    if not running then return end

    elapsed += dt

    if elapsed >= 0.3 then
        elapsed = 0

        local ok, err = pcall(updateESP)

        if not ok then
            diagnostic.Text = "Errore: " .. tostring(err)
        end
    end
end))

local renderName = "NexusSafeAim"

RS:BindToRenderStep(
    renderName,
    Enum.RenderPriority.Camera.Value + 1,
    function()
        if not running or not S.Aim or not aiming then
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then return end

        local target = nearestTarget(camera)

        if target and target:IsDescendantOf(workspace) then
            camera.CFrame = camera.CFrame:Lerp(
                CFrame.lookAt(camera.CFrame.Position, target.Position),
                S.Smooth
            )
        end
    end
)

connect(Players.PlayerRemoving:Connect(clear))

_G.NexusCleanup = function()
    if not running then return end

    running = false

    RS:UnbindFromRenderStep(renderName)

    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end

    for player in pairs(marks) do
        clear(player)
    end

    gui:Destroy()
end

print("NEXUS SAFE EDITION READY")
