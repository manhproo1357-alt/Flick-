local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "ULTRA HACK MENU",
   LoadingTitle = "Initializing Systems...",
   LoadingSubtitle = "by Gemini AI",
   ConfigurationSaving = { Enabled = false }
})

---------------- SERVICES ----------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

---------------- VARIABLES ----------------
local Settings = {
    AimBot = false,
    HardLock = 0.8, -- Độ cứng của aim (0.1 -> 1.0)
    AimFOV = 200,
    ShowFOV = false,
    BoxESP = false,
    FakeLag = false,
    TeleKey = Enum.KeyCode.T,
    LagKey = Enum.KeyCode.Z
}

---------------- TABS ----------------
local MainTab = Window:CreateTab("Combat", 4483362458)
local ESPTab = Window:CreateTab("Visuals", 4483345998)
local MiscTab = Window:CreateTab("Exploits", 4483362458)

---------------- COMBAT (AIMBOT CỨNG) ----------------
MainTab:CreateToggle({
   Name = "Aimbot Hard Lock",
   CurrentValue = false,
   Callback = function(v) Settings.AimBot = v end,
})

MainTab:CreateSlider({
   Name = "Aim Smoothness (Thấp = Cứng)",
   Range = {0, 1},
   Increment = 0.1,
   CurrentValue = 0.8,
   Callback = function(v) Settings.HardLock = v end,
})

---------------- VISUALS (BOX + HIGHLIGHT) ----------------
ESPTab:CreateToggle({
   Name = "Box ESP (2D)",
   CurrentValue = false,
   Callback = function(v) Settings.BoxESP = v end,
})

ESPTab:CreateToggle({
   Name = "Show FOV Circle",
   CurrentValue = false,
   Callback = function(v) Settings.ShowFOV = v end,
})

---------------- EXPLOITS (LAG + TELE) ----------------
MiscTab:CreateSection("Fake Lag (Chặn Packet)")
MiscTab:CreateToggle({
    Name = "Fake Lag / Kill Aura (Z)",
    CurrentValue = false,
    Callback = function(v) 
        Settings.FakeLag = v
        if v then settings().Network.IncomingReplicationLag = 1000 -- Max lag
        else settings().Network.IncomingReplicationLag = 0 end
    end,
})

MiscTab:CreateKeybind({
   Name = "Fake Lag Bind",
   CurrentKey = "Z",
   HoldToInteract = false,
   Callback = function() 
       Settings.FakeLag = not Settings.FakeLag
       settings().Network.IncomingReplicationLag = Settings.FakeLag and 1000 or 0
       Rayfield:Notify({Title = "Fake Lag", Content = Settings.FakeLag and "ON" or "OFF", Duration = 1})
   end,
})

MiscTab:CreateSection("Teleport")
MiscTab:CreateKeybind({
   Name = "Teleport to Closest Player",
   CurrentKey = "T",
   Callback = function()
        local target = getClosest()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
        end
   end,
})

---------------- FUNCTIONS ----------------
function getClosest()
    local closest, dist = nil, math.huge
    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
            local pos, onscreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
            if onscreen then
                local mag = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                if mag < dist and mag < Settings.AimFOV then
                    dist = mag
                    closest = p
                end
            end
        end
    end
    return closest
end

-- BOX ESP LOGIC
local function createBox()
    local box = Drawing.new("Square")
    box.Visible = false
    box.Color = Color3.fromRGB(255, 0, 0)
    box.Thickness = 2
    box.Transparency = 1
    box.Filled = false
    return box
end

local boxes = {}
Players.PlayerAdded:Connect(function(p) boxes[p] = createBox() end)
for _,p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then boxes[p] = createBox() end end

---------------- MAIN LOOP ----------------
RunService.RenderStepped:Connect(function()
    -- AimBot Hard Lock
    if Settings.AimBot and (UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) then
        local target = getClosest()
        if target and target.Character and target.Character:FindFirstChild("Head") then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, target.Character.Head.Position), Settings.HardLock)
        end
    end

    -- BOX ESP Update
    for p, box in pairs(boxes) do
        if Settings.BoxESP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local pos, onscreen = Camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
            if onscreen then
                local size = 1000 / pos.Z -- Scale box theo khoảng cách
                box.Size = Vector2.new(size, size * 1.5)
                box.Position = Vector2.new(pos.X - size/2, pos.Y - (size * 1.5)/2)
                box.Visible = true
            else box.Visible = false end
        else box.Visible = false end
    end
end)

Rayfield:Notify({Title = "Ready", Content = "Z: Fake Lag | T: Teleport", Duration = 5})
