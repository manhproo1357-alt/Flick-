==================================================

-- VISUAL MENU + ESP + HP + AIM FOV + AIMBOT (POV LOCK)

--==================================================



---------------- SERVICES ----------------

local Players = game:GetService("Players")

local RunService = game:GetService("RunService")

local CoreGui = game:GetService("CoreGui")

local UserInputService = game:GetService("UserInputService")



local LocalPlayer = Players.LocalPlayer

local Camera = workspace.CurrentCamera



---------------- GUI ----------------

local gui = Instance.new("ScreenGui", CoreGui)

gui.Name = "VisualMenu"

gui.ResetOnSpawn = false



local openBtn = Instance.new("TextButton", gui)

openBtn.Size = UDim2.fromOffset(48,48)

openBtn.Position = UDim2.fromOffset(20,220)

openBtn.Text = "≡"

openBtn.TextScaled = true

openBtn.BackgroundColor3 = Color3.fromRGB(30,30,30)

openBtn.TextColor3 = Color3.new(1,1,1)

openBtn.Active, openBtn.Draggable = true, true



local menu = Instance.new("Frame", gui)

menu.Size = UDim2.fromOffset(220,240)

menu.Position = UDim2.fromOffset(90,180)

menu.BackgroundColor3 = Color3.fromRGB(20,20,20)

menu.Visible = false

menu.Active, menu.Draggable = true, true



local title = Instance.new("TextLabel", menu)

title.Size = UDim2.fromOffset(220,28)

title.Text = "VISUAL MENU"

title.TextScaled = true

title.TextColor3 = Color3.new(1,1,1)

title.BackgroundColor3 = Color3.fromRGB(40,40,40)



local function toggleBtn(text, y)

local b = Instance.new("TextButton", menu)

b.Size = UDim2.fromOffset(200,28)

b.Position = UDim2.fromOffset(10,y)

b.BackgroundColor3 = Color3.fromRGB(60,60,60)

b.TextColor3 = Color3.new(1,1,1)

b.TextScaled = true

local on = false

b.Text = text..": OFF"

b.MouseButton1Click:Connect(function()

on = not on

b.Text = text..(on and ": ON" or ": OFF")

end)

return function() return on end

end



local ESP_ON    = toggleBtn("ESP", 40)

local HP_ON     = toggleBtn("HP", 74)

local AIMFOV_ON = toggleBtn("AIM FOV", 108)

local AIMBOT_ON = toggleBtn("AIMBOT", 142)



openBtn.MouseButton1Click:Connect(function()

menu.Visible = not menu.Visible

end)



---------------- AIM FOV ----------------

local fov = Instance.new("Frame", gui)

fov.AnchorPoint = Vector2.new(0.5,0.5)

fov.Position = UDim2.fromScale(0.5,0.5)

fov.Size = UDim2.fromOffset(250,250)

fov.BackgroundTransparency = 1

fov.Visible = false



local stroke = Instance.new("UIStroke", fov)

stroke.Thickness = 2

stroke.Color = Color3.fromRGB(0,255,0)



local corner = Instance.new("UICorner", fov)

corner.CornerRadius = UDim.new(1,0)



---------------- ESP + HP ----------------

local highlights = {}

local hpTags = {}



local function addESP(plr)

if plr == LocalPlayer then return end

plr.CharacterAdded:Connect(function(char)

task.wait(0.4)

local hum = char:FindFirstChildOfClass("Humanoid")

local head = char:FindFirstChild("Head")

if hum and head then

local h = Instance.new("Highlight", char)

h.FillTransparency = 1

h.OutlineColor = Color3.fromRGB(255,0,0)

h.Enabled = false

highlights[plr] = h



local bb = Instance.new("BillboardGui", head)

bb.Size = UDim2.fromOffset(70,20)

bb.StudsOffset = Vector3.new(0,2.3,0)

bb.AlwaysOnTop = true

bb.Enabled = false



local tl = Instance.new("TextLabel", bb)

tl.Size = UDim2.fromScale(1,1)

tl.BackgroundTransparency = 1

tl.TextColor3 = Color3.new(0,1,0)

tl.TextScaled = true



hpTags[plr] = {bb=bb, hum=hum, tl=tl}

end

end)

end



for _,p in ipairs(Players:GetPlayers()) do addESP(p) end

Players.PlayerAdded:Connect(addESP)



---------------- ESP LOOP ----------------

RunService.RenderStepped:Connect(function()

fov.Visible = AIMFOV_ON()



for _,h in pairs(highlights) do

h.Enabled = ESP_ON()

end



for _,t in pairs(hpTags) do

if HP_ON() then

t.bb.Enabled = true

t.tl.Text = math.floor(t.hum.Health).." / "..math.floor(t.hum.MaxHealth)

else

t.bb.Enabled = false

end

end

end)



--==================================================

-- AIMBOT (LOCK POV + LEFT & RIGHT CLICK)

--==================================================



local mouse = LocalPlayer:GetMouse()

local lockedTarget = nil

local aiming = false

local AIM_RADIUS = 250



local function getClosest()

local closest, dist = nil, math.huge

for _,p in ipairs(Players:GetPlayers()) do

if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then

local hum = p.Character:FindFirstChildOfClass("Humanoid")

if hum and hum.Health > 0 then

local pos, onscreen = Camera:WorldToViewportPoint(p.Character.Head.Position)

if onscreen then

local mag = (Vector2.new(pos.X,pos.Y) - Vector2.new(mouse.X,mouse.Y)).Magnitude

if mag < dist and mag < AIM_RADIUS then

dist = mag

closest = p

end

end

end

end

end

return closest

end



UserInputService.InputBegan:Connect(function(i)

if not AIMBOT_ON() then return end

if i.UserInputType == Enum.UserInputType.MouseButton1

or i.UserInputType == Enum.UserInputType.MouseButton2 then

aiming = true

if not lockedTarget then

lockedTarget = getClosest()

end

end

end)



UserInputService.InputEnded:Connect(function(i)

if i.UserInputType == Enum.UserInputType.MouseButton1

or i.UserInputType == Enum.UserInputType.MouseButton2 then

aiming = false

lockedTarget = nil

end

end)



RunService.RenderStepped:Connect(function()

if not AIMBOT_ON() then return end

if aiming and lockedTarget

and lockedTarget.Character

and lockedTarget.Character:FindFirstChild("Head") then



local headPos = lockedTarget.Character.Head.Position

Camera.CFrame = Camera.CFrame:Lerp(

CFrame.new(Camera.CFrame.Position, headPos),

0.35 -- độ ghim (0.5 = gắt hơn)

)

end

end)
