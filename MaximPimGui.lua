--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- Variables for dragging
local isDragging = false
local dragStartPosition = Vector2.new()
local menuStartPosition = Vector2.new()

-- Constants for UI state
local MINIMIZED_SIZE = UDim2.new(0, 250, 0, 30)
local FULL_SIZE = UDim2.new(0, 250, 0, 490) -- Increased size to fit new buttons
local isMinimized = false

-- NoClip variables
local noClipEnabled = false
local noClipSpeed = 50 -- Initial speed
local maxNoClipSpeed = 200
local minNoClipSpeed = 10
local isNoclipFrameConnection = nil

-- Spin variables
local isSpinning = false
local currentSpinVelocity = nil
local spinTween = nil
local spinRenderStepConnection = nil

-- Interact variables
local interactEnabled = false
local originalPrompts = {} -- Store original properties here

-- Speedhack variables
local speedhackEnabled = false
local speedhackConnection = nil
local currentSpeed = 16
local maxSpeed = 200
local minSpeed = 16

-- Create the ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CustomMenuGui"
screenGui.Parent = localPlayer.PlayerGui

-- Create the main MenuFrame
local menuFrame = Instance.new("Frame")
menuFrame.Name = "MenuFrame"
menuFrame.Size = FULL_SIZE
menuFrame.Position = UDim2.new(0.5, -125, 0.5, -245)
menuFrame.BackgroundColor3 = Color3.new(0.15, 0.08, 0.3) -- Darker purple
menuFrame.BorderSizePixel = 0
menuFrame.Parent = screenGui

-- Create UICorner for rounded edges on the MenuFrame
local menuCorner = Instance.new("UICorner")
menuCorner.CornerRadius = UDim.new(0, 10)
menuCorner.Parent = menuFrame

-- Create the DragBar
local dragBar = Instance.new("Frame")
dragBar.Name = "DragBar"
dragBar.Size = UDim2.new(1, 0, 0, 30)
dragBar.BackgroundColor3 = Color3.new(0.1, 0.05, 0.2) -- Even darker
dragBar.BorderSizePixel = 0
dragBar.Parent = menuFrame

-- Create UICorner for rounded edges on the DragBar (top corners only)
local dragCorner = Instance.new("UICorner")
dragCorner.CornerRadius = UDim.new(0, 10)
dragCorner.Parent = dragBar

-- Create a UIListLayout to organize the buttons and label
local headerLayout = Instance.new("UIListLayout")
headerLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
headerLayout.VerticalAlignment = Enum.VerticalAlignment.Center
headerLayout.FillDirection = Enum.FillDirection.Horizontal
headerLayout.Padding = UDim.new(0, 5)
headerLayout.Parent = dragBar

-- Create the MaximPim label
local maximPimLabel = Instance.new("TextLabel")
maximPimLabel.Name = "MaximPimLabel"
maximPimLabel.Size = UDim2.new(0, 100, 1, 0)
maximPimLabel.BackgroundColor3 = Color3.new(0, 0, 0)
maximPimLabel.BackgroundTransparency = 1
maximPimLabel.Text = "MaximPim"
maximPimLabel.Font = Enum.Font.Code
maximPimLabel.TextColor3 = Color3.new(1, 1, 1)
maximPimLabel.TextScaled = true
maximPimLabel.Parent = dragBar

-- Create the Minimize Button
local minimizeButton = Instance.new("TextButton")
minimizeButton.Name = "MinimizeButton"
minimizeButton.Size = UDim2.new(0, 30, 1, 0)
minimizeButton.BackgroundColor3 = Color3.new(0, 0, 0)
minimizeButton.BackgroundTransparency = 1
minimizeButton.Text = "▲"
minimizeButton.Font = Enum.Font.SourceSans
minimizeButton.TextColor3 = Color3.new(1, 1, 1)
minimizeButton.TextScaled = true
minimizeButton.Parent = dragBar

