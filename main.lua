-- NEXUS HUB V2 | Luau
-- Per esperienze Roblox in cui hai il permesso di testare.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Evita duplicati dopo un nuovo avvio.
local previous = playerGui:FindFirstChild("NEXUS_HUB")
if previous then previous:Destroy() end
if _G.NexusHubV2Cleanup then pcall(_G.NexusHubV2Cleanup) end

local Nexus = {Name = "NEXUS HUB", Version = "2.0", Settings = {
    ESP = false, Aimbot = false, Names = true, Distance = true,
    Health = false, BoxESP = true, TeamCheck = true,
    ESPColor = "Red", Target = "Head", FOV = 120, Smoothness = 0.15
}}
local settings = Nexus.Settings
local colors = {Red = Color3.fromRGB(255,70,70), Green = Color3.fromRGB(80,255,130), Blue = Color3.fromRGB(80,150,255)}
local connections, markers = {}, {}
local aiming = false
local gui = Instance.new("ScreenGui")
gui.Name = "NEXUS_HUB"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = playerGui

local function corner(parent)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 9)
    c.Parent = parent
end
local function panel(name, width, height, pos)
    local f = Instance.new("Frame")
    f.Name = name
    f.Size = UDim2.fromOffset(width, height)
    f.Position = pos
    f.BackgroundColor3 = Color3.fromRGB(17,20,31)
    f.BorderSizePixel = 0
    f.Parent = gui
    corner(f)
    return f
end
local main = panel("Main", 280, 190, UDim2.new(0.5,-140,0.5,-95))
local espPanel = panel("ESPSettings", 270, 362, UDim2.new(0.5,150,0.5,-95))
espPanel.Visible = false
local function text(parent, value, y, height, size)
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1,-20,0,height)
    t.Position = UDim2.fromOffset(10,y)
    t.BackgroundTransparency = 1
    t.Text = value
    t.TextColor3 = Color3.fromRGB(105,175,255)
    t.TextSize = size or 19
    t.Font = Enum.Font.GothamBold
    t.Parent = parent
    return t
end
text(main,"NEXUS HUB V2",10,35,21)
text(espPanel,"ESP SETTINGS",10,35,20)
local function button(parent, y, caption)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1,-30,0,40)
    b.Position = UDim2.fromOffset(15,y)
    b.BackgroundColor3 = Color3.fromRGB(34,92,222)
    b.TextColor3 = Color3.new(1,1,1)
    b.TextSize = 17
    b.Font = Enum.Font.GothamBold
    b.Text = caption
    b.AutoButtonColor = true
    b.Parent = parent
corner(b)

local label = Instance.new("TextLabel")
label.Name = "ButtonLabel"
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.Text = caption
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.TextSize = 17
label.Font = Enum.Font.GothamBold
label.ZIndex = b.ZIndex + 1
label.Active = false
label.Selectable = false
label.Parent = b

b:GetPropertyChangedSignal("Text"):Connect(function()
    label.Text = b.Text
end)

return b
end
local espButton = button(main,55,"ESP: OFF")
local aimButton = button(main,105,"AIMBOT: OFF")
text(main,"SHIFT: mostra/nasconde | Tasto destro su ESP: opzioni",153,28,11)
local function updateButton(b, label, value)
    b.Text = label .. (value and ": ON" or ": OFF")
end
local function bindToggle(parent, y, label, key)
    local b = button(parent,y,"")
    local function refresh() updateButton(b,label,settings[key]) end
    refresh()
    table.insert(connections,b.MouseButton1Click:Connect(function()
        settings[key] = not settings[key]
        refresh()
    end))
end
bindToggle(espPanel,52,"Names","Names")
bindToggle(espPanel,100,"Distance","Distance")
bindToggle(espPanel,148,"Health","Health")
bindToggle(espPanel,196,"Box ESP","BoxESP")
bindToggle(espPanel,244,"Team Check","TeamCheck")
local colorButton = button(espPanel,292,"Color: Red")
local colorOrder, colorIndex = {"Red","Green","Blue"}, 1
table.insert(connections,colorButton.MouseButton1Click:Connect(function()
    colorIndex = colorIndex % #colorOrder + 1
    settings.ESPColor = colorOrder[colorIndex]
    colorButton.Text = "Color: " .. settings.ESPColor
end))
table.insert(connections,espButton.MouseButton1Click:Connect(function()
    settings.ESP = not settings.ESP
    updateButton(espButton,"ESP",settings.ESP)
end))
table.insert(connections,espButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        espPanel.Visible = not espPanel.Visible
    end
end))
table.insert(connections,aimButton.MouseButton1Click:Connect(function()
    settings.Aimbot = not settings.Aimbot
    updateButton(aimButton,"AIMBOT",settings.Aimbot)
end))
table.insert(connections,UIS.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
        if not main.Visible then espPanel.Visible = false end
    elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = true
    end
end))
table.insert(connections,UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then aiming = false end
end))
local function allowed(p)
    if p == player then return false end
    if settings.TeamCheck and not player.Neutral and not p.Neutral and player.Team == p.Team then return false end
    return true
