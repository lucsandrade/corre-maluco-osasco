-- Corre Maluco Osasco — Etapa 1: Mapa 2x de Osasco (baseado na geografia real)
-- Colar em: ServerScriptService > Script (nome sugerido: MapaLimpoServer)
-- Escala 2x (~2800 x 1500 studs) com bairros e marcos reais de Osasco:
-- Quitaúna, Km 18 (Estação Comandante Sampaio), Av. dos Autonomistas (6 faixas + faixa de ônibus),
-- Bela Vista, Parque de Osasco, Centro, Calçadão (Rua Antônio Agu) com carrinhos de Dogão e pombos,
-- Largo de Osasco, Estação Osasco (Linhas 8 & 9) com trem em movimento, Rodoviária,
-- Ponte Metálica (Viaduto Reinaldo de Oliveira) integrada à Av. Fuad Auada, Vila Yara e Rio Tietê.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

-- Iluminação limpa de fim de tarde em Osasco (sem alterar Lighting.Technology)
Lighting.ClockTime = 16.3
Lighting.Brightness = 2.4
Lighting.OutdoorAmbient = Color3.fromRGB(115, 120, 130)

local oldAtmo = Lighting:FindFirstChild("OsascoAtmosfera")
if oldAtmo then
	oldAtmo:Destroy()
end
local atmo = Instance.new("Atmosphere")
atmo.Name = "OsascoAtmosfera"
atmo.Density = 0.22
atmo.Offset = 0.25
atmo.Color = Color3.fromRGB(235, 212, 182)
atmo.Decay = Color3.fromRGB(175, 185, 210)
atmo.Glare = 0.25
atmo.Haze = 0.9
atmo.Parent = Lighting

-- V2: Pós-processamento cinematográfico "Quadrado Premium" (leve, sem alterar Lighting.Technology)
for _, fxName in ipairs({ "OsascoBloom", "OsascoSunRays", "OsascoColor" }) do
	local oldFx = Lighting:FindFirstChild(fxName)
	if oldFx then
		oldFx:Destroy()
	end
end

local bloom = Instance.new("BloomEffect")
bloom.Name = "OsascoBloom"
bloom.Intensity = 0.45
bloom.Size = 22
bloom.Threshold = 1.1
bloom.Parent = Lighting

local sunRays = Instance.new("SunRaysEffect")
sunRays.Name = "OsascoSunRays"
sunRays.Intensity = 0.14
sunRays.Spread = 0.65
sunRays.Parent = Lighting

local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "OsascoColor"
cc.Brightness = 0.03
cc.Contrast = 0.14
cc.Saturation = 0.18
cc.TintColor = Color3.fromRGB(255, 248, 238)
cc.Parent = Lighting

-- Nuvens 3D no céu de Osasco
local terrain = Workspace:FindFirstChildOfClass("Terrain")
if terrain then
	local oldClouds = terrain:FindFirstChild("OsascoNuvens")
	if oldClouds then
		oldClouds:Destroy()
	end
	local clouds = Instance.new("Clouds")
	clouds.Name = "OsascoNuvens"
	clouds.Cover = 0.48
	clouds.Density = 0.55
	clouds.Color = Color3.fromRGB(255, 240, 222)
	clouds.Parent = terrain
end

-- Limpa versões anteriores do mapa e o SpawnLocation padrão
for _, name in ipairs({ "MapaLimpo", "MapaExpandido", "Cidade", "VisualMaxKm18", "VisualKm18", "TaxiPrototipo", "SpawnLocation" }) do
	local old = Workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

local folder = Instance.new("Folder")
folder.Name = "MapaLimpo"
folder.Parent = Workspace

local function makePart(name, size, pos, color, material, rot, canCollide)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CFrame.new(pos) * (rot or CFrame.new())
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = canCollide == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = folder
	return p
end

local function addSignFace(board, face, text, textColor)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 20
	gui.Parent = board

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.94, 0.86)
	label.Position = UDim2.fromScale(0.03, 0.07)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.Parent = gui
end

local function sideSign(x, z, text, rotY, color, width)
	local rot = CFrame.Angles(0, math.rad(rotY or 0), 0)
	local w = width or 52
	local board = makePart("Placa", Vector3.new(w, 9, 1.5), Vector3.new(x, 12.5, z), color, Enum.Material.SmoothPlastic, rot, false)
	makePart("PostePlaca", Vector3.new(1.5, 12, 1.5), Vector3.new(x, 5.5, z), Color3.fromRGB(70, 74, 82), Enum.Material.Metal, nil, false)
	addSignFace(board, Enum.NormalId.Back, text)
	addSignFace(board, Enum.NormalId.Front, text)
end

