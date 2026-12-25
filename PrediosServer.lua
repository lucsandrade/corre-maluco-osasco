-- Corre Maluco Osasco V7 — Urbanismo Orgânico Alinhado às Ruas Curvas + Marcos Reais de Osasco
-- Colar em: ServerScriptService > Script (nome sugerido: PrediosServer)
-- Zero sobreposição com ruas curvas, Rio Tietê, CPTM ou marcos reais!

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))
local LIMITS = OsascoConfig.MAP_LIMITS

local FOLDER_NAME = "PrediosOsasco"
local old = Workspace:FindFirstChild(FOLDER_NAME)
if old then old:Destroy() end

local folder = Instance.new("Folder")
folder.Name = FOLDER_NAME
folder.Parent = Workspace

local assetsFolder = ServerStorage:FindFirstChild("OsascoAssets")
local oakTpl = assetsFolder and assetsFolder:FindFirstChild("TreeOakTemplate")
local palmTpl = assetsFolder and assetsFolder:FindFirstChild("TreePalmTemplate")

local rng = Random.new(2026077)
local buildingCount = 0
local reservedZones = {}
local placedSpots = {}

local function reserve(x, z, r)
	table.insert(reservedZones, { x = x, z = z, r = r })
end

-- Reservar todos os marcos construídos pelo MapaLimpoServer + Spawn + Drift Zones
reserve(-320, -240, 72) -- Spawn Km 18
reserve(-320, -345, 78) -- Estação Cmte. Sampaio
reserve(580, -250, 108) -- Estação Osasco CPTM
reserve(560, -180, 66)  -- Rotatória do Largo
reserve(560, -105, 58)  -- Calçadão
reserve(330, -385, 76)  -- 1º DP & Cela
reserve(1020, -180, 78) -- Estação Pres. Altino
reserve(1160, -355, 96) -- Havan Osasco
reserve(40, 580, 130)   -- Parque Ecológico
reserve(-1180, -100, 110) -- Parque dos Paturis
reserve(740, -860, 110) -- Arena Osasco
reserve(340, -690, 55)  -- Sem Parar
reserve(225, 160, 55)   -- Drift Prefeitura
reserve(1015, 360, 55)  -- Drift Shopping União
reserve(1040, -455, 55) -- Drift Havan

local function makePart(name, size, cf, color, material, canCollide)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = (typeof(cf) == "CFrame") and cf or CFrame.new(cf)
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

local function makeWedge(name, size, cf, color, material)
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Size = size
	w.CFrame = cf
	w.Color = color
	w.Material = material or Enum.Material.Slate
	w.Anchored = true
	w.CanCollide = false
	w.CanQuery = false
	w.CanTouch = false
	w.TopSurface = Enum.SurfaceType.Smooth
	w.BottomSurface = Enum.SurfaceType.Smooth
	w.Parent = folder
	return w
end

local function makeGableRoofCF(name, baseCF, wX, dZ, peakH, color, material)
	local halfZ = dZ / 2
	makeWedge(name, Vector3.new(wX, peakH, halfZ), baseCF * CFrame.new(0, peakH / 2, -halfZ / 2) * CFrame.Angles(0, math.rad(180), 0), color, material)
	makeWedge(name, Vector3.new(wX, peakH, halfZ), baseCF * CFrame.new(0, peakH / 2, halfZ / 2), color, material)
end

local function addSignText(board, face, text, textColor)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 20
	gui.Parent = board
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(0.94, 0.84)
	lbl.Position = UDim2.fromScale(0.03, 0.08)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = textColor or Color3.fromRGB(255, 255, 255)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Parent = gui
end

