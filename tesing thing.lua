local a1 = Instance.new("BillboardGui")
a1.Parent = script
a1.Size = UDim2.new(0, 100, 0, 100)
a1.AlwaysOnTop = true
a1.Name = "BillboardGui"
local c1 = Instance.new("ImageLabel")
c1.Parent = a1
c1.AnchorPoint = Vector2.new(0.5, 0.5)
c1.Position = UDim2.new(0.5, 0, 0.5, 0)
c1.Size = UDim2.new(0, 100, 0, 100)
c1.Image = "rbxassetid://5412272324"
c1.BackgroundTransparency = 1
local a2 = Instance.new("TextLabel")
a2.Parent = c1
a2.AnchorPoint = Vector2.new(0.5, 0.5)
a2.Position = UDim2.new(0, 0, -0.1, 0)
a2.Size = UDim2.new(1, 0, 0.5, 0)
a2.FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json")
a2.FontFace.Weight = Enum.FontWeight.Medium
a2.TextColor3 = Color3.new(0, 0, 0)
a2.TextSize = 14
a2.TextStrokeColor3 = Color3.new(1, 1, 1)
a2.Name = "Name"
a2.BackgroundTransparency = 1
a2.TextStrokeTransparency = 0
local a3 = Instance.new("TextLabel")
a3.Parent = c1
a3.AnchorPoint = Vector2.new(0, 0.5)
a3.Position = UDim2.new(0.5, 0, -0.1, 0)
a3.Size = UDim2.new(1, 0, 0.5, 0)
a3.FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json")
a3.FontFace.Weight = Enum.FontWeight.Medium
a3.TextColor3 = Color3.new(0, 0, 0)
a3.TextSize = 14
a3.TextStrokeColor3 = Color3.new(1, 1, 1)
a3.Name = "Position"
a3.BackgroundTransparency = 1
a3.TextStrokeTransparency = 0
local a4 = Instance.new("TextLabel")
a4.Parent = c1
a4.AnchorPoint = Vector2.new(0, 0.5)
a4.Position = UDim2.new(0, 0, -0.2, 0)
a4.Size = UDim2.new(1, 0, 0.5, 0)
a4.FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json")
a4.FontFace.Weight = Enum.FontWeight.Medium
a4.TextColor3 = Color3.new(0, 0, 0)
a4.TextSize = 14
a4.TextStrokeColor3 = Color3.new(1, 1, 1)
a4.Name = "Distance"
a4.BackgroundTransparency = 1
a4.TextStrokeTransparency = 0
local b1 = Instance.new("TextLabel")
b1.Parent = c1
b1.AnchorPoint = Vector2.new(0.5, 0.5)
b1.Position = UDim2.new(0, 0, -0.2, 0)
b1.Size = UDim2.new(1, 0, 0.5, 0)
b1.FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json")
b1.FontFace.Weight = Enum.FontWeight.Medium
b1.TextColor3 = Color3.new(0, 0, 0)
b1.TextSize = 10
b1.TextStrokeColor3 = Color3.new(1, 1, 1)
b1.Text = "Name"
b1.BackgroundTransparency = 1
b1.TextStrokeTransparency = 0
local b2 = Instance.new("TextLabel")
b2.Parent = c1
b2.AnchorPoint = Vector2.new(0, 0.5)
b2.Position = UDim2.new(0.5, 0, -0.2, 0)
b2.Size = UDim2.new(1, 0, 0.5, 0)
b2.FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json")
b2.FontFace.Weight = Enum.FontWeight.Medium
b2.TextColor3 = Color3.new(0, 0, 0)
b2.TextSize = 10
b2.TextStrokeColor3 = Color3.new(1, 1, 1)
b2.Text = "Pos"
b2.BackgroundTransparency = 1
b2.TextStrokeTransparency = 0
local b3 = Instance.new("TextLabel")
b3.Parent = c1
b3.AnchorPoint = Vector2.new(0, 0.5)
b3.Position = UDim2.new(0, 0, -0.1, 0)
b3.Size = UDim2.new(1, 0, 0.5, 0)
b3.FontFace = Font.new("rbxasset://fonts/families/Ubuntu.json")
b3.FontFace.Weight = Enum.FontWeight.Medium
b3.TextColor3 = Color3.new(0, 0, 0)
b3.TextSize = 10
b3.TextStrokeColor3 = Color3.new(1, 1, 1)
b3.Text = "Dist"
b3.BackgroundTransparency = 1
b3.TextStrokeTransparency = 0








local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local distance = nil
local closestDistance = nil
-- Create the sound that will play while scanning
local sound = Instance.new("Sound")
sound.SoundId = "rbxassetid://129511449394470" -- Beep / Ping Sound (loopable, good for detectors)
sound.Looped = true
sound.Volume = 0.1
sound.Parent = workspace
local isHolding = false
local closestHrp = nil
local isGPressed = false

-- BillboardGui template parented to this script
local billboardTemplate = script:FindFirstChildOfClass("BillboardGui")
local activeBillboards = {}

local function cleanupAll()
	for _, gui in pairs(activeBillboards) do
		gui:Destroy()
	end
	table.clear(activeBillboards)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.F then
		isHolding = not isHolding
		if not isHolding then
			sound:Stop()
			cleanupAll()
		end
	elseif input.KeyCode == Enum.KeyCode.G then
		isGPressed = not isGPressed
	end
end)

-- Scan every SCAN_INTERVAL seconds; sound plays for PING_DURATION then stops during cooldown
local SCAN_INTERVAL = 0.3
local PING_DURATION = 0.15
local timer = 0
local inCooldown = false

RunService.Heartbeat:Connect(function(dt)
	if not isHolding then return end
	-- While G is held, continuously face the closest humanoid
	if isGPressed and closestHrp then
		local camera = workspace.CurrentCamera
		if camera then
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, closestHrp.Position)
		end
	end

	timer += dt

	-- After the ping finishes, enter cooldown and stop the sound
	if not inCooldown and timer >= PING_DURATION then
		sound:Stop()
		inCooldown = true
	end

	-- Cooldown is over — scan again and play the sound
	if timer >= SCAN_INTERVAL then
		timer = 0
		inCooldown = false

		local character = player.Character
		if not character then return end
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if not hrp then return end

		cleanupAll()

		local closestDistance = math.huge
		closestHrp = nil

		for _, model in workspace:GetDescendants() do
			if model:IsA("Model") and model ~= character then
				local humanoid = model:FindFirstChildOfClass("Humanoid")
				if humanoid then
					local modelHrp = model:FindFirstChild("HumanoidRootPart")
					if modelHrp then
						distance = (hrp.Position - modelHrp.Position).Magnitude
						if distance < closestDistance then
							closestDistance = distance
							closestHrp = modelHrp
						end
						-- Clone the BillboardGui to this HumanoidRootPart
						if billboardTemplate then
							local clone = billboardTemplate:Clone()
							local nameLabel = clone:FindFirstChild("Name", true)
							local posLabel = clone:FindFirstChild("Position", true)
							local distLabel = clone:FindFirstChild("Distance", true)
							local roundCFrame = Vector3.new(
								math.round(modelHrp.CFrame.Position.X),
								math.round(modelHrp.CFrame.Position.Y),
								math.round(modelHrp.CFrame.Position.Z)
							)
							if nameLabel then
								nameLabel.Text = model.Name
							end
							if posLabel then
								posLabel.Text = tostring(roundCFrame)
							end
							if posLabel then
								distLabel.Text = tostring(math.round(closestDistance))
							end
							clone.Parent = modelHrp
							table.insert(activeBillboards, clone)
						end
					end
				end
			end
		end
	end
end
)