--// Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer

--// Remotes
local TadpoleRF = ReplicatedStorage
	:WaitForChild("TadpoleShopComms")
	:WaitForChild("RF")
	:WaitForChild("OnPurchaseItem")

local GearRF = ReplicatedStorage
	:WaitForChild("GearShopComms")
	:WaitForChild("RF")
	:WaitForChild("OnPurchaseItem")

--// Items
local tadpoleItems = {
	{"Archangel Tadpole", "Archangel Frog"},
	{"Jester Tadpole", "Jester Frog"},
	{"Bunblossom Tadpole", "Bunblossom Frog"},
	{"Moltrix Tadpole", "Mortix Toad"},
	{"Arcana Tadpole", "Arcana Toad"},
	{"Runesage Tadpole", "Runesage Frog"},
}

local gearItems = {
	"Cherubbit",
	"Asterveil Catalyst",
	"Pondmother's Phial",
	"Runechime Pillar",
	"Swamp Soother",
	"Azureleaf Pad",
	"Emberleaf Pad",
	"Dripleaf Pad"
}

--// States
local AutoBuyEnabled = false
local AntiAFKEnabled = false

----------------------------------------------------------------
-- UI
----------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
ScreenGui.Name = "FrogAutoBuyUI"
ScreenGui.ResetOnSpawn = false

local Main = Instance.new("Frame", ScreenGui)
Main.Size = UDim2.fromScale(0.34, 0.47)
Main.Position = UDim2.new(1.2, 0, 0.26, 0) -- start offscreen
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Main.BackgroundTransparency = 0.1
Main.Active = true
Main.Draggable = true
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 22)
Instance.new("UIStroke", Main).Color = Color3.fromRGB(130, 180, 255)
Instance.new("UIStroke", Main).Thickness = 1.5
Instance.new("UIStroke", Main).Transparency = 0.2

--// Title
local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1, 0, 0.18, 0)
Title.BackgroundTransparency = 1
Title.Text = "🐸 Frog Pond Auto Buyer"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.TextColor3 = Color3.fromRGB(220, 235, 255)
local Gradient = Instance.new("UIGradient", Title)
Gradient.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 170, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 120, 255))
}

--// Helper for toggles
local function createToggle(text, yPos)
	local btn = Instance.new("TextButton", Main)
	btn.Size = UDim2.fromScale(0.7, 0.16)
	btn.Position = UDim2.fromScale(0.15, yPos)
	btn.Text = text .. ": OFF"
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 16
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 16)
	return btn
end

local AutoBuyToggle = createToggle("AUTO BUY", 0.33)
local AntiAFKToggle = createToggle("ANTI AFK", 0.52)

--// Status
local Status = Instance.new("TextLabel", Main)
Status.Size = UDim2.fromScale(1, 0.1)
Status.Position = UDim2.fromScale(0, 0.75)
Status.BackgroundTransparency = 1
Status.Text = "Status: Idle"
Status.Font = Enum.Font.Gotham
Status.TextSize = 14
Status.TextColor3 = Color3.fromRGB(170, 190, 220)

--// Credits (rainbow)
local Credits = Instance.new("TextLabel", Main)
Credits.Size = UDim2.fromScale(1, 0.08)
Credits.Position = UDim2.fromScale(0, 0.88)
Credits.BackgroundTransparency = 1
Credits.Text = "Created By Alas.M"
Credits.Font = Enum.Font.GothamBold
Credits.TextSize = 13
Credits.TextStrokeTransparency = 0.7
Credits.TextXAlignment = Enum.TextXAlignment.Center

task.spawn(function()
	local hue = 0
	while true do
		hue = (hue + 0.005) % 1
		Credits.TextColor3 = Color3.fromHSV(hue, 1, 1)
		task.wait(0.03)
	end
end)

--// Tween helper
local function tweenColor(obj, color)
	TweenService:Create(
		obj,
		TweenInfo.new(0.25, Enum.EasingStyle.Quad),
		{BackgroundColor3 = color}
	):Play()
end

----------------------------------------------------------------
-- Toggle Logic
----------------------------------------------------------------
AutoBuyToggle.MouseButton1Click:Connect(function()
	AutoBuyEnabled = not AutoBuyEnabled
	if AutoBuyEnabled then
		AutoBuyToggle.Text = "AUTO BUY: ON"
		Status.Text = "Status: Auto buying..."
		tweenColor(AutoBuyToggle, Color3.fromRGB(90, 200, 140))
	else
		AutoBuyToggle.Text = "AUTO BUY: OFF"
		Status.Text = "Status: Idle"
		tweenColor(AutoBuyToggle, Color3.fromRGB(60, 60, 70))
	end
end)

AntiAFKToggle.MouseButton1Click:Connect(function()
	AntiAFKEnabled = not AntiAFKEnabled
	if AntiAFKEnabled then
		AntiAFKToggle.Text = "ANTI AFK: ON"
		tweenColor(AntiAFKToggle, Color3.fromRGB(100, 170, 255))
	else
		AntiAFKToggle.Text = "ANTI AFK: OFF"
		tweenColor(AntiAFKToggle, Color3.fromRGB(60, 60, 70))
	end
end)

----------------------------------------------------------------
-- Instant Auto Buy Loop
----------------------------------------------------------------
task.spawn(function()
	while true do
		if AutoBuyEnabled then
			-- Buy all tadpoles instantly
			for _, pair in ipairs(tadpoleItems) do
				pcall(function()
					TadpoleRF:InvokeServer(unpack(pair))
				end)
			end

			-- Buy all gears instantly
			for _, item in ipairs(gearItems) do
				pcall(function()
					GearRF:InvokeServer(item)
				end)
			end
		end
		task.wait(0.1) -- tiny delay to prevent freezing
	end
end)

----------------------------------------------------------------
-- Anti AFK Loop
----------------------------------------------------------------
task.spawn(function()
	while task.wait(30) do
		if AntiAFKEnabled then
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end
	end
end)

----------------------------------------------------------------
-- Show / Hide UI Button
----------------------------------------------------------------
local ToggleGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
ToggleGui.Name = "FrogUIToggle"
ToggleGui.ResetOnSpawn = false

local ToggleBtn = Instance.new("TextButton", ToggleGui)
ToggleBtn.Size = UDim2.fromScale(0.12, 0.08)
ToggleBtn.Position = UDim2.fromScale(0.02, 0.45)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
ToggleBtn.Text = "OPEN 🐸"
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 14
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Active = true
ToggleBtn.Draggable = true
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 18)
Instance.new("UIStroke", ToggleBtn).Color = Color3.fromRGB(120, 170, 255)

local HiddenPos = UDim2.new(1.2, 0, 0.26, 0)
local VisiblePos = UDim2.new(0.33, 0, 0.26, 0)
local UIVisible = false

ToggleBtn.MouseButton1Click:Connect(function()
	UIVisible = not UIVisible
	if UIVisible then
		ToggleBtn.Text = "CLOSE ❌"
		TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = VisiblePos}):Play()
	else
		ToggleBtn.Text = "OPEN 🐸"
		TweenService:Create(Main, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position = HiddenPos}):Play()
	end
end)