-- Pórtico rodoviário sobre avenida: pilares sempre nas calçadas laterais
local function gantrySign(x, z, spanHalf, heightY, text, color, rotY)
	local rot = CFrame.Angles(0, math.rad(rotY or 0), 0)
	local boardWidth = spanHalf * 2 + 4
	local board = makePart("PlacaPortico", Vector3.new(boardWidth, 7, 1.5), Vector3.new(x, heightY, z), color, Enum.Material.SmoothPlastic, rot, false)
	for _, side in ipairs({ -1, 1 }) do
		local pPos = (CFrame.new(x, heightY / 2, z) * rot * CFrame.new(side * spanHalf, 0, 0)).Position
		makePart("PostePortico", Vector3.new(1.5, heightY, 1.5), pPos, Color3.fromRGB(75, 80, 88), Enum.Material.Metal, rot, false)
	end
	addSignFace(board, Enum.NormalId.Back, text)
	addSignFace(board, Enum.NormalId.Front, text)
end

local function makeTree(x, z, scale)
	local s = scale or 1
	makePart("TroncoArvore", Vector3.new(1.6 * s, 7.5 * s, 1.6 * s), Vector3.new(x, 1 + 3.75 * s, z), Color3.fromRGB(108, 72, 46), Enum.Material.Wood, nil, false)
	makePart("CopaArvore", Vector3.new(8.2 * s, 7.0 * s, 8.2 * s), Vector3.new(x, 1 + 9.2 * s, z), Color3.fromRGB(56, 152, 70), Enum.Material.SmoothPlastic, nil, false)
end

local function makeStreetLight(x, z)
	makePart("PosteLuz", Vector3.new(0.85, 16, 0.85), Vector3.new(x, 9, z), Color3.fromRGB(88, 94, 104), Enum.Material.Metal, nil, false)
	makePart("BracoLuz", Vector3.new(0.65, 0.65, 9), Vector3.new(x, 17, z), Color3.fromRGB(88, 94, 104), Enum.Material.Metal, nil, false)
	makePart("Luminaria", Vector3.new(1.3, 0.5, 2.4), Vector3.new(x, 16.6, z - 4.1), Color3.fromRGB(255, 240, 190), Enum.Material.Neon, nil, false)
	makePart("Luminaria", Vector3.new(1.3, 0.5, 2.4), Vector3.new(x, 16.6, z + 4.1), Color3.fromRGB(255, 240, 190), Enum.Material.Neon, nil, false)
end

local function makeTrafficLight(x, z)
	makePart("PosteSemaforo", Vector3.new(0.95, 14, 0.95), Vector3.new(x, 7.6, z), Color3.fromRGB(58, 62, 70), Enum.Material.Metal, nil, false)
	makePart("CaixaSemaforo", Vector3.new(1.9, 4.8, 1.9), Vector3.new(x, 13.0, z), Color3.fromRGB(32, 35, 40), Enum.Material.SmoothPlastic, nil, false)
	makePart("LuzVermelha", Vector3.new(1.1, 1.0, 2.1), Vector3.new(x, 14.3, z), Color3.fromRGB(235, 55, 55), Enum.Material.Neon, nil, false)
	makePart("LuzAmarela", Vector3.new(1.1, 1.0, 2.1), Vector3.new(x, 13.0, z), Color3.fromRGB(250, 200, 45), Enum.Material.Neon, nil, false)
	makePart("LuzVerde", Vector3.new(1.1, 1.0, 2.1), Vector3.new(x, 11.7, z), Color3.fromRGB(55, 220, 100), Enum.Material.Neon, nil, false)
end

local function makeBusStop(x, z, faceZ)
	makePart("AbrigoFundo", Vector3.new(14, 7.5, 0.6), Vector3.new(x, 4.5, z + faceZ * 2.2), Color3.fromRGB(40, 92, 175), Enum.Material.Metal, nil, false)
	makePart("AbrigoTeto", Vector3.new(15.5, 0.6, 5.8), Vector3.new(x, 8.5, z), Color3.fromRGB(235, 240, 246), Enum.Material.Metal, nil, false)
	makePart("BancoOnibus", Vector3.new(10, 1.2, 1.8), Vector3.new(x, 1.8, z + faceZ * 0.9), Color3.fromRGB(190, 195, 205), Enum.Material.Metal, nil, false)
end

