-- Corre Maluco Osasco — Etapa 1: Mapa 2x de Osasco (baseado na geografia real)
-- Colar em: ServerScriptService > Script (nome sugerido: MapaLimpoServer)

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local okCfg, OsascoConfig = pcall(function()
	return require(ReplicatedStorage:WaitForChild("OsascoConfig", 5))
end)
if not okCfg then OsascoConfig = nil end

local assetsFolder = ServerStorage:FindFirstChild("OsascoAssets")
local oakTpl = assetsFolder and assetsFolder:FindFirstChild("TreeOakTemplate")
local palmTpl = assetsFolder and assetsFolder:FindFirstChild("TreePalmTemplate")
local asphaltTexId = OsascoConfig and OsascoConfig.TEXTURES and OsascoConfig.TEXTURES.asphalt or nil

Lighting.ClockTime = 16.2
Lighting.Brightness = 2.4
Lighting.GlobalShadows = true
Lighting.OutdoorAmbient = Color3.fromRGB(118, 122, 134)

local oldAtmo = Lighting:FindFirstChild("OsascoAtmosfera")
if oldAtmo then oldAtmo:Destroy() end
local atmo = Instance.new("Atmosphere")
atmo.Name = "OsascoAtmosfera"
atmo.Density = 0.20
atmo.Offset = 0.25
atmo.Color = Color3.fromRGB(235, 214, 186)
atmo.Decay = Color3.fromRGB(165, 180, 205)
atmo.Glare = 0.14
atmo.Haze = 0.75
atmo.Parent = Lighting
for _, fxName in ipairs({ "OsascoBloom", "OsascoSunRays", "OsascoColor" }) do
	local oldFx = Lighting:FindFirstChild(fxName)
	if oldFx then oldFx:Destroy() end
end
local bloom = Instance.new("BloomEffect")
bloom.Name = "OsascoBloom"; bloom.Intensity = 0.26; bloom.Size = 18; bloom.Threshold = 1.25; bloom.Parent = Lighting
local sunRays = Instance.new("SunRaysEffect")
sunRays.Name = "OsascoSunRays"; sunRays.Intensity = 0.07; sunRays.Spread = 0.55; sunRays.Parent = Lighting
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "OsascoColor"; cc.Brightness = 0.02; cc.Contrast = 0.12; cc.Saturation = 0.16; cc.TintColor = Color3.fromRGB(255, 249, 240); cc.Parent = Lighting
local terrain = Workspace:FindFirstChildOfClass("Terrain")
if terrain then
	terrain:Clear()
	terrain.WaterColor = Color3.fromRGB(36, 98, 124)
	terrain.WaterTransparency = 0.35
	terrain.WaterWaveSize = 0.12
	terrain.WaterWaveSpeed = 8
	local oldClouds = terrain:FindFirstChild("OsascoNuvens")
	if oldClouds then oldClouds:Destroy() end
	local clouds = Instance.new("Clouds")
	clouds.Name = "OsascoNuvens"; clouds.Cover = 0.44; clouds.Density = 0.50; clouds.Color = Color3.fromRGB(255, 242, 224); clouds.Parent = terrain
end

for _, name in ipairs({ "Baseplate", "MapaLimpo", "MapaExpandido", "Cidade", "VisualMaxKm18", "VisualKm18", "TaxiPrototipo", "SpawnLocation" }) do
	local old = Workspace:FindFirstChild(name)
	if old then old:Destroy() end
end

local folder = Instance.new("Folder")
folder.Name = "MapaLimpo"
folder.Parent = Workspace

local MAX_PART_AXIS = 1800

local function makeSinglePart(name, size, pos, color, material, rot, canCollide)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CFrame.new(pos) * (rot or CFrame.new())
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = canCollide == true
	p.CanQuery = (canCollide == true)
	p.CanTouch = (canCollide == true)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if name == "Rua" and asphaltTexId then
		local tex = Instance.new("Texture")
		tex.Name = "TexturaAsfalto"
		tex.Texture = asphaltTexId
		tex.Face = Enum.NormalId.Top
		tex.StudsPerTileU = 24
		tex.StudsPerTileV = 24
		tex.Transparency = 0.52
		tex.Color3 = Color3.fromRGB(205, 210, 220)
		tex.Parent = p
	end
	p.Parent = folder
	return p
end

-- Divide automaticamente qualquer peça > 1800 studs (Roblox limita Part.Size em 2048!)
local function makePart(name, size, pos, color, material, rot, canCollide)
	if (not rot) and (size.X > MAX_PART_AXIS or size.Z > MAX_PART_AXIS) then
		local nx = math.ceil(size.X / MAX_PART_AXIS)
		local nz = math.ceil(size.Z / MAX_PART_AXIS)
		local segX = size.X / nx
		local segZ = size.Z / nz
		local first = nil
		for ix = 0, nx - 1 do
			local ox = -size.X / 2 + segX * (ix + 0.5)
			for iz = 0, nz - 1 do
				local oz = -size.Z / 2 + segZ * (iz + 0.5)
				local p = makeSinglePart(name, Vector3.new(segX, size.Y, segZ), Vector3.new(pos.X + ox, pos.Y, pos.Z + oz), color, material, nil, canCollide)
				if not first then first = p end
			end
		end
		return first
	end
	return makeSinglePart(name, size, pos, color, material, rot, canCollide)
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

local treeRng = Random.new(202607)
local function makeTree(x, z, scale, usePalm)
	local s = scale or 1
	local tpl = usePalm and palmTpl or oakTpl
	if tpl and tpl:IsA("Model") then
		local clone = tpl:Clone()
		clone.Name = usePalm and "PalmeiraOsasco" or "ArvoreOsasco"
		local baseCF, baseSz = clone:GetBoundingBox()
		local targetH = (usePalm and 19.0 or 17.5) * s
		local factor = targetH / math.max(baseSz.Y, 1)
		local okScale = pcall(function()
			clone:ScaleTo(clone:GetScale() * factor)
		end)
		if okScale then
			clone.Parent = folder
			local rot = CFrame.Angles(0, treeRng:NextNumber(0, math.pi * 2), 0)
			clone:PivotTo(CFrame.new(x, 1.0, z) * rot)
			local cfNow, szNow = clone:GetBoundingBox()
			local bottomY = cfNow.Position.Y - szNow.Y / 2
			local shiftY = 1.0 - bottomY
			clone:PivotTo(clone:GetPivot() + Vector3.new(0, shiftY, 0))
			return
		end
		clone:Destroy()
	end
	-- Fallback nativo
	makePart("TroncoArvore", Vector3.new(1.6 * s, 7.5 * s, 1.6 * s), Vector3.new(x, 1 + 3.75 * s, z), Color3.fromRGB(108, 72, 46), Enum.Material.Wood, nil, false)
	makePart("CopaArvore", Vector3.new(8.2 * s, 7.0 * s, 8.2 * s), Vector3.new(x, 1 + 9.2 * s, z), Color3.fromRGB(56, 152, 70), Enum.Material.SmoothPlastic, nil, false)
end

local function makeStreetLight(x, z, addPointLight)
	makePart("PosteLuz", Vector3.new(0.85, 16, 0.85), Vector3.new(x, 9, z), Color3.fromRGB(88, 94, 104), Enum.Material.Metal, nil, false)
	makePart("BracoLuz", Vector3.new(0.65, 0.65, 9), Vector3.new(x, 17, z), Color3.fromRGB(88, 94, 104), Enum.Material.Metal, nil, false)
	makePart("Luminaria", Vector3.new(1.3, 0.5, 2.4), Vector3.new(x, 16.6, z - 4.1), Color3.fromRGB(255, 240, 190), Enum.Material.Neon, nil, false)
	local lum2 = makePart("Luminaria", Vector3.new(1.3, 0.5, 2.4), Vector3.new(x, 16.6, z + 4.1), Color3.fromRGB(255, 240, 190), Enum.Material.Neon, nil, false)
	if addPointLight then
		local pl = Instance.new("PointLight")
		pl.Name = "LuzPoste"
		pl.Brightness = 1.35
		pl.Range = 38
		pl.Shadows = false
		pl.Color = Color3.fromRGB(255, 232, 185)
		pl:SetAttribute("VisualLight", true)
		pl.Parent = lum2
	end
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

local function makePigeon(x, z, rotY)
	local rot = CFrame.Angles(0, math.rad(rotY or 0), 0)
	makePart("PomboCorpo", Vector3.new(1.1, 0.9, 1.6), Vector3.new(x, 1.55, z), Color3.fromRGB(155, 162, 172), Enum.Material.SmoothPlastic, rot, false)
	local headPos = (CFrame.new(x, 2.15, z) * rot * CFrame.new(0, 0, -0.7)).Position
	makePart("PomboCabeca", Vector3.new(0.65, 0.65, 0.65), headPos, Color3.fromRGB(125, 132, 145), Enum.Material.SmoothPlastic, rot, false)
end

-- Camadas verticais e faixas Z separadas para eliminar 100% do Z-fighting perto do trem/rio!
local NORTH_BRIDGE_XS = { -480, 80, 1180 }
local function isNearNorthBridge(x, margin)
	local m = margin or 42
	for _, bx in ipairs(NORTH_BRIDGE_XS) do
		if math.abs(x - bx) < m then
			return true
		end
	end
	return false
