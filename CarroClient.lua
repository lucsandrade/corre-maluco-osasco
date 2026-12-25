-- Corre Maluco Osasco V4 — Direção Arcade, Drift/Turbo, Câmera Shake, Saltos Reais e Mobile (Client)
-- Colar em: StarterPlayer > StarterPlayerScripts > LocalScript (nome sugerido: CarroClient)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))
local LIMITS = OsascoConfig.MAP_LIMITS

local function createLoopSound(name, key)
	local old = SoundService:FindFirstChild(name)
	if old then old:Destroy() end
	local s = Instance.new("Sound")
	s.Name = name
	s.SoundId = (OsascoConfig.SOUNDS and OsascoConfig.SOUNDS[key]) or ""
	s.Looped = true
	s.Volume = 0
	s.Parent = SoundService
	return s
end

local engineSound = createLoopSound("MotorOsasco_Local", "MotorLoop")
local driftSound = createLoopSound("DriftOsasco_Local", "DriftSkid")
local lastImpactSfx = 0

local ENGINE_PITCH_MULT = {
	moto = 1.32,
	esportivo = 1.15,
	taxi = 1.0,
	camionete = 0.85,
	onibus = 0.72,
}
local HORN_PITCH_MULT = {
	moto = 1.28,
	esportivo = 1.04,
	taxi = 1.0,
	camionete = 0.88,
	onibus = 0.72,
}

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local carEvent = ReplicatedStorage:WaitForChild("CorreMalucoCarroEvent")
local eventosEvent = ReplicatedStorage:FindFirstChild("CorreMalucoEventosEvent") or ReplicatedStorage:WaitForChild("CorreMalucoEventosEvent", 10)

local isTouch = UserInputService.TouchEnabled

local MAX_SPEED = 72
local REVERSE_SPEED = 32
local ACCEL = 72
local BRAKE_DECEL = 140
local COAST_DECEL = 36
local TURN_RATE = 2.25
local DRIFT_TURN_RATE = 3.10

local driftKeyDown = false
local driftTouchDown = false
local brakeKeyDown = false
local brakeTouchDown = false
local currentHum = nil
local currentSeat = nil
local currentCar = nil
local currentChassis = nil
local driftCharge = 0
local boostTimer = 0
local lastForwardSpeed = 0
local shakeIntensity = 0
local lastHonk = 0
local lastReset = 0

local oldHud = playerGui:FindFirstChild("CorreMalucoCarroHUD")
if oldHud then
	oldHud:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "CorreMalucoCarroHUD"
gui.ResetOnSpawn = false
gui.Parent = playerGui

-- Painel de velocidade (compacto no celular, completo no PC)
local speedFrame = Instance.new("Frame")
speedFrame.Name = "PainelCarro"
speedFrame.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
speedFrame.BackgroundTransparency = 0.16
speedFrame.Visible = false
speedFrame.Parent = gui

if isTouch then
	speedFrame.Size = UDim2.fromOffset(178, 74)
	speedFrame.Position = UDim2.new(1, -190, 1, -86)
else
	speedFrame.Size = UDim2.fromOffset(240, 134)
	speedFrame.Position = UDim2.new(1, -256, 1, -150)
end

local sfCorner = Instance.new("UICorner")
sfCorner.CornerRadius = UDim.new(0, 14)
sfCorner.Parent = speedFrame

local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, -16, 0, isTouch and 38 or 48)
speedLabel.Position = UDim2.fromOffset(8, 4)
speedLabel.BackgroundTransparency = 1
speedLabel.Font = Enum.Font.GothamBlack
speedLabel.TextColor3 = Color3.fromRGB(255, 222, 65)
speedLabel.TextScaled = true
speedLabel.Text = "0 KM/H"
speedLabel.Parent = speedFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, isTouch and 16 or 18)
statusLabel.Position = UDim2.fromOffset(8, isTouch and 41 or 50)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextColor3 = Color3.fromRGB(220, 230, 245)
statusLabel.TextScaled = true
statusLabel.Text = isTouch and "Pronto!" or "Shift: Drift | Espaço: Freio | H: Buzina"
statusLabel.Parent = speedFrame

