-- Services
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local UserInputService = game:GetService("UserInputService")

-- GUI utama
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.CoreGui
ScreenGui.ResetOnSpawn = false

-- Toggle button (On/Off)
local ToggleButton = Instance.new("TextButton")
ToggleButton.Parent = ScreenGui
ToggleButton.Size = UDim2.new(0, 60, 0, 60)
ToggleButton.Position = UDim2.new(0.1, 0, 0.3, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Text = "Off"
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.TextSize = 20
ToggleButton.TextScaled = true
ToggleButton.BorderSizePixel = 0
ToggleButton.AutoButtonColor = true
ToggleButton.ZIndex = 10

-- Biar jadi lingkaran
local corner = Instance.new("UICorner", ToggleButton)
corner.CornerRadius = UDim.new(1, 0)

-- Konfirmasi pop-up
local PopupFrame = Instance.new("Frame")
PopupFrame.Parent = ScreenGui
PopupFrame.Size = UDim2.new(0, 200, 0, 100)
PopupFrame.Position = UDim2.new(0.5, -100, 0.5, -50)
PopupFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
PopupFrame.Visible = false
PopupFrame.ZIndex = 20

local popupCorner = Instance.new("UICorner", PopupFrame)
popupCorner.CornerRadius = UDim.new(0.1, 0)

local ConfirmBtn = Instance.new("TextButton")
ConfirmBtn.Parent = PopupFrame
ConfirmBtn.Size = UDim2.new(0.45, 0, 0.4, 0)
ConfirmBtn.Position = UDim2.new(0.05, 0, 0.5, 0)
ConfirmBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
ConfirmBtn.Text = "Confirm"
ConfirmBtn.TextColor3 = Color3.fromRGB(255,255,255)
ConfirmBtn.Font = Enum.Font.GothamBold
ConfirmBtn.TextScaled = true

local CancelBtn = Instance.new("TextButton")
CancelBtn.Parent = PopupFrame
CancelBtn.Size = UDim2.new(0.45, 0, 0.4, 0)
CancelBtn.Position = UDim2.new(0.5, 0, 0.5, 0)
CancelBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
CancelBtn.Text = "Cancel"
CancelBtn.TextColor3 = Color3.fromRGB(255,255,255)
CancelBtn.Font = Enum.Font.GothamBold
CancelBtn.TextScaled = true

-- Logic toggle
local enabled = false
ToggleButton.MouseButton1Click:Connect(function()
	enabled = not enabled
	if enabled then
		ToggleButton.Text = "On"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
	else
		ToggleButton.Text = "Off"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
	end
end)

-- Posisi target klik
local targetPosition = nil

-- ClickTP with confirm
Mouse.Button1Down:Connect(function()
	if enabled and Mouse.Target then
		targetPosition = Mouse.Hit.p
		PopupFrame.Visible = true
	end
end)

-- Tombol Confirm
ConfirmBtn.MouseButton1Click:Connect(function()
	if targetPosition then
		local char = LocalPlayer.Character
		if char and char:FindFirstChild("HumanoidRootPart") then
			char:MoveTo(targetPosition)
		end
	end
	PopupFrame.Visible = false
end)

-- Tombol Cancel
CancelBtn.MouseButton1Click:Connect(function()
	PopupFrame.Visible = false
end)

-- Kalau klik tombol lain di layar, pop-up juga ilang
UserInputService.InputBegan:Connect(function(input, gp)
	if not gp and PopupFrame.Visible then
		if input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if not (ConfirmBtn:IsFocused() or CancelBtn:IsFocused()) then
				PopupFrame.Visible = false
			end
		end
	end
end)

-- Biar tombol toggle bisa digerakin (drag)
local dragging, dragInput, dragStart, startPos
local function update(input)
	local delta = input.Position - dragStart
	ToggleButton.Position = UDim2.new(
		startPos.X.Scale,
		startPos.X.Offset + delta.X,
		startPos.Y.Scale,
		startPos.Y.Offset + delta.Y
	)
end

ToggleButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = ToggleButton.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

ToggleButton.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		update(input)
	end
end)