-- Create the Close Button
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 30, 1, 0)
closeButton.BackgroundColor3 = Color3.new(0, 0, 0)
closeButton.BackgroundTransparency = 1
closeButton.Text = "✖"
closeButton.Font = Enum.Font.SourceSans
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.TextScaled = true
closeButton.Parent = dragBar

-- Create the ContentFrame
local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, 0, 1, -30)
contentFrame.Position = UDim2.new(0, 0, 0, 30)
contentFrame.BackgroundColor3 = Color3.new(0.15, 0.08, 0.3) -- Same as MenuFrame
contentFrame.BorderSizePixel = 0
contentFrame.Parent = menuFrame

-- Create a UIListLayout for the content buttons
local contentLayout = Instance.new("UIListLayout")
contentLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
contentLayout.VerticalAlignment = Enum.VerticalAlignment.Top
contentLayout.FillDirection = Enum.FillDirection.Vertical
contentLayout.Padding = UDim.new(0, 10)
contentLayout.Parent = contentFrame

-- Create a frame for NoClip speed buttons
local noClipSpeedFrame = Instance.new("Frame")
noClipSpeedFrame.Name = "NoClipSpeedFrame"
noClipSpeedFrame.Size = UDim2.new(1, 0, 0, 30)
noClipSpeedFrame.BackgroundColor3 = Color3.new(0.15, 0.08, 0.3)
noClipSpeedFrame.BackgroundTransparency = 1
noClipSpeedFrame.BorderSizePixel = 0
noClipSpeedFrame.Parent = contentFrame

-- Create a UIListLayout for NoClip speed buttons
local noClipSpeedLayout = Instance.new("UIListLayout")
noClipSpeedLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
noClipSpeedLayout.VerticalAlignment = Enum.VerticalAlignment.Center
noClipSpeedLayout.FillDirection = Enum.FillDirection.Horizontal
noClipSpeedLayout.Padding = UDim.new(0, 5)
noClipSpeedLayout.Parent = noClipSpeedFrame

-- Create Decrease NoClip Speed button
local decreaseButton = Instance.new("TextButton")
decreaseButton.Name = "DecreaseSpeedButton"
decreaseButton.Size = UDim2.new(0, 30, 0, 30)
decreaseButton.BackgroundColor3 = Color3.new(0.5, 0, 0) -- Dark red color
decreaseButton.Text = "-"
decreaseButton.Font = Enum.Font.SourceSans
decreaseButton.TextColor3 = Color3.new(1, 1, 1)
decreaseButton.TextScaled = true
decreaseButton.Parent = noClipSpeedFrame

-- Create UICorner for rounded corners
local decCorner = Instance.new("UICorner")
decCorner.CornerRadius = UDim.new(0, 5)
decCorner.Parent = decreaseButton

-- Create Increase NoClip Speed button
local increaseButton = Instance.new("TextButton")
increaseButton.Name = "IncreaseSpeedButton"
increaseButton.Size = UDim2.new(0, 30, 0, 30)
increaseButton.BackgroundColor3 = Color3.new(0, 0.5, 0) -- Dark green color
increaseButton.Text = "+"
increaseButton.Font = Enum.Font.SourceSans
increaseButton.TextColor3 = Color3.new(1, 1, 1)
increaseButton.TextScaled = true
increaseButton.Parent = noClipSpeedFrame

-- Create UICorner for rounded corners
local incCorner = Instance.new("UICorner")
incCorner.CornerRadius = UDim.new(0, 5)
incCorner.Parent = increaseButton

-- Create NoClip button
local noClipButton = Instance.new("TextButton")
noClipButton.Name = "NoClipButton"
noClipButton.Size = UDim2.new(1, -10, 0, 30)
noClipButton.BackgroundColor3 = Color3.new(0.1, 0.3, 0.5)
noClipButton.Text = "NoClip (" .. tostring(noClipSpeed) .. ")"
noClipButton.Font = Enum.Font.SourceSans
noClipButton.TextColor3 = Color3.new(1, 1, 1)
noClipButton.TextScaled = true
noClipButton.Parent = contentFrame