-- Barra de carga do Turbo de Drift
local turboBg = Instance.new("Frame")
turboBg.Name = "BarraTurboBg"
turboBg.Size = UDim2.new(1, -16, 0, isTouch and 9 or 11)
turboBg.Position = UDim2.fromOffset(8, isTouch and 59 or 71)
turboBg.BackgroundColor3 = Color3.fromRGB(40, 46, 58)
turboBg.BorderSizePixel = 0
turboBg.Parent = speedFrame
local tbCorner = Instance.new("UICorner")
tbCorner.CornerRadius = UDim.new(1, 0)
tbCorner.Parent = turboBg

local turboFill = Instance.new("Frame")
turboFill.Name = "BarraTurboFill"
turboFill.Size = UDim2.fromScale(0, 1)
turboFill.BackgroundColor3 = Color3.fromRGB(255, 165, 40)
turboFill.BorderSizePixel = 0
turboFill.Parent = turboBg
local tfCorner = Instance.new("UICorner")
tfCorner.CornerRadius = UDim.new(1, 0)
tfCorner.Parent = turboFill

local function makeButton(parent, text, size, pos, bgColor)
	local btn = Instance.new("TextButton")
	btn.Size = size
	btn.Position = pos
	btn.BackgroundColor3 = bgColor
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBlack
	btn.TextScaled = true
	btn.Text = text
	btn.AutoButtonColor = true
	btn.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 10)
	c.Parent = btn
	return btn
end

local btnDrift, btnBrake, btnHonk, btnReset
local mobileCluster = nil

if isTouch then
	-- Cluster ergonômico no lado direito para polegar no celular (longe do joystick esquerdo!)
	mobileCluster = Instance.new("Frame")
	mobileCluster.Name = "ControlesMobile"
	mobileCluster.Size = UDim2.fromOffset(196, 112)
	mobileCluster.Position = UDim2.new(1, -206, 1, -206)
	mobileCluster.BackgroundTransparency = 1
	mobileCluster.Visible = false
	mobileCluster:SetAttribute("NoAutoStroke", true)
	mobileCluster.Parent = gui

	btnDrift = makeButton(mobileCluster, "DRIFT", UDim2.fromOffset(96, 54), UDim2.fromOffset(0, 56), Color3.fromRGB(232, 130, 28))
	btnBrake = makeButton(mobileCluster, "FREIO", UDim2.fromOffset(92, 54), UDim2.fromOffset(102, 56), Color3.fromRGB(165, 42, 42))
	btnHonk = makeButton(mobileCluster, "BUZINA", UDim2.fromOffset(96, 44), UDim2.fromOffset(0, 4), Color3.fromRGB(45, 135, 220))
	btnReset = makeButton(mobileCluster, "RESET", UDim2.fromOffset(92, 44), UDim2.fromOffset(102, 4), Color3.fromRGB(195, 55, 55))
else
	btnDrift = makeButton(speedFrame, "DRIFT", UDim2.fromOffset(55, 34), UDim2.fromOffset(8, 90), Color3.fromRGB(232, 130, 28))
	btnBrake = makeButton(speedFrame, "FREIO", UDim2.fromOffset(55, 34), UDim2.fromOffset(66, 90), Color3.fromRGB(165, 42, 42))
	btnHonk = makeButton(speedFrame, "BUZINA", UDim2.fromOffset(56, 34), UDim2.fromOffset(124, 90), Color3.fromRGB(45, 135, 220))
	btnReset = makeButton(speedFrame, "RESET", UDim2.fromOffset(49, 34), UDim2.fromOffset(183, 90), Color3.fromRGB(195, 55, 55))
end

local hintLabel = Instance.new("TextButton")
hintLabel.Name = "DicaCarro"
hintLabel.Size = isTouch and UDim2.fromOffset(220, 44) or UDim2.fromOffset(210, 34)
hintLabel.Position = UDim2.new(0.5, isTouch and -110 or -105, 1, isTouch and -58 or -46)
hintLabel.BackgroundColor3 = Color3.fromRGB(245, 185, 30)
hintLabel.TextColor3 = Color3.fromRGB(20, 24, 32)
hintLabel.Font = Enum.Font.GothamBlack
hintLabel.TextScaled = true
hintLabel.Text = isTouch and "🚕 CHAMAR MEU CARRO" or "🚕 CHAMAR TÁXI (T)"
hintLabel.AutoButtonColor = true
hintLabel.Parent = gui
local hintCorner = Instance.new("UICorner")
hintCorner.CornerRadius = UDim.new(0, 12)
hintCorner.Parent = hintLabel

