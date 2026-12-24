-- Corre Maluco Osasco — Carro Arcade Multiplayer + Suporte a Skins (Server)
-- Colar em: ServerScriptService > Script (nome sugerido: CarroServer)
-- Cada jogador recebe seu próprio táxi no Km 18 (até 16 jogadores sem sobreposição),
-- com botão de chamar táxi, proteção de dono, limpeza automática ao sair e aplicação de skins ao vivo.

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FOLDER_NAME = "CarrosOsasco"
local oldFolder = Workspace:FindFirstChild(FOLDER_NAME)
if oldFolder then
	oldFolder:Destroy()
end

local carsFolder = Instance.new("Folder")
carsFolder.Name = FOLDER_NAME
carsFolder.Parent = Workspace

local oldEvent = ReplicatedStorage:FindFirstChild("CorreMalucoCarroEvent")
if oldEvent then
	oldEvent:Destroy()
end
local carEvent = Instance.new("RemoteEvent")
carEvent.Name = "CorreMalucoCarroEvent"
carEvent.Parent = ReplicatedStorage

-- Baia de estacionamento organizada no Km 18 (até 16 carros lado a lado sem bater)
local function getSpawnPosForSlot(slot)
	local row = math.floor((slot - 1) / 4)
	local col = (slot - 1) % 4
	local x = -760 + (col - 1.5) * 11
	local z = 102 + row * 18
	return Vector3.new(x, 3.8, z)
end

local function weldPart(model, root, name, size, relCF, color, material, shape, canCollide, massless)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Shape = shape or Enum.PartType.Block
	p.CFrame = root.CFrame * relCF
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.CanCollide = canCollide == true
	p.Massless = massless ~= false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = model

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = root
	weld.Part1 = p
	weld.Parent = p
	return p
end

local function addLabel(part, face, text, textColor)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Label_" .. face.Name
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 24
	gui.Parent = part

	local lbl = Instance.new("TextLabel")
	lbl.Name = "Texto"
	lbl.Size = UDim2.fromScale(0.95, 0.85)
	lbl.Position = UDim2.fromScale(0.025, 0.075)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = textColor or Color3.fromRGB(20, 20, 20)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Parent = gui
end

