local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "FLICK MENU - RAYFIELD EDITION",
    LoadingTitle = "Loading Systems...",
    LoadingSubtitle = "by Gemini",
    ConfigurationSaving = { Enabled = false }
})

---------------- SERVICES ----------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

---------------- VARIABLES ----------------
local Settings = {
    ESP = false,
    HP = false,
    Box = false,
    AimBot = false,
    AimFOV = false,
    HardLock = 0.8, -- Độ cứng (0.1 -> 1.0)
    FakeLag = false,
    LagBind = Enum.KeyCode.Z,
    TeleBind = Enum.KeyCode.T
}

local AIM_RADIUS = 250
local lockedTarget = nil
local aiming = false

---------------- TABS ----------------
local MainTab = Window:CreateTab("Main", 4483362458)
local VisualTab = Window:CreateTab("Visuals", 4483345998)

---------------- MAIN TAB (COMBAT & EXPLOITS) ----------------
MainTab:CreateSection("Aimbot")

MainTab:CreateToggle({
    Name = "Enable Aimbot (Hard Lock)",
    CurrentValue = false,
    Callback = function(v) Settings.AimBot = v end,
})

MainTab:CreateSlider({
    Name = "Aimbot Smoothness (1.0 = Cứng nhất)",
    Range = {0.1, 1},
    Increment = 0.1,
    CurrentValue = 0.8,
    Callback = function(v) Settings.HardLock = v end,
})

MainTab:CreateSection("Exploits")

MainTab:CreateToggle({
    Name = "Fake Lag (Bấm Z)",
    CurrentValue = false,
    Callback = function(v) 
        Settings.FakeLag = v 
        settings().Network.IncomingReplicationLag = v and 1000 or 0
    end,
})

MainTab:CreateKeybind({
    Name = "Teleport to Closest (T)",
    CurrentKey = "T",
    Callback = function()
        local target = getClosest()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
        end
    end,
})

---------------- VISUAL TAB ----------------
VisualTab:CreateSection("ESP Options")

VisualTab:CreateToggle({
    Name = "Highlight ESP",
    CurrentValue = false,
    Callback = function(v) Settings.ESP = v end,
})

VisualTab:CreateToggle({
    Name = "Box ESP (Khung)",
    CurrentValue = false,
    Callback = function(v) Settings.Box = v end,
})

VisualTab:CreateToggle({
    Name = "Health Tags",
    CurrentValue = false,
    Callback = function(v) Settings.HP = v end,
})

VisualTab:CreateSection("FOV Settings")

VisualTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = false,
    Callback = function(v) Settings.AimFOV = v end,
})

VisualTab:CreateSlider({
    Name = "FOV Radius",
    Range = {50, 800},
    Increment = 10,
    CurrentValue = 250,
    Callback = function(v) 
        AIM_RADIUS = v 
        if fov_circle then fov_circle.Size = UDim2.fromOffset(v*2, v*2) end
    end,
})

---------------- FOV UI (TỪ SCRIPT GỐC) ----------------
local fov_circle = Instance.new("Frame", CoreGui:FindFirstChild("Rayfield") or CoreGui)
fov_circle.AnchorPoint = Vector2.new(0.5,0.5)
fov_circle.Position = UDim2.fromScale(0.5,0.5)
fov_circle.Size = UDim2.fromOffset(AIM_RADIUS*2, AIM_RADIUS*2)
fov_circle.BackgroundTransparency = 1
fov_circle.Visible = false
local stroke = Instance.new("UIStroke", fov_circle)
stroke.Thickness = 2
stroke.Color = Color3.fromRGB(0,255,0)
local corner = Instance.new("UICorner", fov_circle)
corner.CornerRadius = UDim.new(1,0)

---------------- FUNCTIONS ----------------
function getClosest()
    local closest, dist = nil, AIM_RADIUS
    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local pos, onscreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
                if onscreen then
                    local mag = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                    if mag < dist then
                        dist = mag
                        closest = p
                    end
                end
            end
        end
    end
    return closest
end

-- Box ESP drawing
local function createBox()
    local b = Drawing.new("Square")
    b.Visible = false
    b.Color = Color3.new(1,0,0)
    b.Thickness = 2
    b.Filled = false
    return b
end

local boxes = {}
local highlights = {}
local hpTags = {}

local function addESP(plr)
    if plr == LocalPlayer then return end
    boxes[plr] = createBox()
    plr.CharacterAdded:Connect(function(char)
        task.wait(0.5)
        local h = Instance.new("Highlight", char)
        h.FillTransparency = 1
        h.Enabled = false
        highlights[plr] = h

        local head = char:WaitForChild("Head")
        local bb = Instance.new("BillboardGui", head)
        bb.Size = UDim2.fromOffset(70,20)
        bb.StudsOffset = Vector3.new(0,2.3,0)
        bb.AlwaysOnTop = true
        local tl = Instance.new("TextLabel", bb)
        tl.Size = UDim2.fromScale(1,1)
        tl.BackgroundTransparency = 1
        tl.TextColor3 = Color3.new(0,1,0)
        tl.TextScaled = true
        hpTags[plr] = {bb=bb, hum=char:WaitForChild("Humanoid"), tl=tl}
    end)
end

for _,p in ipairs(Players:GetPlayers()) do addESP(p) end
Players.PlayerAdded:Connect(addESP)

---------------- LOOPS ----------------
UserInputService.InputBegan:Connect(function(i, chat)
    if chat then return end
    -- Aimbot Detection
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = true
        lockedTarget = getClosest()
    end
    -- Fake Lag Keybind (Z)
    if i.KeyCode == Settings.LagBind then
        Settings.FakeLag = not Settings.FakeLag
        settings().Network.IncomingReplicationLag = Settings.FakeLag and 1000 or 0
        Rayfield:Notify({Title = "Fake Lag", Content = Settings.FakeLag and "ON (Địch sẽ đứng im)" or "OFF", Duration = 2})
    end
end)

UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = false
        lockedTarget = nil
    end
end)

RunService.RenderStepped:Connect(function()
    fov_circle.Visible = Settings.AimFOV
    
    -- Aimbot Hard Lock
    if Settings.AimBot and aiming and lockedTarget and lockedTarget.Character and lockedTarget.Character:FindFirstChild("Head") then
        Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, lockedTarget.Character.Head.Position), Settings.HardLock)
    end

    -- Visuals Update
    for p, h in pairs(highlights) do h.Enabled = Settings.ESP end
    for p, t in pairs(hpTags) do
        t.bb.Enabled = Settings.HP
        if Settings.HP then t.tl.Text = math.floor(t.hum.Health).." HP" end
    end
    
    -- Box ESP Update
    for p, box in pairs(boxes) do
        if Settings.Box and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local pos, onscreen = Camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
            if onscreen then
                local size = 2000 / pos.Z
                box.Size = Vector2.new(size, size * 1.5)
                box.Position = Vector2.new(pos.X - size/2, pos.Y - (size*1.5)/2)
                box.Visible = true
            else box.Visible = false end
        else box.Visible = false end
    end
end)