local function makeDogaoCart(x, z, rotY)
	local rot = CFrame.Angles(0, math.rad(rotY or 0), 0)
	local base = makePart("CarrinhoDogao", Vector3.new(7.5, 3.3, 3.8), Vector3.new(x, 2.8, z), Color3.fromRGB(228, 232, 238), Enum.Material.Metal, rot, false)
	makePart("ToldoDogao", Vector3.new(8.2, 0.7, 5.0), Vector3.new(x, 7.5, z), Color3.fromRGB(220, 45, 40), Enum.Material.SmoothPlastic, rot, false)
	makePart("FaixaDogao", Vector3.new(8.3, 0.5, 5.1), Vector3.new(x, 7.0, z), Color3.fromRGB(250, 210, 40), Enum.Material.SmoothPlastic, rot, false)
	addSignFace(base, Enum.NormalId.Front, "DOGÃO DE OSASCO", Color3.fromRGB(210, 35, 35))
	addSignFace(base, Enum.NormalId.Back, "DOGÃO DE OSASCO", Color3.fromRGB(210, 35, 35))
end

-- Pombo estilizado de Osasco (detalhe divertido no Calçadão / Largo)
local function makePigeon(x, z, rotY)
	local rot = CFrame.Angles(0, math.rad(rotY or 0), 0)
	makePart("PomboCorpo", Vector3.new(1.1, 0.9, 1.6), Vector3.new(x, 1.55, z), Color3.fromRGB(155, 162, 172), Enum.Material.SmoothPlastic, rot, false)
	local headPos = (CFrame.new(x, 2.15, z) * rot * CFrame.new(0, 0, -0.7)).Position
	makePart("PomboCabeca", Vector3.new(0.65, 0.65, 0.65), headPos, Color3.fromRGB(125, 132, 145), Enum.Material.SmoothPlastic, rot, false)
end

-- ============================================================================
-- 1. TERRENO BASE (2x), RIO TIETÊ, MARGINAL E LINHA DO TREM (CPTM LINHAS 8 & 9)
-- ============================================================================
makePart("Chao", Vector3.new(2800, 2, 1500), Vector3.new(70, -1, 40), Color3.fromRGB(98, 178, 98), Enum.Material.Grass, nil, true)

-- Rio Tietê ao norte
makePart("RioTiete", Vector3.new(2800, 1.2, 120), Vector3.new(70, 0.1, -520), Color3.fromRGB(52, 132, 185), Enum.Material.Glass, nil, false)
makePart("MargemRio", Vector3.new(2800, 1.6, 36), Vector3.new(70, 0.4, -444), Color3.fromRGB(88, 168, 96), Enum.Material.Grass, nil, true)
makePart("MuretaMarginal", Vector3.new(2800, 2.4, 1.8), Vector3.new(70, 2.0, -427), Color3.fromRGB(180, 184, 190), Enum.Material.Concrete, nil, true)

for x = -1160, 1260, 220 do
	makeTree(x, -445, 1.25)
end

-- Linha do Trem CPTM (z = -380)
makePart("LinhaTrem", Vector3.new(2800, 1.1, 28), Vector3.new(70, 0.35, -380), Color3.fromRGB(108, 102, 96), Enum.Material.Concrete, nil, true)
for x = -1240, 1320, 36 do
	makePart("Dormente", Vector3.new(3.2, 0.5, 22), Vector3.new(x, 0.95, -380), Color3.fromRGB(95, 68, 45), Enum.Material.WoodPlanks, nil, false)
end
makePart("TrilhoNorte", Vector3.new(2800, 0.5, 1.1), Vector3.new(70, 1.25, -386), Color3.fromRGB(185, 190, 198), Enum.Material.Metal, nil, false)
makePart("TrilhoSul", Vector3.new(2800, 0.5, 1.1), Vector3.new(70, 1.25, -374), Color3.fromRGB(185, 190, 198), Enum.Material.Metal, nil, false)

-- Trem de 4 vagões da CPTM (animado entre Quitaúna, Km 18, Osasco e Pres. Altino)
local trainParts = {}
for i = -1, 2 do
	local offset = i * 46
	local body = makePart("VagaoTrem", Vector3.new(42, 10.5, 10.5), Vector3.new(offset, 6.7, -380), Color3.fromRGB(224, 230, 238), Enum.Material.Metal, nil, false)
	local stripe = makePart("FaixaTrem", Vector3.new(42.2, 2.2, 10.7), Vector3.new(offset, 4.6, -380), Color3.fromRGB(210, 45, 55), Enum.Material.SmoothPlastic, nil, false)
	local windows = makePart("JanelasTrem", Vector3.new(36, 3.4, 10.8), Vector3.new(offset, 8.4, -380), Color3.fromRGB(45, 65, 95), Enum.Material.Glass, nil, false)
	table.insert(trainParts, { part = body, ox = offset, y = 6.7 })
	table.insert(trainParts, { part = stripe, ox = offset, y = 4.6 })
	table.insert(trainParts, { part = windows, ox = offset, y = 8.4 })
end