local function createArcadeCar(player, slot)
	local spawnPos = getSpawnPosForSlot(slot)
	local model = Instance.new("Model")
	model.Name = "Carro_" .. tostring(player.UserId)
	model:SetAttribute("OwnerUserId", player.UserId)
	model:SetAttribute("SpawnX", spawnPos.X)
	model:SetAttribute("SpawnY", spawnPos.Y)
	model:SetAttribute("SpawnZ", spawnPos.Z)

	-- 1. Chassi principal
	local chassis = Instance.new("Part")
	chassis.Name = "Chassi"
	chassis.Size = Vector3.new(7.4, 1.8, 14.2)
	chassis.CFrame = CFrame.new(spawnPos)
	chassis.Color = Color3.fromRGB(248, 198, 28)
	chassis.Material = Enum.Material.SmoothPlastic
	chassis.CanCollide = true
	chassis.CustomPhysicalProperties = PhysicalProperties.new(1.1, 0.02, 0.0, 100, 100)
	chassis.TopSurface = Enum.SurfaceType.Smooth
	chassis.BottomSurface = Enum.SurfaceType.Smooth
	chassis.Parent = model

	model.PrimaryPart = chassis

	-- 2. Quatro esferas de contato invisíveis (sobem a Ponte Metálica sem travar)
	local wheelOffsets = {
		{ name = "FL", x = -3.4, z = -4.5 },
		{ name = "FR", x = 3.4, z = -4.5 },
		{ name = "RL", x = -3.4, z = 4.5 },
		{ name = "RR", x = 3.4, z = 4.5 },
	}
	for _, w in ipairs(wheelOffsets) do
		local skid = weldPart(model, chassis, "Skid_" .. w.name, Vector3.new(2.7, 2.7, 2.7), CFrame.new(w.x, -1.1, w.z), Color3.fromRGB(30, 30, 30), Enum.Material.SmoothPlastic, Enum.PartType.Ball, true, false)
		skid.Transparency = 1
		skid.CustomPhysicalProperties = PhysicalProperties.new(0.8, 0.01, 0.0, 100, 100)

		weldPart(model, chassis, "Roda_" .. w.name, Vector3.new(1.3, 2.7, 2.7), CFrame.new(w.x * 1.06, -1.1, w.z), Color3.fromRGB(32, 34, 38), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder, false, true)
		weldPart(model, chassis, "Calota_" .. w.name, Vector3.new(1.4, 1.5, 1.5), CFrame.new(w.x * 1.07, -1.1, w.z), Color3.fromRGB(220, 224, 232), Enum.Material.Metal, Enum.PartType.Cylinder, false, true)
	end

	-- 3. Carroceria pintável (peças marcadas para o sistema de Skins trocar cor/material ao vivo!)
	local bodyParts = {
		weldPart(model, chassis, "Capo", Vector3.new(7.2, 0.6, 5.2), CFrame.new(0, 1.15, -4.2), Color3.fromRGB(252, 205, 35), Enum.Material.SmoothPlastic, nil, false, true),
		weldPart(model, chassis, "PortaMalas", Vector3.new(7.2, 0.7, 3.6), CFrame.new(0, 1.2, 5.0), Color3.fromRGB(252, 205, 35), Enum.Material.SmoothPlastic, nil, false, true),
		weldPart(model, chassis, "CabineTeto", Vector3.new(6.4, 0.5, 5.6), CFrame.new(0, 3.6, 0.6), Color3.fromRGB(248, 198, 28), Enum.Material.SmoothPlastic, nil, false, true),
	}
	chassis:SetAttribute("SkinRole", "Primary")
	for _, bp in ipairs(bodyParts) do
		bp:SetAttribute("SkinRole", "Primary")
	end

	weldPart(model, chassis, "ParaBrisa", Vector3.new(6.2, 2.2, 0.35), CFrame.new(0, 2.35, -2.0) * CFrame.Angles(math.rad(-22), 0, 0), Color3.fromRGB(90, 165, 220), Enum.Material.Glass, nil, false, true)
	weldPart(model, chassis, "VidroTraseiro", Vector3.new(6.2, 2.1, 0.35), CFrame.new(0, 2.35, 3.3) * CFrame.Angles(math.rad(20), 0, 0), Color3.fromRGB(70, 130, 180), Enum.Material.Glass, nil, false, true)

	for _, sx in ipairs({ -2.95, 2.95 }) do
		weldPart(model, chassis, "ColunaF", Vector3.new(0.4, 2.4, 0.4), CFrame.new(sx, 2.35, -1.6), Color3.fromRGB(35, 38, 44), Enum.Material.SmoothPlastic, nil, false, true)
		weldPart(model, chassis, "ColunaT", Vector3.new(0.4, 2.4, 0.4), CFrame.new(sx, 2.35, 3.0), Color3.fromRGB(35, 38, 44), Enum.Material.SmoothPlastic, nil, false, true)
		local stripe = weldPart(model, chassis, "FaixaLateral", Vector3.new(0.15, 0.7, 12.6), CFrame.new(sx * 1.26, 0.15, 0), Color3.fromRGB(25, 27, 32), Enum.Material.SmoothPlastic, nil, false, true)
		stripe:SetAttribute("SkinRole", "Accent")
	end

	weldPart(model, chassis, "ParaChoqueF", Vector3.new(7.6, 0.9, 0.8), CFrame.new(0, -0.35, -7.2), Color3.fromRGB(45, 48, 55), Enum.Material.Metal, nil, false, true)
	weldPart(model, chassis, "ParaChoqueT", Vector3.new(7.6, 0.9, 0.8), CFrame.new(0, -0.35, 7.2), Color3.fromRGB(45, 48, 55), Enum.Material.Metal, nil, false, true)

	-- Neon embaixo do carro (ativado nas skins especiais!)
	local underglow = weldPart(model, chassis, "NeonBaixo", Vector3.new(6.0, 0.25, 11.0), CFrame.new(0, -1.0, 0), Color3.fromRGB(255, 215, 50), Enum.Material.Neon, nil, false, true)
	underglow.Transparency = 1
	underglow:SetAttribute("SkinRole", "Underglow")

	for _, sx in ipairs({ -2.4, 2.4 }) do
		local farol = weldPart(model, chassis, "Farol", Vector3.new(1.5, 0.7, 0.3), CFrame.new(sx, 0.35, -7.15), Color3.fromRGB(255, 248, 200), Enum.Material.Neon, nil, false, true)
		local spot = Instance.new("SpotLight")
		spot.Face = Enum.NormalId.Front
		spot.Range = 55
		spot.Angle = 55
		spot.Brightness = 2.4
		spot.Color = Color3.fromRGB(255, 245, 205)
		spot.Parent = farol
		weldPart(model, chassis, "Lanterna", Vector3.new(1.6, 0.7, 0.3), CFrame.new(sx, 0.35, 7.15), Color3.fromRGB(165, 25, 25), Enum.Material.Neon, nil, false, true)
	end

	local plate = weldPart(model, chassis, "PlacaCarro", Vector3.new(2.6, 0.75, 0.2), CFrame.new(0, -0.2, 7.55), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false, true)
	addLabel(plate, Enum.NormalId.Back, "OSA-18", Color3.fromRGB(20, 45, 110))

	local signTop = weldPart(model, chassis, "LuminosoTaxi", Vector3.new(4.2, 1.15, 1.5), CFrame.new(0, 4.35, 0.5), Color3.fromRGB(255, 232, 95), Enum.Material.Neon, nil, false, true)
	signTop:SetAttribute("SkinRole", "Sign")
	addLabel(signTop, Enum.NormalId.Front, "CORRE MALUCO", Color3.fromRGB(25, 25, 25))
	addLabel(signTop, Enum.NormalId.Back, "CORRE MALUCO", Color3.fromRGB(25, 25, 25))

	-- Trilhas de drift nas rodas traseiras
	for _, sideName in ipairs({ "RL", "RR" }) do
		local sx = sideName == "RL" and -3.4 or 3.4
		local a0 = Instance.new("Attachment")
		a0.Name = "DriftA0_" .. sideName
		a0.Position = Vector3.new(sx - 0.35, -2.2, 4.5)
		a0.Parent = chassis

		local a1 = Instance.new("Attachment")
		a1.Name = "DriftA1_" .. sideName
		a1.Position = Vector3.new(sx + 0.35, -2.2, 4.5)
		a1.Parent = chassis

		local trail = Instance.new("Trail")
		trail.Name = "DriftTrail_" .. sideName
		trail.Attachment0 = a0
		trail.Attachment1 = a1
		trail.Lifetime = 0.45
		trail.Color = ColorSequence.new(Color3.fromRGB(255, 195, 55), Color3.fromRGB(220, 220, 220))
		trail.Transparency = NumberSequence.new(0.25, 1)
		trail.LightEmission = 0.4
		trail.Enabled = false
		trail.Parent = chassis

		local smoke = Instance.new("ParticleEmitter")
		smoke.Name = "DriftSmoke_" .. sideName
		smoke.Rate = 28
		smoke.Lifetime = NumberRange.new(0.25, 0.5)
		smoke.Speed = NumberRange.new(4, 10)
		smoke.SpreadAngle = Vector2.new(35, 35)
		smoke.Size = NumberSequence.new(0.6, 2.2)
		smoke.Color = ColorSequence.new(Color3.fromRGB(255, 200, 75), Color3.fromRGB(235, 235, 235))
		smoke.Transparency = NumberSequence.new(0.2, 1)
		smoke.LightEmission = 0.3
		smoke.Enabled = false
		smoke.Parent = a0
	end

	-- 4. VehicleSeat + ProximityPrompt exclusivo do dono
	local seat = Instance.new("VehicleSeat")
	seat.Name = "DriverSeat"
	seat.Size = Vector3.new(2.6, 0.8, 2.6)
	seat.CFrame = chassis.CFrame * CFrame.new(0, 1.25, 0.4)
	seat.Color = Color3.fromRGB(40, 42, 48)
	seat.Material = Enum.Material.SmoothPlastic
	seat.HeadsUpDisplay = false
	seat.MaxSpeed = 90
	seat.Torque = 10
	seat.TurnSpeed = 2
	seat.CanCollide = false
	seat.Parent = model

	local seatWeld = Instance.new("WeldConstraint")
	seatWeld.Part0 = chassis
	seatWeld.Part1 = seat
	seatWeld.Parent = seat

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Dirigir"
	prompt.ObjectText = "Táxi de " .. player.DisplayName
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.Parent = seat

	prompt.Triggered:Connect(function(plr)
		if plr.UserId ~= player.UserId then
			return
		end
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and not seat.Occupant then
			seat:Sit(hum)
		end
	end)

	-- Impede outro jogador de roubar o carro em multiplayer e transfere posse de rede ao dono
	seat:GetPropertyChangedSignal("Occupant"):Connect(function()
		local occ = seat.Occupant
		prompt.Enabled = (occ == nil)
		if occ then
			local plr = Players:GetPlayerFromCharacter(occ.Parent)
			if plr and plr.UserId ~= player.UserId then
				occ.Jump = true
				return
			end
			if plr then
				pcall(function()
					chassis:SetNetworkOwner(plr)
				end)
			end
		end
	end)

	model.Parent = carsFolder
	return model