end

local function buildOsascoTerrain(terr)
	if not terr then return end
	-- 1. Leito e água real do Rio Tietê (Z ∈ [-590, -464], Y ∈ [-14, -0.2])
	terr:FillBlock(CFrame.new(-585, -15, -527), Vector3.new(1310, 4, 126), Enum.Material.Mud)
	terr:FillBlock(CFrame.new(725, -15, -527), Vector3.new(1310, 4, 126), Enum.Material.Mud)
	terr:FillBlock(CFrame.new(-585, -7.1, -527), Vector3.new(1310, 13.8, 126), Enum.Material.Water)
	terr:FillBlock(CFrame.new(725, -7.1, -527), Vector3.new(1310, 13.8, 126), Enum.Material.Water)

	-- 2. Margens orgânicas baixas ao longo do rio (barrancos suaves, longe dos 3 viadutos!)
	local bankRng = Random.new(202608)
	for x = -1140, 1280, 72 do
		if not isNearNorthBridge(x, 46) then
			local matS = bankRng:NextNumber() < 0.72 and Enum.Material.Grass or Enum.Material.Ground
			terr:FillBall(Vector3.new(x, -4.2, -460 + bankRng:NextNumber(-2, 2)), bankRng:NextNumber(6.5, 8.8), matS)
			local matN = bankRng:NextNumber() < 0.72 and Enum.Material.Grass or Enum.Material.Ground
			terr:FillBall(Vector3.new(x, -4.2, -594 + bankRng:NextNumber(-2, 2)), bankRng:NextNumber(6.5, 8.8), matN)
		end
	end

	-- 3. Serras suaves em 2 camadas no horizonte (esferas largas e enterradas — sem "bolas" redondas!)
	local hillRng = Random.new(202609)
	local function addRidge(x, z, y, r)
		terr:FillBall(Vector3.new(x, y, z), r, Enum.Material.Grass)
		if r >= 122 then
			terr:FillBall(Vector3.new(x + r * 0.12, y - 4, z), r * 0.78, Enum.Material.LeafyGrass)
		end
	end
	-- Norte (Z + r < -1248)
	for x = -1380, 1520, 155 do
		local r = hillRng:NextNumber(96, 144)
		local z = math.min(hillRng:NextNumber(-1560, -1385), -1252 - r)
		addRidge(x + hillRng:NextNumber(-20, 20), z, hillRng:NextNumber(-62, -38), r)
	end
	-- Sul (Z - r > 538)
	for x = -1380, 1520, 160 do
		local r = hillRng:NextNumber(94, 140)
		local z = math.max(hillRng:NextNumber(660, 840), 542 + r)
		addRidge(x + hillRng:NextNumber(-20, 20), z, hillRng:NextNumber(-62, -40), r)
	end
	-- Oeste (X + r < -1212)
	for z = -1260, 540, 165 do
		local r = hillRng:NextNumber(94, 140)
		local x = math.min(hillRng:NextNumber(-1520, -1345), -1218 - r)
		addRidge(x, z + hillRng:NextNumber(-20, 20), hillRng:NextNumber(-62, -40), r)
	end
	-- Leste (X - r > 1352)
	for z = -1260, 540, 165 do
		local r = hillRng:NextNumber(94, 140)
		local x = math.max(hillRng:NextNumber(1485, 1660), 1358 + r)
		addRidge(x, z + hillRng:NextNumber(-20, 20), hillRng:NextNumber(-62, -40), r)
	end
end

buildOsascoTerrain(terrain)

-- Chão separado em Sul e Norte para abrir o leito real do Rio Tietê (sem Z-fighting!)
makePart("Chao", Vector3.new(2800, 2, 1124), Vector3.new(70, -1.15, 98), Color3.fromRGB(84, 152, 78), Enum.Material.LeafyGrass, nil, true)
makePart("Chao", Vector3.new(2800, 2, 750), Vector3.new(70, -1.15, -965), Color3.fromRGB(84, 152, 78), Enum.Material.LeafyGrass, nil, true)
makePart("MargemRio", Vector3.new(2800, 1.5, 38), Vector3.new(70, 0.45, -445), Color3.fromRGB(84, 152, 78), Enum.Material.LeafyGrass, nil, true)
makePart("MargemRioNorte", Vector3.new(2800, 1.5, 70), Vector3.new(70, 0.45, -625), Color3.fromRGB(84, 152, 78), Enum.Material.LeafyGrass, nil, true)

-- Muretas ribeirinhas segmentadas (vão livre de 44 studs nos 3 viadutos Norte: X = -480, 80, 1180)
local function makeRiversideWall(name, zPos)
	local spans = {
		{ -1172, -502 },
		{ -458, 58 },
		{ 102, 1158 },
		{ 1202, 1312 },
	}
	for _, sp in ipairs(spans) do
		local w = sp[2] - sp[1]
		local cx = (sp[1] + sp[2]) / 2
		makePart(name, Vector3.new(w, 3.2, 2.2), Vector3.new(cx, 2.4, zPos), Color3.fromRGB(180, 184, 190), Enum.Material.Concrete, nil, true)
	end
end
makeRiversideWall("MuretaMarginal", -426.5)
makeRiversideWall("MuretaMarginalNorte", -594)

-- Barreiras físicas e visuais nas 4 bordas do mapa (segmentadas < 1800 studs para nunca sofrer corte em 2048!)
local function makeInvisibleBox(name, size, pos)
	local nx = math.ceil(size.X / MAX_PART_AXIS)
	local nz = math.ceil(size.Z / MAX_PART_AXIS)
	local segX = size.X / nx
	local segZ = size.Z / nz
	for ix = 0, nx - 1 do
		local ox = -size.X / 2 + segX * (ix + 0.5)
		for iz = 0, nz - 1 do
			local oz = -size.Z / 2 + segZ * (iz + 0.5)
			local wall = Instance.new("Part")
			wall.Name = name
			wall.Size = Vector3.new(segX, size.Y, segZ)
			wall.Position = Vector3.new(pos.X + ox, pos.Y, pos.Z + oz)
			wall.Anchored = true
			wall.CanCollide = true
			wall.CanQuery = false
			wall.CanTouch = false
			wall.Transparency = 1
			wall.Parent = folder
		end
	end
end
makeInvisibleBox("ChaoSeguranca", Vector3.new(3600, 4, 2800), Vector3.new(70, -12, -340))
local function makeMapBorder(name, curbSize, curbPos, wallSize, wallPos)
	makePart("MuretaBorda_" .. name, curbSize, curbPos, Color3.fromRGB(182, 186, 194), Enum.Material.Concrete, nil, true)
	makeInvisibleBox("BarreiraBorda_" .. name, wallSize, wallPos)
end
makeMapBorder("Oeste", Vector3.new(6, 3.2, 1726), Vector3.new(-1175, 2.2, -360), Vector3.new(40, 140, 1820), Vector3.new(-1195, 70, -360))
makeMapBorder("Leste", Vector3.new(6, 3.2, 1726), Vector3.new(1315, 2.2, -360), Vector3.new(40, 140, 1820), Vector3.new(1335, 70, -360))
makeMapBorder("Sul", Vector3.new(2500, 3.2, 6), Vector3.new(70, 2.2, 500), Vector3.new(2600, 140, 40), Vector3.new(70, 70, 520))
makeMapBorder("Norte", Vector3.new(2500, 3.2, 6), Vector3.new(70, 2.2, -1220), Vector3.new(2600, 140, 40), Vector3.new(70, 70, -1240))

for x = -1160, 1260, 220 do
	if not isNearNorthBridge(x, 42) then
		makeTree(x, -445, 1.25)
	end
	if not isNearNorthBridge(x, 115) then
		makeTree(x, -625, 1.25)
	end
end

makePart("LinhaTrem", Vector3.new(2800, 1.0, 28), Vector3.new(70, 0.55, -380), Color3.fromRGB(108, 102, 96), Enum.Material.Concrete, nil, true)
for x = -1240, 1320, 36 do
	makePart("Dormente", Vector3.new(3.2, 0.5, 22), Vector3.new(x, 0.95, -380), Color3.fromRGB(95, 68, 45), Enum.Material.WoodPlanks, nil, false)
end
makePart("TrilhoNorte", Vector3.new(2800, 0.5, 1.1), Vector3.new(70, 1.25, -386), Color3.fromRGB(185, 190, 198), Enum.Material.Metal, nil, false)
makePart("TrilhoSul", Vector3.new(2800, 0.5, 1.1), Vector3.new(70, 1.25, -374), Color3.fromRGB(185, 190, 198), Enum.Material.Metal, nil, false)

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

local horizontalRoads = {
	{ z = -1180, width = 34 },
	{ z = -960, width = 44 },
	{ z = -700, width = 64, isCastelo = true },
	{ z = -240, width = 36 },
	{ z = 40, width = 56, isAutonomistas = true },
	{ z = 260, width = 36 },
	{ z = 440, width = 34 },
}
local verticalXs = { -1040, -760, -480, -200, 80, 340, 620, 920, 1180 }

