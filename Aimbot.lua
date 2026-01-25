-- Xóa các bản Rayfield cũ để tránh lỗi
local Rayfield = loadstring(game:HttpGet('https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua'))()

local Window = Rayfield:CreateWindow({
    Name = "Fps Game",
    LoadingTitle = "Đang Bypass....",
    LoadingSubtitle = "by Mika",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false -- Tắt key để menu hiện luôn
})

-- Ép buộc Menu hiện lên ngay khi script chạy
Window:AddToConfig("MenuVisible", true)

---------------- SERVICES ----------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

---------------- SETTINGS ----------------
local Settings = {
    ESP = false,
    HP = false,
    Box = false,
    AimBot = false,
    AimFOV = false,
    HardLock = 0.8,
    FakeLag = false
}

local AIM_RADIUS = 250
local aiming = false
local lockedTarget = nil

---------------- TABS ----------------
local MainTab = Window:CreateTab("Main", 4483362458)
local VisualTab = Window:CreateTab("Visuals", 4483345998)

---------------- COMBAT ----------------
MainTab:CreateToggle({
    Name = "Aimbot Hard Lock",
    CurrentValue = false,
    Callback = function(v) Settings.AimBot = v end,
})

MainTab:CreateSlider({
    Name = "Độ ghim (Hardness)",
    Range = {0.1, 1},
    Increment = 0.1,
    CurrentValue = 0.8,
    Callback = function(v) Settings.HardLock = v end,
})

MainTab:CreateKeybind({
    Name = "Fake Lag (F)",
    CurrentKey = "E",
    Callback = function()
        Settings.FakeLag = not Settings.FakeLag
        settings().Network.IncomingReplicationLag = Settings.FakeLag and 1000 or 0
        Rayfield:Notify({Title = "Fake Lag", Content = Settings.FakeLag and "Bật" or "Tắt"})
    end,
})

MainTab:CreateKeybind({
    Name = "Teleport to Closest (E)",
    CurrentKey = "E",
    Callback = function()
        local target = getClosest()
        if target and target.Character then
            LocalPlayer.Character:MoveTo(target.Character.Head.Position)
        end
    end,
})

---------------- VISUALS ----------------
VisualTab:CreateToggle({
    Name = "Box ESP",
    CurrentValue = false,
    Callback = function(v) Settings.Box = v end,
})

VisualTab:CreateToggle({
    Name = "Highlight ESP",
    CurrentValue = false,
    Callback = function(v) Settings.ESP = v end,
})

VisualTab:CreateToggle({
    Name = "Health Text",
    CurrentValue = false,
    Callback = function(v) Settings.HP = v end,
})

VisualTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = false,
    Callback = function(v) Settings.AimFOV = v end,
})

---------------- LOGIC (GIỮ Y HỆT BẢN THỦ CÔNG) ----------------
function getClosest()
    local closest, dist = nil, AIM_RADIUS
    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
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
    return closest
end

-- Vẽ FOV (Dùng Drawing API cho chuyên nghiệp)
local circle = Drawing.new("Circle")
circle.Transparency = 1
circle.Thickness = 2
circle.Color = Color3.fromRGB(0, 255, 0)
circle.Filled = false

-- ESP & Boxes
local boxes = {}
local function createBox()
    local b = Drawing.new("Square")
    b.Thickness = 1
    b.Color = Color3.new(1,0,0)
    b.Filled = false
    return b
end

RunService.RenderStepped:Connect(function()
    -- FOV Circle
    circle.Visible = Settings.AimFOV
    circle.Radius = AIM_RADIUS
    circle.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    -- Aimbot
    if Settings.AimBot and aiming and lockedTarget and lockedTarget.Character then
        local head = lockedTarget.Character:FindFirstChild("Head")
        if head then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, head.Position), Settings.HardLock)
        end
    end

    -- ESP & Boxes
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            -- Highlight & HP y hệt bản cũ của bạn
            local high = p.Character:FindFirstChildOfClass("Highlight")
            if high then high.Enabled = Settings.ESP end
            
            -- Box logic
            if Settings.Box then
                if not boxes[p] then boxes[p] = createBox() end
                local root = p.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    local pos, onscreen = Camera:WorldToViewportPoint(root.Position)
                    if onscreen then
                        local size = 2000 / pos.Z
                        boxes[p].Size = Vector2.new(size, size * 1.5)
                        boxes[p].Position = Vector2.new(pos.X - size/2, pos.Y - (size*1.5)/2)
                        boxes[p].Visible = true
                    else boxes[p].Visible = false end
                end
            elseif boxes[p] then boxes[p].Visible = false end
        end
    end
end)

UserInputService.InputBegan:Connect(function(i, chat)
    if chat then return end
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = true
        lockedTarget = getClosest()
    end
end)

UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = false
        lockedTarget = nil
    end
end)

Rayfield:Notify({Title = "Thành công!", Content = "Menu đã sẵn sàng. Phím đóng/mở mặc định là RightCtrl.", Duration = 5})
