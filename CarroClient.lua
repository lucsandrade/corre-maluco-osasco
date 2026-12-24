-- Corre Maluco Osasco — Etapa 3: Controle Arcade do Carro (Client)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local carEvent = ReplicatedStorage:WaitForChild("CorreMalucoCarroEvent")

local MAX_SPEED = 72
local REVERSE_SPEED = 32
local ACCEL = 72
local BRAKE_DECEL = 135
local COAST_DECEL = 36
local TURN_RATE = 2.25
local DRIFT_TURN_RATE = 3.10

local driftKeyDown = false
local driftTouchDown = false
local brakeKeyDown = false
local currentSeat = nil
local currentCar = nil
local currentChassis = nil
local driftDuration = 0
local boostTimer = 0
local lastHonk = 0
local lastReset = 0

local oldHud = playerGui:FindFirstChild("CorreMalucoCarroHUD")
if oldHud then oldHud:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CorreMalucoCarroHUD"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local speedFrame = Instance.new("Frame")
speedFrame.Name = "PainelCarro"
speedFrame.Size = UDim2.fromOffset(226, 120)
speedFrame.Position = UDim2.new(1, -242, 1, -138)
speedFrame.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
speedFrame.BackgroundTransparency = 0.18
speedFrame.Visible = false
speedFrame.Parent = gui

local sfCorner = Instance.new("UICorner")
sfCorner.CornerRadius = UDim.new(0, 14)
sfCorner.Parent = speedFrame

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, -16, 0, 50)
speedLabel.Position = UDim2.fromOffset(8, 4)
speedLabel.BackgroundTransparency = 1
speedLabel.Font = Enum.Font.GothamBlack
speedLabel.TextColor3 = Color3.fromRGB(255, 222, 65)
speedLabel.TextScaled = true
speedLabel.Text = "0 KM/H"
speedLabel.Parent = speedFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 20)
statusLabel.Position = UDim2.fromOffset(8, 52)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextColor3 = Color3.fromRGB(220, 230, 245)
statusLabel.TextScaled = true
statusLabel.Text = "Shift: Drift | H: Buzina | R: Reset"
statusLabel.Parent = speedFrame

local function makeActionButton(text, xOffset, width, bgColor)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(width, 34)
	btn.Position = UDim2.fromOffset(xOffset, 78)
	btn.BackgroundColor3 = bgColor
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBlack
	btn.TextScaled = true
	btn.Text = text
	btn.AutoButtonColor = true
	btn.Parent = speedFrame
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = btn
	return btn
end

local btnDrift = makeActionButton("DRIFT", 8, 68, Color3.fromRGB(230, 130, 30))
local btnHonk = makeActionButton("BUZINA", 80, 70, Color3.fromRGB(45, 135, 220))
local btnReset = makeActionButton("RESET", 154, 64, Color3.fromRGB(195, 55, 55))

local hintLabel = Instance.new("TextButton")
hintLabel.Name = "DicaCarro"
hintLabel.Size = UDim2.fromOffset(210, 34)
hintLabel.Position = UDim2.new(0.5, -105, 1, -46)
hintLabel.BackgroundColor3 = Color3.fromRGB(245, 185, 30)
hintLabel.TextColor3 = Color3.fromRGB(20, 24, 32)
hintLabel.Font = Enum.Font.GothamBlack
hintLabel.TextScaled = true
hintLabel.Text = "🚕 CHAMAR TÁXI (T)"
hintLabel.AutoButtonColor = true
hintLabel.Parent = gui
local hintCorner = Instance.new("UICorner")
hintCorner.CornerRadius = UDim.new(0, 12)
hintCorner.Parent = hintLabel
local lastSummon = 0
local function doSummon()
	if currentSeat then return end
	if os.clock() - lastSummon < 1.2 then return end
	lastSummon = os.clock()
	carEvent:FireServer("Summon")
end
hintLabel.MouseButton1Click:Connect(doSummon)

local function doHonk()
	if not currentSeat then return end
	if os.clock() - lastHonk < 0.6 then return end
	lastHonk = os.clock()
	carEvent:FireServer("Honk")
end

local function doReset()
	if not currentSeat then return end
	if os.clock() - lastReset < 1.0 then return end
	lastReset = os.clock()
	carEvent:FireServer("Reset")
end

btnDrift.MouseButton1Down:Connect(function() driftTouchDown = true end)
btnDrift.MouseButton1Up:Connect(function() driftTouchDown = false end)
btnDrift.MouseLeave:Connect(function() driftTouchDown = false end)
btnHonk.MouseButton1Click:Connect(doHonk)
btnReset.MouseButton1Click:Connect(doReset)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		driftKeyDown = true
	elseif input.KeyCode == Enum.KeyCode.Space then
		brakeKeyDown = true
	elseif input.KeyCode == Enum.KeyCode.H then
		doHonk()
	elseif input.KeyCode == Enum.KeyCode.R then
		doReset()
	elseif input.KeyCode == Enum.KeyCode.T then
		doSummon()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.LeftShift or input.KeyCode == Enum.KeyCode.RightShift then
		driftKeyDown = false
	elseif input.KeyCode == Enum.KeyCode.Space then
		brakeKeyDown = false
	end