local roadMinX, roadMaxX = -1160, 1300
local roadLenX = roadMaxX - roadMinX
local roadCenterX = (roadMinX + roadMaxX) / 2
local roadMinZ, roadMaxZ = -290, 490
local roadLenZ = roadMaxZ - roadMinZ
local roadCenterZ = (roadMinZ + roadMaxZ) / 2

for _, r in ipairs(horizontalRoads) do
	local sideW = r.width + 18
	makePart("Calcada", Vector3.new(roadLenX, 0.7, sideW), Vector3.new(roadCenterX, 0.35, r.z), Color3.fromRGB(196, 194, 188), Enum.Material.Pavement, nil, true)
	makePart("Rua", Vector3.new(roadLenX, 0.9, r.width), Vector3.new(roadCenterX, 0.45, r.z), Color3.fromRGB(44, 46, 52), Enum.Material.Asphalt, nil, true)
	for x = roadMinX + 30, roadMaxX - 30, 56 do
		if r.isCastelo then
			for _, fz in ipairs({ -21, -10.5, 10.5, 21 }) do
				makePart("FaixaCastelo", Vector3.new(24, 0.22, 1.2), Vector3.new(x, 0.98, r.z + fz), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
			end
		elseif r.isAutonomistas then
			makePart("Faixa", Vector3.new(22, 0.22, 1.2), Vector3.new(x, 0.98, r.z - 14), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
			makePart("Faixa", Vector3.new(22, 0.22, 1.2), Vector3.new(x, 0.98, r.z + 14), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
		else
			makePart("Faixa", Vector3.new(20, 0.22, 1.5), Vector3.new(x, 0.98, r.z), Color3.fromRGB(255, 220, 85), Enum.Material.SmoothPlastic, nil, false)
		end
	end
	if r.isAutonomistas then
		makePart("FaixaOnibusNorte", Vector3.new(roadLenX, 0.14, 1.0), Vector3.new(roadCenterX, 0.96, r.z - 22.5), Color3.fromRGB(210, 65, 55), Enum.Material.SmoothPlastic, nil, false)
		makePart("FaixaOnibusSul", Vector3.new(roadLenX, 0.14, 1.0), Vector3.new(roadCenterX, 0.96, r.z + 22.5), Color3.fromRGB(210, 65, 55), Enum.Material.SmoothPlastic, nil, false)
	elseif r.isCastelo then
		-- Divisória central New Jersey entre cruzamentos + iluminação rodoviária
		for i = 1, #verticalXs - 1 do
			local x1 = verticalXs[i] + 24
			local x2 = verticalXs[i + 1] - 24
			local len = x2 - x1
			if len > 30 then
				local midX = (x1 + x2) / 2
				makePart("NewJerseyCastelo", Vector3.new(len, 2.4, 2.6), Vector3.new(midX, 2.1, r.z), Color3.fromRGB(190, 194, 200), Enum.Material.Concrete, nil, true)
				makeStreetLight(midX, r.z, i % 2 == 1)
			end
		end
	end
end

local znRoadMinZ, znRoadMaxZ = -1197, -658
local znRoadLenZ = znRoadMaxZ - znRoadMinZ
local znRoadCenterZ = (znRoadMinZ + znRoadMaxZ) / 2

for _, x in ipairs(verticalXs) do
	makePart("Calcada", Vector3.new(52, 0.7, roadLenZ), Vector3.new(x, 0.35, roadCenterZ), Color3.fromRGB(196, 194, 188), Enum.Material.Pavement, nil, true)
	makePart("Rua", Vector3.new(34, 0.9, roadLenZ), Vector3.new(x, 0.45, roadCenterZ), Color3.fromRGB(44, 46, 52), Enum.Material.Asphalt, nil, true)
	for z = roadMinZ + 30, roadMaxZ - 30, 56 do
		makePart("Faixa", Vector3.new(1.5, 0.22, 20), Vector3.new(x, 0.98, z), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
	end

	-- Extensão vertical na Zona Norte (Castello Branco <-> Marginal Norte)
	makePart("Calcada", Vector3.new(52, 0.7, znRoadLenZ), Vector3.new(x, 0.35, znRoadCenterZ), Color3.fromRGB(196, 194, 188), Enum.Material.Pavement, nil, true)
	makePart("Rua", Vector3.new(34, 0.9, znRoadLenZ), Vector3.new(x, 0.45, znRoadCenterZ), Color3.fromRGB(44, 46, 52), Enum.Material.Asphalt, nil, true)
	for z = znRoadMinZ + 30, znRoadMaxZ - 30, 56 do
		makePart("Faixa", Vector3.new(1.5, 0.22, 20), Vector3.new(x, 0.98, z), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
	end
end

for _, vx in ipairs(verticalXs) do
	if vx ~= 620 then
		for i = -2, 2 do
			makePart("FaixaPedestre", Vector3.new(3.2, 0.24, 46), Vector3.new(vx + i * 7.5, 1.0, 40), Color3.fromRGB(250, 250, 250), Enum.Material.SmoothPlastic, nil, false)
		end
	end
end

for i = 1, #verticalXs - 1 do
	local x1 = verticalXs[i] + 24
	local x2 = verticalXs[i + 1] - 24
	local len = x2 - x1
	if len > 30 then
		local midX = (x1 + x2) / 2
		makePart("CanteiroAutonomistas", Vector3.new(len, 1.15, 5.2), Vector3.new(midX, 0.98, 40), Color3.fromRGB(78, 168, 88), Enum.Material.Grass, nil, false)
		makeStreetLight(midX - len * 0.25, 40, i % 2 == 1)
		makeStreetLight(midX + len * 0.25, 40, false)
		makeTree(midX, 40, 1.05, true)
		makeTree(midX - len * 0.38, 40, 0.95, true)
		makeTree(midX + len * 0.38, 40, 0.95, true)
	end
end

for _, vx in ipairs({ -760, -480, -200, 80, 340, 920 }) do
	makeTrafficLight(vx + 22, 72)
	makeTrafficLight(vx - 22, 8)
end

makeBusStop(-900, 73, 1)
makeBusStop(-620, 7, -1)
makeBusStop(-60, 73, 1)
makeBusStop(210, 7, -1)
makeBusStop(770, 73, 1)
makeBusStop(340, -264, -1)
makeBusStop(-340, -934, 1)
makeBusStop(210, -986, -1)
makeBusStop(770, -934, 1)

-- Arborização urbana de calçada nas avenidas secundárias (evita cruzamentos e marcos)
local function isNearVerticalRoad(x, margin)
	for _, vx in ipairs(verticalXs) do
		if math.abs(x - vx) < margin then return true end
	end
	return false
end
for x = -980, 1140, 120 do
	if not isNearVerticalRoad(x, 42) then
		makeTree(x, -214, 0.92, false)
		if not (x >= -455 and x <= -225) then
			makeTree(x, 286, 0.92, false)
		end
		if not (x >= -455 and x <= -225) and not (x >= 660 and x <= 880) then
			makeTree(x, -930, 0.95, false)
		end
	end
end

local colDefs = {
	{ x1 = -1012, x2 = -788 },
	{ x1 = -732, x2 = -508 },
	{ x1 = -452, x2 = -228 },
	{ x1 = -172, x2 = 52 },
	{ x1 = 108, x2 = 312 },
	{ x1 = 368, x2 = 592 },
	{ x1 = 648, x2 = 892 },
	{ x1 = 948, x2 = 1152 },
}
local rowDefs = {
	{ z1 = -212, z2 = 1 },
	{ z1 = 79, z2 = 232 },
	{ z1 = 288, z2 = 413 },
}
local znRowDefs = {
	{ z1 = -929, z2 = -740 },
	{ z1 = -1155, z2 = -991 },
}
for _, c in ipairs(colDefs) do
	local cx = (c.x1 + c.x2) / 2
	local sx = c.x2 - c.x1
	for _, r in ipairs(rowDefs) do
		local cz = (r.z1 + r.z2) / 2
		local sz = r.z2 - r.z1
		-- Evita Z-fighting com o piso dedicado CalcadaoBase (quarteirão 6,2)
		if not (math.abs(cx - 480) < 10 and math.abs(cz - 155.5) < 10) then
			local bMat = (cx >= -172 and cx <= 892 and cz >= -212 and cz <= 232) and Enum.Material.Pavement or Enum.Material.Concrete
			makePart("BaseQuarteirao", Vector3.new(sx, 1.0, sz), Vector3.new(cx, 0.5, cz), Color3.fromRGB(178, 182, 176), bMat, nil, true)
		end
	end
	for _, r in ipairs(znRowDefs) do
		local cz = (r.z1 + r.z2) / 2
		local sz = r.z2 - r.z1
		-- Pula o bloco do Parque do Bonfim para evitar Z-fighting com o gramado
		if not (math.abs(cx - (-340)) < 10 and math.abs(cz - (-834.5)) < 10) then
			makePart("BaseQuarteirao", Vector3.new(sx, 1.0, sz), Vector3.new(cx, 0.5, cz), Color3.fromRGB(178, 182, 176), Enum.Material.Concrete, nil, true)
		end
	end
end

-- 4. CALÇADÃO DE OSASCO (RUA ANTÔNIO AGU) — Inspirado na foto real!
-- Cobertura metálica branca em "Y", luminárias no teto, piso cinza com grelha central,
-- fileira de barracas de Dogão com toldo vermelho, lixeiras vermelhas e galerias comerciais.
local calcX = 480
local calcZ1, calcZ2 = 79, 232
local calcMidZ = (calcZ1 + calcZ2) / 2
local calcLen = calcZ2 - calcZ1

-- Piso liso de concreto cinza claro + faixa central + grelha metálica de drenagem (marca registrada!)
makePart("CalcadaoBase", Vector3.new(224, 1.04, calcLen), Vector3.new(calcX, 0.52, calcMidZ), Color3.fromRGB(186, 188, 192), Enum.Material.Concrete, nil, true)
makePart("CalcadaoFaixaCentro", Vector3.new(12, 0.14, calcLen), Vector3.new(calcX, 1.08, calcMidZ), Color3.fromRGB(156, 158, 164), Enum.Material.Concrete, nil, false)
makePart("GrelhaCentral", Vector3.new(2.2, 0.18, calcLen - 4), Vector3.new(calcX, 1.12, calcMidZ), Color3.fromRGB(58, 62, 68), Enum.Material.DiamondPlate, nil, false)

-- Estrutura metálica real do Calçadão: 7 módulos com colunas brancas, base escura, braços em "Y" e teto metálico!
local function makeBeam(p1, p2, thick, col)
	local p = Instance.new("Part")
	p.Name = "VigaCalcadao"
	p.Size = Vector3.new(thick, thick, (p2 - p1).Magnitude + 0.3)
	p.CFrame = CFrame.lookAt((p1 + p2) / 2, p2)
	p.Color = col
	p.Material = Enum.Material.Metal
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Parent = folder
	return p
end

local canopyY = 23.5
local colOffset = 20
local bayZs = { 86, 109, 132, 155, 178, 201, 224 }

for idx, bz in ipairs(bayZs) do
	for _, side in ipairs({ -1, 1 }) do
		local cx = calcX + side * colOffset
		-- Base escura revestida (como na foto real!)
		makePart("BaseColunaCalc", Vector3.new(2.0, 6.2, 2.0), Vector3.new(cx, 4.1, bz), Color3.fromRGB(78, 72, 68), Enum.Material.Concrete, nil, false)
		-- Coluna branca metálica alta
		local colPart = makePart("ColunaCalc", Vector3.new(1.5, 15.5, 1.5), Vector3.new(cx, 14.8, bz), Color3.fromRGB(238, 240, 244), Enum.Material.Metal, nil, false)
		colPart.Shape = Enum.PartType.Cylinder
		colPart.CFrame = CFrame.new(cx, 14.8, bz) * CFrame.Angles(0, 0, math.rad(90))
		-- Braços diagonais em "Y" sustentando a cobertura
		local forkBase = Vector3.new(cx, 16.5, bz)
		makeBeam(forkBase, Vector3.new(cx - side * 7.5, canopyY - 0.6, bz), 0.75, Color3.fromRGB(228, 232, 238))
		makeBeam(forkBase, Vector3.new(cx + side * 4.5, canopyY - 0.6, bz), 0.75, Color3.fromRGB(228, 232, 238))
	end

	-- Treliça transversal ligando os dois lados + luminárias brancas no teto (sem brilho estourado)
	makeBeam(Vector3.new(calcX - colOffset - 4, canopyY - 0.5, bz), Vector3.new(calcX + colOffset + 4, canopyY - 0.5, bz), 0.85, Color3.fromRGB(215, 220, 226))
	local l1 = makePart("LuzTetoCalc", Vector3.new(2.6, 0.4, 2.6), Vector3.new(calcX - 6, canopyY - 1.0, bz), Color3.fromRGB(255, 246, 225), Enum.Material.Neon, nil, false)
	makePart("LuzTetoCalc", Vector3.new(2.6, 0.4, 2.6), Vector3.new(calcX + 6, canopyY - 1.0, bz), Color3.fromRGB(255, 246, 225), Enum.Material.Neon, nil, false)
	if idx % 2 == 0 then
		local pl = Instance.new("PointLight")
		pl.Name = "LuzCalcadao"
		pl.Brightness = 1.4
		pl.Range = 36
		pl.Shadows = false
		pl.Color = Color3.fromRGB(255, 238, 205)
		pl:SetAttribute("VisualLight", true)
		pl.Parent = l1
	end

	-- Placa de cobertura metálica entre módulos (com pequena folga de respiro como na foto)
	if idx < #bayZs then
		local midZ = (bz + bayZs[idx + 1]) / 2
		makePart("CoberturaCalc", Vector3.new(colOffset * 2 + 10, 0.6, 20.5), Vector3.new(calcX, canopyY, midZ), Color3.fromRGB(198, 204, 212), Enum.Material.Metal, nil, false)
		makePart("VigaLongCalc", Vector3.new(0.7, 0.7, 23), Vector3.new(calcX - 10, canopyY - 0.6, midZ), Color3.fromRGB(220, 224, 230), Enum.Material.Metal, nil, false)
		makePart("VigaLongCalc", Vector3.new(0.7, 0.7, 23), Vector3.new(calcX + 10, canopyY - 0.6, midZ), Color3.fromRGB(220, 224, 230), Enum.Material.Metal, nil, false)
	end
end

-- Placas limpas de entrada do Calçadão nas duas pontas (sem brilho estourado!)
for _, pz in ipairs({ 84, 226 }) do
	local board = makePart("PlacaCalcadao", Vector3.new(44, 4.6, 1.2), Vector3.new(calcX, 20.8, pz), Color3.fromRGB(205, 52, 38), Enum.Material.SmoothPlastic, nil, false)
	addSignFace(board, Enum.NormalId.Front, "CALÇADÃO DE OSASCO • RUA ANTÔNIO AGU")
	addSignFace(board, Enum.NormalId.Back, "CALÇADÃO DE OSASCO • RUA ANTÔNIO AGU")
end

-- Fileiras de barracas/carrinhos de Dogão com toldo vermelho nas laterais + lixeiras vermelhas e banquinhos amarelos!
for _, dz in ipairs({ 100, 142, 184 }) do
	makeDogaoCart(calcX - 15.5, dz, 90)
	makeDogaoCart(calcX + 15.5, dz + 14, -90)
	-- Lixeiras vermelhas perto das colunas (detalhe real da foto!)
	makePart("LixeiraVermelha", Vector3.new(1.5, 2.4, 1.5), Vector3.new(calcX - 18.5, 2.2, dz + 7), Color3.fromRGB(200, 42, 42), Enum.Material.SmoothPlastic, nil, false)
	makePart("LixeiraVermelha", Vector3.new(1.5, 2.4, 1.5), Vector3.new(calcX + 18.5, 2.2, dz - 5), Color3.fromRGB(200, 42, 42), Enum.Material.SmoothPlastic, nil, false)
	-- Banquinho amarelo ao lado do carrinho
	makePart("BancoAmarelo", Vector3.new(1.4, 1.4, 1.4), Vector3.new(calcX - 10.5, 1.7, dz), Color3.fromRGB(245, 205, 45), Enum.Material.SmoothPlastic, nil, false)
end

-- Carrinho de Dogão no Largo da Estação + pombos clássicos
makeDogaoCart(295, -268, 0)
makePigeon(calcX - 5, 120, 35)
makePigeon(calcX + 4, 165, -40)
makePigeon(312, -265, 110)

-- Galerias comerciais dos dois lados atrás das colunas do Calçadão
local calcShopsLeft = {
	{ name = "BANCO DE OSASCO", col = Color3.fromRGB(205, 38, 45), awn = Color3.fromRGB(235, 240, 248), wall = Color3.fromRGB(238, 240, 244) },
	{ name = "LOJÃO ANTÔNIO AGU", col = Color3.fromRGB(45, 115, 215), awn = Color3.fromRGB(240, 185, 40), wall = Color3.fromRGB(232, 238, 246) },
	{ name = "PASTEL & CALDO DE CANA", col = Color3.fromRGB(235, 135, 35), awn = Color3.fromRGB(52, 162, 82), wall = Color3.fromRGB(244, 224, 200) },
	{ name = "CALÇADOS DO CENTRO", col = Color3.fromRGB(165, 58, 145), awn = Color3.fromRGB(248, 212, 80), wall = Color3.fromRGB(238, 226, 236) },
}
local calcShopsRight = {
	{ name = "AÇAÍ DO CALÇADÃO", col = Color3.fromRGB(118, 42, 168), awn = Color3.fromRGB(190, 95, 240), wall = Color3.fromRGB(236, 224, 242) },
	{ name = "MODA POPULAR OSASCO", col = Color3.fromRGB(225, 72, 115), awn = Color3.fromRGB(250, 215, 75), wall = Color3.fromRGB(248, 232, 224) },
	{ name = "RELOJOARIA DO LARGO", col = Color3.fromRGB(42, 92, 165), awn = Color3.fromRGB(225, 235, 248), wall = Color3.fromRGB(224, 232, 240) },
	{ name = "SORVETERIA GELADÃO", col = Color3.fromRGB(52, 168, 218), awn = Color3.fromRGB(245, 118, 162), wall = Color3.fromRGB(224, 240, 246) },
}

local function buildCalcadaoShop(cx, cz, sideDirX, info)
	local sx, sz, sh = 50, 32, 26
	makePart("LojaCalcadao", Vector3.new(sx, sh, sz), Vector3.new(cx, 1 + sh / 2, cz), info.wall, Enum.Material.SmoothPlastic, nil, true)
	makePart("PlatibandaCalc", Vector3.new(sx + 1, 1.6, sz + 1), Vector3.new(cx, 1 + sh + 0.8, cz), info.col, Enum.Material.Concrete, nil, false)
	local faceX = cx + sideDirX * (sx / 2)
	local faceNorm = sideDirX > 0 and Enum.NormalId.Right or Enum.NormalId.Left
	makePart("VitrineCalc", Vector3.new(0.5, 7.5, 24), Vector3.new(faceX + sideDirX * 0.25, 5.0, cz), Color3.fromRGB(115, 195, 238), Enum.Material.Glass, nil, false)
	makePart("ToldoCalc", Vector3.new(3.2, 0.7, 28), Vector3.new(faceX + sideDirX * 1.6, 9.8, cz), info.awn, Enum.Material.SmoothPlastic, CFrame.Angles(0, 0, math.rad(-sideDirX * 14)), false)
	local sign = makePart("LetreiroCalc", Vector3.new(0.6, 3.6, 28), Vector3.new(faceX + sideDirX * 0.35, 12.8, cz), info.col, Enum.Material.SmoothPlastic, nil, false)
	addSignFace(sign, faceNorm, info.name)
	makePart("JanelaCalc", Vector3.new(0.4, 4.6, 24), Vector3.new(faceX + sideDirX * 0.2, 20.2, cz), Color3.fromRGB(68, 102, 138), Enum.Material.Glass, nil, false)
end

for i = 1, 4 do
	local cz = calcZ1 + 21 + (i - 1) * 37
	buildCalcadaoShop(calcX - 68, cz, 1, calcShopsLeft[i])
	buildCalcadaoShop(calcX + 68, cz, -1, calcShopsRight[i])
end

-- Estação Osasco (CPTM Linhas 8 Diamante & 9 Esmeralda) com Cobertura Arqueada Metálica!
do
	local ex, ez = 340, -322
	makePart("EstacaoOsasco", Vector3.new(182, 18, 46), Vector3.new(ex, 9.5, ez), Color3.fromRGB(224, 228, 234), Enum.Material.Concrete, nil, true)
	makePart("VitrineEstacao", Vector3.new(156, 10, 1), Vector3.new(ex, 6.2, ez + 23.2), Color3.fromRGB(98, 174, 222), Enum.Material.Glass, nil, false)
	-- Faixas oficiais CPTM (Linha 8 Diamante + Linha 9 Esmeralda)
	makePart("FaixaCPTM_L8", Vector3.new(183, 1.8, 47), Vector3.new(ex, 16.5, ez), Color3.fromRGB(142, 146, 154), Enum.Material.SmoothPlastic, nil, false)
	makePart("FaixaCPTM_L9", Vector3.new(183, 1.8, 47), Vector3.new(ex, 18.4, ez), Color3.fromRGB(28, 148, 92), Enum.Material.SmoothPlastic, nil, false)

	-- Cobertura arqueada metálica (5 segmentos em arco + 6 nervuras estruturais + claraboia)
	local arcSegs = 5
	for i = 0, arcSegs - 1 do
		local t1 = (i / arcSegs) - 0.5
		local t2 = ((i + 1) / arcSegs) - 0.5
		local z1 = ez + t1 * 62
		local z2 = ez + t2 * 62
		local y1 = 20.5 + math.cos(t1 * math.pi * 0.92) * 8.5
		local y2 = 20.5 + math.cos(t2 * math.pi * 0.92) * 8.5
		local p1 = Vector3.new(ex, y1, z1)
		local p2 = Vector3.new(ex, y2, z2)
		local segCF = CFrame.lookAt((p1 + p2) / 2, p2)
		local isGlass = (i == 2)
		local seg = makePart(
			"ArcoEstacaoCPTM",
			Vector3.new(196, 0.9, (p2 - p1).Magnitude + 0.8),
			Vector3.zero,
			isGlass and Color3.fromRGB(135, 205, 238) or Color3.fromRGB(205, 212, 222),
			isGlass and Enum.Material.Glass or Enum.Material.Metal,
			nil,
			false
		)
		seg.CFrame = segCF
		for _, rx in ipairs({ -88, -52, -18, 18, 52, 88 }) do
			local rib = makePart("NervuraEstacaoCPTM", Vector3.new(2.2, 1.8, (p2 - p1).Magnitude + 1.0), Vector3.zero, Color3.fromRGB(48, 105, 180), Enum.Material.Metal, nil, false)
			rib.CFrame = CFrame.new(ex + rx, (y1 + y2) / 2 - 0.6, (z1 + z2) / 2) * (segCF - segCF.Position)
		end
	end

	-- Passarela elevada envidraçada sobre a linha do trem (Y = 17.5, livre acima do trem!)
	makePart("PassarelaEstacao", Vector3.new(20, 1.4, 48), Vector3.new(ex, 16.8, -372), Color3.fromRGB(192, 200, 212), Enum.Material.Metal, nil, true)
	makePart("PassarelaVidroE", Vector3.new(0.6, 5.5, 48), Vector3.new(ex - 9.7, 20.2, -372), Color3.fromRGB(122, 192, 232), Enum.Material.Glass, nil, false)
	makePart("PassarelaVidroD", Vector3.new(0.6, 5.5, 48), Vector3.new(ex + 9.7, 20.2, -372), Color3.fromRGB(122, 192, 232), Enum.Material.Glass, nil, false)
	makePart("PassarelaTeto", Vector3.new(21, 0.9, 49), Vector3.new(ex, 23.2, -372), Color3.fromRGB(48, 105, 180), Enum.Material.Metal, nil, false)
end
sideSign(340, -284, "ESTAÇÃO OSASCO • LINHAS 8 & 9", 0, Color3.fromRGB(48, 105, 180), 62)

-- Rotatória Real do Largo de Osasco (X = 340, Z = -240)
do
	local lx, lz = 340, -240
	local rotDisc = makePart("RotatoriaAsfalto", Vector3.new(0.94, 96, 96), Vector3.new(lx, 0.47, lz), Color3.fromRGB(44, 46, 52), Enum.Material.Asphalt, CFrame.Angles(0, 0, math.rad(90)), true)
	rotDisc.Shape = Enum.PartType.Cylinder
	for i = 0, 7 do
		local ang = (i / 8) * math.pi * 2
		local dx, dz = math.cos(ang) * 24, math.sin(ang) * 24
		local dash = makePart("FaixaRotatoria", Vector3.new(1.1, 0.16, 9.5), Vector3.new(lx + dx, 0.98, lz + dz), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, CFrame.Angles(0, -ang, 0), false)
		local _ = dash
	end
	local islandCurb = makePart("IlhaRotatoria", Vector3.new(1.6, 18, 18), Vector3.new(lx, 1.2, lz), Color3.fromRGB(190, 194, 200), Enum.Material.Concrete, CFrame.Angles(0, 0, math.rad(90)), true)
	islandCurb.Shape = Enum.PartType.Cylinder
	local islandGrass = makePart("GramadoRotatoria", Vector3.new(0.3, 15.5, 15.5), Vector3.new(lx, 2.02, lz), Color3.fromRGB(82, 154, 76), Enum.Material.LeafyGrass, CFrame.Angles(0, 0, math.rad(90)), false)
	islandGrass.Shape = Enum.PartType.Cylinder
	-- Monumento / Relógio do Largo de Osasco
	makePart("BaseRelogioLargo", Vector3.new(7.4, 2.4, 7.4), Vector3.new(lx, 3.2, lz), Color3.fromRGB(165, 168, 174), Enum.Material.Concrete, nil, true)
	makePart("RelogioLargo", Vector3.new(4.2, 18, 4.2), Vector3.new(lx, 13.0, lz), Color3.fromRGB(232, 234, 238), Enum.Material.Plaster, nil, true)
	makePart("TopoRelogioLargo", Vector3.new(5.2, 5.2, 5.2), Vector3.new(lx, 23.0, lz), Color3.fromRGB(36, 72, 132), Enum.Material.Metal, nil, false)
	for _, offs in ipairs({
		{ Vector3.new(0, 0, 2.65), Vector3.new(3.4, 3.4, 0.25) },
		{ Vector3.new(0, 0, -2.65), Vector3.new(3.4, 3.4, 0.25) },
		{ Vector3.new(2.65, 0, 0), Vector3.new(0.25, 3.4, 3.4) },
		{ Vector3.new(-2.65, 0, 0), Vector3.new(0.25, 3.4, 3.4) },
	}) do
		makePart("MostradorRelogio", offs[2], Vector3.new(lx, 23.0, lz) + offs[1], Color3.fromRGB(255, 224, 112), Enum.Material.Neon, nil, false)
	end
	local lSign = makePart("PlacaLargo", Vector3.new(22, 2.8, 0.8), Vector3.new(lx, 10.5, lz + 2.4), Color3.fromRGB(36, 72, 132), Enum.Material.SmoothPlastic, nil, false)
	addSignFace(lSign, Enum.NormalId.Back, "LARGO DE OSASCO")
	addSignFace(lSign, Enum.NormalId.Front, "LARGO DE OSASCO")
end

makePart("EstacaoKm18", Vector3.new(115, 14, 30), Vector3.new(-760, 7, -330), Color3.fromRGB(226, 230, 236), Enum.Material.Concrete, nil, true)
makePart("CoberturaEstacaoKm18", Vector3.new(126, 3.5, 38), Vector3.new(-760, 15.5, -330), Color3.fromRGB(38, 145, 95), Enum.Material.Metal, nil, false)
sideSign(-760, -298, "ESTAÇÃO CMTE. SAMPAIO • KM 18", 0, Color3.fromRGB(35, 145, 95), 60)

makePart("EstacaoAltino", Vector3.new(115, 14, 30), Vector3.new(920, 7, -330), Color3.fromRGB(226, 230, 236), Enum.Material.Concrete, nil, true)
makePart("CoberturaEstacaoAltino", Vector3.new(126, 3.5, 38), Vector3.new(920, 15.5, -330), Color3.fromRGB(185, 65, 55), Enum.Material.Metal, nil, false)
sideSign(920, -298, "ESTAÇÃO PRES. ALTINO", 0, Color3.fromRGB(185, 65, 55), 52)

-- 1º DP • DELEGACIA & CADEIA DE OSASCO (X = -120, Z = -318)
do
	local dpX, dpZ = -120, -318
	makePart("PisoDelegacia", Vector3.new(108, 1.2, 62), Vector3.new(-112, 0.6, dpZ + 8), Color3.fromRGB(192, 196, 204), Enum.Material.Concrete, nil, true)
	makePart("DelegaciaCorpo", Vector3.new(64, 22, 34), Vector3.new(dpX, 12, dpZ - 4), Color3.fromRGB(232, 236, 242), Enum.Material.Concrete, nil, true)
	makePart("DelegaciaFaixa", Vector3.new(65, 4.5, 35), Vector3.new(dpX, 20.5, dpZ - 4), Color3.fromRGB(24, 52, 110), Enum.Material.SmoothPlastic, nil, false)
	makePart("DelegaciaVitrine", Vector3.new(44, 7.5, 0.6), Vector3.new(dpX, 5.2, dpZ + 13.3), Color3.fromRGB(85, 150, 205), Enum.Material.Glass, nil, false)
	makePart("GiroDP_Azul", Vector3.new(5, 1.8, 2.2), Vector3.new(dpX - 3.5, 24.0, dpZ + 11), Color3.fromRGB(35, 130, 255), Enum.Material.Neon, nil, false)
	makePart("GiroDP_Verm", Vector3.new(5, 1.8, 2.2), Vector3.new(dpX + 3.5, 24.0, dpZ + 11), Color3.fromRGB(255, 45, 45), Enum.Material.Neon, nil, false)
	local dpSign = makePart("PlacaDelegacia", Vector3.new(52, 5.2, 1.0), Vector3.new(dpX, 16.5, dpZ + 13.6), Color3.fromRGB(22, 42, 86), Enum.Material.SmoothPlastic, nil, false)
	addSignFace(dpSign, Enum.NormalId.Front, "1º DP • DELEGACIA DE OSASCO")
	addSignFace(dpSign, Enum.NormalId.Back, "1º DP • DELEGACIA DE OSASCO")

	-- Cela gradeada sólida no anexo lateral direito (100% oco, fora de DelegaciaCorpo que termina em X = -88!)
	local cX, cZ = -76, -318
	makePart("CelaPiso", Vector3.new(18, 1.0, 14), Vector3.new(cX, 1.1, cZ), Color3.fromRGB(92, 96, 104), Enum.Material.Concrete, nil, true)
	makePart("CelaTeto", Vector3.new(18, 1.2, 14), Vector3.new(cX, 13.2, cZ), Color3.fromRGB(72, 76, 84), Enum.Material.Concrete, nil, true)
	makePart("CelaParedeFundo", Vector3.new(18, 12, 1.2), Vector3.new(cX, 7.1, cZ - 6.6), Color3.fromRGB(115, 120, 128), Enum.Material.Concrete, nil, true)
	makePart("CelaParedeEsq", Vector3.new(1.2, 12, 14), Vector3.new(cX - 8.6, 7.1, cZ), Color3.fromRGB(115, 120, 128), Enum.Material.Concrete, nil, true)
	makePart("CelaParedeDir", Vector3.new(1.2, 12, 14), Vector3.new(cX + 8.6, 7.1, cZ), Color3.fromRGB(115, 120, 128), Enum.Material.Concrete, nil, true)
	for gx = -7.2, 7.2, 2.4 do
		makePart("GradeCela", Vector3.new(0.45, 12, 0.45), Vector3.new(cX + gx, 7.1, cZ + 6.6), Color3.fromRGB(48, 52, 60), Enum.Material.Metal, nil, true)
	end
	makePart("BarraCela", Vector3.new(18, 0.55, 0.55), Vector3.new(cX, 7.1, cZ + 6.6), Color3.fromRGB(48, 52, 60), Enum.Material.Metal, nil, true)
	local celaSign = makePart("PlacaCela", Vector3.new(16, 2.6, 0.8), Vector3.new(cX, 14.5, cZ + 6.6), Color3.fromRGB(165, 42, 42), Enum.Material.SmoothPlastic, nil, false)
	addSignFace(celaSign, Enum.NormalId.Front, "CELA 1º DP")
	addSignFace(celaSign, Enum.NormalId.Back, "CELA 1º DP")

	-- 2 viaturas estacionadas na porta da Delegacia
	for _, vx in ipairs({ -95, -145 }) do
		makePart("ViaturaDP_Corpo", Vector3.new(7.2, 2.0, 14.0), Vector3.new(vx, 2.2, -294), Color3.fromRGB(24, 28, 36), Enum.Material.SmoothPlastic, nil, true)
		makePart("ViaturaDP_Cab", Vector3.new(6.2, 2.0, 6.2), Vector3.new(vx, 4.1, -294), Color3.fromRGB(242, 245, 250), Enum.Material.SmoothPlastic, nil, false)
		makePart("ViaturaDP_GiroA", Vector3.new(2.0, 0.7, 1.0), Vector3.new(vx - 1.2, 5.4, -294), Color3.fromRGB(35, 130, 255), Enum.Material.Neon, nil, false)
		makePart("ViaturaDP_GiroV", Vector3.new(2.0, 0.7, 1.0), Vector3.new(vx + 1.2, 5.4, -294), Color3.fromRGB(255, 45, 45), Enum.Material.Neon, nil, false)
	end
	-- Placa lateral discreta para não tampar a fachada nem as 2 viaturas do 1º DP
	local warnBoard = makePart("Placa", Vector3.new(28, 4.8, 1.0), Vector3.new(-168, 8.2, -280), Color3.fromRGB(30, 58, 125), Enum.Material.SmoothPlastic, nil, false)
	makePart("PostePlaca", Vector3.new(1.0, 8.0, 1.0), Vector3.new(-168, 4.0, -280), Color3.fromRGB(70, 74, 82), Enum.Material.Metal, nil, false)
	addSignFace(warnBoard, Enum.NormalId.Front, "BUZINE 2x AQUI!")
	addSignFace(warnBoard, Enum.NormalId.Back, "BUZINE 2x AQUI!")
end

makePart("Rodoviaria", Vector3.new(145, 17, 54), Vector3.new(545, 8.5, -320), Color3.fromRGB(240, 222, 194), Enum.Material.Concrete, nil, true)
makePart("CoberturaRodoviaria", Vector3.new(160, 4, 68), Vector3.new(545, 19, -320), Color3.fromRGB(228, 118, 42), Enum.Material.Metal, nil, false)
makePart("VitrineRodoviaria", Vector3.new(120, 7.5, 1), Vector3.new(545, 5.5, -292.5), Color3.fromRGB(115, 185, 232), Enum.Material.Glass, nil, false)
sideSign(545, -280, "RODOVIÁRIA DE OSASCO", 0, Color3.fromRGB(225, 115, 38), 54)

local bridgeX, bridgeZ = 620, 40
local deckY = 21.0
local deckThick = 2.4
local deckTopY = deckY + deckThick / 2
local deckLen = 124
local halfDeck = deckLen / 2

makePart("TabuleiroPonte", Vector3.new(34, deckThick, deckLen), Vector3.new(bridgeX, deckY, bridgeZ), Color3.fromRGB(92, 98, 106), Enum.Material.Concrete, nil, true)
makePart("FaixaPonte", Vector3.new(1.5, 0.2, deckLen - 4), Vector3.new(bridgeX, deckTopY + 0.08, bridgeZ), Color3.fromRGB(255, 225, 90), Enum.Material.SmoothPlastic, nil, false)

for _, pz in ipairs({ bridgeZ - halfDeck, bridgeZ + halfDeck }) do
	for _, side in ipairs({ -1, 1 }) do
		makePart("PilarPonte", Vector3.new(3.8, deckY, 3.8), Vector3.new(bridgeX + side * 14.2, deckY / 2, pz), Color3.fromRGB(145, 150, 158), Enum.Material.Concrete, nil, true)
	end
end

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
	stripe.CanQuery = false
	stripe.CanTouch = false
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

makeBridgeRamp(bridgeZ - halfDeck - 78, bridgeZ - halfDeck)
makeBridgeRamp(bridgeZ + halfDeck + 78, bridgeZ + halfDeck)

for _, side in ipairs({ -1, 1 }) do
	makePart("GuardaCorpoPonte", Vector3.new(1.4, 3.0, deckLen), Vector3.new(bridgeX + side * 16.3, deckTopY + 1.5, bridgeZ), Color3.fromRGB(215, 220, 226), Enum.Material.Concrete, nil, true)
end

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
		seg.CanQuery = false
		seg.CanTouch = false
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
		local trava = makePart("TravaArcoPonte", Vector3.new((pR - pL).Magnitude, 1.6, 1.6), (pL + pR) / 2, Color3.fromRGB(245, 190, 35), Enum.Material.Metal, nil, false)
		if i == 8 then
			local pl = Instance.new("PointLight")
			pl.Name = "LuzPonte"
			pl.Brightness = 1.6
			pl.Range = 55
			pl.Shadows = false
			pl.Color = Color3.fromRGB(255, 215, 110)
			pl:SetAttribute("VisualLight", true)
			pl.Parent = trava
		end
	end
end

makePart("GramadoParque", Vector3.new(210, 1.2, 114), Vector3.new(-340, 0.7, 350.5), Color3.fromRGB(72, 172, 82), Enum.Material.Grass, nil, true)
makePart("LagoParque", Vector3.new(72, 0.5, 42), Vector3.new(-365, 1.15, 352), Color3.fromRGB(68, 172, 224), Enum.Material.Glass, nil, false)
makePart("PistaParque", Vector3.new(190, 0.3, 10), Vector3.new(-340, 1.35, 308), Color3.fromRGB(215, 200, 175), Enum.Material.Concrete, nil, false)
makePart("CupulaBorboletario", Vector3.new(34, 16, 34), Vector3.new(-285, 9, 355), Color3.fromRGB(175, 232, 215), Enum.Material.Glass, nil, true)
sideSign(-340, 294, "PARQUE DE OSASCO • BORBOLETÁRIO", 0, Color3.fromRGB(48, 155, 82), 54)
for _, tx in ipairs({ -425, -395, -315, -255 }) do
	makeTree(tx, 392, 1.15)
	makeTree(tx, 315, 0.95)
end

gantrySign(-760, 105, 21, 18, "KM 18", Color3.fromRGB(35, 145, 95))
gantrySign(-200, -140, 21, 18, "BELA VISTA • PREFEITURA", Color3.fromRGB(55, 90, 150))
gantrySign(340, 105, 21, 18, "CENTRO DE OSASCO", Color3.fromRGB(45, 115, 220))
gantrySign(620, 185, 21, 18, "PONTE METÁLICA • VILA YARA", Color3.fromRGB(225, 150, 35))
gantrySign(920, 105, 21, 18, "VILA YARA • SHOPPING", Color3.fromRGB(185, 65, 55))
gantrySign(-340, 40, 32, 20, "AV. DOS AUTONOMISTAS", Color3.fromRGB(42, 52, 72), 90)
gantrySign(480, 40, 32, 20, "AV. DOS AUTONOMISTAS", Color3.fromRGB(42, 52, 72), 90)

-- ============================================================
-- V5: 3 VIADUTOS NORTE (SOBRE TREM CPTM E RIO TIETÊ) + CASTELLO BRANCO + ZONA NORTE
-- ============================================================
local function makeNorthBridge(bx, titleText)
	local nbDeckY = 16.8
	local nbThick = 2.4
	local nbTopY = nbDeckY + nbThick / 2 -- 18.0 (vão livre de 3.65 studs acima do trem!)
	local nbZ = -470
	local nbLen = 230 -- cobre Z ∈ [-585, -355]

	makePart("TabuleiroViaduto", Vector3.new(34, nbThick, nbLen), Vector3.new(bx, nbDeckY, nbZ), Color3.fromRGB(92, 98, 106), Enum.Material.Concrete, nil, true)
	makePart("FaixaViaduto", Vector3.new(1.5, 0.2, nbLen - 4), Vector3.new(bx, nbTopY + 0.08, nbZ), Color3.fromRGB(255, 225, 90), Enum.Material.SmoothPlastic, nil, false)
	for _, side in ipairs({ -1, 1 }) do
		makePart("GuardaCorpoViaduto", Vector3.new(1.4, 3.0, nbLen), Vector3.new(bx + side * 16.3, nbTopY + 1.5, nbZ), Color3.fromRGB(215, 220, 226), Enum.Material.Concrete, nil, true)
	end
	for _, pz in ipairs({ -355, -445, -585 }) do
		for _, side in ipairs({ -1, 1 }) do
			makePart("PilarViaduto", Vector3.new(3.8, nbDeckY, 3.8), Vector3.new(bx + side * 14.2, nbDeckY / 2, pz), Color3.fromRGB(145, 150, 158), Enum.Material.Concrete, nil, true)
		end
	end

	local function makeNbRamp(zGround, zDeck)
		local pLow = Vector3.new(bx, 0.9, zGround)
		local pHigh = Vector3.new(bx, nbTopY, zDeck)
		local mid = (pLow + pHigh) / 2
		local len = (pHigh - pLow).Magnitude
		local cf = CFrame.lookAt(mid, pHigh)
		local rampThick = 2.0

		local ramp = Instance.new("Part")
		ramp.Name = "RampaViaduto"
		ramp.Size = Vector3.new(34, rampThick, len + 1.6)
		ramp.CFrame = cf * CFrame.new(0, -rampThick / 2, 0)
		ramp.Color = Color3.fromRGB(92, 98, 106)
		ramp.Material = Enum.Material.Concrete
		ramp.Anchored = true
		ramp.CanCollide = true
		ramp.CanQuery = true
		ramp.CanTouch = true
		ramp.TopSurface = Enum.SurfaceType.Smooth
		ramp.BottomSurface = Enum.SurfaceType.Smooth
		ramp.Parent = folder

		local stripe = Instance.new("Part")
		stripe.Name = "FaixaRampaViaduto"
		stripe.Size = Vector3.new(1.5, 0.16, len - 2)
		stripe.CFrame = cf * CFrame.new(0, 0.08, 0)
		stripe.Color = Color3.fromRGB(255, 225, 90)
		stripe.Material = Enum.Material.SmoothPlastic
		stripe.Anchored = true
		stripe.CanCollide = false
		stripe.CanQuery = false
		stripe.CanTouch = false
		stripe.Parent = folder

		for _, side in ipairs({ -1, 1 }) do
			local wall = Instance.new("Part")
			wall.Name = "GuardaCorpoRampaViaduto"
			wall.Size = Vector3.new(1.4, 2.8, len + 0.8)
			wall.CFrame = cf * CFrame.new(side * 16.3, 1.4, 0)
			wall.Color = Color3.fromRGB(215, 220, 226)
			wall.Material = Enum.Material.Concrete
			wall.Anchored = true
			wall.CanCollide = true
			wall.CanQuery = true
			wall.CanTouch = true
			wall.Parent = folder
		end
	end

	makeNbRamp(-280, -355)
	makeNbRamp(-660, -585)
	gantrySign(bx, nbZ, 18, nbTopY + 14, titleText, Color3.fromRGB(28, 125, 68))
end

makeNorthBridge(-480, "VIADUTO KM 18 • CASTELLO BRANCO")
makeNorthBridge(80, "VIADUTO CENTRAL • BONFIM / CASTELLO")
makeNorthBridge(1180, "VIADUTO VILA YARA • CASTELLO BRANCO")

-- Alças Curvas da Rodovia Castello Branco (Trevo de Osasco em Km 18 e Central!)
local function makeCasteloInterchange(bx)
	for _, side in ipairs({ -1, 1 }) do
		local p0 = Vector3.new(bx + side * 14, 0.46, -648)
		local pCtrl = Vector3.new(bx + side * 26, 0.46, -678)
		local p1 = Vector3.new(bx + side * 96, 0.46, -680)
		local segs = 8
		for i = 0, segs - 1 do
			local tA = i / segs
			local tB = (i + 1) / segs
			local qA = (1 - tA) * (1 - tA) * p0 + 2 * (1 - tA) * tA * pCtrl + tA * tA * p1
			local qB = (1 - tB) * (1 - tB) * p0 + 2 * (1 - tB) * tB * pCtrl + tB * tB * p1
			local mid = (qA + qB) / 2
			local len = (qB - qA).Magnitude + 1.2
			local cf = CFrame.lookAt(mid, qB)
			local seg = makePart("AlcaCastelo", Vector3.new(18, 0.92, len), Vector3.zero, Color3.fromRGB(44, 46, 52), Enum.Material.Asphalt, nil, true)
			seg.CFrame = cf
			local dash = makePart("FaixaAlca", Vector3.new(1.0, 0.16, len * 0.6), Vector3.zero, Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
			dash.CFrame = cf * CFrame.new(0, 0.48, 0)
			local outer = makePart("GuardaAlca", Vector3.new(1.2, 2.0, len), Vector3.zero, Color3.fromRGB(190, 194, 200), Enum.Material.Concrete, nil, true)
			outer.CFrame = cf * CFrame.new(-side * 9.4, 1.0, 0)
		end
		local island = makePart("IlhaTrevo", Vector3.new(28, 0.45, 16), Vector3.new(bx + side * 38, 0.85, -654), Color3.fromRGB(84, 152, 78), Enum.Material.LeafyGrass, nil, false)
		island.CFrame = CFrame.new(bx + side * 38, 0.85, -654) * CFrame.Angles(0, math.rad(side * 18), 0)
	end
end
makeCasteloInterchange(-480)
makeCasteloInterchange(80)

-- Pórtico Pedágio / Sem Parar elevado na Rod. Castello Branco (pistas 100% livres embaixo!)
do
	local px, pz = 340, -700
	local roof = makePart("CoberturaPedagio", Vector3.new(18, 3.2, 76), Vector3.new(px, 21, pz), Color3.fromRGB(28, 125, 68), Enum.Material.Metal, nil, false)
	for _, sz in ipairs({ -35, 35 }) do
		makePart("PilarPedagio", Vector3.new(3.2, 21, 3.2), Vector3.new(px, 10.5, pz + sz), Color3.fromRGB(190, 196, 206), Enum.Material.Concrete, nil, true)
	end
	local tollSign = makePart("PlacaPedagio", Vector3.new(1.2, 5.2, 66), Vector3.new(px - 9.2, 21.5, pz), Color3.fromRGB(22, 95, 52), Enum.Material.SmoothPlastic, nil, false)
	addSignFace(tollSign, Enum.NormalId.Left, "ROD. CASTELLO BRANCO • SP-280 • SEM PARAR")
	addSignFace(tollSign, Enum.NormalId.Right, "ROD. CASTELLO BRANCO • SP-280 • SEM PARAR")
	local tollSignBack = makePart("PlacaPedagioLeste", Vector3.new(1.2, 5.2, 66), Vector3.new(px + 9.2, 21.5, pz), Color3.fromRGB(22, 95, 52), Enum.Material.SmoothPlastic, nil, false)
	addSignFace(tollSignBack, Enum.NormalId.Right, "ROD. CASTELLO BRANCO • SP-280 • SEM PARAR")
	addSignFace(tollSignBack, Enum.NormalId.Left, "ROD. CASTELLO BRANCO • SP-280 • SEM PARAR")
	local _ = roof
end

gantrySign(-620, -700, 36, 20, "CASTELLO BRANCO • VIA EXPRESSA", Color3.fromRGB(28, 125, 68), 90)
gantrySign(820, -700, 36, 20, "CASTELLO BRANCO • VIA EXPRESSA", Color3.fromRGB(28, 125, 68), 90)
sideSign(-480, -748, "ZONA NORTE • BONFIM", 0, Color3.fromRGB(28, 125, 68), 52)
gantrySign(80, -922, 21, 18, "ROCHDALE • ARENA", Color3.fromRGB(45, 115, 220))
sideSign(770, -748, "ROCHA • ATACADÃO", 0, Color3.fromRGB(225, 115, 38), 50)

-- Parque do Bonfim (col 3, ZN row 1: X = -340, Z = -834.5)
makePart("GramadoBonfim", Vector3.new(210, 1.2, 176), Vector3.new(-340, 0.7, -834.5), Color3.fromRGB(72, 172, 82), Enum.Material.Grass, nil, true)
makePart("LagoBonfim", Vector3.new(76, 0.5, 46), Vector3.new(-355, 1.15, -840), Color3.fromRGB(68, 172, 224), Enum.Material.Glass, nil, false)
makePart("PistaBonfim", Vector3.new(190, 0.3, 10), Vector3.new(-340, 1.35, -775), Color3.fromRGB(215, 200, 175), Enum.Material.Concrete, nil, false)
makePart("PistaBonfimNorte", Vector3.new(190, 0.3, 10), Vector3.new(-340, 1.35, -895), Color3.fromRGB(215, 200, 175), Enum.Material.Concrete, nil, false)
sideSign(-340, -746, "PARQUE DO BONFIM • ZONA NORTE", 0, Color3.fromRGB(48, 155, 82), 56)
for _, tx in ipairs({ -425, -395, -285, -255 }) do
	makeTree(tx, -762, 1.1)
	makeTree(tx, -906, 1.15)
end

-- Arena Osasco / Rochdale (col 5, ZN row 2: X = 210, Z = -1073)
do
	local ax, az = 210, -1073
	makePart("ArenaGramado", Vector3.new(146, 0.6, 108), Vector3.new(ax, 1.15, az), Color3.fromRGB(62, 168, 72), Enum.Material.Grass, nil, true)
	makePart("ArenaLinhaMeio", Vector3.new(1.5, 0.14, 100), Vector3.new(ax, 1.48, az), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
	makePart("ArenaArquibNorte", Vector3.new(166, 18, 18), Vector3.new(ax, 9.8, az - 62), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete, nil, true)
	makePart("ArenaArquibSul", Vector3.new(166, 18, 18), Vector3.new(ax, 9.8, az + 62), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete, nil, true)
	makePart("ArenaArquibOeste", Vector3.new(18, 18, 106), Vector3.new(ax - 80, 9.8, az), Color3.fromRGB(28, 72, 155), Enum.Material.Concrete, nil, true)
	makePart("ArenaArquibLeste", Vector3.new(18, 18, 106), Vector3.new(ax + 80, 9.8, az), Color3.fromRGB(28, 72, 155), Enum.Material.Concrete, nil, true)
	for _, cx in ipairs({ -84, 84 }) do
		for _, cz in ipairs({ -64, 64 }) do
			makePart("TorreRefletor", Vector3.new(2.2, 34, 2.2), Vector3.new(ax + cx, 18, az + cz), Color3.fromRGB(95, 102, 114), Enum.Material.Metal, nil, false)
			makePart("RefletorArena", Vector3.new(9, 4.5, 2.2), Vector3.new(ax + cx, 35, az + cz), Color3.fromRGB(255, 248, 220), Enum.Material.Neon, nil, false)
		end
	end
	local arenaSign = makePart("PlacaArena", Vector3.new(66, 5.5, 1.2), Vector3.new(ax, 19.5, az + 71.5), Color3.fromRGB(28, 72, 155), Enum.Material.SmoothPlastic, nil, false)
	addSignFace(arenaSign, Enum.NormalId.Front, "ARENA OSASCO • ROCHDALE")
	addSignFace(arenaSign, Enum.NormalId.Back, "ARENA OSASCO • ROCHDALE")
end

-- Atacadão da Zona Norte / Rocha (col 7, ZN row 1: galpão recuado p/ deixar estacionamento p/ Zona de Drift!)
do
	local rx, rz = 770, -860
	makePart("AtacadaoCorpo", Vector3.new(185, 26, 92), Vector3.new(rx, 14, rz), Color3.fromRGB(238, 240, 244), Enum.Material.Concrete, nil, true)
	makePart("AtacadaoFaixa", Vector3.new(187, 4.5, 94), Vector3.new(rx, 25, rz), Color3.fromRGB(235, 125, 32), Enum.Material.Metal, nil, false)
	makePart("AtacadaoMarquise", Vector3.new(150, 1.8, 12), Vector3.new(rx, 9.5, rz + 51), Color3.fromRGB(38, 148, 78), Enum.Material.Metal, nil, false)
	local rSign = makePart("LetreiroAtacadao", Vector3.new(108, 6.2, 1.2), Vector3.new(rx, 18, rz + 46.8), Color3.fromRGB(235, 118, 28), Enum.Material.SmoothPlastic, nil, false)
	addSignFace(rSign, Enum.NormalId.Back, "ATACADÃO DA ZONA NORTE • ROCHA")
	addSignFace(rSign, Enum.NormalId.Front, "ATACADÃO DA ZONA NORTE • ROCHA")
end

local spawn = Instance.new("SpawnLocation")
spawn.Name = "SpawnKm18"
spawn.Size = Vector3.new(14, 1, 14)
spawn.Position = Vector3.new(-760, 1.2, 125)
spawn.Color = Color3.fromRGB(55, 200, 110)
spawn.Material = Enum.Material.SmoothPlastic
spawn.Transparency = 0.88
spawn.Anchored = true
spawn.CanCollide = true
spawn.Neutral = true
spawn.Parent = folder

print("Corre Maluco V6 (Fase 2): serras suaves, alcas Castello, Rotatoria do Largo e Estacao CPTM arqueada prontas")
