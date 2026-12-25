-- Corre Maluco Osasco V7 — GTA Osasco: Mapa Oficial Real com Curvas, Future Lighting, DNIT/CET & Marcos
-- Colar em: ServerScriptService > Script (nome sugerido: MapaLimpoServer)

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))
local LIMITS = OsascoConfig.MAP_LIMITS

local assetsFolder = ServerStorage:FindFirstChild("OsascoAssets")
local oakTpl = assetsFolder and assetsFolder:FindFirstChild("TreeOakTemplate")
local palmTpl = assetsFolder and assetsFolder:FindFirstChild("TreePalmTemplate")

-- 1. Iluminação Realista (LightingStyle = Realistic já ativado no Studio!)
Lighting.ClockTime = 16.4
Lighting.Brightness = 2.6
Lighting.GlobalShadows = true
Lighting.OutdoorAmbient = Color3.fromRGB(108, 114, 128)
pcall(function()
	Lighting.EnvironmentSpecularScale = 1.0
	Lighting.EnvironmentDiffuseScale = 0.85
	Lighting.ShadowSoftness = 0.18
end)

for _, fxName in ipairs({ "OsascoAtmosfera", "OsascoBloom", "OsascoSunRays", "OsascoColor", "OsascoDOF" }) do
	local oldFx = Lighting:FindFirstChild(fxName)
	if oldFx then oldFx:Destroy() end
end

local atmo = Instance.new("Atmosphere")
atmo.Name = "OsascoAtmosfera"
atmo.Density = 0.24
atmo.Offset = 0.25
atmo.Color = Color3.fromRGB(235, 214, 186)
atmo.Decay = Color3.fromRGB(165, 180, 205)
atmo.Glare = 0.18
atmo.Haze = 0.85
atmo.Parent = Lighting

local bloom = Instance.new("BloomEffect")
bloom.Name = "OsascoBloom"; bloom.Intensity = 0.20; bloom.Size = 18; bloom.Threshold = 1.35; bloom.Parent = Lighting
local sunRays = Instance.new("SunRaysEffect")
sunRays.Name = "OsascoSunRays"; sunRays.Intensity = 0.08; sunRays.Spread = 0.55; sunRays.Parent = Lighting
local cc = Instance.new("ColorCorrectionEffect")
cc.Name = "OsascoColor"; cc.Brightness = 0.01; cc.Contrast = 0.16; cc.Saturation = 0.08; cc.TintColor = Color3.fromRGB(255, 248, 238); cc.Parent = Lighting
local dof = Instance.new("DepthOfFieldEffect")
dof.Name = "OsascoDOF"; dof.FocusDistance = 65; dof.InFocusRadius = 115; dof.FarIntensity = 0.12; dof.NearIntensity = 0; dof.Parent = Lighting

local terrain = Workspace:FindFirstChildOfClass("Terrain")
if terrain then
	terrain:Clear()
	terrain.WaterColor = Color3.fromRGB(32, 92, 120)
	terrain.WaterTransparency = 0.32
	terrain.WaterWaveSize = 0.12
	terrain.WaterWaveSpeed = 8
	local oldClouds = terrain:FindFirstChild("OsascoNuvens")
	if oldClouds then oldClouds:Destroy() end
	local clouds = Instance.new("Clouds")
	clouds.Name = "OsascoNuvens"; clouds.Cover = 0.42; clouds.Density = 0.48; clouds.Color = Color3.fromRGB(255, 242, 224); clouds.Parent = terrain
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
	p.Parent = folder
	return p
end

local function makePart(name, size, pos, color, material, rot, canCollide)
	if (not rot) and (size.X > MAX_PART_AXIS or size.Z > MAX_PART_AXIS) then
		local nx = math.ceil(size.X / MAX_PART_AXIS)
		local nz = math.ceil(size.Z / MAX_PART_AXIS)
		local segX, segZ = size.X / nx, size.Z / nz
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

local function makeInvisibleBox(name, size, pos)
	local nx = math.ceil(size.X / MAX_PART_AXIS)
	local nz = math.ceil(size.Z / MAX_PART_AXIS)
	local segX, segZ = size.X / nx, size.Z / nz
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

-- Placas brasileiras padrão DNIT/CET (borda branca dupla + escudo SP-280/SP-021 + setas!)
local function addDnitFace(board, face, text, shield)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 22
	gui.Parent = board

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(0.94, 0.86)
	frame.Position = UDim2.fromScale(0.03, 0.07)
	frame.BackgroundTransparency = 1
	frame.Parent = gui
	local st = Instance.new("UIStroke")
	st.Thickness = 4
	st.Color = Color3.fromRGB(248, 250, 252)
	st.Parent = frame
	local cr = Instance.new("UICorner")
	cr.CornerRadius = UDim.new(0.12, 0)
	cr.Parent = frame

	if shield then
		local badge = Instance.new("TextLabel")
		badge.Size = UDim2.fromScale(0.22, 0.72)
		badge.Position = UDim2.fromScale(0.03, 0.14)
		badge.BackgroundColor3 = Color3.fromRGB(248, 250, 252)
		badge.TextColor3 = Color3.fromRGB(16, 20, 28)
		badge.Font = Enum.Font.GothamBlack
		badge.TextScaled = true
		badge.Text = shield
		badge.Parent = frame
		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(0.18, 0)
		bc.Parent = badge

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(0.71, 0.82)
		lbl.Position = UDim2.fromScale(0.27, 0.09)
		lbl.BackgroundTransparency = 1
		lbl.Text = text
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextScaled = true
		lbl.Parent = frame
	else
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(0.94, 0.84)
		lbl.Position = UDim2.fromScale(0.03, 0.08)
		lbl.BackgroundTransparency = 1
		lbl.Text = text
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextScaled = true
		lbl.Parent = frame
	end
end

local function dnitGantrySign(x, z, spanHalf, heightY, text, color, rotY, shield)
	local rot = CFrame.Angles(0, math.rad(rotY or 0), 0)
	local boardWidth = spanHalf * 2 + 4
	local board = makePart("PlacaDNIT", Vector3.new(boardWidth, 7.6, 1.4), Vector3.new(x, heightY, z), color, Enum.Material.SmoothPlastic, rot, false)
	for _, side in ipairs({ -1, 1 }) do
		local pPos = (CFrame.new(x, heightY / 2, z) * rot * CFrame.new(side * spanHalf, 0, 0)).Position
		makePart("PostePortico", Vector3.new(1.5, heightY, 1.5), pPos, Color3.fromRGB(82, 88, 98), Enum.Material.Metal, rot, false)
	end
	addDnitFace(board, Enum.NormalId.Front, text, shield)
	addDnitFace(board, Enum.NormalId.Back, text, shield)