end

local honkPhrases = {
	"BIIIII! SAI DA FRENTE!",
	"FOM FOM! TÔ NO CORRE!",
	"BI-BIII! OSASCO NÃO PARA!",
	"PASSA QUE É DOGÃO!",
}

local function triggerHonkEffect(car)
	local chassis = car and car:FindFirstChild("Chassi")
	if not chassis then
		return
	end
	car:SetAttribute("LastHonkTime", os.clock())

	local oldBill = chassis:FindFirstChild("BuzinaGui")
	if oldBill then
		oldBill:Destroy()
	end
	local bill = Instance.new("BillboardGui")
	bill.Name = "BuzinaGui"
	bill.Size = UDim2.fromOffset(230, 44)
	bill.StudsOffset = Vector3.new(0, 7.2, 0)
	bill.AlwaysOnTop = true
	bill.Parent = chassis

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(250, 200, 35)
	lbl.TextColor3 = Color3.fromRGB(20, 20, 20)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Text = honkPhrases[math.random(1, #honkPhrases)]
	lbl.Parent = bill

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = lbl

	local ring = Instance.new("Part")
	ring.Name = "OndaBuzina"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.4, 8, 8)
	ring.CFrame = chassis.CFrame * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90))
	ring.Color = Color3.fromRGB(255, 225, 70)
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.35
	ring.Anchored = true
	ring.CanCollide = false
	ring.Parent = carsFolder

	task.spawn(function()
		for step = 1, 10 do
			if not ring.Parent then
				break
			end
			local s = 8 + step * 3.4
			ring.Size = Vector3.new(0.35, s, s)
			ring.Transparency = 0.35 + step * 0.065
			task.wait(0.03)
		end
		if ring.Parent then
			ring:Destroy()
		end
		task.wait(0.75)
		if bill.Parent then
			bill:Destroy()
		end
	end)
