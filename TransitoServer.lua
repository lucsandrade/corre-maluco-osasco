-- Corre Maluco Osasco V4 — Trânsito Otimizado de Carros e Ônibus (sem ghosting entre veículos)
-- Colar em: ServerScriptService > Script (nome sugerido: TransitoServer)

local Workspace = game:GetService("Workspace")

local FOLDER_NAME = "TransitoOsasco"
local oldFolder = Workspace:FindFirstChild(FOLDER_NAME)
if oldFolder then
	oldFolder:Destroy()
end

local trafficFolder = Instance.new("Folder")
trafficFolder.Name = FOLDER_NAME
trafficFolder.Parent = Workspace

local MIN_X = -1140
local MAX_X = 1280
local SPAN_X = MAX_X - MIN_X

local function makePart(parent, name, size, relCF, rootCF, color, material, canCollide, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Shape = shape or Enum.PartType.Block
	p.CFrame = rootCF * relCF
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = canCollide == true
	p.CanQuery = (canCollide == true)
	p.CanTouch = (canCollide == true)
	if canCollide == true then
		p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.08, 0.0, 100, 100)
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function addBusSign(board, face, text)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 22
	gui.Parent = board

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(0.95, 0.85)
	lbl.Position = UDim2.fromScale(0.025, 0.075)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(255, 225, 65)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Parent = gui
end

local function createTrafficCar(index, startPos, dirX, color)
	local model = Instance.new("Model")
	model.Name = "CarroTransito_" .. tostring(index)
	model.Parent = trafficFolder

	local yaw = dirX > 0 and math.rad(-90) or math.rad(90)
	local rootCF = CFrame.new(startPos) * CFrame.Angles(0, yaw, 0)

	local body = makePart(model, "Corpo", Vector3.new(6.8, 2.1, 13.0), CFrame.new(0, 0, 0), rootCF, color, Enum.Material.SmoothPlastic, true)
	model.PrimaryPart = body

	makePart(model, "Cabine", Vector3.new(6.0, 2.0, 6.2), CFrame.new(0, 1.9, 0.5), rootCF, color, Enum.Material.SmoothPlastic, false)
	makePart(model, "Vidros", Vector3.new(6.15, 1.4, 5.4), CFrame.new(0, 1.95, 0.5), rootCF, Color3.fromRGB(65, 105, 145), Enum.Material.Glass, false)
	makePart(model, "Farol", Vector3.new(5.6, 0.6, 0.25), CFrame.new(0, 0.15, -6.55), rootCF, Color3.fromRGB(255, 248, 200), Enum.Material.Neon, false)
	makePart(model, "Lanterna", Vector3.new(5.6, 0.6, 0.25), CFrame.new(0, 0.15, 6.55), rootCF, Color3.fromRGB(215, 35, 35), Enum.Material.Neon, false)
	makePart(model, "RodasF", Vector3.new(7.2, 2.2, 2.2), CFrame.new(0, -1.0, -4.0), rootCF, Color3.fromRGB(32, 34, 38), Enum.Material.SmoothPlastic, false, Enum.PartType.Cylinder)
	makePart(model, "RodasT", Vector3.new(7.2, 2.2, 2.2), CFrame.new(0, -1.0, 4.0), rootCF, Color3.fromRGB(32, 34, 38), Enum.Material.SmoothPlastic, false, Enum.PartType.Cylinder)

	return model, yaw
end

