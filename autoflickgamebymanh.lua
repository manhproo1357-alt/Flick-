--==============================--
--   AUTO FLICK + WALL RAY     --
--==============================--

-- Services
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

--================ SETTINGS =================--
local FLICK_TIME = 0.2      -- thời gian xoay màn
local JUMP_DELAY = 0.15     -- GIỮ NGUYÊN thời gian nhảy
local LOOP_DELAY = 0.3      -- delay mỗi vòng auto

local autoFlick = false
local wallhopRay = true

--================ GUI =================--
local gui = Instance.new("ScreenGui", player.PlayerGui)

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0.2,0,0.18,0)
frame.Position = UDim2.new(0.4,0,0.4,0)
frame.BackgroundColor3 = Color3.fromRGB(30,30,30)
frame.BackgroundTransparency = 0.2
frame.Active = true
frame.Draggable = true

local toggleBtn = Instance.new("TextButton", frame)
toggleBtn.Size = UDim2.new(0.9,0,0.4,0)
toggleBtn.Position = UDim2.new(0.05,0,0.1,0)
toggleBtn.Text = "Auto Flick: OFF (Q)"
toggleBtn.TextScaled = true
toggleBtn.BackgroundColor3 = Color3.fromRGB(50,50,50)
toggleBtn.TextColor3 = Color3.new(1,1,1)

local modeLabel = Instance.new("TextLabel", frame)
modeLabel.Size = UDim2.new(0.9,0,0.3,0)
modeLabel.Position = UDim2.new(0.05,0,0.6,0)
modeLabel.Text = "Wallhop: Ray"
modeLabel.TextScaled = true
modeLabel.BackgroundTransparency = 1
modeLabel.TextColor3 = Color3.new(1,1,1)

--================ FLICK =================--
local function flick()
	local old = camera.CFrame
	camera.CFrame = old * CFrame.Angles(0, math.rad(90), 0)
	task.wait(FLICK_TIME)
	camera.CFrame = old
end

--================ AUTO LOOP =================--
task.spawn(function()
	while true do
		task.wait(LOOP_DELAY)
		if autoFlick and wallhopRay then
			local char = player.Character
			if not char then continue end

			local hum = char:FindFirstChild("Humanoid")
			local root = char:FindFirstChild("HumanoidRootPart")
			if not hum or not root then continue end

			local ray = Ray.new(root.Position, root.CFrame.LookVector * 5)
			local hit = workspace:FindPartOnRayWithIgnoreList(ray, {char})

			if hit and hit.Position.Y > root.Position.Y then
				hum.Jump = true
				task.wait(JUMP_DELAY)
				flick()
			end
		end
	end
end)

--================ TOGGLE =================--
local function toggleAuto()
	autoFlick = not autoFlick
	toggleBtn.Text = "Auto Flick: " .. (autoFlick and "ON (Q)" or "OFF (Q)")
end

toggleBtn.MouseButton1Click:Connect(toggleAuto)

UIS.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.Q then
		toggleAuto()
	end
end)