end

local function resetCar(car)
	local chassis = car and car:FindFirstChild("Chassi")
	if not chassis then
		return
	end
	local pos = chassis.Position
	local outOfBounds = pos.Y < -5 or pos.Z < -420 or pos.Z > 540 or pos.X < -1220 or pos.X > 1360
	local targetCF
	if outOfBounds then
		local sx = car:GetAttribute("SpawnX") or -760
		local sy = car:GetAttribute("SpawnY") or 3.8
		local sz = car:GetAttribute("SpawnZ") or 102
		targetCF = CFrame.new(sx, sy + 1.5, sz)
	else
		local look = chassis.CFrame.LookVector
		local flatLook = Vector3.new(look.X, 0, look.Z)
		if flatLook.Magnitude < 0.05 then
			flatLook = Vector3.new(0, 0, -1)
		end
		local safePos = Vector3.new(pos.X, math.max(pos.Y + 3.2, 4.5), pos.Z)
		targetCF = CFrame.lookAt(safePos, safePos + flatLook.Unit)
	end
	chassis.AssemblyLinearVelocity = Vector3.zero
	chassis.AssemblyAngularVelocity = Vector3.zero
	car:PivotTo(targetCF)
end

local playerCars = {}
local nextSlot = 0

local function summonCarToPlayer(player)
	local car = playerCars[player]
	if not car or not car.Parent then
		return
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = car:FindFirstChild("DriverSeat")
	local chassis = car:FindFirstChild("Chassi")
	if not root or not hum or not seat or not chassis then
		return
	end
	if seat.Occupant then
		return
	end

	local fwd = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	if fwd.Magnitude < 0.05 then
		fwd = Vector3.new(0, 0, -1)
	end
	local targetPos = root.Position + fwd.Unit * 10 + Vector3.new(0, 2.5, 0)
	chassis.AssemblyLinearVelocity = Vector3.zero
	chassis.AssemblyAngularVelocity = Vector3.zero
	car:PivotTo(CFrame.lookAt(targetPos, targetPos + fwd.Unit))
	task.defer(function()
		if hum.Parent and not seat.Occupant then
			seat:Sit(hum)
		end
	end)
end

carEvent.OnServerEvent:Connect(function(player, action)
	local car = playerCars[player]
	if not car or not car.Parent then
		return
	end

	if action == "Summon" then
		summonCarToPlayer(player)
		return
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local seat = hum and hum.SeatPart
	if not seat or seat.Parent ~= car then
		return
	end

	if action == "Honk" then
		triggerHonkEffect(car)
	elseif action == "Reset" then
		resetCar(car)
	end
end)

local function onPlayerAdded(player)
	nextSlot = (nextSlot % 16) + 1
	local car = createArcadeCar(player, nextSlot)
	playerCars[player] = car
end

local function onPlayerRemoving(player)
	local car = playerCars[player]
	if car and car.Parent then
		car:Destroy()
	end
	playerCars[player] = nil
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, plr in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, plr)
end

print("Corre Maluco: carro multiplayer pronto")