task.spawn(function()
	local trainX = -1120
	local dir = 1
	local speed = 82
	while folder.Parent do
		local dt = task.wait(0.05)
		trainX += dir * speed * dt
		if trainX > 1120 then
			trainX = 1120
			dir = -1
			task.wait(1.5)
		elseif trainX < -1120 then
			trainX = -1120
			dir = 1
			task.wait(1.5)
		end
		for _, item in ipairs(trainParts) do
			item.part.CFrame = CFrame.new(trainX + item.ox, item.y, -380)
		end
	end
end)

-- ============================================================================
-- 2. MALHA VIÁRIA REALISTA DE OSASCO (ESCALA 2x)
-- ============================================================================
-- Avenidas horizontais (Leste-Oeste)
-- z = -240: Av. Marechal Rondon / Largo de Osasco
-- z =   40: Av. dos Autonomistas (principal, 56 studs de largura!)
-- z =  260: Av. Santo Antônio / Bela Vista
-- z =  440: Av. Hirant Sanazar / Zona Sul
local horizontalRoads = {
	{ z = -240, width = 36 },
	{ z = 40, width = 56, isAutonomistas = true },
	{ z = 260, width = 36 },
	{ z = 440, width = 34 },
}

-- Avenidas verticais (Norte-Sul)
-- -1040 Quitaúna | -760 Km 18 | -480 Jd. das Flores | -200 Bela Vista/Prefeitura
--    80 Primitiva Vianco | 340 Largo/Centro | 620 Ponte Metálica/Fuad Auada | 920 Vila Yara/Altino | 1180 Divisa SP
local verticalXs = { -1040, -760, -480, -200, 80, 340, 620, 920, 1180 }

local roadMinX, roadMaxX = -1160, 1300
local roadLenX = roadMaxX - roadMinX -- 2460
local roadCenterX = (roadMinX + roadMaxX) / 2 -- 70

local roadMinZ, roadMaxZ = -290, 490
local roadLenZ = roadMaxZ - roadMinZ -- 780
local roadCenterZ = (roadMinZ + roadMaxZ) / 2 -- 100