end)

local function setDriftTrails(car, enabled)
	local ch = car and car:FindFirstChild("Chassi")
	if not ch then return end
	for _, n in ipairs({ "DriftTrail_RL", "DriftTrail_RR" }) do
		local tr = ch:FindFirstChild(n)
		if tr then tr.Enabled = enabled end
	end
	for _, aName in ipairs({ "DriftA0_RL", "DriftA0_RR" }) do
		local att = ch:FindFirstChild(aName)
		local sm = att and att:FindFirstChildOfClass("ParticleEmitter")
		if sm then sm.Enabled = enabled end
	end
end

local function setBrakeLights(car, braking)
	if not car then return end
	local col = braking and Color3.fromRGB(255, 45, 45) or Color3.fromRGB(165, 25, 25)
	for _, child in ipairs(car:GetChildren()) do
		if child.Name == "Lanterna" and child:IsA("BasePart") then
			child.Color = col
		end
	end
end

local function attachCharacter(char)
	local hum = char:WaitForChild("Humanoid")
	hum.Seated:Connect(function(active, seatPart)
		if active and seatPart and seatPart:IsA("VehicleSeat") then
			currentSeat = seatPart
			currentCar = seatPart.Parent
			currentChassis = currentCar and currentCar:FindFirstChild("Chassi")
			speedFrame.Visible = true
			hintLabel.Visible = false
		else
			if currentCar then setDriftTrails(currentCar, false) end
			currentSeat = nil
			currentCar = nil
			currentChassis = nil
			driftKeyDown = false
			driftTouchDown = false
			brakeKeyDown = false
			speedFrame.Visible = false
			hintLabel.Visible = true
			if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = 70 end
		end
	end)
end

if player.Character then attachCharacter(player.Character) end
player.CharacterAdded:Connect(attachCharacter)

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local MAX_PITCH_SIN = math.sin(math.rad(25))

