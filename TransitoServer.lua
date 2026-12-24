-- Corre Maluco Osasco — Etapa 5: Trânsito de Carros e Ônibus
-- Colar em: ServerScriptService > Script (nome sugerido: TransitoServer)
-- Carros e ônibus municipais estilizados circulando nos dois sentidos da Av. dos Autonomistas
-- (incluindo a faixa exclusiva de ônibus!) e nas avenidas paralelas, sem invadir quarteirões.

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

-- Constrói um carro de trânsito leve (8 Parts, frente em -Z)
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

	-- 2 eixos visuais simples (otimizado)
	makePart(model, "RodasF", Vector3.new(7.2, 2.2, 2.2), CFrame.new(0, -1.0, -4.0), rootCF, Color3.fromRGB(32, 34, 38), Enum.Material.SmoothPlastic, false, Enum.PartType.Cylinder)
	makePart(model, "RodasT", Vector3.new(7.2, 2.2, 2.2), CFrame.new(0, -1.0, 4.0), rootCF, Color3.fromRGB(32, 34, 38), Enum.Material.SmoothPlastic, false, Enum.PartType.Cylinder)

	return model, yaw
end

-- Constrói um ônibus municipal de Osasco (9 Parts, frente em -Z)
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
	Color3.fromRGB(215, 55, 55),   -- vermelho
	Color3.fromRGB(50, 115, 205),  -- azul
	Color3.fromRGB(230, 234, 240), -- branco
	Color3.fromRGB(130, 138, 148), -- prata
	Color3.fromRGB(55, 165, 90),   -- verde
	Color3.fromRGB(55, 62, 74),    -- grafite
	Color3.fromRGB(235, 130, 40),  -- laranja
}

local busRoutes = {
	"KM 18 ↔ CENTRO",
	"AUTONOMISTAS EXPRESS",
	"OSASCO ↔ VILA YARA",
	"ESTAÇÃO ↔ BELA VISTA",
	"SHOPPING ↔ KM 18",
	"RODOVIÁRIA ↔ QUITAÚNA",
}

-- Faixas seguras do Mapa 2x de Osasco (100% no asfalto, nunca invadem canteiro ou quarteirão)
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
		speed = speed,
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
		speed = speed,
		halfLen = 13.5,
	})
end

-- 1. Av. dos Autonomistas (z = 40): carros nos dois sentidos + ônibus na faixa exclusiva
for i = 0, 4 do
	local xEast = MIN_X + 180 + i * 470
	local xWest = MAX_X - 160 - i * 470
	addCar(xEast, 49.5, 1, 36 + (i % 3) * 4)   -- Leste (Km 18 -> Vila Yara)
	addCar(xWest, 30.5, -1, 36 + (i % 3) * 4)  -- Oeste (Vila Yara -> Km 18)
end

for i = 0, 2 do
	addBus(MIN_X + 260 + i * 780, 60.5, 1, 27, true)   -- Ônibus faixa sul (Leste)
	addBus(MAX_X - 280 - i * 780, 19.5, -1, 27, false) -- Ônibus faixa norte (Oeste)
end

-- 2. Trânsito leve nas avenidas paralelas (Av. Marechal Rondon z = -240 e Av. Santo Antônio z = 260)
addCar(-600, -231, 1, 32)
addCar(400, -249, -1, 32)
addCar(-300, 269, 1, 32)
addCar(600, 251, -1, 32)

-- Verifica se algum táxi do jogador está bem na frente na mesma faixa (evita batida injusta parado)
local function isPlayerCarAhead(v)
	local carsFolder = Workspace:FindFirstChild("CarrosOsasco")
	if not carsFolder then
		return false
	end
	for _, car in ipairs(carsFolder:GetChildren()) do
		local ch = car:FindFirstChild("Chassi")
		if ch then
			local dz = math.abs(ch.Position.Z - v.z)
			if dz < 8.5 then
				local dx = (ch.Position.X - v.x) * v.dirX
				if dx > v.halfLen and dx < v.halfLen + 22 then
					return true
				end
			end
		end
	end
	return false
end

-- Loop único leve (~33 FPS) para movimentar todo o trânsito de Osasco
task.spawn(function()
	while trafficFolder.Parent do
		local dt = task.wait(0.03)
		for _, v in ipairs(vehicles) do
			if v.model.Parent then
				local curSpeed = isPlayerCarAhead(v) and 0 or v.speed
				if curSpeed > 0 then
					v.x += v.dirX * curSpeed * dt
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

print("Corre Maluco: transito pronto (" .. tostring(#vehicles) .. " veiculos)")