end

local function dnitSideSign(x, z, text, rotY, color, width, shield)
	local rot = CFrame.Angles(0, math.rad(rotY or 0), 0)
	local w = width or 46
	local board = makePart("PlacaDNIT", Vector3.new(w, 8.2, 1.2), Vector3.new(x, 12.2, z), color, Enum.Material.SmoothPlastic, rot, false)
	makePart("PostePlaca", Vector3.new(1.3, 11.5, 1.3), Vector3.new(x, 5.7, z), Color3.fromRGB(78, 84, 92), Enum.Material.Metal, nil, false)
	addDnitFace(board, Enum.NormalId.Front, text, shield)
	addDnitFace(board, Enum.NormalId.Back, text, shield)
end

local treeRng = Random.new(202611)
local function makeTree(x, z, scale, usePalm)
	local s = scale or 1
	local tpl = usePalm and palmTpl or oakTpl
	if tpl and tpl:IsA("Model") then
		local clone = tpl:Clone()
		clone.Name = usePalm and "PalmeiraOsasco" or "ArvoreOsasco"
		local _, baseSz = clone:GetBoundingBox()
		local targetH = (usePalm and 18.5 or 17.0) * s
		local factor = targetH / math.max(baseSz.Y, 1)
		local okScale = pcall(function()
			clone:ScaleTo(clone:GetScale() * factor)
		end)
		if okScale then
			clone.Parent = folder
			clone:PivotTo(CFrame.new(x, 1.0, z) * CFrame.Angles(0, treeRng:NextNumber(0, math.pi * 2), 0))
			local cfNow, szNow = clone:GetBoundingBox()
			local bottomY = cfNow.Position.Y - szNow.Y / 2
			clone:PivotTo(clone:GetPivot() + Vector3.new(0, 1.0 - bottomY, 0))
			return
		end
		clone:Destroy()
	end
	makePart("TroncoArvore", Vector3.new(1.5 * s, 7 * s, 1.5 * s), Vector3.new(x, 1 + 3.5 * s, z), Color3.fromRGB(108, 72, 46), Enum.Material.Wood, nil, false)
	makePart("CopaArvore", Vector3.new(7.5 * s, 6.5 * s, 7.5 * s), Vector3.new(x, 1 + 8.6 * s, z), Color3.fromRGB(56, 148, 68), Enum.Material.LeafyGrass, nil, false)
end

-- Semáforo em braço metálico em L (padrão CET/SP!)
local function makeTrafficLightL(x, z, rotY)
	local rot = CFrame.Angles(0, math.rad(rotY or 0), 0)
	makePart("PosteSemaforoL", Vector3.new(0.95, 16, 0.95), Vector3.new(x, 8.2, z), Color3.fromRGB(52, 56, 64), Enum.Material.Metal, rot, false)
	local armCF = CFrame.new(x, 15.8, z) * rot * CFrame.new(5.5, 0, 0)
	local arm = makePart("BracoSemaforoL", Vector3.new(11, 0.65, 0.65), Vector3.zero, Color3.fromRGB(52, 56, 64), Enum.Material.Metal, nil, false)
	arm.CFrame = armCF
	local boxCF = CFrame.new(x, 14.4, z) * rot * CFrame.new(9.5, 0, 0)
	local box = makePart("CaixaSemaforoL", Vector3.new(1.7, 4.4, 1.7), Vector3.zero, Color3.fromRGB(28, 30, 36), Enum.Material.SmoothPlastic, nil, false)
	box.CFrame = boxCF
	local r = makePart("LuzVerm", Vector3.new(1.0, 0.9, 1.9), Vector3.zero, Color3.fromRGB(235, 50, 50), Enum.Material.Neon, nil, false); r.CFrame = boxCF * CFrame.new(0, 1.2, 0)
	local y = makePart("LuzAmar", Vector3.new(1.0, 0.9, 1.9), Vector3.zero, Color3.fromRGB(250, 200, 45), Enum.Material.Neon, nil, false); y.CFrame = boxCF
	local g = makePart("LuzVerd", Vector3.new(1.0, 0.9, 1.9), Vector3.zero, Color3.fromRGB(55, 220, 100), Enum.Material.Neon, nil, false); g.CFrame = boxCF * CFrame.new(0, -1.2, 0)
end

local function makeStreetLight(x, z, rotY, addLight)
	local rot = CFrame.Angles(0, math.rad(rotY or 0), 0)
	makePart("PosteLuz", Vector3.new(0.8, 16, 0.8), Vector3.new(x, 8.8, z), Color3.fromRGB(84, 90, 100), Enum.Material.Metal, rot, false)
	local lumCF = CFrame.new(x, 16.5, z) * rot * CFrame.new(0, 0, -2.5)
	local lum = makePart("Luminaria", Vector3.new(1.2, 0.45, 2.2), Vector3.zero, Color3.fromRGB(255, 240, 192), Enum.Material.Neon, nil, false)
	lum.CFrame = lumCF
	if addLight then
		local pl = Instance.new("PointLight")
		pl.Name = "LuzPoste"
		pl.Brightness = 1.6
		pl.Range = 44
		pl.Shadows = true
		pl.Color = Color3.fromRGB(255, 232, 185)
		pl:SetAttribute("VisualLight", true)
		pl.Parent = lum
	end
end

local function makeBusStop(x, z, rotY)
	local rot = CFrame.Angles(0, math.rad(rotY or 0), 0)
	local cf = CFrame.new(x, 1.0, z) * rot
	local back = makePart("AbrigoFundo", Vector3.new(13, 7.2, 0.6), Vector3.zero, Color3.fromRGB(36, 88, 170), Enum.Material.Metal, nil, false)
	back.CFrame = cf * CFrame.new(0, 3.6, 2.0)
	local roof = makePart("AbrigoTeto", Vector3.new(14.5, 0.6, 5.4), Vector3.zero, Color3.fromRGB(235, 240, 246), Enum.Material.Metal, nil, false)
	roof.CFrame = cf * CFrame.new(0, 7.5, 0)
	local bench = makePart("BancoOnibus", Vector3.new(9.5, 1.1, 1.6), Vector3.zero, Color3.fromRGB(190, 195, 205), Enum.Material.Metal, nil, false)
	bench.CFrame = cf * CFrame.new(0, 1.2, 0.8)
end