RunService.Heartbeat:Connect(function(dt)
	if not currentSeat or not currentChassis or not currentCar or not currentCar.Parent then
		return
	end

	dt = math.min(dt, 0.05)
	local cf = currentChassis.CFrame
	local look = cf.LookVector
	local right = cf.RightVector
	local up = cf.UpVector

	rayParams.FilterDescendantsInstances = { currentCar, player.Character }
	local ray = workspace:Raycast(cf.Position, Vector3.new(0, -4.6, 0), rayParams)
	local grounded = ray ~= nil

	local vel = currentChassis.AssemblyLinearVelocity
	local forwardSpeed = vel:Dot(look)
	local lateralSpeed = vel:Dot(right)

	local throttle = currentSeat.ThrottleFloat
	local steer = currentSeat.SteerFloat
	local isDrifting = (driftKeyDown or driftTouchDown) and math.abs(forwardSpeed) > 22 and math.abs(steer) > 0.1
	local isBraking = brakeKeyDown or (throttle < -0.1 and forwardSpeed > 8) or (throttle > 0.1 and forwardSpeed < -8)

	if grounded then
		local vMax = currentCar:GetAttribute("MaxSpeed") or MAX_SPEED
		local vRev = currentCar:GetAttribute("ReverseSpeed") or REVERSE_SPEED
		local vAccel = currentCar:GetAttribute("Accel") or ACCEL
		local vTurn = currentCar:GetAttribute("TurnRate") or TURN_RATE
		local vDriftTurn = currentCar:GetAttribute("DriftTurnRate") or DRIFT_TURN_RATE
		local vBoost = currentCar:GetAttribute("BoostBonus") or 14

		if isDrifting then
			driftDuration += dt
		else
			if driftDuration >= 0.45 then boostTimer = 0.65 end
			driftDuration = 0
		end
		if boostTimer > 0 then boostTimer -= dt end

		local topSpeed = boostTimer > 0 and (vMax + vBoost) or vMax

		if brakeKeyDown then
			if math.abs(forwardSpeed) < BRAKE_DECEL * dt then
				forwardSpeed = 0
			else
				forwardSpeed -= math.sign(forwardSpeed) * BRAKE_DECEL * dt
			end
		elseif throttle > 0.05 then
			local rate = forwardSpeed < 0 and BRAKE_DECEL or vAccel
			forwardSpeed = math.min(forwardSpeed + throttle * rate * dt, topSpeed)
		elseif throttle < -0.05 then
			local rate = forwardSpeed > 0 and BRAKE_DECEL or (vAccel * 0.78)
			forwardSpeed = math.max(forwardSpeed + throttle * rate * dt, -vRev)
		else
			if math.abs(forwardSpeed) < COAST_DECEL * dt then
				forwardSpeed = 0
			else
				forwardSpeed -= math.sign(forwardSpeed) * COAST_DECEL * dt
			end
		end

		local grip = isDrifting and 0.065 or 0.28
		lateralSpeed = lateralSpeed * (1 - math.clamp(grip * (dt * 60), 0, 1))

		local floorNormal = ray.Normal
		local slopeForward = look - floorNormal * look:Dot(floorNormal)
		slopeForward = slopeForward.Magnitude > 0.01 and slopeForward.Unit or look
		local slopeRight = right - floorNormal * right:Dot(floorNormal)
		slopeRight = slopeRight.Magnitude > 0.01 and slopeRight.Unit or right

		local newVel = slopeForward * forwardSpeed + slopeRight * lateralSpeed
		if floorNormal.Y > 0.99 then
			newVel = Vector3.new(newVel.X, math.min(vel.Y, 0), newVel.Z)
		end
		currentChassis.AssemblyLinearVelocity = newVel

		local speedFactor = math.clamp(math.abs(forwardSpeed) / 22, 0, 1)
		local dirSign = forwardSpeed >= -1 and 1 or -1
		local turnRate = isDrifting and vDriftTurn or vTurn
		local yawVel = -steer * turnRate * speedFactor * dirSign

		local rollError = right.Y
		local pitchCorrection = 0
		if look.Y > MAX_PITCH_SIN then
			pitchCorrection = -(look.Y - MAX_PITCH_SIN) * 14
		elseif look.Y < -MAX_PITCH_SIN then
			pitchCorrection = -(look.Y + MAX_PITCH_SIN) * 14
		end
		local selfRight = up.Y < 0.25 and 8 or (rollError * 10)

		currentChassis.AssemblyAngularVelocity = Vector3.new(0, yawVel, 0) + look * selfRight + right * pitchCorrection
	else
		local rollError = right.Y
		local pitchError = -look.Y * 4
		currentChassis.AssemblyAngularVelocity = Vector3.new(0, currentChassis.AssemblyAngularVelocity.Y * 0.96, 0)
			+ look * (rollError * 6)
			+ right * pitchError
	end

	setDriftTrails(currentCar, isDrifting)
	setBrakeLights(currentCar, isBraking)
	local cam = workspace.CurrentCamera
	if cam then
		local speedRatio = math.clamp(math.abs(forwardSpeed) / MAX_SPEED, 0, 1.2)
		local targetFov = 70 + speedRatio * 14 + (boostTimer > 0 and 8 or 0)
		cam.FieldOfView = cam.FieldOfView + (targetFov - cam.FieldOfView) * math.min(dt * 8, 1)
	end

	local kmh = math.floor(math.abs(forwardSpeed) * 1.15)
	speedLabel.Text = tostring(kmh) .. " KM/H"
	if boostTimer > 0 then
		statusLabel.Text = "TURBO DO DRIFT!"
		statusLabel.TextColor3 = Color3.fromRGB(95, 240, 140)
	elseif isDrifting then
		statusLabel.Text = "DRIFT!"
		statusLabel.TextColor3 = Color3.fromRGB(255, 180, 50)
	else
		statusLabel.Text = "Shift: Drift | H: Buzina | R: Reset"
		statusLabel.TextColor3 = Color3.fromRGB(220, 230, 245)
	end
end)

-- V2.1: Polimento visual responsivo (PC + Celular) com UIScale, UIStroke e safe-zone de touch
local _UIS = game:GetService("UserInputService")
local function _setupResponsiveHUD(targetGui, isMiniMapGui)
	local uiScale = targetGui:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	uiScale.Parent = targetGui
	local function _refreshScale()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		local s = math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.62, 1.05)
		uiScale.Scale = s
	end
	_refreshScale()
	local cam = workspace.CurrentCamera
	if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(_refreshScale) end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		local c = workspace.CurrentCamera
		if c then _refreshScale(); c:GetPropertyChangedSignal("ViewportSize"):Connect(_refreshScale) end
	end)

	-- Aplica borda elegante (UIStroke) nos painéis e botões principais
	for _, d in ipairs(targetGui:GetDescendants()) do
		if (d:IsA("Frame") or d:IsA("TextButton") or d:IsA("TextLabel")) and d.BackgroundTransparency < 0.8 then
			if d.Parent == targetGui then
				if not d:FindFirstChildOfClass("UIStroke") then
					local st = Instance.new("UIStroke")
					st.Thickness = 2
					st.Transparency = 0.35
					st.Color = Color3.fromRGB(255, 210, 65)
					st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					st.Parent = d
				end
			end
		end
	end

	-- No celular (touch), move o minimapa para o meio-esquerdo para não atrapalhar o joystick virtual
	if isMiniMapGui and _UIS.TouchEnabled then
		local mm = targetGui:FindFirstChild("MinimapaOsasco")
		if mm then
			mm.Position = UDim2.new(0, 12, 0.36, 0)
		end
	end
end

_setupResponsiveHUD(gui, false)

print("Corre Maluco: controle do carro pronto")