end
local function clearMarker(p)
    local m = markers[p]
    if m then
        if m.highlight then m.highlight:Destroy() end
        if m.billboard then m.billboard:Destroy() end
        markers[p] = nil
    end
end
local function updateESP()
    for _,p in ipairs(Players:GetPlayers()) do
        local char = p.Character
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")
        local head = char and char:FindFirstChild("Head")
        local valid = settings.ESP and allowed(p) and char and head and humanoid and humanoid.Health > 0
        if not valid then
            clearMarker(p)
        else
            local m = markers[p]
            if not m or m.character ~= char then
                clearMarker(p)
                m = {character=char}
                local h = Instance.new("Highlight")
                h.Name = "NexusESP"
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.FillTransparency = 0.8
                h.OutlineTransparency = 0
                h.Adornee = char
                h.Parent = gui
                m.highlight = h
                local billboard = Instance.new("BillboardGui")
                billboard.Name = "NexusInfo"
                billboard.Adornee = head
                billboard.AlwaysOnTop = true
                billboard.Size = UDim2.fromOffset(220,70)
                billboard.StudsOffsetWorldSpace = Vector3.new(0,2.5,0)
                billboard.Parent = gui
                local label = Instance.new("TextLabel")
                label.Size = UDim2.fromScale(1,1)
                label.BackgroundTransparency = 1
                label.TextColor3 = Color3.new(1,1,1)
                label.TextStrokeTransparency = 0.25
                label.TextSize = 14
                label.Font = Enum.Font.GothamBold
                label.TextWrapped = true
                label.Parent = billboard
                m.billboard, m.label = billboard, label
                markers[p] = m
            end
            local color = colors[settings.ESPColor] or colors.Red
            m.highlight.Enabled = settings.BoxESP
            m.highlight.FillColor = color
            m.highlight.OutlineColor = color
            local lines = {}
            if settings.Names then table.insert(lines,p.DisplayName) end
            if settings.Distance then
                local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                if myRoot then table.insert(lines,math.floor((head.Position-myRoot.Position).Magnitude) .. " studs") end
            end
            if settings.Health then table.insert(lines,"HP: " .. math.ceil(humanoid.Health) .. "/" .. math.ceil(humanoid.MaxHealth)) end
            m.billboard.Enabled = #lines > 0
            m.label.Text = table.concat(lines," | ")
            m.label.TextColor3 = color
        end
    end
end
local elapsed = 0
table.insert(connections,RunService.Heartbeat:Connect(function(dt)
    elapsed = elapsed + dt
    if elapsed >= 0.2 then elapsed = 0; updateESP() end
end))
table.insert(connections,Players.PlayerRemoving:Connect(clearMarker))
local function nearestHead(camera)
    local mouse = UIS:GetMouseLocation()
    local best, bestDistance = nil, settings.FOV
    for _,p in ipairs(Players:GetPlayers()) do
        if allowed(p) then
            local char = p.Character
            local head = char and char:FindFirstChild("Head")
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
            if head and humanoid and humanoid.Health > 0 then
                local screen, visible = camera:WorldToViewportPoint(head.Position)
                if visible and screen.Z > 0 then
                    local distance = (Vector2.new(screen.X,screen.Y)-mouse).Magnitude
                    if distance < bestDistance then best, bestDistance = head, distance end
                end
            end
        end
    end
    return best
end
-- La camera del gioco puo' sovrascrivere l'orientamento; non e' garantita la compatibilita'.
local renderName = "NexusHubV2Aim"
RunService:BindToRenderStep(renderName,Enum.RenderPriority.Camera.Value + 1,function()
    if not settings.Aimbot or not aiming then return end
    local camera = workspace.CurrentCamera
    if not camera then return end
    local head = nearestHead(camera)

    print("NEXUS TARGET:", head and head:GetFullName() or "NESSUNO")
    
    if head then
        local desired = CFrame.lookAt(camera.CFrame.Position,head.Position)
        camera.CFrame = camera.CFrame:Lerp(desired,math.clamp(settings.Smoothness,0,1))
    end
end)
_G.NexusHubV2Cleanup = function()
    RunService:UnbindFromRenderStep(renderName)
    for _,connection in ipairs(connections) do connection:Disconnect() end
    for p in pairs(markers) do clearMarker(p) end
    gui:Destroy()
end
print("NEXUS HUB V2 READY")
return Nexus