local lastSummon = 0
local lastDriftReport = 0
local lastSpeedReport = 0
local summonTextDefault = isTouch and "🚕 CHAMAR MEU CARRO" or "🚕 CHAMAR TÁXI (T)"

local function refreshHintVisibility()
	if currentSeat or player:GetAttribute("OsascoJailed") == true then
		hintLabel.Visible = false
	else
		hintLabel.Visible = true
	end
end

player:GetAttributeChangedSignal("OsascoJailed"):Connect(refreshHintVisibility)

carEvent.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" then return end
	if data.kind == "Summoned" then
		hintLabel.Text = "🚕 Carro chegou!"
		task.delay(1.2, function()
			hintLabel.Text = summonTextDefault
		end)
	elseif data.kind == "Toast" and data.text then
		hintLabel.Text = data.text
		hintLabel.Visible = true
		task.delay(2.2, function()
			hintLabel.Text = summonTextDefault
			refreshHintVisibility()
		end)
	end
end)

local function doSummon()
	if currentSeat then
		return
	end
	if player:GetAttribute("OsascoJailed") == true then
		return
	end
	if os.clock() - lastSummon < 1.6 then
		return
	end
	lastSummon = os.clock()
	hintLabel.Text = "🚕 Chamando..."
	carEvent:FireServer("Summon")
	task.delay(1.2, function()
		if not currentSeat then
			hintLabel.Text = summonTextDefault
		end
	end)
end
hintLabel.MouseButton1Click:Connect(doSummon)

local function doHonk()
	if not currentSeat then
		return
	end
	if os.clock() - lastHonk < 0.8 then
		return
	end
	lastHonk = os.clock()
	shakeIntensity = math.max(shakeIntensity, 0.25)
	-- Som 3D da buzina já é tocado pelo servidor no Chassi (audível por todos sem duplicar!)
	carEvent:FireServer("Honk")
end

local function doReset()
	if not currentSeat then
		return
	end
	if os.clock() - lastReset < 2.0 then
		return
	end
	lastReset = os.clock()
	carEvent:FireServer("Reset")
end

btnDrift.MouseButton1Down:Connect(function() driftTouchDown = true end)
btnDrift.MouseButton1Up:Connect(function() driftTouchDown = false end)
btnDrift.MouseLeave:Connect(function() driftTouchDown = false end)
btnBrake.MouseButton1Down:Connect(function() brakeTouchDown = true end)
btnBrake.MouseButton1Up:Connect(function() brakeTouchDown = false end)
btnBrake.MouseLeave:Connect(function() brakeTouchDown = false end)
btnHonk.MouseButton1Click:Connect(doHonk)
btnReset.MouseButton1Click:Connect(doReset)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then
		return
	end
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

-- Impulso real de salto quando passa em rampa (enviado pelo EventosOsascoServer)
if eventosEvent then
	eventosEvent.OnClientEvent:Connect(function(data)
		if data and data.kind == "RampLaunch" and currentChassis and currentCar and currentCar.Parent then
			local jumpMult = currentCar:GetAttribute("JumpMult") or 1.0
			local look = currentChassis.CFrame.LookVector
			local flatLook = Vector3.new(look.X, 0, look.Z)
			if flatLook.Magnitude > 0.05 then
				flatLook = flatLook.Unit
			else
				flatLook = Vector3.new(0, 0, -1)
			end
			local fwdBoost = (data.forwardBoost or 18) * jumpMult
			local upBoost = (data.upBoost or 34) * jumpMult
			local vel = currentChassis.AssemblyLinearVelocity
			currentChassis.AssemblyLinearVelocity = Vector3.new(
				vel.X + flatLook.X * fwdBoost,
				math.max(vel.Y, 0) + upBoost,
				vel.Z + flatLook.Z * fwdBoost
			)
			boostTimer = math.max(boostTimer, 0.55)
			shakeIntensity = math.max(shakeIntensity, 0.9)
			OsascoConfig.PlaySFX("TurboBoost", 0.48, 1.08)
		end
	end)