local function placeTree(x, z, scale, usePalm)
	local s = scale or 0.9
	local tpl = usePalm and palmTpl or oakTpl
	if tpl and tpl:IsA("Model") then
		local clone = tpl:Clone()
		clone.Name = usePalm and "PalmeiraPraca" or "ArvorePraca"
		local _, baseSz = clone:GetBoundingBox()
		local okScale = pcall(function()
			clone:ScaleTo(clone:GetScale() * (((usePalm and 17 or 15.5) * s) / math.max(baseSz.Y, 1)))
		end)
		if okScale then
			clone.Parent = folder
			clone:PivotTo(CFrame.new(x, 1.0, z) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0))
			local cfNow, szNow = clone:GetBoundingBox()
			clone:PivotTo(clone:GetPivot() + Vector3.new(0, 1.0 - (cfNow.Position.Y - szNow.Y / 2), 0))
			return
		end
		clone:Destroy()
	end
	makePart("TroncoPraca", Vector3.new(1.3 * s, 6.5 * s, 1.3 * s), Vector3.new(x, 1 + 3.25 * s, z), Color3.fromRGB(108, 72, 46), Enum.Material.Wood, false)
	makePart("CopaPraca", Vector3.new(6.8 * s, 5.8 * s, 6.8 * s), Vector3.new(x, 1 + 7.8 * s, z), Color3.fromRGB(56, 148, 68), Enum.Material.LeafyGrass, false)
end