-- Create UICorner for rounded corners
local noclipCorner = Instance.new("UICorner")
noclipCorner.CornerRadius = UDim.new(0, 5)
noclipCorner.Parent = noClipButton

-- Create Spin button
local spinButton = Instance.new("TextButton")
spinButton.Name = "SpinButton"
spinButton.Size = UDim2.new(1, -10, 0, 30)
spinButton.BackgroundColor3 = Color3.new(0.4, 0.1, 0.4)
spinButton.Text = "Spin"
spinButton.Font = Enum.Font.SourceSans
spinButton.TextColor3 = Color3.new(1, 1, 1)
spinButton.TextScaled = true
spinButton.Parent = contentFrame

-- Create UICorner for rounded corners
local spinCorner = Instance.new("UICorner")
spinCorner.CornerRadius = UDim.new(0, 5)
spinCorner.Parent = spinButton

-- New button: Stop All
local stopAllButton = Instance.new("TextButton")
stopAllButton.Name = "StopAllButton"
stopAllButton.Size = UDim2.new(1, -10, 0, 30)
stopAllButton.BackgroundColor3 = Color3.new(0.8, 0.2, 0.2)
stopAllButton.Text = "Stop All"
stopAllButton.Font = Enum.Font.SourceSans
stopAllButton.TextColor3 = Color3.new(1, 1, 1)
stopAllButton.TextScaled = true
stopAllButton.Parent = contentFrame

-- Create UICorner for rounded corners
local stopAllCorner = Instance.new("UICorner")
stopAllCorner.CornerRadius = UDim.new(0, 5)
stopAllCorner.Parent = stopAllButton

-- New button: Stop Spin Only
local stopSpinButton = Instance.new("TextButton")
stopSpinButton.Name = "StopSpinOnlyButton"
stopSpinButton.Size = UDim2.new(1, -10, 0, 30)
stopSpinButton.BackgroundColor3 = Color3.new(0.4, 0.2, 0.8)
stopSpinButton.Text = "Stop Spin Only"
stopSpinButton.Font = Enum.Font.SourceSans
stopSpinButton.TextColor3 = Color3.new(1, 1, 1)
stopSpinButton.TextScaled = true
stopSpinButton.Parent = contentFrame

-- Create UICorner for rounded corners
local stopSpinCorner = Instance.new("UICorner")
stopSpinCorner.CornerRadius = UDim.new(0, 5)
stopSpinCorner.Parent = stopSpinButton

-- New button: Instant Interact
local interactButton = Instance.new("TextButton")
interactButton.Name = "InteractButton"
interactButton.Size = UDim2.new(1, -10, 0, 30)
interactButton.BackgroundColor3 = Color3.new(0.2, 0.5, 0.2)
interactButton.Text = "Instant/Infinite Interact (OFF)"
interactButton.Font = Enum.Font.SourceSans
interactButton.TextColor3 = Color3.new(1, 1, 1)
interactButton.TextScaled = true
interactButton.Parent = contentFrame

-- Create UICorner for rounded corners
local interactCorner = Instance.new("UICorner")
interactCorner.CornerRadius = UDim.new(0, 5)
interactCorner.Parent = interactButton

-- Create a frame for Speedhack buttons
local speedhackFrame = Instance.new("Frame")
speedhackFrame.Name = "SpeedhackFrame"
speedhackFrame.Size = UDim2.new(1, 0, 0, 30)
speedhackFrame.BackgroundColor3 = Color3.new(0.15, 0.08, 0.3)
speedhackFrame.BackgroundTransparency = 1
speedhackFrame.BorderSizePixel = 0
speedhackFrame.Parent = contentFrame

-- Create a UIListLayout for Speedhack buttons
local speedhackLayout = Instance.new("UIListLayout")
speedhackLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
speedhackLayout.VerticalAlignment = Enum.VerticalAlignment.Center
speedhackLayout.FillDirection = Enum.FillDirection.Horizontal
speedhackLayout.Padding = UDim.new(0, 5)
speedhackLayout.Parent = speedhackFrame