local function createOsascoBus(index, startPos, dirX, mainColor, stripeColor, routeText)
	local model = Instance.new("Model")
	model.Name = "OnibusOsasco_" .. tostring(index)
	model.Parent = trafficFolder

	local yaw = dirX > 0 and math.rad(-90) or math.rad(90)
	local rootCF = CFrame.new(startPos) * CFrame.Angles(0, yaw, 0)

	local body = makePart(model, "CorpoOnibus", Vector3.new(8.2, 7.2, 24.5), CFrame.new(0, 0, 0), rootCF, mainColor, Enum.Material.SmoothPlastic, true)
	model.PrimaryPart = body

	makePart(model, "FaixaOnibus", Vector3.new(8.35, 1.8, 24.6), CFrame.new(0, -1.1, 0), rootCF, stripeColor, Enum.Material.SmoothPlastic, false)
	makePart(model, "JanelasLaterais", Vector3.new(8.35, 2.8, 20.5), CFrame.new(0, 1.3, 0.5), rootCF, Color3.fromRGB(58, 92, 130), Enum.Material.Glass, false)
	makePart(model, "ParaBrisaOnibus", Vector3.new(7.4, 3.2, 0.3), CFrame.new(0, 1.0, -12.3), rootCF, Color3.fromRGB(72, 118, 165), Enum.Material.Glass, false)
	makePart(model, "Farol", Vector3.new(6.8, 0.7, 0.3), CFrame.new(0, -2.2, -12.3), rootCF, Color3.fromRGB(255, 248, 200), Enum.Material.Neon, false)
	makePart(model, "Lanterna", Vector3.new(6.8, 0.7, 0.3), CFrame.new(0, -2.2, 12.3), rootCF, Color3.fromRGB(220, 35, 35), Enum.Material.Neon, false)

	local letreiro = makePart(model, "LetreiroLinha", Vector3.new(6.4, 1.1, 0.3), CFrame.new(0, 2.85, -12.35), rootCF, Color3.fromRGB(20, 22, 28), Enum.Material.SmoothPlastic, false)
	addBusSign(letreiro, Enum.NormalId.Front, routeText)

	makePart(model, "RodasF", Vector3.new(8.6, 2.8, 2.8), CFrame.new(0, -3.4, -7.8), rootCF, Color3.fromRGB(30, 32, 36), Enum.Material.SmoothPlastic, false, Enum.PartType.Cylinder)
	makePart(model, "RodasT", Vector3.new(8.6, 2.8, 2.8), CFrame.new(0, -3.4, 7.8), rootCF, Color3.fromRGB(30, 32, 36), Enum.Material.SmoothPlastic, false, Enum.PartType.Cylinder)

	return model, yaw
end

local carColors = {
	Color3.fromRGB(215, 55, 55),
	Color3.fromRGB(50, 115, 205),
	Color3.fromRGB(230, 234, 240),
	Color3.fromRGB(130, 138, 148),
	Color3.fromRGB(55, 165, 90),
	Color3.fromRGB(55, 62, 74),
	Color3.fromRGB(235, 130, 40),
}

local busRoutes = {
	"KM 18 ↔ CENTRO",
	"AUTONOMISTAS EXPRESS",
	"OSASCO ↔ VILA YARA",
	"ESTAÇÃO ↔ BELA VISTA",
	"SHOPPING ↔ KM 18",
	"RODOVIÁRIA ↔ QUITAÚNA",
	"CASTELLO BRANCO EXPRESS",
	"ROCHDALE ↔ CENTRO",
}

local vehicles = {}
local vIndex = 0