-- Carros estacionados leves (dão vida aos bolsões de Shopping, Havan, Prefeitura e MercadoCar!)
local parkedColors = {
	Color3.fromRGB(220, 52, 48), Color3.fromRGB(48, 108, 205), Color3.fromRGB(235, 238, 244),
	Color3.fromRGB(68, 74, 84), Color3.fromRGB(58, 155, 88), Color3.fromRGB(195, 198, 205),
}
local function makeParkedCar(x, z, rotY)
	local cf = CFrame.new(x, 2.0, z) * CFrame.Angles(0, math.rad(rotY or 0), 0)
	local col = parkedColors[rng:NextInteger(1, #parkedColors)]
	makePart("CarroEstac", Vector3.new(6.6, 2.0, 12.6), cf, col, Enum.Material.SmoothPlastic, true)
	makePart("CabEstac", Vector3.new(5.8, 1.8, 6.0), cf * CFrame.new(0, 1.8, 0.4), col, Enum.Material.SmoothPlastic, false)
	makePart("VidroEstac", Vector3.new(5.95, 1.2, 5.2), cf * CFrame.new(0, 1.8, 0.4), Color3.fromRGB(60, 96, 136), Enum.Material.Glass, false)
end

-- 1. MARCOS REAIS DE OSASCO (posições exatas do mapa oficial!)
-- 1a. Quartel de Quitaúna — 2º BIL (-830, -520)
do
	local cx, cz = -830, -520
	reserve(cx, cz, 118)
	makePart("PatioQuartel", Vector3.new(178, 1.0, 116), Vector3.new(cx, 0.5, cz), Color3.fromRGB(184, 184, 178), Enum.Material.Concrete, true)
	local hp = makePart("HelipontoQuartel", Vector3.new(0.25, 26, 26), CFrame.new(cx + 58, 1.08, cz - 14) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(54, 58, 66), Enum.Material.Asphalt, false)
	hp.Shape = Enum.PartType.Cylinder
	makePart("MuroQuartelFE", Vector3.new(58, 6.2, 2.2), Vector3.new(cx - 58, 4.1, cz + 56), Color3.fromRGB(228, 224, 206), Enum.Material.Concrete, true)
	makePart("MuroQuartelFD", Vector3.new(58, 6.2, 2.2), Vector3.new(cx + 58, 4.1, cz + 56), Color3.fromRGB(228, 224, 206), Enum.Material.Concrete, true)
	local portalTop = makePart("PortalQuartel", Vector3.new(62, 5.6, 5.8), Vector3.new(cx, 18.5, cz + 56), Color3.fromRGB(64, 86, 52), Enum.Material.Concrete, false)
	addSignText(portalTop, Enum.NormalId.Front, "QUARTEL DE QUITAÚNA • 2º BIL")
	addSignText(portalTop, Enum.NormalId.Back, "QUARTEL DE QUITAÚNA • 2º BIL")
	makePart("PavilhaoQuartel", Vector3.new(124, 20, 42), Vector3.new(cx, 11, cz - 26), Color3.fromRGB(238, 232, 212), Enum.Material.Plaster, true)
	makeGableRoofCF("TelhadoQuartel", CFrame.new(cx, 21, cz - 26), 128, 46, 7.2, Color3.fromRGB(158, 72, 44), Enum.Material.Slate)
	makePart("MastroQuartel", Vector3.new(0.6, 22, 0.6), Vector3.new(cx, 12, cz + 18), Color3.fromRGB(220, 224, 230), Enum.Material.Metal, false)
	makePart("BandeiraBR", Vector3.new(9.5, 5.6, 0.2), Vector3.new(cx + 5, 20.2, cz + 18), Color3.fromRGB(36, 148, 68), Enum.Material.SmoothPlastic, false)
	buildingCount += 1
end

-- 1b. UNIFESP Campus Osasco (-790, 140)
do
	local cx, cz = -850, 140
	reserve(cx, cz, 86)
	makePart("UnifespCorpo", Vector3.new(112, 26, 62), Vector3.new(cx, 14, cz), Color3.fromRGB(232, 236, 240), Enum.Material.Concrete, true)
	makePart("UnifespFaixa", Vector3.new(114, 4.5, 64), Vector3.new(cx, 25, cz), Color3.fromRGB(48, 132, 82), Enum.Material.Metal, false)
	local s = makePart("LetreiroUnifesp", Vector3.new(74, 5.2, 1.0), Vector3.new(cx + 56.6, 18, cz), Color3.fromRGB(38, 112, 68), Enum.Material.SmoothPlastic, false)
	addSignText(s, Enum.NormalId.Right, "UNIFESP • CAMPUS OSASCO")
	addSignText(s, Enum.NormalId.Left, "UNIFESP • CAMPUS OSASCO")
	buildingCount += 1
end

-- 1c. MercadoCar Osasco (195, -265)
do
	local cx, cz = 225, -245
	reserve(cx, cz, 72)
	makePart("MercadoCarCorpo", Vector3.new(94, 22, 48), Vector3.new(cx, 12, cz), Color3.fromRGB(32, 84, 178), Enum.Material.Concrete, true)
	makePart("MercadoCarFaixa", Vector3.new(96, 4.2, 50), Vector3.new(cx, 21.5, cz), Color3.fromRGB(248, 204, 38), Enum.Material.Metal, false)
	local s = makePart("LetreiroMercadoCar", Vector3.new(66, 5.0, 1.0), Vector3.new(cx, 15.5, cz + 24.6), Color3.fromRGB(32, 84, 178), Enum.Material.SmoothPlastic, false)
	addSignText(s, Enum.NormalId.Front, "MERCADOCAR OSASCO", Color3.fromRGB(255, 218, 52))
	addSignText(s, Enum.NormalId.Back, "MERCADOCAR OSASCO", Color3.fromRGB(255, 218, 52))
	makeParkedCar(cx - 24, cz + 38, 0)
	makeParkedCar(cx - 8, cz + 38, 0)
	makeParkedCar(cx + 12, cz + 38, 0)
	buildingCount += 1
end

-- 1d. Prefeitura de Osasco (225, 220)
do
	local cx, cz = 225, 220
	reserve(cx, cz, 86)
	makePart("PracaPrefeitura", Vector3.new(118, 1.1, 108), Vector3.new(cx, 0.55, cz - 14), Color3.fromRGB(204, 200, 192), Enum.Material.Pavement, true)
	makePart("CorpoPrefeitura", Vector3.new(104, 30, 52), Vector3.new(cx, 16, cz + 14), Color3.fromRGB(238, 240, 244), Enum.Material.Plaster, true)
	makePart("VidroPrefeitura", Vector3.new(88, 18, 1), Vector3.new(cx, 16, cz - 12.2), Color3.fromRGB(85, 165, 220), Enum.Material.Glass, false)
	local s = makePart("LetreiroPrefeitura", Vector3.new(64, 5.0, 1.0), Vector3.new(cx, 27, cz - 12.6), Color3.fromRGB(35, 85, 165), Enum.Material.SmoothPlastic, false)
	addSignText(s, Enum.NormalId.Front, "PREFEITURA DE OSASCO")
	makePart("EspelhoDagua", Vector3.new(46, 0.6, 16), Vector3.new(cx, 1.35, cz - 38), Color3.fromRGB(70, 175, 228), Enum.Material.Glass, false)
	makeParkedCar(cx - 38, cz - 58, 90)
	makeParkedCar(cx + 38, cz - 58, 90)
	buildingCount += 1
end

-- 1e. Catedral de Santo Antônio (430, 355) — Torre Campanário de 66 studs!
do
	local cx, cz = 430, 355
	reserve(cx, cz, 94)
	makePart("PracaCatedral", Vector3.new(136, 1.1, 118), Vector3.new(cx, 0.55, cz), Color3.fromRGB(194, 188, 178), Enum.Material.Cobblestone, true)
	makePart("NaveCatedral", Vector3.new(62, 28, 70), Vector3.new(cx, 15, cz + 4), Color3.fromRGB(242, 236, 222), Enum.Material.Plaster, true)
	makeGableRoofCF("TelhadoCatedral", CFrame.new(cx, 29, cz + 4), 66, 74, 11, Color3.fromRGB(78, 84, 96), Enum.Material.Slate)
	local vitral = makePart("VitralCatedral", Vector3.new(1.0, 11, 11), CFrame.new(cx, 21.5, cz - 31.2) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(255, 208, 92), Enum.Material.Neon, false)
	vitral.Shape = Enum.PartType.Cylinder
	local s = makePart("LetreiroCatedral", Vector3.new(50, 3.8, 0.9), Vector3.new(cx, 11.8, cz - 31.8), Color3.fromRGB(48, 62, 92), Enum.Material.SmoothPlastic, false)
	addSignText(s, Enum.NormalId.Front, "CATEDRAL DE SANTO ANTÔNIO")
	local tx, tz = cx + 38, cz - 20
	makePart("TorreCatedral", Vector3.new(15, 66, 15), Vector3.new(tx, 34, tz), Color3.fromRGB(242, 236, 222), Enum.Material.Plaster, true)
	makePart("SineiraCatedral", Vector3.new(10, 10, 16), Vector3.new(tx, 58, tz), Color3.fromRGB(255, 218, 128), Enum.Material.Neon, false)
	makePart("CruzVertical", Vector3.new(1.8, 11, 1.8), Vector3.new(tx, 73, tz), Color3.fromRGB(255, 210, 58), Enum.Material.Neon, false)
	makePart("CruzHorizontal", Vector3.new(7.5, 1.8, 1.8), Vector3.new(tx, 75, tz), Color3.fromRGB(255, 210, 58), Enum.Material.Neon, false)
	placeTree(cx - 48, cz - 28, 0.95, false)
	placeTree(cx - 48, cz + 30, 0.95, true)
	buildingCount += 1
end

-- 1f. Shopping União de Osasco (1135, 360) — pátio aberto em (1015, 360) para Drift!
do
	local cx, cz = 1135, 360
	reserve(cx, cz, 106)
	makePart("CorpoShopping", Vector3.new(136, 34, 96), Vector3.new(cx, 18, cz), Color3.fromRGB(236, 238, 242), Enum.Material.Concrete, true)
	makePart("PlatibandaShopping", Vector3.new(140, 3.2, 100), Vector3.new(cx, 36.6, cz), Color3.fromRGB(36, 88, 178), Enum.Material.Metal, false)
	makePart("AtrioShopping", Vector3.new(24, 38, 62), Vector3.new(cx - 72, 20, cz), Color3.fromRGB(92, 176, 232), Enum.Material.Glass, true)
	local s = makePart("LetreiroShopping", Vector3.new(78, 6.2, 1.0), CFrame.new(cx - 84.5, 31.5, cz) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(36, 88, 188), Enum.Material.SmoothPlastic, false)
	addSignText(s, Enum.NormalId.Front, "SHOPPING UNIÃO • OSASCO")
	addSignText(s, Enum.NormalId.Back, "SHOPPING UNIÃO • OSASCO")
	local tot = makePart("TotemShoppingUniao", Vector3.new(12, 50, 4.2), Vector3.new(1055, 26, 290), Color3.fromRGB(36, 88, 188), Enum.Material.Metal, true)
	addSignText(tot, Enum.NormalId.Front, "SHOPPING\nUNIÃO\nOSASCO", Color3.fromRGB(255, 222, 65))
	addSignText(tot, Enum.NormalId.Back, "SHOPPING\nUNIÃO\nOSASCO", Color3.fromRGB(255, 222, 65))
	makeParkedCar(1062, 422, 0)
	makeParkedCar(1080, 422, 0)
	makeParkedCar(1098, 422, 0)
	buildingCount += 1
end

-- 1g. 3 Postos de Gasolina transitáveis
local gasBrands = {
	{ x = -480, z = -155, rotY = 8, name = "POSTO OSASCÃO 24H", primary = Color3.fromRGB(220, 48, 42), accent = Color3.fromRGB(250, 205, 42) },
	{ x = 445, z = -775, rotY = 6, name = "POSTO CASTELLO EXPRESS", primary = Color3.fromRGB(34, 148, 78), accent = Color3.fromRGB(248, 212, 48) },
	{ x = 835, z = 340, rotY = 42, name = "AUTO POSTO VILA YARA", primary = Color3.fromRGB(28, 118, 205), accent = Color3.fromRGB(245, 190, 38) },
}
for _, gb in ipairs(gasBrands) do
	reserve(gb.x, gb.z, 54)
	local cf = CFrame.new(gb.x, 1.0, gb.z) * CFrame.Angles(0, math.rad(gb.rotY), 0)
	makePart("PatioPosto", Vector3.new(66, 0.22, 44), cf * CFrame.new(0, 0.11, 0), Color3.fromRGB(48, 50, 56), Enum.Material.Asphalt, false)
	makePart("CoberturaPosto", Vector3.new(54, 2.0, 26), cf * CFrame.new(0, 14.5, 0), Color3.fromRGB(238, 242, 246), Enum.Material.Metal, false)
	makePart("FaixaPosto", Vector3.new(54.8, 1.4, 26.8), cf * CFrame.new(0, 15.0, 0), gb.primary, Enum.Material.SmoothPlastic, false)
	local sign = makePart("LetreiroPosto", Vector3.new(46, 2.8, 0.7), cf * CFrame.new(0, 15.1, 13.7), gb.primary, Enum.Material.SmoothPlastic, false)
	addSignText(sign, Enum.NormalId.Front, gb.name)
	for _, px in ipairs({ -18, 18 }) do
		makePart("PilarPosto", Vector3.new(1.8, 13.6, 1.8), cf * CFrame.new(px, 6.8, -7), Color3.fromRGB(232, 236, 242), Enum.Material.Metal, true)
		makePart("PilarPosto", Vector3.new(1.8, 13.6, 1.8), cf * CFrame.new(px, 6.8, 7), Color3.fromRGB(232, 236, 242), Enum.Material.Metal, true)
		makePart("BombaCombustivel", Vector3.new(2.2, 4.4, 2.2), cf * CFrame.new(px, 2.6, 0), gb.primary, Enum.Material.Metal, true)
	end
	buildingCount += 1
end

-- 2. Função de checagem geométrica estrita (zero invasão de ruas, rio, trilho ou marcos!)
local function pointToSegDist(px, pz, ax, az, bx, bz)
	local abx, abz = bx - ax, bz - az
	local lenSq = abx * abx + abz * abz
	local t = lenSq > 0 and math.clamp(((px - ax) * abx + (pz - az) * abz) / lenSq, 0, 1) or 0
	local cx, cz = ax + abx * t, az + abz * t
	local dx, dz = px - cx, pz - cz
	return math.sqrt(dx * dx + dz * dz)
end

local function isSpotClear(x, z, halfSize)
	if x - halfSize < LIMITS.minX + 20 or x + halfSize > LIMITS.maxX - 20 or z - halfSize < LIMITS.minZ + 20 or z + halfSize > LIMITS.maxZ - 20 then
		return false
	end
	if math.abs(z - OsascoConfig.GetRiverZ(x)) < halfSize + 72 then
		return false
	end
	if math.abs(z - OsascoConfig.GetCptmZ(x)) < halfSize + 30 then
		return false
	end
	for _, rz in ipairs(reservedZones) do
		local dx, dz = x - rz.x, z - rz.z
		if (dx * dx + dz * dz) < (rz.r + halfSize) ^ 2 then
			return false
		end
	end
	for _, road in ipairs(OsascoConfig.ROADS) do
		local pts = road.points
		local minClear = road.width * 0.5 + halfSize + 12
		for i = 1, #pts - 1 do
			if pointToSegDist(x, z, pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2]) < minClear then
				return false
			end
		end
	end
	for _, sp in ipairs(placedSpots) do
		local dx, dz = x - sp.x, z - sp.z
		if (dx * dx + dz * dz) < (sp.r + halfSize + 8) ^ 2 then
			return false
		end
	end
	return true
end

-- 3. 5 Estilos Arquitetônicos alinhados ao ângulo real de cada rua curva!
local wallPalettes = {
	Color3.fromRGB(236, 224, 202), Color3.fromRGB(222, 228, 236), Color3.fromRGB(240, 212, 192),
	Color3.fromRGB(212, 230, 220), Color3.fromRGB(232, 218, 228), Color3.fromRGB(238, 228, 190),
}
local roofColors = { Color3.fromRGB(162, 72, 44), Color3.fromRGB(142, 62, 38), Color3.fromRGB(174, 84, 48) }
local shopNames = { "DOGÃO DO ZÉ", "PADARIA PÃO QUENTE", "AÇAÍ DO KM 18", "FARMÁCIA SÓ REMÉDIO", "BARBEARIA RÉGUA", "MERCADINHO PREÇO BOM", "PIZZARIA TURBO", "CAFÉ DO CORRE", "SORVETERIA GELADÃO", "LOJÃO 10", "LANCHONETE X-TUDO" }
local shopColors = { Color3.fromRGB(215, 52, 44), Color3.fromRGB(42, 118, 178), Color3.fromRGB(115, 45, 155), Color3.fromRGB(42, 148, 108), Color3.fromRGB(228, 108, 32) }

local function buildAlignedBuilding(style, x, z, lookAtX, lookAtZ, w, d)
	local baseCF = CFrame.lookAt(Vector3.new(x, 1.0, z), Vector3.new(lookAtX, 1.0, lookAtZ))
	local col = wallPalettes[rng:NextInteger(1, #wallPalettes)]

	if style == "sobrado" then
		local h = rng:NextNumber() < 0.5 and 11.5 or 19.5
		makePart("CorpoCasa", Vector3.new(w, h, d), baseCF * CFrame.new(0, h / 2, 0), col, Enum.Material.Plaster, true)
		makeGableRoofCF("TelhadoTelha", baseCF * CFrame.new(0, h, 0), w + 2.4, d + 2.4, 5.2, roofColors[rng:NextInteger(1, #roofColors)], Enum.Material.Slate)
		makePart("JanelaCasa", Vector3.new(w * 0.5, 4.0, 0.4), baseCF * CFrame.new(0, 6.2, -d / 2 - 0.2), Color3.fromRGB(72, 118, 158), Enum.Material.Glass, false)
	elseif style == "galpao" then
		local h = rng:NextInteger(18, 24)
		local band = shopColors[rng:NextInteger(1, #shopColors)]
		makePart("CorpoGalpao", Vector3.new(w, h, d), baseCF * CFrame.new(0, h / 2, 0), Color3.fromRGB(204, 208, 214), Enum.Material.Concrete, true)
		makePart("FaixaGalpao", Vector3.new(w + 0.8, 3.0, d + 0.8), baseCF * CFrame.new(0, h - 2.2, 0), band, Enum.Material.Metal, false)
		makeGableRoofCF("TelhadoGalpao", baseCF * CFrame.new(0, h, 0), w + 1.8, d + 1.8, 5.0, Color3.fromRGB(142, 148, 158), Enum.Material.DiamondPlate)
	elseif style == "torre" then
		local floors = rng:NextInteger(5, 9)
		local h = 14 + (floors - 1) * 11
		makePart("TorreCorpo", Vector3.new(w * 0.86, h, d * 0.86), baseCF * CFrame.new(0, h / 2, 0), col, Enum.Material.Plaster, true)
		makePart("TorreTopo", Vector3.new(w * 0.42, 6.5, d * 0.42), baseCF * CFrame.new(0, h + 3.25, 0), Color3.fromRGB(64, 72, 86), Enum.Material.Concrete, false)
		for f = 2, floors, 2 do
			local fy = 14 + (f - 2) * 11 + 4
			makePart("JanelaTorre", Vector3.new(w * 0.72, 5.0, 0.4), baseCF * CFrame.new(0, fy, -d * 0.43 - 0.2), Color3.fromRGB(70, 118, 162), Enum.Material.Glass, false)
			makePart("SacadaVidro", Vector3.new(w * 0.5, 2.0, 2.2), baseCF * CFrame.new(0, fy - 1.2, -d * 0.43 - 1.1), Color3.fromRGB(115, 190, 235), Enum.Material.Glass, false)
		end
	elseif style == "pracinha" then
		makePart("PracinhaChao", Vector3.new(w, 0.3, d), baseCF * CFrame.new(0, 0.15, 0), Color3.fromRGB(178, 174, 166), Enum.Material.Cobblestone, false)
		makePart("CanteiroPracinha", Vector3.new(w * 0.6, 0.55, d * 0.6), baseCF * CFrame.new(0, 0.28, 0), Color3.fromRGB(82, 152, 74), Enum.Material.LeafyGrass, false)
		placeTree(x, z, 0.95, rng:NextNumber() < 0.4)
	else
		local h = rng:NextInteger(15, 26)
		local sCol = shopColors[rng:NextInteger(1, #shopColors)]
		makePart("CorpoPredio", Vector3.new(w, h, d), baseCF * CFrame.new(0, h / 2, 0), col, Enum.Material.Plaster, true)
		makePart("Vitrine", Vector3.new(w * 0.68, 7.2, 0.45), baseCF * CFrame.new(0, 4.4, -d / 2 - 0.25), Color3.fromRGB(108, 182, 224), Enum.Material.Glass, false)
		local sign = makePart("Letreiro", Vector3.new(w * 0.84, 3.6, 0.6), baseCF * CFrame.new(0, 12.2, -d / 2 - 0.35), sCol, Enum.Material.SmoothPlastic, false)
		addSignText(sign, Enum.NormalId.Front, shopNames[rng:NextInteger(1, #shopNames)])
	end
	buildingCount += 1
end

local styleCounts = 0
local MAX_ORGANIC = 112
for _, road in ipairs(OsascoConfig.ROADS) do
	if road.id ~= "Rodoanel_SP021" then
		local pts = road.points
		for i = 1, #pts - 1 do
			local ax, az = pts[i][1], pts[i][2]
			local bx, bz = pts[i + 1][1], pts[i + 1][2]
			local dx, dz = bx - ax, bz - az
			local len = math.sqrt(dx * dx + dz * dz)
			if len >= 120 then
				local ux, uz = dx / len, dz / len
				local nx, nz = -uz, ux
				local step = 88
				local steps = math.floor(len / step)
				for s = 1, steps do
					if styleCounts >= MAX_ORGANIC then break end
					local t = (s - 0.5) / steps
					local rx, rz = ax + dx * t, az + dz * t
					for _, side in ipairs({ -1, 1 }) do
						if styleCounts >= MAX_ORGANIC then break end
						if road.id == "CastelloBranco_SP280" and side == 1 then
							-- Pula lado sul da Castello (perto do rio)
						else
							local bw = rng:NextInteger(44, 58)
							local bd = rng:NextInteger(36, 48)
							local offset = road.width * 0.5 + bd * 0.5 + 18
							local px = rx + nx * side * offset
							local pz = rz + nz * side * offset
							local rad = math.max(bw, bd) * 0.56
							if isSpotClear(px, pz, rad) then
								local style = "comercio"
								if road.id == "CastelloBranco_SP280" or px < -600 then
									style = rng:NextNumber() < 0.55 and "galpao" or "sobrado"
								elseif px > 680 and pz > 0 then
									style = rng:NextNumber() < 0.65 and "torre" or "comercio"
								elseif road.id == "Av_Eucalipto_DasFlores" or road.id == "Av_Hildebrando_Feijo" then
									local r = rng:NextNumber()
									style = r < 0.14 and "pracinha" or (r < 0.72 and "sobrado" or "comercio")
								elseif road.id == "Av_Autonomistas" or road.id == "Corredor_Central" then
									style = rng:NextNumber() < 0.35 and "torre" or "comercio"
								end
								buildAlignedBuilding(style, px, pz, rx, rz, bw, bd)
								table.insert(placedSpots, { x = px, z = pz, r = rad })
								styleCounts += 1
							end
						end
					end
				end
			end
		end
	end
end

print("Corre Maluco V7 (GTA Osasco): urbanismo organico + marcos reais prontos (" .. tostring(buildingCount) .. " construcoes)")