end

local function setDriftTrails(car, enabled)
	local ch = car and car:FindFirstChild("Chassi")
	if not ch then
		return
	end
	for _, n in ipairs({ "DriftTrail_RL", "DriftTrail_RR" }) do
		local tr = ch:FindFirstChild(n)
		if tr then
			tr.Enabled = enabled
		end
	end
	for _, aName in ipairs({ "DriftA0_RL", "DriftA0_RR" }) do
		local att = ch:FindFirstChild(aName)
		local sm = att and att:FindFirstChildOfClass("ParticleEmitter")
		if sm then
			sm.Enabled = enabled
		end
	end
end

local function setBrakeLights(car, braking)
	if not car then
		return
	end
	local col = braking and Color3.fromRGB(255, 35, 35) or Color3.fromRGB(130, 22, 22)
	local mat = braking and Enum.Material.Neon or Enum.Material.SmoothPlastic
	for _, child in ipairs(car:GetChildren()) do
		if child.Name == "Lanterna" and child:IsA("BasePart") then
			child.Color = col
			child.Material = mat
		end
	end
end

local function attachCharacter(char)
	local hum = char:WaitForChild("Humanoid")
	currentHum = hum
	hum.Seated:Connect(function(active, seatPart)
		if active and seatPart and seatPart:IsA("VehicleSeat") then
			currentSeat = seatPart
			currentCar = seatPart.Parent
			currentChassis = currentCar and currentCar:FindFirstChild("Chassi")
			speedFrame.Visible = true
			if mobileCluster then
				mobileCluster.Visible = true
			end
			hintLabel.Visible = false
			lastForwardSpeed = 0
		else
			if currentCar then
				setDriftTrails(currentCar, false)
			end
			if engineSound.IsPlaying then engineSound:Stop() end
			if driftSound.IsPlaying then driftSound:Stop() end
			engineSound.Volume = 0
			driftSound.Volume = 0
			if currentHum then
				currentHum.CameraOffset = Vector3.zero
			end
			currentSeat = nil
			currentCar = nil
			currentChassis = nil
			driftKeyDown = false
			driftTouchDown = false
			brakeKeyDown = false
			brakeTouchDown = false
			driftCharge = 0
			boostTimer = 0
			shakeIntensity = 0
			speedFrame.Visible = false
			if mobileCluster then
				mobileCluster.Visible = false
			end
			refreshHintVisibility()
			if workspace.CurrentCamera then
				workspace.CurrentCamera.FieldOfView = 70
			end
		end
	end)
end

if player.Character then
	attachCharacter(player.Character)