for _, r in ipairs(horizontalRoads) do
	local sideW = r.width + 18
	makePart("Calcada", Vector3.new(roadLenX, 0.7, sideW), Vector3.new(roadCenterX, 0.35, r.z), Color3.fromRGB(205, 204, 198), Enum.Material.Concrete, nil, true)
	makePart("Rua", Vector3.new(roadLenX, 0.9, r.width), Vector3.new(roadCenterX, 0.45, r.z), Color3.fromRGB(44, 46, 52), Enum.Material.Asphalt, nil, true)

	-- Faixas tracejadas
	for x = roadMinX + 30, roadMaxX - 30, 56 do
		if r.isAutonomistas then
			makePart("Faixa", Vector3.new(22, 0.22, 1.2), Vector3.new(x, 0.98, r.z - 14), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
			makePart("Faixa", Vector3.new(22, 0.22, 1.2), Vector3.new(x, 0.98, r.z + 14), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
		else
			makePart("Faixa", Vector3.new(20, 0.22, 1.5), Vector3.new(x, 0.98, r.z), Color3.fromRGB(255, 220, 85), Enum.Material.SmoothPlastic, nil, false)
		end
	end

	-- Faixa exclusiva de ônibus nas bordas da Av. dos Autonomistas (detalhe real de Osasco!)
	if r.isAutonomistas then
		makePart("FaixaOnibusNorte", Vector3.new(roadLenX, 0.14, 1.0), Vector3.new(roadCenterX, 0.96, r.z - 22.5), Color3.fromRGB(210, 65, 55), Enum.Material.SmoothPlastic, nil, false)
		makePart("FaixaOnibusSul", Vector3.new(roadLenX, 0.14, 1.0), Vector3.new(roadCenterX, 0.96, r.z + 22.5), Color3.fromRGB(210, 65, 55), Enum.Material.SmoothPlastic, nil, false)
	end
end

for _, x in ipairs(verticalXs) do
	makePart("Calcada", Vector3.new(52, 0.7, roadLenZ), Vector3.new(x, 0.35, roadCenterZ), Color3.fromRGB(205, 204, 198), Enum.Material.Concrete, nil, true)
	makePart("Rua", Vector3.new(34, 0.9, roadLenZ), Vector3.new(x, 0.45, roadCenterZ), Color3.fromRGB(44, 46, 52), Enum.Material.Asphalt, nil, true)
	for z = roadMinZ + 30, roadMaxZ - 30, 56 do
		makePart("Faixa", Vector3.new(1.5, 0.22, 20), Vector3.new(x, 0.98, z), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
	end
end

-- Faixas de pedestre na Av. dos Autonomistas (z = 40)
for _, vx in ipairs(verticalXs) do
	if vx ~= 620 then -- em x=620 passa a Ponte Metálica por cima
		for i = -2, 2 do
			makePart("FaixaPedestre", Vector3.new(3.2, 0.24, 46), Vector3.new(vx + i * 7.5, 1.0, 40), Color3.fromRGB(250, 250, 250), Enum.Material.SmoothPlastic, nil, false)
		end
	end
end

-- Canteiro central arborizado e iluminado da Av. dos Autonomistas (trechos entre cruzamentos)
for i = 1, #verticalXs - 1 do
	local x1 = verticalXs[i] + 24
	local x2 = verticalXs[i + 1] - 24
	local len = x2 - x1
	if len > 30 then
		local midX = (x1 + x2) / 2
		makePart("CanteiroAutonomistas", Vector3.new(len, 1.15, 5.2), Vector3.new(midX, 0.98, 40), Color3.fromRGB(78, 168, 88), Enum.Material.Grass, nil, false)
		makeStreetLight(midX - len * 0.25, 40)
		makeStreetLight(midX + len * 0.25, 40)
		makeTree(midX, 40, 1.05)
		makeTree(midX - len * 0.38, 40, 0.95)
		makeTree(midX + len * 0.38, 40, 0.95)
	end
end

-- Semáforos nas esquinas principais da Autonomistas (sempre na calçada!)
for _, vx in ipairs({ -760, -480, -200, 80, 340, 920 }) do
	makeTrafficLight(vx + 22, 72)
	makeTrafficLight(vx - 22, 8)
end

-- Pontos de ônibus ao longo da Autonomistas e da Estação Osasco
makeBusStop(-900, 73, 1)
makeBusStop(-620, 7, -1)
makeBusStop(-60, 73, 1)
makeBusStop(210, 7, -1)
makeBusStop(770, 73, 1)
makeBusStop(340, -264, -1)

-- ============================================================================
-- 3. BASES DOS QUARTEIRÕES (8 colunas x 3 fileiras amplas)
-- ============================================================================
local colDefs = {
	{ x1 = -1012, x2 = -788 }, -- -900 (Quitaúna / Km 18 Oeste)
	{ x1 = -732, x2 = -508 },  -- -620 (Km 18)
	{ x1 = -452, x2 = -228 },  -- -340 (Jardim das Flores / Parque)
	{ x1 = -172, x2 = 52 },    --  -60 (Bela Vista / Prefeitura)
	{ x1 = 108, x2 = 312 },    --  210 (Centro Oeste / Primitiva Vianco)
	{ x1 = 368, x2 = 592 },    --  480 (Centro / Calçadão)
	{ x1 = 648, x2 = 892 },    --  770 (Vila Yara / Shopping)
	{ x1 = 948, x2 = 1152 },   -- 1050 (Vila Yara Leste / Pres. Altino)
}

local rowDefs = {
	{ z1 = -212, z2 = 1 },   -- Norte da Autonomistas
	{ z1 = 79, z2 = 232 },   -- Sul da Autonomistas
	{ z1 = 288, z2 = 413 },  -- Sul da Av. Santo Antônio
}

for _, c in ipairs(colDefs) do
	local cx = (c.x1 + c.x2) / 2
	local sx = c.x2 - c.x1
	for _, r in ipairs(rowDefs) do
		local cz = (r.z1 + r.z2) / 2
		local sz = r.z2 - r.z1
		makePart("BaseQuarteirao", Vector3.new(sx, 1.0, sz), Vector3.new(cx, 0.5, cz), Color3.fromRGB(190, 196, 182), Enum.Material.Concrete, nil, true)
	end
end

-- ============================================================================
-- 4. CALÇADÃO DE OSASCO (RUA ANTÔNIO AGU) + CARRINHOS DE DOGÃO + POMBOS
-- ============================================================================
local calcCenter = Vector3.new(395, 0.75, 110)
local calcRot = CFrame.Angles(0, math.rad(-18), 0)
makePart("Calcadao", Vector3.new(38, 1.0, 280), calcCenter, Color3.fromRGB(228, 214, 188), Enum.Material.Concrete, calcRot, true)

for i = -5, 5 do
	local pPos = (CFrame.new(calcCenter) * calcRot * CFrame.new(0, 0.58, i * 24)).Position
	makePart("PisoCalcadao", Vector3.new(32, 0.2, 3.5), pPos, Color3.fromRGB(188, 162, 132), Enum.Material.Concrete, calcRot, false)
end

-- Arco de entrada do Calçadão
local arcoPos = (CFrame.new(calcCenter) * calcRot * CFrame.new(0, 14.5, 45)).Position
local arcoBoard = makePart("ArcoCalcadao", Vector3.new(36, 5.5, 1.5), arcoPos, Color3.fromRGB(220, 72, 38), Enum.Material.SmoothPlastic, calcRot, false)
addSignFace(arcoBoard, Enum.NormalId.Front, "CALÇADÃO DE OSASCO")
addSignFace(arcoBoard, Enum.NormalId.Back, "CALÇADÃO DE OSASCO")
for _, s in ipairs({ -17, 17 }) do
	local pilarPos = (CFrame.new(calcCenter) * calcRot * CFrame.new(s, 7.2, 45)).Position
	makePart("PilarCalcadao", Vector3.new(1.6, 15, 1.6), pilarPos, Color3.fromRGB(70, 76, 86), Enum.Material.Metal, calcRot, false)
end

-- Carrinhos de Dogão de Osasco + pombos no Calçadão e no Largo
local dog1 = (CFrame.new(calcCenter) * calcRot * CFrame.new(-8, 0, 82)).Position
local dog2 = (CFrame.new(calcCenter) * calcRot * CFrame.new(8, 0, 12)).Position
makeDogaoCart(dog1.X, dog1.Z, -18)
makeDogaoCart(dog2.X, dog2.Z, -18)
makeDogaoCart(295, -268, 0) -- Largo da Estação Osasco

makePigeon(dog1.X + 7, dog1.Z + 5, 35)
makePigeon(dog1.X + 10, dog1.Z + 2, -20)
makePigeon(312, -265, 110)

-- ============================================================================
-- 5. ESTAÇÕES DA CPTM (CMTE. SAMPAIO, OSASCO, PRES. ALTINO) E RODOVIÁRIA
-- ============================================================================
-- Estação Osasco (principal, Linhas 8 & 9)
makePart("EstacaoOsasco", Vector3.new(180, 20, 48), Vector3.new(340, 10, -322), Color3.fromRGB(226, 230, 236), Enum.Material.Concrete, nil, true)
makePart("CoberturaEstacao", Vector3.new(196, 4.5, 64), Vector3.new(340, 22, -322), Color3.fromRGB(48, 105, 180), Enum.Material.Metal, nil, false)
makePart("VitrineEstacao", Vector3.new(150, 9, 1), Vector3.new(340, 6.5, -297.5), Color3.fromRGB(115, 185, 232), Enum.Material.Glass, nil, false)
makePart("PassarelaEstacao", Vector3.new(18, 4.5, 42), Vector3.new(340, 17, -360), Color3.fromRGB(200, 208, 218), Enum.Material.Metal, nil, false)
sideSign(340, -284, "ESTAÇÃO OSASCO • LINHAS 8 & 9", 0, Color3.fromRGB(48, 105, 180), 62)

-- Estação Comandante Sampaio (Km 18)
makePart("EstacaoKm18", Vector3.new(115, 14, 30), Vector3.new(-760, 7, -330), Color3.fromRGB(226, 230, 236), Enum.Material.Concrete, nil, true)
makePart("CoberturaEstacaoKm18", Vector3.new(126, 3.5, 38), Vector3.new(-760, 15.5, -330), Color3.fromRGB(38, 145, 95), Enum.Material.Metal, nil, false)
sideSign(-760, -298, "ESTAÇÃO CMTE. SAMPAIO • KM 18", 0, Color3.fromRGB(35, 145, 95), 60)

-- Estação Presidente Altino (Leste / Vila Yara)
makePart("EstacaoAltino", Vector3.new(115, 14, 30), Vector3.new(920, 7, -330), Color3.fromRGB(226, 230, 236), Enum.Material.Concrete, nil, true)
makePart("CoberturaEstacaoAltino", Vector3.new(126, 3.5, 38), Vector3.new(920, 15.5, -330), Color3.fromRGB(185, 65, 55), Enum.Material.Metal, nil, false)
sideSign(920, -298, "ESTAÇÃO PRES. ALTINO", 0, Color3.fromRGB(185, 65, 55), 52)

-- Terminal Rodoviário de Osasco (ao lado da Estação Osasco)
makePart("Rodoviaria", Vector3.new(145, 17, 54), Vector3.new(545, 8.5, -320), Color3.fromRGB(240, 222, 194), Enum.Material.Concrete, nil, true)
makePart("CoberturaRodoviaria", Vector3.new(160, 4, 68), Vector3.new(545, 19, -320), Color3.fromRGB(228, 118, 42), Enum.Material.Metal, nil, false)
makePart("VitrineRodoviaria", Vector3.new(120, 7.5, 1), Vector3.new(545, 5.5, -292.5), Color3.fromRGB(115, 185, 232), Enum.Material.Glass, nil, false)
sideSign(545, -280, "RODOVIÁRIA DE OSASCO", 0, Color3.fromRGB(225, 115, 38), 54)

-- ============================================================================
-- 6. PONTE METÁLICA AMARELA (VIADUTO REINALDO DE OLIVEIRA) EM x = 620, z = 40
-- Integrada diretamente à avenida vertical x = 620 (subida e descida 100% lisas!)
-- ============================================================================
local bridgeX, bridgeZ = 620, 40
local deckY = 21.0
local deckThick = 2.4
local deckTopY = deckY + deckThick / 2 -- 22.2
local deckLen = 124 -- de z = -22 até z = 102 (folga total sobre Autonomistas z = 12..68)
local halfDeck = deckLen / 2

makePart("TabuleiroPonte", Vector3.new(34, deckThick, deckLen), Vector3.new(bridgeX, deckY, bridgeZ), Color3.fromRGB(92, 98, 106), Enum.Material.Concrete, nil, true)
makePart("FaixaPonte", Vector3.new(1.5, 0.2, deckLen - 4), Vector3.new(bridgeX, deckTopY + 0.08, bridgeZ), Color3.fromRGB(255, 225, 90), Enum.Material.SmoothPlastic, nil, false)

-- Pilares estruturais fora da Autonomistas (z = -22 e z = 102)
for _, pz in ipairs({ bridgeZ - halfDeck, bridgeZ + halfDeck }) do
	for _, side in ipairs({ -1, 1 }) do
		makePart("PilarPonte", Vector3.new(3.8, deckY, 3.8), Vector3.new(bridgeX + side * 14.2, deckY / 2, pz), Color3.fromRGB(145, 150, 158), Enum.Material.Concrete, nil, true)
	end
end

-- Rampas conectadas matematicamente do asfalto (y = 0.9) até o tabuleiro (y = 22.2)
local function makeBridgeRamp(zGround, zDeck)
	local pLow = Vector3.new(bridgeX, 0.9, zGround)
	local pHigh = Vector3.new(bridgeX, deckTopY, zDeck)
	local mid = (pLow + pHigh) / 2
	local len = (pHigh - pLow).Magnitude
	local cf = CFrame.lookAt(mid, pHigh)
	local rampThick = 2.0

	local ramp = Instance.new("Part")
	ramp.Name = "RampaPonte"
	ramp.Size = Vector3.new(34, rampThick, len + 1.2)
	ramp.CFrame = cf * CFrame.new(0, -rampThick / 2, 0)
	ramp.Color = Color3.fromRGB(92, 98, 106)
	ramp.Material = Enum.Material.Concrete
	ramp.Anchored = true
	ramp.CanCollide = true
	ramp.TopSurface = Enum.SurfaceType.Smooth
	ramp.BottomSurface = Enum.SurfaceType.Smooth
	ramp.Parent = folder

	local stripe = Instance.new("Part")
	stripe.Name = "FaixaRampaPonte"
	stripe.Size = Vector3.new(1.5, 0.16, len - 2)
	stripe.CFrame = cf * CFrame.new(0, 0.08, 0)
	stripe.Color = Color3.fromRGB(255, 225, 90)
	stripe.Material = Enum.Material.SmoothPlastic
	stripe.Anchored = true
	stripe.CanCollide = false
	stripe.Parent = folder

	for _, side in ipairs({ -1, 1 }) do
		local wall = Instance.new("Part")
		wall.Name = "GuardaCorpoRampa"
		wall.Size = Vector3.new(1.4, 2.8, len + 0.6)
		wall.CFrame = cf * CFrame.new(side * 16.3, 1.4, 0)
		wall.Color = Color3.fromRGB(215, 220, 226)
		wall.Material = Enum.Material.Concrete
		wall.Anchored = true
		wall.CanCollide = true
		wall.Parent = folder
	end
end

makeBridgeRamp(bridgeZ - halfDeck - 78, bridgeZ - halfDeck) -- Norte: z = -100 até z = -22
makeBridgeRamp(bridgeZ + halfDeck + 78, bridgeZ + halfDeck) -- Sul: z = 180 até z = 102

-- Muretas laterais do tabuleiro
for _, side in ipairs({ -1, 1 }) do
	makePart("GuardaCorpoPonte", Vector3.new(1.4, 3.0, deckLen), Vector3.new(bridgeX + side * 16.3, deckTopY + 1.5, bridgeZ), Color3.fromRGB(215, 220, 226), Enum.Material.Concrete, nil, true)
end

-- Arcos metálicos amarelos contínuos com CFrame.lookAt
local archSpan = deckLen - 4
local archHeight = 32
local archSegs = 16
local function archPoint(side, t)
	local z = bridgeZ - archSpan / 2 + t * archSpan
	local y = deckTopY + 1.0 + math.sin(t * math.pi) * archHeight
	return Vector3.new(bridgeX + side * 16.6, y, z)
end

for i = 0, archSegs - 1 do
	local t1 = i / archSegs
	local t2 = (i + 1) / archSegs
	for _, side in ipairs({ -1, 1 }) do
		local p1 = archPoint(side, t1)
		local p2 = archPoint(side, t2)
		local seg = Instance.new("Part")
		seg.Name = "ArcoPonte"
		seg.Size = Vector3.new(2.6, 2.8, (p2 - p1).Magnitude + 0.7)
		seg.CFrame = CFrame.lookAt((p1 + p2) / 2, p2)
		seg.Color = Color3.fromRGB(245, 190, 35)
		seg.Material = Enum.Material.Metal
		seg.Anchored = true
		seg.CanCollide = false
		seg.Parent = folder

		if i > 0 and i % 2 == 0 then
			local cableH = p1.Y - deckTopY
			if cableH > 1 then
				makePart("CaboPonte", Vector3.new(0.7, cableH, 0.7), Vector3.new(p1.X, deckTopY + cableH / 2, p1.Z), Color3.fromRGB(245, 190, 35), Enum.Material.Metal, nil, false)
			end
		end
	end

	if i >= 4 and i <= archSegs - 4 and i % 2 == 0 then
		local pL = archPoint(-1, t1)
		local pR = archPoint(1, t1)
		makePart("TravaArcoPonte", Vector3.new((pR - pL).Magnitude, 1.6, 1.6), (pL + pR) / 2, Color3.fromRGB(245, 190, 35), Enum.Material.Metal, nil, false)
	end
end

-- ============================================================================
-- 7. PARQUE DE OSASCO / BORBOLETÁRIO NO QUARTEIRÃO (-340, 350)
-- ============================================================================
makePart("GramadoParque", Vector3.new(210, 1.2, 114), Vector3.new(-340, 0.7, 350.5), Color3.fromRGB(72, 172, 82), Enum.Material.Grass, nil, true)
makePart("LagoParque", Vector3.new(72, 0.5, 42), Vector3.new(-365, 1.15, 352), Color3.fromRGB(68, 172, 224), Enum.Material.Glass, nil, false)
makePart("PistaParque", Vector3.new(190, 0.3, 10), Vector3.new(-340, 1.35, 308), Color3.fromRGB(215, 200, 175), Enum.Material.Concrete, nil, false)
makePart("CupulaBorboletario", Vector3.new(34, 16, 34), Vector3.new(-285, 9, 355), Color3.fromRGB(175, 232, 215), Enum.Material.Glass, nil, true)
sideSign(-340, 294, "PARQUE DE OSASCO • BORBOLETÁRIO", 0, Color3.fromRGB(48, 155, 82), 54)
for _, tx in ipairs({ -425, -395, -315, -255 }) do
	makeTree(tx, 392, 1.15)
	makeTree(tx, 315, 0.95)
end

-- ============================================================================
-- 8. PÓRTICOS DE BAIRROS E AVENIDAS DE OSASCO
-- ============================================================================
gantrySign(-760, 105, 21, 18, "KM 18", Color3.fromRGB(35, 145, 95))
gantrySign(-200, -140, 21, 18, "BELA VISTA • PREFEITURA", Color3.fromRGB(55, 90, 150))
gantrySign(340, 105, 21, 18, "CENTRO DE OSASCO", Color3.fromRGB(45, 115, 220))
gantrySign(620, 185, 21, 18, "PONTE METÁLICA • VILA YARA", Color3.fromRGB(225, 150, 35))
gantrySign(920, 105, 21, 18, "VILA YARA • SHOPPING", Color3.fromRGB(185, 65, 55))
gantrySign(-340, 40, 32, 20, "AV. DOS AUTONOMISTAS", Color3.fromRGB(42, 52, 72), 90)
gantrySign(480, 40, 32, 20, "AV. DOS AUTONOMISTAS", Color3.fromRGB(42, 52, 72), 90)

-- ============================================================================
-- 9. SPAWN OFICIAL NO KM 18 (em x = -760, z = 125, olhando para a Autonomistas)
-- ============================================================================
local spawn = Instance.new("SpawnLocation")
spawn.Name = "SpawnKm18"
spawn.Size = Vector3.new(14, 1, 14)
spawn.Position = Vector3.new(-760, 1.2, 125)
spawn.Color = Color3.fromRGB(55, 200, 110)
spawn.Material = Enum.Material.Neon
spawn.Anchored = true
spawn.CanCollide = true
spawn.Neutral = true
spawn.Parent = folder

print("Corre Maluco: mapa 2x de Osasco pronto")