-- Create Decrease Speedhack button
local speedhackDecreaseButton = Instance.new("TextButton")
speedhackDecreaseButton.Name = "DecreaseSpeedButton"
speedhackDecreaseButton.Size = UDim2.new(0, 30, 0, 30)
speedhackDecreaseButton.BackgroundColor3 = Color3.new(0.5, 0, 0) -- Dark red color
speedhackDecreaseButton.Text = "-"
speedhackDecreaseButton.Font = Enum.Font.SourceSans
speedhackDecreaseButton.TextColor3 = Color3.new(1, 1, 1)
speedhackDecreaseButton.TextScaled = true
speedhackDecreaseButton.Parent = speedhackFrame

-- Create UICorner for rounded corners
local shDecCorner = Instance.new("UICorner")
shDecCorner.CornerRadius = UDim.new(0, 5)
shDecCorner.Parent = speedhackDecreaseButton

-- Create Increase Speedhack button
local speedhackIncreaseButton = Instance.new("TextButton")
speedhackIncreaseButton.Name = "IncreaseSpeedButton"
speedhackIncreaseButton.Size = UDim2.new(0, 30, 0, 30)
speedhackIncreaseButton.BackgroundColor3 = Color3.new(0, 0.5, 0) -- Dark green color
speedhackIncreaseButton.Text = "+"
speedhackIncreaseButton.Font = Enum.Font.SourceSans
speedhackIncreaseButton.TextColor3 = Color3.new(1, 1, 1)
speedhackIncreaseButton.TextScaled = true
speedhackIncreaseButton.Parent = speedhackFrame

-- Create UICorner for rounded corners
local shIncCorner = Instance.new("UICorner")
shIncCorner.CornerRadius = UDim.new(0, 5)
shIncCorner.Parent = speedhackIncreaseButton

-- Create Speedhack button
local speedhackButton = Instance.new("TextButton")
speedhackButton.Name = "SpeedhackButton"
speedhackButton.Size = UDim2.new(1, -10, 0, 30)
speedhackButton.BackgroundColor3 = Color3.new(0.2, 0.2, 0.6)
speedhackButton.Text = "Speedhack (" .. tostring(currentSpeed) .. ")"
speedhackButton.Font = Enum.Font.SourceSans
speedhackButton.TextColor3 = Color3.new(1, 1, 1)
speedhackButton.TextScaled = true
speedhackButton.Parent = contentFrame

-- Create UICorner for rounded corners
local shCorner = Instance.new("UICorner")
shCorner.CornerRadius = UDim.new(0, 5)
shCorner.Parent = speedhackButton

-------------------------------------------------------------------------------

---
-- Handles the start of the drag
---
local function startDrag(input)
	isDragging = true
	dragStartPosition = input.Position
	menuStartPosition = menuFrame.Position
end

---
-- Handles the continuation of the drag
---
local function onDrag(input)
	if isDragging then
		local delta = input.Position - dragStartPosition
		local newX = menuStartPosition.X.Offset + delta.X
		local newY = menuStartPosition.Y.Offset + delta.Y
		menuFrame.Position = UDim2.new(0, newX, 0, newY)
	end
end

---
-- Handles the end of the drag
---
local function endDrag()
	isDragging = false
end

---
-- Toggles the menu state between minimized and full size
---
local function toggleMinimize()
	isMinimized = not isMinimized

	local targetSize = isMinimized and MINIMIZED_SIZE or FULL_SIZE
	local targetText = isMinimized and "▼" or "▲"

	menuFrame:TweenSize(targetSize, "Out", "Quad", 0.3, true)
	contentFrame.Visible = not isMinimized
	minimizeButton.Text = targetText
end

---
-- Closes the menu
---
local function closeMenu()
	screenGui:Destroy()
	-- Restore original settings
	if noClipEnabled then toggleNoClip() end
	if isSpinning then toggleSpin() end
	if interactEnabled then toggleInteract() end
	if speedhackEnabled then toggleSpeedhack() end
end