end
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
	local pos = cf.Position
	local hitBorder = false

	-- Proteção anti-queda instantânea no cliente (evita tunneling no celular em FPS baixo!)
	if LIMITS and (pos.X < LIMITS.minX - 2 or pos.X > LIMITS.maxX + 2 or pos.Z < LIMITS.minZ - 2 or pos.Z > LIMITS.maxZ + 2 or pos.Y < -2) then
		local safeX = math.clamp(pos.X, LIMITS.minX + 18, LIMITS.maxX - 18)
		local safeZ = math.clamp(pos.Z, LIMITS.minZ + 18, LIMITS.maxZ - 18)
		local flatLook = Vector3.new(look.X, 0, look.Z)
		if flatLook.Magnitude < 0.05 then flatLook = Vector3.new(0, 0, -1) end
		local safePos = Vector3.new(safeX, 4.8, safeZ)
		currentChassis.AssemblyLinearVelocity = Vector3.zero
		currentChassis.AssemblyAngularVelocity = Vector3.zero
		currentCar:PivotTo(CFrame.lookAt(safePos, safePos + flatLook.Unit))
		statusLabel.Text = "🚧 LIMITE DE OSASCO!"
		statusLabel.TextColor3 = Color3.fromRGB(255, 195, 70)
		return
	end

	-- Raycast alinhado ao eixo do veículo (-up) com fallback vertical (melhor contato na Ponte Metálica!)
	rayParams.FilterDescendantsInstances = { currentCar, player.Character }
	local ray = workspace:Raycast(cf.Position, -up * 4.8, rayParams)
	if not ray then
		ray = workspace:Raycast(cf.Position, Vector3.new(0, -4.8, 0), rayParams)
	end
	local grounded = ray ~= nil

	local vel = currentChassis.AssemblyLinearVelocity
	local forwardSpeed = vel:Dot(look)
	local lateralSpeed = vel:Dot(right)

	-- Detecta impacto brusco para micro-shake de câmera
	local speedDrop = math.abs(lastForwardSpeed) - math.abs(forwardSpeed)
	if speedDrop > 28 then
		shakeIntensity = math.max(shakeIntensity, math.clamp(speedDrop / 55, 0.35, 1.0))
		if os.clock() - lastImpactSfx >= 0.45 then
			lastImpactSfx = os.clock()
			OsascoConfig.PlaySFX("Impacto", math.clamp(speedDrop / 65, 0.2, 0.55), 0.95)
		end
	end
	lastForwardSpeed = forwardSpeed

	local throttle = currentSeat.ThrottleFloat
	local steer = currentSeat.SteerFloat
	local holdingBrake = brakeKeyDown or brakeTouchDown
	local holdingDrift = driftKeyDown or driftTouchDown
	local isDrifting = holdingDrift and math.abs(forwardSpeed) > 22 and math.abs(steer) > 0.1
	local isBraking = holdingBrake or (throttle < -0.1 and forwardSpeed > 8) or (throttle > 0.1 and forwardSpeed < -8)

	local vMax = currentCar:GetAttribute("MaxSpeed") or MAX_SPEED
	local vRev = currentCar:GetAttribute("ReverseSpeed") or REVERSE_SPEED
	local vAccel = currentCar:GetAttribute("Accel") or ACCEL
	local vTurn = currentCar:GetAttribute("TurnRate") or TURN_RATE
	local vDriftTurn = currentCar:GetAttribute("DriftTurnRate") or DRIFT_TURN_RATE
	local vBoost = currentCar:GetAttribute("BoostBonus") or 14
	local driftChargeMult = currentCar:GetAttribute("DriftChargeMult") or 1.0
	local gripMult = currentCar:GetAttribute("GripMult") or 1.0

	if grounded then
		if isDrifting then
			driftCharge = math.min(1, driftCharge + dt * 1.45 * driftChargeMult)
		else
			if driftCharge >= 0.55 then
				boostTimer = 0.45 + driftCharge * 0.45
				shakeIntensity = math.max(shakeIntensity, 0.5)
				OsascoConfig.PlaySFX("TurboBoost", 0.45, 1.05)
				if math.abs(forwardSpeed) >= 34 and os.clock() - lastDriftReport >= 2.6 then
					lastDriftReport = os.clock()
					carEvent:FireServer("DriftTurbo")
				end
			end
			driftCharge = math.max(0, driftCharge - dt * 2.5)
		end
		if boostTimer > 0 then
			boostTimer -= dt
		end

		local topSpeed = boostTimer > 0 and (vMax + vBoost) or vMax

		if holdingBrake then
			local brakeRate = BRAKE_DECEL * gripMult
			if math.abs(forwardSpeed) < brakeRate * dt then
				forwardSpeed = 0
			else
				forwardSpeed -= math.sign(forwardSpeed) * brakeRate * dt
			end
		elseif throttle > 0.05 then
			local rate = forwardSpeed < 0 and (BRAKE_DECEL * gripMult) or vAccel
			forwardSpeed = math.min(forwardSpeed + throttle * rate * dt, topSpeed)
		elseif throttle < -0.05 then
			local rate = forwardSpeed > 0 and (BRAKE_DECEL * gripMult) or (vAccel * 0.78)
			forwardSpeed = math.max(forwardSpeed + throttle * rate * dt, -vRev)
		else
			if math.abs(forwardSpeed) < COAST_DECEL * dt then
				forwardSpeed = 0
			else
				forwardSpeed -= math.sign(forwardSpeed) * COAST_DECEL * dt
			end
		end

		local grip = isDrifting and 0.068 or math.min(0.45, 0.28 * gripMult)
		lateralSpeed = lateralSpeed * (1 - math.clamp(grip * (dt * 60), 0, 1))

		local floorNormal = ray.Normal
		local slopeForward = look - floorNormal * look:Dot(floorNormal)
		slopeForward = slopeForward.Magnitude > 0.01 and slopeForward.Unit or look
		local slopeRight = right - floorNormal * right:Dot(floorNormal)
		slopeRight = slopeRight.Magnitude > 0.01 and slopeRight.Unit or right

		local newVel = slopeForward * forwardSpeed + slopeRight * lateralSpeed
		if floorNormal.Y > 0.99 then
			newVel = Vector3.new(newVel.X, math.clamp(vel.Y, -35, 2), newVel.Z)
		else
			newVel = Vector3.new(newVel.X, math.min(newVel.Y, 18), newVel.Z)
		end
		if LIMITS then
			local vx, vy, vz = newVel.X, newVel.Y, newVel.Z
			if pos.X <= LIMITS.minX + 6 and vx < 0 then vx = 18; hitBorder = true end
			if pos.X >= LIMITS.maxX - 6 and vx > 0 then vx = -18; hitBorder = true end
			if pos.Z <= LIMITS.minZ + 6 and vz < 0 then vz = 18; hitBorder = true end
			if pos.Z >= LIMITS.maxZ - 6 and vz > 0 then vz = -18; hitBorder = true end
			if hitBorder then
				newVel = Vector3.new(vx, vy, vz)
			end
		end
		currentChassis.AssemblyLinearVelocity = newVel

		-- Curva responsiva em baixa velocidade e mais firme em alta velocidade
		local lowSpeedGain = math.clamp(math.abs(forwardSpeed) / 20, 0, 1)
		local highSpeedStability = 1 - math.clamp((math.abs(forwardSpeed) - vMax * 0.65) / (vMax * 1.4), 0, 0.22)
		local dirSign = forwardSpeed >= -1 and 1 or -1
		local turnRate = (isDrifting and vDriftTurn or vTurn) * highSpeedStability
		local yawVel = -steer * turnRate * lowSpeedGain * dirSign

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
		if LIMITS then
			local vx, vy, vz = vel.X, vel.Y, vel.Z
			if pos.X <= LIMITS.minX + 6 and vx < 0 then vx = 18; hitBorder = true end
			if pos.X >= LIMITS.maxX - 6 and vx > 0 then vx = -18; hitBorder = true end
			if pos.Z <= LIMITS.minZ + 6 and vz < 0 then vz = 18; hitBorder = true end
			if pos.Z >= LIMITS.maxZ - 6 and vz > 0 then vz = -18; hitBorder = true end
			if hitBorder then
				currentChassis.AssemblyLinearVelocity = Vector3.new(vx, vy, vz)
			end
		end
		local rollError = right.Y
		local pitchError = -look.Y * 4
		currentChassis.AssemblyAngularVelocity = Vector3.new(0, currentChassis.AssemblyAngularVelocity.Y * 0.96, 0)
			+ look * (rollError * 6)
			+ right * pitchError
	end

	setDriftTrails(currentCar, isDrifting)
	setBrakeLights(currentCar, isBraking)

	-- Áudio reativo do motor e do drift (respeita botão SOM/MUDO)
	local audioMuted = (workspace:GetAttribute("OsascoAudioMode") == "MUDO")
	if audioMuted then
		if engineSound.IsPlaying then engineSound:Stop() end
		if driftSound.IsPlaying then driftSound:Stop() end
	else
		local vId = currentCar:GetAttribute("VehicleId") or "taxi"
		local spdRatio = math.clamp(math.abs(forwardSpeed) / math.max(vMax, 40), 0, 1.2)
		local targetEngVol = 0.16 + math.clamp(spdRatio, 0, 1) * 0.22
		local targetEngPitch = (0.72 + spdRatio * 1.0 + (boostTimer > 0 and 0.24 or 0)) * (ENGINE_PITCH_MULT[vId] or 1.0)
		engineSound.Volume = engineSound.Volume + (targetEngVol - engineSound.Volume) * math.min(dt * 8, 1)
		engineSound.PlaybackSpeed = math.clamp(engineSound.PlaybackSpeed + (targetEngPitch - engineSound.PlaybackSpeed) * math.min(dt * 8, 1), 0.5, 2.5)
		if not engineSound.IsPlaying then pcall(function() engineSound:Play() end) end

		local targetDriftVol = isDrifting and 0.28 or 0
		driftSound.Volume = driftSound.Volume + (targetDriftVol - driftSound.Volume) * math.min(dt * 12, 1)
		if isDrifting and not driftSound.IsPlaying then pcall(function() driftSound:Play() end)
		elseif not isDrifting and driftSound.Volume < 0.02 and driftSound.IsPlaying then driftSound:Stop() end
	end

	-- FOV proporcional ao vMax real de cada veículo!
	local cam = workspace.CurrentCamera
	if cam then
		local speedRatio = math.clamp(math.abs(forwardSpeed) / math.max(vMax, 40), 0, 1.25)
		local targetFov = 70 + speedRatio * 15 + (boostTimer > 0 and 8 or 0)
		cam.FieldOfView = cam.FieldOfView + (targetFov - cam.FieldOfView) * math.min(dt * 8, 1)
	end

	-- Micro-shake suave de câmera em turbo, salto ou batida
	if currentHum then
		if shakeIntensity > 0.02 then
			shakeIntensity = math.max(0, shakeIntensity - dt * 3.2)
			local rx = (math.random() - 0.5) * shakeIntensity * 0.9
			local ry = (math.random() - 0.5) * shakeIntensity * 0.7
			currentHum.CameraOffset = Vector3.new(rx, ry, 0)
		else
			currentHum.CameraOffset = Vector3.zero
		end
	end

	-- Atualiza barra de turbo e velocímetro
	local fillRatio = boostTimer > 0 and 1 or driftCharge
	turboFill.Size = UDim2.fromScale(math.clamp(fillRatio, 0, 1), 1)
	if boostTimer > 0 then
		turboFill.BackgroundColor3 = Color3.fromRGB(85, 245, 140)
	elseif driftCharge >= 0.55 then
		turboFill.BackgroundColor3 = Color3.fromRGB(255, 230, 65)
	else
		turboFill.BackgroundColor3 = Color3.fromRGB(255, 150, 40)
	end

	local kmh = math.floor(math.abs(forwardSpeed) * 1.15)
	if kmh >= 100 and grounded and os.clock() - lastSpeedReport >= 5.5 then
		lastSpeedReport = os.clock()
		carEvent:FireServer("HighSpeed")
	end
	speedLabel.Text = tostring(kmh) .. " KM/H"
	if hitBorder then
		statusLabel.Text = "🚧 LIMITE DE OSASCO!"
		statusLabel.TextColor3 = Color3.fromRGB(255, 195, 70)
	elseif boostTimer > 0 then
		statusLabel.Text = "🔥 TURBO ATIVO!"
		statusLabel.TextColor3 = Color3.fromRGB(95, 240, 140)
	elseif not grounded then
		statusLabel.Text = "🚀 NO AR!"
		statusLabel.TextColor3 = Color3.fromRGB(255, 215, 65)
	elseif isDrifting then
		statusLabel.Text = driftCharge >= 0.55 and "SOLTE P/ TURBO!" or "DRIFT..."
		statusLabel.TextColor3 = driftCharge >= 0.55 and Color3.fromRGB(115, 250, 140) or Color3.fromRGB(255, 180, 50)
	else
		statusLabel.Text = isTouch and "Pronto!" or "Shift: Drift | Espaço: Freio | H: Buzina"
		statusLabel.TextColor3 = Color3.fromRGB(220, 230, 245)
	end
end)

OsascoConfig.SetupResponsiveHUD(gui)

print("Corre Maluco V4: direcao arcade, turbo visual, shake e controles mobile prontos")