local function makeDogaoCart(x, z, rotY)
	local rot = CFrame.Angles(0, math.rad(rotY or 0), 0)
	local base = makePart("CarrinhoDogao", Vector3.new(7.2, 3.2, 3.6), Vector3.new(x, 2.7, z), Color3.fromRGB(228, 232, 238), Enum.Material.Metal, rot, false)
	makePart("ToldoDogao", Vector3.new(8.0, 0.65, 4.8), Vector3.new(x, 7.2, z), Color3.fromRGB(220, 45, 40), Enum.Material.SmoothPlastic, rot, false)
	makePart("FaixaDogao", Vector3.new(8.1, 0.45, 4.9), Vector3.new(x, 6.75, z), Color3.fromRGB(250, 210, 40), Enum.Material.SmoothPlastic, rot, false)
	addDnitFace(base, Enum.NormalId.Front, "DOGÃO")
	addDnitFace(base, Enum.NormalId.Back, "DOGÃO")
end

-- 2. Terrain: Rio Tietê curvo real (Water) + serras suaves no horizonte
if terrain then
	local riverPts = OsascoConfig.RIO_TIETE
	for i = 1, #riverPts - 1 do
		local p1 = Vector3.new(riverPts[i][1], -7.1, riverPts[i][2])
		local p2 = Vector3.new(riverPts[i + 1][1], -7.1, riverPts[i + 1][2])
		local mid = (p1 + p2) / 2
		local len = (p2 - p1).Magnitude + 28
		local cf = CFrame.lookAt(mid, p2)
		terrain:FillBlock(cf * CFrame.new(0, -7.9, 0), Vector3.new(118, 4, len), Enum.Material.Mud)
		terrain:FillBlock(cf, Vector3.new(118, 13.8, len), Enum.Material.Water)
		terrain:FillCylinder(CFrame.new(p1.X, -7.1, p1.Z), 13.8, 59, Enum.Material.Water)
	end
	local lastR = riverPts[#riverPts]
	terrain:FillCylinder(CFrame.new(lastR[1], -7.1, lastR[2]), 13.8, 59, Enum.Material.Water)

	local hillRng = Random.new(202612)
	local function addRidge(x, z, y, r)
		terrain:FillBall(Vector3.new(x, y, z), r, Enum.Material.Grass)
		if r >= 120 then
			terrain:FillBall(Vector3.new(x + r * 0.1, y - 4, z), r * 0.78, Enum.Material.LeafyGrass)
		end
	end
	for x = -1480, 1580, 165 do
		local r = hillRng:NextNumber(98, 144)
		addRidge(x, math.min(hillRng:NextNumber(-1320, -1140), LIMITS.minZ - 35 - r), hillRng:NextNumber(-62, -38), r)
	end
	for x = -1480, 1580, 170 do
		local r = hillRng:NextNumber(96, 140)
		addRidge(x, math.max(hillRng:NextNumber(1080, 1260), LIMITS.maxZ + 35 + r), hillRng:NextNumber(-62, -40), r)
	end
	for z = -1040, 980, 175 do
		local r = hillRng:NextNumber(96, 140)
		addRidge(math.min(hillRng:NextNumber(-1620, -1420), LIMITS.minX - 35 - r), z, hillRng:NextNumber(-62, -40), r)
		addRidge(math.max(hillRng:NextNumber(1520, 1720), LIMITS.maxX + 35 + r), z, hillRng:NextNumber(-62, -40), r)
	end
end

-- Chão em 12 faixas verticais abrindo exatamente o canal curvo do Rio Tietê (sem Z-fighting!)
for colX = -1380, 1260, 240 do
	local x1, x2 = colX, colX + 240
	local cx = (x1 + x2) / 2
	local rzL = OsascoConfig.GetRiverZ(x1)
	local rzC = OsascoConfig.GetRiverZ(cx)
	local rzR = OsascoConfig.GetRiverZ(x2)
	local southStart = math.max(rzL, rzC, rzR) + 56
	local northEnd = math.min(rzL, rzC, rzR) - 56
	local sLen = 1040 - southStart
	if sLen > 20 then
		makePart("Chao", Vector3.new(240.4, 2, sLen), Vector3.new(cx, -1.15, southStart + sLen / 2), Color3.fromRGB(82, 148, 76), Enum.Material.LeafyGrass, nil, true)
	end
	local nLen = northEnd - (-1080)
	if nLen > 20 then
		makePart("Chao", Vector3.new(240.4, 2, nLen), Vector3.new(cx, -1.15, -1080 + nLen / 2), Color3.fromRGB(82, 148, 76), Enum.Material.LeafyGrass, nil, true)
	end
end

-- Piso invisível de segurança + 4 barreiras 40×140 studs fechando todo o perímetro!
local mapW = LIMITS.maxX - LIMITS.minX
local mapD = LIMITS.maxZ - LIMITS.minZ
local midX = (LIMITS.minX + LIMITS.maxX) / 2
local midZ = (LIMITS.minZ + LIMITS.maxZ) / 2
makeInvisibleBox("ChaoSeguranca", Vector3.new(mapW + 1000, 4, mapD + 1000), Vector3.new(midX, -12, midZ))

local function makeBorder(name, curbSize, curbPos, wallSize, wallPos)
	makePart("MuretaBorda_" .. name, curbSize, curbPos, Color3.fromRGB(178, 182, 190), Enum.Material.Concrete, nil, true)
	makeInvisibleBox("BarreiraBorda_" .. name, wallSize, wallPos)
end
makeBorder("Oeste", Vector3.new(6, 3.2, mapD + 20), Vector3.new(LIMITS.minX - 5, 2.2, midZ), Vector3.new(40, 140, mapD + 120), Vector3.new(LIMITS.minX - 25, 70, midZ))
makeBorder("Leste", Vector3.new(6, 3.2, mapD + 20), Vector3.new(LIMITS.maxX + 5, 2.2, midZ), Vector3.new(40, 140, mapD + 120), Vector3.new(LIMITS.maxX + 25, 70, midZ))
makeBorder("Sul", Vector3.new(mapW + 20, 3.2, 6), Vector3.new(midX, 2.2, LIMITS.maxZ + 5), Vector3.new(mapW + 120, 140, 40), Vector3.new(midX, 70, LIMITS.maxZ + 25))
makeBorder("Norte", Vector3.new(mapW + 20, 3.2, 6), Vector3.new(midX, 2.2, LIMITS.minZ - 5), Vector3.new(mapW + 120, 140, 40), Vector3.new(midX, 70, LIMITS.minZ - 25))

-- 3. Construtor de Ruas Curvas (Spline Roads) + 4 Viadutos sobre o Rio Tietê!
local function makeViaduct(bx, titleText, shield, zNorthTarget, zSouthTarget)
	local rz = OsascoConfig.GetRiverZ(bx)
	local deckY = 6.2
	local deckThick = 2.4
	local deckTopY = deckY + deckThick / 2
	local deckHalf = 54
	local rampLen = 24

	makePart("TabuleiroViaduto", Vector3.new(36, deckThick, deckHalf * 2), Vector3.new(bx, deckY, rz), Color3.fromRGB(86, 92, 100), Enum.Material.Concrete, nil, true)
	makePart("FaixaViaduto", Vector3.new(1.5, 0.2, deckHalf * 2 - 4), Vector3.new(bx, deckTopY + 0.08, rz), Color3.fromRGB(255, 225, 90), Enum.Material.SmoothPlastic, nil, false)
	for _, side in ipairs({ -1, 1 }) do
		makePart("GuardaCorpoViaduto", Vector3.new(1.4, 3.0, deckHalf * 2), Vector3.new(bx + side * 17.3, deckTopY + 1.5, rz), Color3.fromRGB(210, 215, 222), Enum.Material.Concrete, nil, true)
	end
	for _, pz in ipairs({ rz - deckHalf + 8, rz, rz + deckHalf - 8 }) do
		for _, side in ipairs({ -1, 1 }) do
			makePart("PilarViaduto", Vector3.new(3.8, deckY + 12, 3.8), Vector3.new(bx + side * 15, (deckY - 12) / 2, pz), Color3.fromRGB(142, 148, 156), Enum.Material.Concrete, nil, true)
		end
	end

	for _, dir in ipairs({ -1, 1 }) do
		local zDeck = rz + dir * deckHalf
		local zGround = rz + dir * (deckHalf + rampLen)
		local pLow = Vector3.new(bx, 0.9, zGround)
		local pHigh = Vector3.new(bx, deckTopY, zDeck)
		local mid = (pLow + pHigh) / 2
		local len = (pHigh - pLow).Magnitude
		local cf = CFrame.lookAt(mid, pHigh)

		local ramp = makePart("RampaViaduto", Vector3.new(36, 2.0, len + 2.0), Vector3.zero, Color3.fromRGB(86, 92, 100), Enum.Material.Concrete, nil, true)
		ramp.CFrame = cf * CFrame.new(0, -1.0, 0)
		local stripe = makePart("FaixaRampaViaduto", Vector3.new(1.5, 0.16, len - 2), Vector3.zero, Color3.fromRGB(255, 225, 90), Enum.Material.SmoothPlastic, nil, false)
		stripe.CFrame = cf * CFrame.new(0, 0.08, 0)
		for _, side in ipairs({ -1, 1 }) do
			local rail = makePart("GuardaCorpoRampaViaduto", Vector3.new(1.4, 2.6, len), Vector3.zero, Color3.fromRGB(210, 215, 222), Enum.Material.Concrete, nil, true)
			rail.CFrame = cf * CFrame.new(side * 17.3, 1.3, 0)
		end

		-- Conector EXATO até o vértice da avenida (ZERO sobreposição com Castello ou Nações Unidas!)
		local zTarget = (dir == -1) and zNorthTarget or zSouthTarget
		local connLen = math.abs(zTarget - zGround) + 2
		if connLen > 2 then
			makePart("Rua", Vector3.new(36, 0.9, connLen), Vector3.new(bx, 0.45, (zGround + zTarget) / 2), Color3.fromRGB(40, 42, 48), Enum.Material.Asphalt, nil, true)
		end
	end

	dnitGantrySign(bx, rz, 19, deckTopY + 14, titleText, Color3.fromRGB(16, 108, 56), 0, shield)
end

local function buildSplineRoad(road)
	local pts = road.points
	local w = road.width
	local isHighway = (road.kind == "highway")
	local isAuton = (road.id == "Av_Autonomistas")
	local sideW = isHighway and 0 or (w + 18)

	for i = 1, #pts - 1 do
		local ax, az = pts[i][1], pts[i][2]
		local bx, bz = pts[i + 1][1], pts[i + 1][2]
		local mx, mz = (ax + bx) * 0.5, (az + bz) * 0.5
		local riverZ = OsascoConfig.GetRiverZ(mx)
		local crossesRiver = math.abs(mz - riverZ) < 110 and math.abs(bx - ax) < 140

		if not crossesRiver then
			local pA = Vector3.new(ax, 0.45, az)
			local pB = Vector3.new(bx, 0.45, bz)
			local delta = pB - pA
			local len = delta.Magnitude
			local cf = CFrame.lookAt((pA + pB) / 2, pB)

			if sideW > 0 then
				local sw = makePart("Calcada", Vector3.new(sideW, 0.7, len + 2), Vector3.zero, Color3.fromRGB(194, 192, 186), Enum.Material.Pavement, nil, true)
				sw.CFrame = cf * CFrame.new(0, -0.1, 0)
			end

			local asph = makePart("Rua", Vector3.new(w, 0.9, len + 2), Vector3.zero, Color3.fromRGB(40, 42, 48), Enum.Material.Asphalt, nil, true)
			asph.CFrame = cf

			-- Junção circular lisa no vértice inicial (sem frestas nas curvas!)
			local junc = makePart("JuncaoRua", Vector3.new(0.9, w, w), Vector3.new(ax, 0.45, az), Color3.fromRGB(40, 42, 48), Enum.Material.Asphalt, CFrame.Angles(0, 0, math.rad(90)), true)
			junc.Shape = Enum.PartType.Cylinder

			-- Faixas e iluminação
			local step = 52
			local count = math.max(1, math.floor(len / step))
			for s = 0, count - 1 do
				local t = (s + 0.5) / count
				local segPos = pA:Lerp(pB, t)
				local segCF = CFrame.lookAt(segPos, pB)
				if isHighway then
					for _, ox in ipairs({ -20, -10, 10, 20 }) do
						if math.abs(ox) < w * 0.46 then
							local f = makePart("FaixaRodovia", Vector3.new(1.1, 0.16, 20), Vector3.zero, Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
							f.CFrame = segCF * CFrame.new(ox, 0.48, 0)
						end
					end
				elseif isAuton then
					for _, ox in ipairs({ -12, 12 }) do
						local f = makePart("Faixa", Vector3.new(1.1, 0.16, 20), Vector3.zero, Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic, nil, false)
						f.CFrame = segCF * CFrame.new(ox, 0.48, 0)
					end
					for _, ox in ipairs({ -22, 22 }) do
						local br = makePart("FaixaOnibus", Vector3.new(1.0, 0.14, len / count + 1), Vector3.zero, Color3.fromRGB(205, 58, 48), Enum.Material.SmoothPlastic, nil, false)
						br.CFrame = segCF * CFrame.new(ox, 0.46, 0)
					end
				else
					local f = makePart("Faixa", Vector3.new(1.2, 0.16, 18), Vector3.zero, Color3.fromRGB(250, 215, 78), Enum.Material.SmoothPlastic, nil, false)
					f.CFrame = segCF * CFrame.new(0, 0.48, 0)
				end
			end

			if isHighway and len > 80 then
				local div = makePart("NewJerseyRodovia", Vector3.new(2.2, 2.2, len * 0.72), Vector3.zero, Color3.fromRGB(186, 190, 196), Enum.Material.Concrete, nil, true)
				div.CFrame = cf * CFrame.new(0, 1.35, 0)
				if i % 2 == 1 then
					makeStreetLight(mx, mz, 0, true)
				end
			end
		end
	end
end

for _, road in ipairs(OsascoConfig.ROADS) do
	buildSplineRoad(road)
end

makeViaduct(-1010, "RODOANEL • PONTE TIETÊ", "SP-021", -860, -460)
makeViaduct(105, "VIADUTO CENTRAL • CASTELLO", "SP-280", -715, -430)
makeViaduct(580, "VIADUTO BONFIM • ESTAÇÃO", "SP-280", -670, -405)
makeViaduct(1050, "VIADUTO ALTINO • CASTELLO", "SP-280", -675, -405)

-- 4. Linha CPTM Curva + Trem Animado na Curva Real! (passagem de nível rente ao asfalto)
local cptmPts = OsascoConfig.CPTM_LINE
for i = 1, #cptmPts - 1 do
	local p1 = Vector3.new(cptmPts[i][1], 0.40, cptmPts[i][2])
	local p2 = Vector3.new(cptmPts[i + 1][1], 0.40, cptmPts[i + 1][2])
	local len = (p2 - p1).Magnitude
	local cf = CFrame.lookAt((p1 + p2) / 2, p2)
	local ball = makePart("LinhaTrem", Vector3.new(24, 1.0, len + 4), Vector3.zero, Color3.fromRGB(106, 100, 94), Enum.Material.Concrete, nil, true)
	ball.CFrame = cf
	for _, ox in ipairs({ -5.5, 5.5 }) do
		local rail = makePart("TrilhoCPTM", Vector3.new(0.8, 0.14, len + 2), Vector3.zero, Color3.fromRGB(185, 190, 198), Enum.Material.Metal, nil, false)
		rail.CFrame = cf * CFrame.new(ox, 0.56, 0)
	end
	local ties = math.floor(len / 34)
	for t = 1, ties do
		local pos = p1:Lerp(p2, t / (ties + 1))
		local dor = makePart("Dormente", Vector3.new(18, 0.25, 2.8), Vector3.zero, Color3.fromRGB(92, 66, 44), Enum.Material.WoodPlanks, nil, false)
		dor.CFrame = CFrame.lookAt(pos + Vector3.new(0, 0.36, 0), p2 + Vector3.new(0, 0.36, 0))
	end
end

local trainCars = {}
for i = 0, 3 do
	local m = Instance.new("Model")
	m.Name = "VagaoCPTM_" .. tostring(i + 1)
	m.Parent = folder
	local body = Instance.new("Part")
	body.Name = "Corpo"
	body.Size = Vector3.new(10.2, 10.2, 40)
	body.Color = Color3.fromRGB(224, 230, 238)
	body.Material = Enum.Material.Metal
	body.Anchored = true
	body.CanCollide = false
	body.Parent = m
	m.PrimaryPart = body
	local stripe = Instance.new("Part")
	stripe.Name = "Faixa"
	stripe.Size = Vector3.new(10.4, 2.2, 40.2)
	stripe.CFrame = CFrame.new(0, -2.0, 0)
	stripe.Color = Color3.fromRGB(205, 42, 52)
	stripe.Material = Enum.Material.SmoothPlastic
	stripe.Anchored = true
	stripe.CanCollide = false
	stripe.Parent = m
	local win = Instance.new("Part")
	win.Name = "Janelas"
	win.Size = Vector3.new(10.5, 3.2, 34)
	win.CFrame = CFrame.new(0, 1.8, 0)
	win.Color = Color3.fromRGB(45, 68, 98)
	win.Material = Enum.Material.Glass
	win.Anchored = true
	win.CanCollide = false
	win.Parent = m
	table.insert(trainCars, { model = m, body = body, stripe = stripe, win = win, offset = (i - 1.5) * 44 })
end

task.spawn(function()
	local tx = -980
	local dir = 1
	local spd = 76
	while folder.Parent do
		local dt = task.wait(0.05)
		tx += dir * spd * dt
		if tx > 1120 then tx = 1120; dir = -1; task.wait(1.5)
		elseif tx < -980 then tx = -980; dir = 1; task.wait(1.5) end
		for _, tc in ipairs(trainCars) do
			local x = tx + tc.offset
			local z1 = OsascoConfig.GetCptmZ(x)
			local z2 = OsascoConfig.GetCptmZ(x + 12)
			local cf = CFrame.lookAt(Vector3.new(x, 6.7, z1), Vector3.new(x + 12, 6.7, z2))
			tc.body.CFrame = cf
			tc.stripe.CFrame = cf * CFrame.new(0, -2.0, 0)
			tc.win.CFrame = cf * CFrame.new(0, 1.8, 0)
		end
	end
end)

-- 5. Marcos Reais Integrados ao Mapa Oficial
-- 5a. Estação Osasco CPTM Arqueada (675, -238) + Rotatória do Largo (560, -180)
do
	local ex, ez = 675, -238
	makePart("EstacaoOsasco", Vector3.new(132, 18, 40), Vector3.new(ex, 9.5, ez), Color3.fromRGB(224, 228, 234), Enum.Material.Concrete, nil, true)
	makePart("VitrineEstacao", Vector3.new(112, 10, 1), Vector3.new(ex, 6.2, ez + 20.3), Color3.fromRGB(98, 174, 222), Enum.Material.Glass, nil, false)
	makePart("FaixaCPTM_L8", Vector3.new(133, 1.8, 41), Vector3.new(ex, 16.5, ez), Color3.fromRGB(142, 146, 154), Enum.Material.SmoothPlastic, nil, false)
	makePart("FaixaCPTM_L9", Vector3.new(133, 1.8, 41), Vector3.new(ex, 18.4, ez), Color3.fromRGB(28, 148, 92), Enum.Material.SmoothPlastic, nil, false)
	for i = 0, 4 do
		local t1, t2 = (i / 5) - 0.5, ((i + 1) / 5) - 0.5
		local p1 = Vector3.new(ex, 20.5 + math.cos(t1 * math.pi * 0.92) * 8.2, ez + t1 * 52)
		local p2 = Vector3.new(ex, 20.5 + math.cos(t2 * math.pi * 0.92) * 8.2, ez + t2 * 52)
		local cf = CFrame.lookAt((p1 + p2) / 2, p2)
		local isGlass = (i == 2)
		local seg = makePart("ArcoEstacaoCPTM", Vector3.new(142, 0.9, (p2 - p1).Magnitude + 0.8), Vector3.zero, isGlass and Color3.fromRGB(135, 205, 238) or Color3.fromRGB(205, 212, 222), isGlass and Enum.Material.Glass or Enum.Material.Metal, nil, false)
		seg.CFrame = cf
	end
	dnitSideSign(675, -206, "ESTAÇÃO OSASCO • LINHAS 8 & 9", 0, Color3.fromRGB(22, 74, 152), 58)

	local lx, lz = 560, -180
	local rotDisc = makePart("RotatoriaAsfalto", Vector3.new(0.94, 88, 88), Vector3.new(lx, 0.47, lz), Color3.fromRGB(40, 42, 48), Enum.Material.Asphalt, CFrame.Angles(0, 0, math.rad(90)), true)
	rotDisc.Shape = Enum.PartType.Cylinder
	local curb = makePart("IlhaRotatoria", Vector3.new(1.6, 18, 18), Vector3.new(lx, 1.2, lz), Color3.fromRGB(190, 194, 200), Enum.Material.Concrete, CFrame.Angles(0, 0, math.rad(90)), true)
	curb.Shape = Enum.PartType.Cylinder
	local gr = makePart("GramadoRotatoria", Vector3.new(0.3, 15.5, 15.5), Vector3.new(lx, 2.02, lz), Color3.fromRGB(82, 154, 76), Enum.Material.LeafyGrass, CFrame.Angles(0, 0, math.rad(90)), false)
	gr.Shape = Enum.PartType.Cylinder
	makePart("RelogioLargo", Vector3.new(4.2, 18, 4.2), Vector3.new(lx, 12.5, lz), Color3.fromRGB(232, 234, 238), Enum.Material.Plaster, nil, true)
	makePart("TopoRelogioLargo", Vector3.new(5.2, 5.2, 5.2), Vector3.new(lx, 22.5, lz), Color3.fromRGB(36, 72, 132), Enum.Material.Metal, nil, false)
	makePart("MostradorRelogio", Vector3.new(3.4, 3.4, 5.6), Vector3.new(lx, 22.5, lz), Color3.fromRGB(255, 224, 112), Enum.Material.Neon, nil, false)
end

-- Estações Cmte. Sampaio e Pres. Altino
makePart("EstacaoKm18", Vector3.new(112, 14, 28), Vector3.new(-320, 7, -345), Color3.fromRGB(224, 228, 234), Enum.Material.Concrete, nil, true)
makePart("CoberturaKm18", Vector3.new(124, 3.2, 36), Vector3.new(-320, 15.5, -345), Color3.fromRGB(28, 142, 92), Enum.Material.Metal, nil, false)
dnitSideSign(-320, -315, "ESTAÇÃO CMTE. SAMPAIO", 0, Color3.fromRGB(16, 108, 56), 54)

makePart("EstacaoAltino", Vector3.new(104, 14, 28), Vector3.new(1125, 7, -165), Color3.fromRGB(224, 228, 234), Enum.Material.Concrete, nil, true)
makePart("CoberturaAltino", Vector3.new(114, 3.2, 34), Vector3.new(1125, 15.5, -165), Color3.fromRGB(185, 58, 48), Enum.Material.Metal, nil, false)
dnitSideSign(1125, -138, "ESTAÇÃO PRES. ALTINO", 0, Color3.fromRGB(22, 74, 152), 50)

-- 5b. 1º DP & Cela oca (320, -385) + anexo lateral (362, -385)
do
	local dpX, dpZ = 320, -385
	makePart("PisoDelegacia", Vector3.new(108, 1.2, 58), Vector3.new(330, 0.6, dpZ), Color3.fromRGB(188, 192, 200), Enum.Material.Pavement, nil, true)
	makePart("DelegaciaCorpo", Vector3.new(60, 22, 32), Vector3.new(dpX, 12, dpZ), Color3.fromRGB(232, 236, 242), Enum.Material.Concrete, nil, true)
	makePart("DelegaciaFaixa", Vector3.new(61, 4.5, 33), Vector3.new(dpX, 20.5, dpZ), Color3.fromRGB(24, 52, 110), Enum.Material.SmoothPlastic, nil, false)
	makePart("GiroDP_Azul", Vector3.new(5, 1.8, 2.2), Vector3.new(dpX - 3.5, 24.0, dpZ - 14), Color3.fromRGB(35, 130, 255), Enum.Material.Neon, nil, false)
	makePart("GiroDP_Verm", Vector3.new(5, 1.8, 2.2), Vector3.new(dpX + 3.5, 24.0, dpZ - 14), Color3.fromRGB(255, 45, 45), Enum.Material.Neon, nil, false)
	local dpSign = makePart("PlacaDelegacia", Vector3.new(50, 5.0, 1.0), Vector3.new(dpX, 16.5, dpZ - 16.5), Color3.fromRGB(22, 42, 86), Enum.Material.SmoothPlastic, nil, false)
	addDnitFace(dpSign, Enum.NormalId.Front, "1º DP • DELEGACIA DE OSASCO")
	addDnitFace(dpSign, Enum.NormalId.Back, "1º DP • DELEGACIA DE OSASCO")

	local cX, cZ = 362, -385
	makePart("CelaPiso", Vector3.new(18, 1.0, 14), Vector3.new(cX, 1.1, cZ), Color3.fromRGB(92, 96, 104), Enum.Material.Concrete, nil, true)
	makePart("CelaTeto", Vector3.new(18, 1.2, 14), Vector3.new(cX, 13.2, cZ), Color3.fromRGB(72, 76, 84), Enum.Material.Concrete, nil, true)
	makePart("CelaParedeFundo", Vector3.new(18, 12, 1.2), Vector3.new(cX, 7.1, cZ + 6.6), Color3.fromRGB(115, 120, 128), Enum.Material.Concrete, nil, true)
	makePart("CelaParedeEsq", Vector3.new(1.2, 12, 14), Vector3.new(cX - 8.6, 7.1, cZ), Color3.fromRGB(115, 120, 128), Enum.Material.Concrete, nil, true)
	makePart("CelaParedeDir", Vector3.new(1.2, 12, 14), Vector3.new(cX + 8.6, 7.1, cZ), Color3.fromRGB(115, 120, 128), Enum.Material.Concrete, nil, true)
	for gx = -7.2, 7.2, 2.4 do
		makePart("GradeCela", Vector3.new(0.45, 12, 0.45), Vector3.new(cX + gx, 7.1, cZ - 6.6), Color3.fromRGB(48, 52, 60), Enum.Material.Metal, nil, true)
	end
	local cSign = makePart("PlacaCela", Vector3.new(16, 2.6, 0.8), Vector3.new(cX, 14.5, cZ - 6.6), Color3.fromRGB(165, 42, 42), Enum.Material.SmoothPlastic, nil, false)
	addDnitFace(cSign, Enum.NormalId.Front, "CELA 1º DP")
	addDnitFace(cSign, Enum.NormalId.Back, "CELA 1º DP")
end

-- 5c. Calçadão de Osasco (Rua Antônio Agu) em X = 560, Z ∈ [-145, -65] (entre Estação e Autonomistas!)
do
	local calcX, calcMidZ, calcLen = 560, -105, 80
	makePart("CalcadaoBase", Vector3.new(46, 1.04, calcLen), Vector3.new(calcX, 0.52, calcMidZ), Color3.fromRGB(184, 186, 190), Enum.Material.Pavement, nil, true)
	makePart("GrelhaCentral", Vector3.new(2.2, 0.18, calcLen - 4), Vector3.new(calcX, 1.12, calcMidZ), Color3.fromRGB(58, 62, 68), Enum.Material.DiamondPlate, nil, false)
	for _, bz in ipairs({ -135, -115, -95, -75 }) do
		for _, side in ipairs({ -1, 1 }) do
			makePart("ColunaCalc", Vector3.new(1.5, 20, 1.5), Vector3.new(calcX + side * 18, 11, bz), Color3.fromRGB(238, 240, 244), Enum.Material.Metal, nil, false)
		end
		makePart("CoberturaCalc", Vector3.new(44, 0.7, 17), Vector3.new(calcX, 21.5, bz), Color3.fromRGB(198, 204, 212), Enum.Material.Metal, nil, false)
	end
	for _, dz in ipairs({ -125, -85 }) do
		makeDogaoCart(calcX - 13.5, dz, 90)
		makeDogaoCart(calcX + 13.5, dz, -90)
	end
	local pCalc = makePart("PlacaCalcadao", Vector3.new(42, 4.4, 1.2), Vector3.new(calcX, 18.8, -142), Color3.fromRGB(205, 52, 38), Enum.Material.SmoothPlastic, nil, false)
	addDnitFace(pCalc, Enum.NormalId.Front, "CALÇADÃO DE OSASCO")
	addDnitFace(pCalc, Enum.NormalId.Back, "CALÇADÃO DE OSASCO")
end

-- 5d. Havan Osasco (1175, -285) com fachada azul/branca e Estátua da Liberdade!
do
	local hx, hz = 1175, -285
	makePart("PatioHavan", Vector3.new(136, 1.0, 96), Vector3.new(hx, 0.5, hz), Color3.fromRGB(52, 54, 60), Enum.Material.Asphalt, nil, true)
	makePart("HavanCorpo", Vector3.new(104, 26, 54), Vector3.new(hx, 14, hz - 11), Color3.fromRGB(24, 64, 152), Enum.Material.Concrete, nil, true)
	makePart("HavanFrontao", Vector3.new(106, 10, 6), Vector3.new(hx, 22, hz + 18), Color3.fromRGB(238, 240, 246), Enum.Material.Concrete, nil, false)
	local hSign = makePart("LetreiroHavan", Vector3.new(72, 6.2, 1.2), Vector3.new(hx, 22, hz + 21.6), Color3.fromRGB(24, 64, 152), Enum.Material.SmoothPlastic, nil, false)
	addDnitFace(hSign, Enum.NormalId.Front, "HAVAN • OSASCO")
	addDnitFace(hSign, Enum.NormalId.Back, "HAVAN • OSASCO")
	-- Estátua da Liberdade estilizada!
	local sx, sz = 1125, -250
	makePart("BaseEstatua", Vector3.new(12, 14, 12), Vector3.new(sx, 8, sz), Color3.fromRGB(215, 218, 222), Enum.Material.Concrete, nil, true)
	makePart("CorpoEstatua", Vector3.new(6, 26, 6), Vector3.new(sx, 28, sz), Color3.fromRGB(82, 168, 148), Enum.Material.Metal, nil, false)
	makePart("TochaEstatua", Vector3.new(2.6, 4.5, 2.6), Vector3.new(sx + 3.5, 44, sz), Color3.fromRGB(255, 215, 65), Enum.Material.Neon, nil, false)
end

-- 5e. Parque Ecológico Dionísio Alvarez (-15, 615) & Parque dos Paturis (-1185, -100)
makePart("GramadoEco", Vector3.new(190, 1.2, 136), Vector3.new(-15, 0.7, 615), Color3.fromRGB(68, 162, 76), Enum.Material.LeafyGrass, nil, true)
makePart("LagoEco", Vector3.new(72, 0.5, 48), Vector3.new(-15, 1.15, 615), Color3.fromRGB(58, 158, 214), Enum.Material.Glass, nil, false)
for _, tx in ipairs({ -80, -35, 10, 55 }) do
	makeTree(tx, 562, 1.1, false)
	makeTree(tx, 668, 1.05, true)
end
dnitSideSign(-15, 545, "PARQUE ECOLÓGICO", 0, Color3.fromRGB(28, 128, 68), 46)

makePart("GramadoPaturis", Vector3.new(104, 1.2, 240), Vector3.new(-1185, 0.7, -100), Color3.fromRGB(66, 156, 72), Enum.Material.LeafyGrass, nil, true)
for z = -200, 0, 65 do
	makeTree(-1185, z, 1.2, false)
end

-- 5f. Arena Osasco (Rochdale, 740, -860)
do
	local ax, az = 740, -860
	makePart("ArenaGramado", Vector3.new(146, 0.6, 108), Vector3.new(ax, 1.15, az), Color3.fromRGB(62, 168, 72), Enum.Material.Grass, nil, true)
	makePart("ArenaArquibN", Vector3.new(164, 18, 16), Vector3.new(ax, 9.8, az - 60), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete, nil, true)
	makePart("ArenaArquibS", Vector3.new(164, 18, 16), Vector3.new(ax, 9.8, az + 60), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete, nil, true)
	for _, cx in ipairs({ -82, 82 }) do
		for _, cz in ipairs({ -60, 60 }) do
			makePart("TorreRefletor", Vector3.new(2.2, 34, 2.2), Vector3.new(ax + cx, 18, az + cz), Color3.fromRGB(95, 102, 114), Enum.Material.Metal, nil, false)
			makePart("RefletorArena", Vector3.new(9, 4.5, 2.2), Vector3.new(ax + cx, 35, az + cz), Color3.fromRGB(255, 248, 220), Enum.Material.Neon, nil, false)
		end
	end
end

-- 5g. Pórticos DNIT SP-280 / SP-021 + Semáforos em L + Pontos de Ônibus
dnitGantrySign(340, -690, 38, 21, "CASTELLO BRANCO • SEM PARAR", Color3.fromRGB(16, 108, 56), 90, "SP-280")
dnitGantrySign(-590, -798, 38, 21, "BARUERI ⬆ | OSASCO ↗", Color3.fromRGB(16, 108, 56), 90, "SP-280")
dnitGantrySign(-1060, 120, 32, 21, "RODOANEL • QUITAÚNA", Color3.fromRGB(16, 108, 56), 0, "SP-021")
dnitGantrySign(-320, -240, 30, 19, "KM 18 • AV. AUTONOMISTAS", Color3.fromRGB(22, 74, 152), 90)
dnitGantrySign(480, -110, 30, 19, "CENTRO • CALÇADÃO", Color3.fromRGB(22, 74, 152), 90)

-- Helper seguro para semáforos, pontos de ônibus e postes na calçada (ZERO no asfalto!)
local roadById = {}
for _, r in ipairs(OsascoConfig.ROADS) do
	roadById[r.id] = r
end

local function ptSegDist(px, pz, ax, az, bx, bz)
	local abx, abz = bx - ax, bz - az
	local lenSq = abx * abx + abz * abz
	local t = lenSq > 0 and math.clamp(((px - ax) * abx + (pz - az) * abz) / lenSq, 0, 1) or 0
	local cx, cz = ax + abx * t, az + abz * t
	local dx, dz = px - cx, pz - cz
	return math.sqrt(dx * dx + dz * dz)
end

local function isRoadsideClear(px, pz, minMargin)
	if math.abs(pz - OsascoConfig.GetRiverZ(px)) < 60 then return false end
	if math.abs(pz - OsascoConfig.GetCptmZ(px)) < 16 then return false end
	for _, road in ipairs(OsascoConfig.ROADS) do
		local pts = road.points
		local lim = road.width * 0.5 + minMargin
		for i = 1, #pts - 1 do
			if ptSegDist(px, pz, pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2]) < lim then
				return false
			end
		end
	end
	return true
end

local function placeRoadsideProp(roadId, segIdx, t, side, extraOffset, builderFn)
	local road = roadById[roadId]
	if not road or not road.points[segIdx] or not road.points[segIdx + 1] then return false end
	local ax, az = road.points[segIdx][1], road.points[segIdx][2]
	local bx, bz = road.points[segIdx + 1][1], road.points[segIdx + 1][2]
	local dx, dz = bx - ax, bz - az
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 1 then return false end
	local ux, uz = dx / len, dz / len
	local nx, nz = -uz, ux
	local rx, rz = ax + dx * t, az + dz * t
	local px = rx + nx * side * (road.width * 0.5 + extraOffset)
	local pz = rz + nz * side * (road.width * 0.5 + extraOffset)
	if not isRoadsideClear(px, pz, 2.8) then return false end
	local rotDeg = math.deg(math.atan2(rx - px, rz - pz))
	builderFn(px, pz, rotDeg)
	return true
end

-- Semáforos em L seguros (calçada, virados para a pista!)
for _, sp in ipairs({
	{ "Av_Autonomistas", 2, 0.85, -1 }, { "Av_Autonomistas", 3, 0.12, -1 }, { "Av_Autonomistas", 3, 0.86, 1 },
	{ "Av_Autonomistas", 4, 0.82, -1 }, { "Av_Autonomistas", 5, 0.45, -1 }, { "Av_Autonomistas", 6, 0.82, 1 },
	{ "Corredor_Central", 4, 0.35, 1 }, { "Av_Brasil_Bonfim", 5, 0.35, -1 },
	{ "Av_SantoAntonio", 2, 0.35, -1 }, { "Av_Hildebrando_Feijo", 2, 0.55, 1 },
}) do
	placeRoadsideProp(sp[1], sp[2], sp[3], sp[4], 4.2, function(px, pz, rotDeg)
		makeTrafficLightL(px, pz, rotDeg + 90)
	end)
end

-- Pontos de Ônibus seguros (calçada, zero invasão no asfalto!)
for _, sp in ipairs({
	{ "Av_Autonomistas", 1, 0.50, 1 }, { "Av_Autonomistas", 2, 0.48, 1 }, { "Av_Autonomistas", 3, 0.45, 1 },
	{ "Av_Autonomistas", 4, 0.42, -1 }, { "Av_Autonomistas", 5, 0.65, 1 }, { "Av_Autonomistas", 6, 0.45, -1 },
	{ "Corredor_Central", 5, 0.45, -1 }, { "Av_Eucalipto_DasFlores", 3, 0.50, 1 },
}) do
	placeRoadsideProp(sp[1], sp[2], sp[3], sp[4], 5.6, function(px, pz, rotDeg)
		makeBusStop(px, pz, rotDeg + 180)
	end)
end

-- Postes de iluminação realistas ao longo das avenidas principais
for _, rId in ipairs({ "Av_Autonomistas", "Corredor_Central", "Av_Brasil_Bonfim", "Corredor_Altino_Uniao", "Av_SantoAntonio", "Av_Hildebrando_Feijo", "Av_Eucalipto_DasFlores" }) do
	local r = roadById[rId]
	if r then
		for si = 1, #r.points - 1 do
			local ax, az = r.points[si][1], r.points[si][2]
			local bx, bz = r.points[si + 1][1], r.points[si + 1][2]
			local len = math.sqrt((bx - ax)^2 + (bz - az)^2)
			local nL = math.max(1, math.floor(len / 135))
			for k = 1, nL do
				local t = (k - 0.5) / nL
				local side = ((si + k) % 2 == 0) and 1 or -1
				local wantLight = (rId == "Av_Autonomistas" or (k % 2 == 1))
				placeRoadsideProp(rId, si, t, side, 3.8, function(px, pz, rotDeg)
					makeStreetLight(px, pz, rotDeg + 180, wantLight)
				end)
			end
		end
	end
end

-- Spawn oficial no Km 18 (Av. dos Autonomistas — sem degrau físico sob o carro!)
local spawn = Instance.new("SpawnLocation")
spawn.Name = "SpawnKm18"
spawn.Size = Vector3.new(14, 0.4, 14)
spawn.Position = Vector3.new(-320, 0.92, -240)
spawn.Color = Color3.fromRGB(55, 200, 110)
spawn.Material = Enum.Material.SmoothPlastic
spawn.Transparency = 1
spawn.Anchored = true
spawn.CanCollide = false
spawn.Neutral = true
spawn.Parent = folder

print("Corre Maluco V7 (GTA Osasco): mapa real com curvas, Rio Tiete S-curve, CPTM, DNIT e marcos pronto")