---
-- Updates character position based on keys pressed
---
local function moveCharacter()
	local camera = workspace.CurrentCamera
	local cf = camera.CFrame

	local direction = Vector3.new()
	if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction += cf.lookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction -= cf.lookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction -= cf.rightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction += cf.rightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction += Vector3.new(0, 1, 0) end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then direction -= Vector3.new(0, 1, 0) end

	if direction.Magnitude > 0 then
		local movement = direction.Unit * noClipSpeed * RunService.RenderStepped:Wait()
		rootPart.CFrame += movement
	end
end

---
-- Toggles the NoClip function
---
local function toggleNoClip()
	noClipEnabled = not noClipEnabled

	if noClipEnabled then
		if speedhackEnabled then toggleSpeedhack() end -- Disable speedhack to prevent conflicts

		humanoid.PlatformStand = true -- Allows the character to float
		humanoid.WalkSpeed = 0 -- Disable walking

		-- Disable collisions for all parts of the character
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end

		-- Start the movement loop
		isNoclipFrameConnection = RunService.RenderStepped:Connect(moveCharacter)
	else
		humanoid.PlatformStand = false
		humanoid.WalkSpeed = 16

		-- Re-enable collisions
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = true
			end
		end

		-- Disconnect the movement loop
		if isNoclipFrameConnection then
			isNoclipFrameConnection:Disconnect()
			isNoclipFrameConnection = nil
		end
	end

	noClipButton.Text = "NoClip (" .. tostring(noClipSpeed) .. ")"
end

---
-- Increases NoClip speed
---
local function increaseNoClipSpeed()
	noClipSpeed = math.min(maxNoClipSpeed, noClipSpeed + 10)
	noClipButton.Text = "NoClip (" .. tostring(noClipSpeed) .. ")"
end

---
-- Decreases NoClip speed
---
local function decreaseNoClipSpeed()
	noClipSpeed = math.max(minNoClipSpeed, noClipSpeed - 10)
	noClipButton.Text = "NoClip (" .. tostring(noClipSpeed) .. ")"
end

---
-- Toggles the spin function
---
local function toggleSpin()
	isSpinning = not isSpinning

	if isSpinning then
		-- Teleport player up by 15 studs
		rootPart.CFrame = rootPart.CFrame * CFrame.new(0, 15, 0)

		-- Disable NoClip and speedhack to prevent conflicts
		if noClipEnabled then toggleNoClip() end
		if speedhackEnabled then toggleSpeedhack() end

		-- Make character immovable
		humanoid.PlatformStand = true
		humanoid.WalkSpeed = 0

		-- Create and parent the BodyAngularVelocity
		if currentSpinVelocity then
			currentSpinVelocity:Destroy()
			currentSpinVelocity = nil
		end
		currentSpinVelocity = Instance.new("BodyAngularVelocity")
		currentSpinVelocity.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		currentSpinVelocity.AngularVelocity = Vector3.new(10, 10, 10)
		currentSpinVelocity.Parent = rootPart

		-- Tween for gradual acceleration
		local spinTweenInfo = TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local tweenGoal = {AngularVelocity = Vector3.new(50, 50, 50)}
		spinTween = TweenService:Create(currentSpinVelocity, spinTweenInfo, tweenGoal)
		spinTween:Play()

		spinButton.Text = "Spin (ON)"
	else
		-- Stop and destroy the spin effect
		if currentSpinVelocity then
			currentSpinVelocity:Destroy()
			currentSpinVelocity = nil
		end
		if spinTween then
			spinTween:Cancel()
		end

		-- Restore character movement and gravity
		humanoid.PlatformStand = false
		humanoid.WalkSpeed = 16

		spinButton.Text = "Spin (OFF)"
	end
end

---
-- Stops all special functions (NoClip and Spin)
---
local function stopAll()
	if isSpinning then toggleSpin() end
	if noClipEnabled then toggleNoClip() end
	if interactEnabled then toggleInteract() end
	if speedhackEnabled then toggleSpeedhack() end
end