local function addCar(x, z, dirX, speed)
	vIndex += 1
	local col = carColors[(vIndex % #carColors) + 1]
	local model, yaw = createTrafficCar(vIndex, Vector3.new(x, 2.95, z), dirX, col)
	table.insert(vehicles, {
		model = model,
		x = x,
		y = 2.95,
		z = z,
		dirX = dirX,
		yaw = yaw,
		baseSpeed = speed,
		curSpeed = speed,
		halfLen = 7.5,
	})
end

local function addBus(x, z, dirX, speed, isBlue)
	vIndex += 1
	local mainCol = isBlue and Color3.fromRGB(236, 240, 246) or Color3.fromRGB(245, 242, 232)
	local stripeCol = isBlue and Color3.fromRGB(38, 105, 195) or Color3.fromRGB(48, 158, 78)
	local route = busRoutes[(vIndex % #busRoutes) + 1]
	local model, yaw = createOsascoBus(vIndex, Vector3.new(x, 5.5, z), dirX, mainCol, stripeCol, route)
	table.insert(vehicles, {
		model = model,
		x = x,
		y = 5.5,
		z = z,
		dirX = dirX,
		yaw = yaw,
		baseSpeed = speed,
		curSpeed = speed,
		halfLen = 13.5,
	})
end

for i = 0, 4 do
	local xEast = MIN_X + 180 + i * 470
	local xWest = MAX_X - 160 - i * 470
	addCar(xEast, 49.5, 1, 36 + (i % 3) * 4)
	addCar(xWest, 30.5, -1, 36 + (i % 3) * 4)
end

for i = 0, 2 do
	addBus(MIN_X + 260 + i * 780, 60.5, 1, 27, true)
	addBus(MAX_X - 280 - i * 780, 19.5, -1, 27, false)
end

addCar(-600, -227, 1, 32)
addCar(400, -253, -1, 32)
addCar(-300, 269, 1, 32)
addCar(600, 251, -1, 32)

-- Rodovia Castello Branco (SP-280, Z = -700): tráfego expresso em 2 sentidos
for i = 0, 3 do
	local xEast = MIN_X + 200 + i * 580
	local xWest = MAX_X - 200 - i * 580
	addCar(xEast, -682, 1, 54 + (i % 3) * 4)
	addCar(xWest, -718, -1, 54 + (i % 3) * 4)
end
addBus(-420, -674, 1, 38, true)
addBus(640, -726, -1, 38, false)

-- Av. Brasil / Rochdale (Zona Norte, Z = -960)
addCar(-500, -950, 1, 34)
addCar(500, -970, -1, 34)

local cachedCarsFolder = Workspace:FindFirstChild("CarrosOsasco")

local function getTargetSpeed(v, idx)
	-- 1. Respeita veículos do jogador à frente na mesma faixa
	if not cachedCarsFolder or not cachedCarsFolder.Parent then
		cachedCarsFolder = Workspace:FindFirstChild("CarrosOsasco")
	end
	if cachedCarsFolder then
		for _, car in ipairs(cachedCarsFolder:GetChildren()) do
			local ch = car:FindFirstChild("Chassi")
			if ch then
				if math.abs(ch.Position.Z - v.z) < 8.5 then
					local dx = (ch.Position.X - v.x) * v.dirX
					if dx > v.halfLen and dx < v.halfLen + 24 then
						return 0
					end
				end
			end
		end
	end

	-- 2. Respeita outros veículos do trânsito na mesma faixa (evita ghosting/fusão!)
	for j, other in ipairs(vehicles) do
		if j ~= idx and other.dirX == v.dirX and math.abs(other.z - v.z) < 5.0 then
			local rawDx = (other.x - v.x) * v.dirX
			-- Considera wrap-around nas pontas do mapa
			if rawDx < -SPAN_X * 0.5 then
				rawDx += SPAN_X
			end
			local minGap = v.halfLen + other.halfLen + 14
			if rawDx > 0 and rawDx < minGap then
				return math.min(v.baseSpeed, other.curSpeed * 0.75)
			elseif rawDx > 0 and rawDx < minGap + 18 then
				return math.min(v.baseSpeed, other.curSpeed)
			end
		end
	end

	return v.baseSpeed
end

-- Loop otimizado a 20 Hz (reduz tráfego de rede e mantém movimento suave)
task.spawn(function()
	while trafficFolder.Parent do
		local dt = task.wait(0.05)
		for idx, v in ipairs(vehicles) do
			if v.model.Parent then
				local target = getTargetSpeed(v, idx)
				local lerpRate = target < v.curSpeed and 8 or 3
				v.curSpeed = v.curSpeed + (target - v.curSpeed) * math.min(dt * lerpRate, 1)
				if v.curSpeed > 0.3 then
					v.x += v.dirX * v.curSpeed * dt
					if v.x > MAX_X then
						v.x -= SPAN_X
					elseif v.x < MIN_X then
						v.x += SPAN_X
					end
					v.model:PivotTo(CFrame.new(v.x, v.y, v.z) * CFrame.Angles(0, v.yaw, 0))
				end
			end
		end
	end
end)

print("Corre Maluco V4: transito otimizado sem ghosting (" .. tostring(#vehicles) .. " veiculos)")