---
-- Stops only the spin function
---
local function stopSpinOnly()
	if isSpinning then toggleSpin() end
end

---
-- Toggles Instant Interact
---
local function toggleInteract()
	interactEnabled = not interactEnabled
	local prompts = Workspace:GetDescendants()

	if interactEnabled then
		interactButton.Text = "Instant/Infinite Interact (ON)"
		for _, instance in ipairs(prompts) do
			if instance:IsA("ProximityPrompt") then
				-- Store original properties
				originalPrompts[instance] = {
					MaxActivationDistance = instance.MaxActivationDistance,
					HoldDuration = instance.HoldDuration
				}
				-- Change to instant and far away
				instance.MaxActivationDistance = math.huge
				instance.HoldDuration = 0
			end
		end
	else
		interactButton.Text = "Instant/Infinite Interact (OFF)"
		for _, instance in ipairs(prompts) do
			if instance:IsA("ProximityPrompt") then
				local original = originalPrompts[instance]
				if original then
					-- Restore original properties
					instance.MaxActivationDistance = original.MaxActivationDistance
					instance.HoldDuration = original.HoldDuration
					originalPrompts[instance] = nil -- Clear data
				end
			end
		end
	end
end

---
-- Toggles Speedhack on/off
---
local function toggleSpeedhack()
	speedhackEnabled = not speedhackEnabled

	if speedhackEnabled then
		if noClipEnabled then toggleNoClip() end -- Disable noclip to prevent conflicts

		speedhackButton.Text = "Speedhack (" .. tostring(currentSpeed) .. ")"
		humanoid.WalkSpeed = currentSpeed
		-- Constantly update the speed to prevent other scripts from changing it
		speedhackConnection = RunService.Heartbeat:Connect(function()
			humanoid.WalkSpeed = currentSpeed
		end)
	else
		if speedhackConnection then
			speedhackConnection:Disconnect()
			speedhackConnection = nil
		end
		humanoid.WalkSpeed = 16 -- Default speed
		speedhackButton.Text = "Speedhack (OFF)"
	end
end

---
-- Increases Speedhack speed
---
local function increaseSpeedhackSpeed()
	currentSpeed = math.min(maxSpeed, currentSpeed + 10)
	humanoid.WalkSpeed = currentSpeed
	speedhackButton.Text = "Speedhack (" .. tostring(currentSpeed) .. ")"
end

---
-- Decreases Speedhack speed
---
local function decreaseSpeedhackSpeed()
	currentSpeed = math.max(minSpeed, currentSpeed - 10)
	humanoid.WalkSpeed = currentSpeed
	speedhackButton.Text = "Speedhack (" .. tostring(currentSpeed) .. ")"
end


-- Connect the functions to the UI events
dragBar.InputBegan:Connect(function(input, gameProcessedEvent)
	if gameProcessedEvent then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		startDrag(input)
	end
end)

UserInputService.InputChanged:Connect(function(input, gameProcessedEvent)
	if gameProcessedEvent then return end
	if isDragging then
		onDrag(input)
	end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessedEvent)
	if gameProcessedEvent then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		endDrag()
	end
end)

minimizeButton.MouseButton1Click:Connect(toggleMinimize)
closeButton.MouseButton1Click:Connect(closeMenu)

noClipButton.MouseButton1Click:Connect(toggleNoClip)
increaseButton.MouseButton1Click:Connect(increaseNoClipSpeed)
decreaseButton.MouseButton1Click:Connect(decreaseNoClipSpeed)
spinButton.MouseButton1Click:Connect(toggleSpin)
stopAllButton.MouseButton1Click:Connect(stopAll)
stopSpinButton.MouseButton1Click:Connect(stopSpinOnly)
interactButton.MouseButton1Click:Connect(toggleInteract)
speedhackButton.MouseButton1Click:Connect(toggleSpeedhack)
speedhackIncreaseButton.MouseButton1Click:Connect(increaseSpeedhackSpeed)
speedhackDecreaseButton.MouseButton1Click:Connect(decreaseSpeedhackSpeed)
