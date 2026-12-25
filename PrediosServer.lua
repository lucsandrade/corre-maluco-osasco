-- Corre Maluco Osasco V7.5 — Urbanismo Denso (2 Passos) + Prédios 3D/PBR + Arquitetura Realista & Marcos Corrigidos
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
local vehAssets = assetsFolder and assetsFolder:FindFirstChild("Vehicles")
local trafficTpl = vehAssets and vehAssets:FindFirstChild("traffic")
local bldAssets = assetsFolder and assetsFolder:FindFirstChild("Buildings")

local towerTemplates, houseTemplates = {}, {}
if bldAssets then
	for _, m in ipairs(bldAssets:GetChildren()) do
		if m:IsA("Model") and m.PrimaryPart then
			local kind = m:GetAttribute("BuildingKind")
			if kind == "sobrado" then
				table.insert(houseTemplates, m)
			else
				-- Real_Building1..11 são torres urbanas — usar como torres/edifícios médios e altos!
				table.insert(towerTemplates, m)
			end
		end
	end
end

local rng = Random.new(2026088)
local buildingCount = 0
local treeCount = 0
local parkedCount = 0
local reservedZones = {}
local placedSpots = {}

local function reserve(x, z, r)
	table.insert(reservedZones, { x = x, z = z, r = r })
end

-- Reservar TODOS os marcos construídos pelo MapaLimpoServer (coordenadas V7.5 corrigidas!) + Spawn + Drift Zones
reserve(-320, -240, 56) -- Spawn Km 18
reserve(-320, -345, 72) -- Estação Cmte. Sampaio
reserve(675, -238, 84)  -- Estação Osasco CPTM (fora da Av. Brasil/Bonfim!)
reserve(560, -180, 62)  -- Rotatória do Largo
reserve(560, -105, 52)  -- Calçadão
reserve(330, -385, 68)  -- 1º DP & Cela
reserve(1125, -165, 68) -- Estação Pres. Altino (fora do Corredor!)
reserve(1175, -285, 84) -- Havan Osasco (fora da Av. Nações Unidas!)
reserve(-15, 615, 118)  -- Parque Ecológico (fora das avenidas!)
reserve(-1185, -100, 95) -- Parque dos Paturis
reserve(740, -860, 102) -- Arena Osasco
reserve(340, -690, 50)  -- Sem Parar
reserve(225, 160, 48)   -- Drift Prefeitura
reserve(1015, 360, 48)  -- Drift Shopping União
reserve(1040, -455, 48) -- Drift Havan

local function makePart(name, size, cf, color, material, canCollide, reflectance)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = (typeof(cf) == "CFrame") and cf or CFrame.new(cf)
	p.Color = color
	p.Material = material or Enum.Material.Concrete
	p.Reflectance = reflectance or 0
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
			treeCount += 1
			return
		end
		clone:Destroy()
	end
	makePart("TroncoPraca", Vector3.new(1.3 * s, 6.5 * s, 1.3 * s), Vector3.new(x, 1 + 3.25 * s, z), Color3.fromRGB(108, 72, 46), Enum.Material.Wood, false)
	makePart("CopaPraca", Vector3.new(6.8 * s, 5.8 * s, 6.8 * s), Vector3.new(x, 1 + 7.8 * s, z), Color3.fromRGB(56, 148, 68), Enum.Material.LeafyGrass, false)
	treeCount += 1
end

-- Carros estacionados 3D reais (clonados de ServerStorage.OsascoAssets.Vehicles.traffic)
local parkedColors = {
	Color3.fromRGB(186, 48, 44), Color3.fromRGB(44, 88, 165), Color3.fromRGB(224, 228, 234),
	Color3.fromRGB(68, 74, 84), Color3.fromRGB(48, 128, 74), Color3.fromRGB(168, 174, 182),
	Color3.fromRGB(32, 34, 40), Color3.fromRGB(142, 42, 52),
}
local function makeParkedCar(x, z, rotY)
	local col = parkedColors[rng:NextInteger(1, #parkedColors)]
	local yaw = math.rad(rotY or 0)
	if trafficTpl and trafficTpl:IsA("Model") and trafficTpl.PrimaryPart then
		local car = trafficTpl:Clone()
		car.Name = "CarroEstac3D"
		local halfH = car:GetAttribute("HalfHeight") or 2.15
		for _, d in ipairs(car:GetDescendants()) do
			if d:IsA("WeldConstraint") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
				if d:GetAttribute("SkinRole") == "Primary" then
					d.Color = col
					local sa = d:IsA("MeshPart") and d:FindFirstChildOfClass("SurfaceAppearance") or nil
					if sa then sa.Color = col end
					d.Reflectance = 0.25
				end
			end
		end
		car.Parent = folder
		car:PivotTo(CFrame.new(x, 1.0 + halfH, z) * CFrame.Angles(0, yaw, 0))
		makePart("ColCarroEstac", Vector3.new(6.2, 3.2, 13.0), CFrame.new(x, 2.6, z) * CFrame.Angles(0, yaw, 0), col, Enum.Material.SmoothPlastic, true).Transparency = 1
		parkedCount += 1
		return
	end
	local cf = CFrame.new(x, 2.0, z) * CFrame.Angles(0, yaw, 0)
	makePart("CarroEstac", Vector3.new(6.6, 2.0, 12.6), cf, col, Enum.Material.SmoothPlastic, true, 0.2)
	makePart("CabEstac", Vector3.new(5.8, 1.8, 6.0), cf * CFrame.new(0, 1.8, 0.4), col, Enum.Material.SmoothPlastic, false, 0.2)
	makePart("VidroEstac", Vector3.new(5.95, 1.2, 5.2), cf * CFrame.new(0, 1.8, 0.4), Color3.fromRGB(60, 96, 136), Enum.Material.Glass, false, 0.35)
	parkedCount += 1
end

-- 1. MARCOS REAIS DE OSASCO (TODOS auditados com 0 invasão de rua!)
-- 1a. Quartel de Quitaúna — 2º BIL (-830, -520)
do
	local cx, cz = -830, -520
	reserve(cx, cz, 114)
	makePart("PatioQuartel", Vector3.new(178, 1.0, 116), Vector3.new(cx, 0.5, cz), Color3.fromRGB(184, 184, 178), Enum.Material.Concrete, true)
	local hp = makePart("HelipontoQuartel", Vector3.new(0.25, 26, 26), CFrame.new(cx + 58, 1.08, cz - 14) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(54, 58, 66), Enum.Material.Asphalt, false)
	hp.Shape = Enum.PartType.Cylinder
	makePart("MuroQuartelFE", Vector3.new(58, 6.2, 2.2), Vector3.new(cx - 58, 4.1, cz + 56), Color3.fromRGB(228, 224, 206), Enum.Material.Concrete, true)
	makePart("MuroQuartelFD", Vector3.new(58, 6.2, 2.2), Vector3.new(cx + 58, 4.1, cz + 56), Color3.fromRGB(228, 224, 206), Enum.Material.Concrete, true)
	local portalTop = makePart("PortalQuartel", Vector3.new(62, 5.6, 5.8), Vector3.new(cx, 18.5, cz + 56), Color3.fromRGB(64, 86, 52), Enum.Material.Concrete, false)
	addSignText(portalTop, Enum.NormalId.Front, "QUARTEL DE QUITAÚNA • 2º BIL")
	addSignText(portalTop, Enum.NormalId.Back, "QUARTEL DE QUITAÚNA • 2º BIL")
	makePart("PavilhaoQuartel", Vector3.new(124, 20, 42), Vector3.new(cx, 11, cz - 26), Color3.fromRGB(238, 232, 212), Enum.Material.Concrete, true)
	makeGableRoofCF("TelhadoQuartel", CFrame.new(cx, 21, cz - 26), 128, 46, 7.2, Color3.fromRGB(158, 72, 44), Enum.Material.Slate)
	makePart("MastroQuartel", Vector3.new(0.6, 22, 0.6), Vector3.new(cx, 12, cz + 18), Color3.fromRGB(220, 224, 230), Enum.Material.Metal, false)
	makePart("BandeiraBR", Vector3.new(9.5, 5.6, 0.2), Vector3.new(cx + 5, 20.2, cz + 18), Color3.fromRGB(36, 148, 68), Enum.Material.SmoothPlastic, false)
	makeParkedCar(cx - 48, cz + 32, 0)
	makeParkedCar(cx - 34, cz + 32, 0)
	buildingCount += 1
end

-- 1b. UNIFESP Campus Osasco (-850, 140)
do
	local cx, cz = -850, 140
	reserve(cx, cz, 82)
	makePart("UnifespCorpo", Vector3.new(112, 26, 62), Vector3.new(cx, 14, cz), Color3.fromRGB(232, 236, 240), Enum.Material.Concrete, true)
	makePart("UnifespFaixa", Vector3.new(114, 4.5, 64), Vector3.new(cx, 25, cz), Color3.fromRGB(48, 132, 82), Enum.Material.Metal, false)
	for oz = -20, 20, 20 do
		makePart("JanelaUnifesp", Vector3.new(0.6, 12, 12), Vector3.new(cx + 56.2, 14, cz + oz), Color3.fromRGB(72, 132, 182), Enum.Material.Glass, false, 0.35)
	end
	local s = makePart("LetreiroUnifesp", Vector3.new(74, 5.2, 1.0), Vector3.new(cx + 56.6, 21.5, cz), Color3.fromRGB(38, 112, 68), Enum.Material.SmoothPlastic, false)
	addSignText(s, Enum.NormalId.Right, "UNIFESP • CAMPUS OSASCO")
	addSignText(s, Enum.NormalId.Left, "UNIFESP • CAMPUS OSASCO")
	buildingCount += 1
end

-- 1c. MercadoCar Osasco (225, -264) — afastado da Av. dos Autonomistas!
do
	local cx, cz = 225, -264
	reserve(cx, cz, 66)
	makePart("MercadoCarCorpo", Vector3.new(94, 22, 46), Vector3.new(cx, 12, cz), Color3.fromRGB(32, 84, 178), Enum.Material.Concrete, true)
	makePart("MercadoCarFaixa", Vector3.new(96, 4.2, 48), Vector3.new(cx, 21.5, cz), Color3.fromRGB(248, 204, 38), Enum.Material.Metal, false)
	makePart("MarquiseMC", Vector3.new(90, 1.2, 6), Vector3.new(cx, 9.5, cz + 25), Color3.fromRGB(248, 204, 38), Enum.Material.Metal, false)
	local s = makePart("LetreiroMercadoCar", Vector3.new(66, 5.0, 1.0), Vector3.new(cx, 15.5, cz + 23.6), Color3.fromRGB(32, 84, 178), Enum.Material.SmoothPlastic, false)
	addSignText(s, Enum.NormalId.Front, "MERCADOCAR OSASCO", Color3.fromRGB(255, 218, 52))
	addSignText(s, Enum.NormalId.Back, "MERCADOCAR OSASCO", Color3.fromRGB(255, 218, 52))
	makeParkedCar(cx - 24, cz + 30, 0)
	makeParkedCar(cx - 8, cz + 30, 0)
	makeParkedCar(cx + 12, cz + 30, 0)
	makeParkedCar(cx + 28, cz + 30, 0)
	buildingCount += 1
end

-- 1d. Prefeitura de Osasco (225, 220)
do
	local cx, cz = 225, 220
	reserve(cx, cz, 82)
	makePart("PracaPrefeitura", Vector3.new(118, 1.1, 108), Vector3.new(cx, 0.55, cz - 14), Color3.fromRGB(204, 200, 192), Enum.Material.Pavement, true)
	makePart("CorpoPrefeitura", Vector3.new(104, 30, 52), Vector3.new(cx, 16, cz + 14), Color3.fromRGB(238, 240, 244), Enum.Material.Concrete, true)
	makePart("VidroPrefeitura", Vector3.new(88, 18, 1), Vector3.new(cx, 16, cz - 12.2), Color3.fromRGB(85, 155, 210), Enum.Material.Glass, false, 0.4)
	for px = -36, 36, 24 do
		makePart("PilastraPref", Vector3.new(3.2, 30, 2.2), Vector3.new(cx + px, 16, cz - 12.8), Color3.fromRGB(224, 228, 234), Enum.Material.Concrete, false)
	end
	local s = makePart("LetreiroPrefeitura", Vector3.new(64, 5.0, 1.0), Vector3.new(cx, 27, cz - 12.6), Color3.fromRGB(35, 85, 165), Enum.Material.SmoothPlastic, false)
	addSignText(s, Enum.NormalId.Front, "PREFEITURA DE OSASCO")
	makePart("EspelhoDagua", Vector3.new(46, 0.6, 16), Vector3.new(cx, 1.35, cz - 38), Color3.fromRGB(70, 175, 228), Enum.Material.Glass, false, 0.5)
	makeParkedCar(cx - 38, cz - 54, 90)
	makeParkedCar(cx - 20, cz - 54, 90)
	makeParkedCar(cx + 20, cz - 54, 90)
	makeParkedCar(cx + 38, cz - 54, 90)
	buildingCount += 1
end

-- 1e. Catedral de Santo Antônio (480, 265) — 100% FORA da Av. Santo Antônio!
do
	local cx, cz = 480, 265
	reserve(cx, cz, 74)
	makePart("PracaCatedral", Vector3.new(104, 1.1, 100), Vector3.new(cx, 0.55, cz), Color3.fromRGB(194, 188, 178), Enum.Material.Cobblestone, true)
	makePart("DegrausCatedral", Vector3.new(48, 1.4, 8), Vector3.new(cx, 1.4, cz - 32), Color3.fromRGB(218, 214, 206), Enum.Material.Concrete, true)
	makePart("NaveCatedral", Vector3.new(54, 28, 62), Vector3.new(cx, 15, cz + 4), Color3.fromRGB(242, 236, 222), Enum.Material.Brick, true)
	makeGableRoofCF("TelhadoCatedral", CFrame.new(cx, 29, cz + 4), 58, 66, 10.5, Color3.fromRGB(78, 84, 96), Enum.Material.Slate)
	-- Pórtico com 4 colunas e vitrais laterais
	for _, px in ipairs({ -18, -7, 7, 18 }) do
		makePart("ColunaCatedral", Vector3.new(2.2, 22, 2.2), Vector3.new(cx + px, 12, cz - 28.5), Color3.fromRGB(246, 242, 232), Enum.Material.Concrete, false)
	end
	for _, oz in ipairs({ -12, 4, 20 }) do
		for _, sx in ipairs({ -1, 1 }) do
			makePart("VitralLatCat", Vector3.new(0.8, 12, 6), Vector3.new(cx + sx * 27.1, 17, cz + oz), Color3.fromRGB(255, 208, 112), Enum.Material.Neon, false)
		end
	end
	local vitral = makePart("VitralCatedral", Vector3.new(1.0, 10, 10), CFrame.new(cx, 21.5, cz - 27.3) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(255, 208, 92), Enum.Material.Neon, false)
	vitral.Shape = Enum.PartType.Cylinder
	local s = makePart("LetreiroCatedral", Vector3.new(44, 3.6, 0.9), Vector3.new(cx, 11.8, cz - 27.9), Color3.fromRGB(48, 62, 92), Enum.Material.SmoothPlastic, false)
	addSignText(s, Enum.NormalId.Front, "CATEDRAL DE SANTO ANTÔNIO")
	local tx, tz = cx + 32, cz - 18
	makePart("TorreCatedral", Vector3.new(14, 66, 14), Vector3.new(tx, 34, tz), Color3.fromRGB(242, 236, 222), Enum.Material.Brick, true)
	makePart("SineiraCatedral", Vector3.new(9, 10, 15), Vector3.new(tx, 58, tz), Color3.fromRGB(255, 218, 128), Enum.Material.Neon, false)
	makePart("CruzVertical", Vector3.new(1.8, 11, 1.8), Vector3.new(tx, 73, tz), Color3.fromRGB(255, 210, 58), Enum.Material.Neon, false)
	makePart("CruzHorizontal", Vector3.new(7.5, 1.8, 1.8), Vector3.new(tx, 75, tz), Color3.fromRGB(255, 210, 58), Enum.Material.Neon, false)
	placeTree(cx - 38, cz - 24, 0.95, false)
	placeTree(cx - 38, cz + 26, 0.95, true)
	makeParkedCar(cx - 36, cz - 42, 0)
	makeParkedCar(cx - 20, cz - 42, 0)
	buildingCount += 1
end

-- 1f. Shopping União de Osasco (1165, 340) — afastado da Av. dos Autonomistas!
do
	local cx, cz = 1165, 340
	reserve(cx, cz, 94)
	makePart("CorpoShopping", Vector3.new(130, 34, 92), Vector3.new(cx, 18, cz), Color3.fromRGB(236, 238, 242), Enum.Material.Concrete, true)
	makePart("PlatibandaShopping", Vector3.new(134, 3.2, 96), Vector3.new(cx, 36.6, cz), Color3.fromRGB(36, 88, 178), Enum.Material.Metal, false)
	makePart("AtrioShopping", Vector3.new(22, 38, 58), Vector3.new(cx - 68, 20, cz), Color3.fromRGB(92, 176, 232), Enum.Material.Glass, true, 0.4)
	local s = makePart("LetreiroShopping", Vector3.new(74, 6.0, 1.0), CFrame.new(cx - 79.5, 31.5, cz) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(36, 88, 188), Enum.Material.SmoothPlastic, false)
	addSignText(s, Enum.NormalId.Front, "SHOPPING UNIÃO • OSASCO")
	addSignText(s, Enum.NormalId.Back, "SHOPPING UNIÃO • OSASCO")
	local tot = makePart("TotemShoppingUniao", Vector3.new(12, 50, 4.2), Vector3.new(1068, 26, 286), Color3.fromRGB(36, 88, 188), Enum.Material.Metal, true)
	addSignText(tot, Enum.NormalId.Front, "SHOPPING\nUNIÃO\nOSASCO", Color3.fromRGB(255, 222, 65))
	addSignText(tot, Enum.NormalId.Back, "SHOPPING\nUNIÃO\nOSASCO", Color3.fromRGB(255, 222, 65))
	makeParkedCar(1078, 392, 0)
	makeParkedCar(1094, 392, 0)
	makeParkedCar(1110, 392, 0)
	makeParkedCar(1126, 392, 0)
	makeParkedCar(1142, 392, 0)
	buildingCount += 1
end

-- 1g. 3 Postos de Gasolina transitáveis (Posto Vila Yara corrigido para (818, 358)!)
local gasBrands = {
	{ x = -480, z = -155, rotY = 8, name = "POSTO OSASCÃO 24H", primary = Color3.fromRGB(220, 48, 42) },
	{ x = 445, z = -775, rotY = 6, name = "POSTO CASTELLO EXPRESS", primary = Color3.fromRGB(34, 148, 78) },
	{ x = 818, z = 358, rotY = 42, name = "AUTO POSTO VILA YARA", primary = Color3.fromRGB(28, 118, 205) },
}
for _, gb in ipairs(gasBrands) do
	reserve(gb.x, gb.z, 50)
	local cf = CFrame.new(gb.x, 1.0, gb.z) * CFrame.Angles(0, math.rad(gb.rotY), 0)
	makePart("PatioPosto", Vector3.new(62, 0.22, 42), cf * CFrame.new(0, 0.11, 0), Color3.fromRGB(48, 50, 56), Enum.Material.Asphalt, false)
	makePart("CoberturaPosto", Vector3.new(52, 2.0, 24), cf * CFrame.new(0, 14.5, 0), Color3.fromRGB(238, 242, 246), Enum.Material.Metal, false)
	makePart("FaixaPosto", Vector3.new(52.8, 1.4, 24.8), cf * CFrame.new(0, 15.0, 0), gb.primary, Enum.Material.SmoothPlastic, false)
	local sign = makePart("LetreiroPosto", Vector3.new(44, 2.8, 0.7), cf * CFrame.new(0, 15.1, 12.7), gb.primary, Enum.Material.SmoothPlastic, false)
	addSignText(sign, Enum.NormalId.Front, gb.name)
	for _, px in ipairs({ -16, 16 }) do
		makePart("PilarPosto", Vector3.new(1.8, 13.6, 1.8), cf * CFrame.new(px, 6.8, -6.5), Color3.fromRGB(232, 236, 242), Enum.Material.Metal, true)
		makePart("PilarPosto", Vector3.new(1.8, 13.6, 1.8), cf * CFrame.new(px, 6.8, 6.5), Color3.fromRGB(232, 236, 242), Enum.Material.Metal, true)
		makePart("BombaCombustivel", Vector3.new(2.2, 4.4, 2.2), cf * CFrame.new(px, 2.6, 0), gb.primary, Enum.Material.Metal, true)
	end
	makeParkedCar(gb.x - 10, gb.z + 18, gb.rotY)
	buildingCount += 1
end

-- Carros extras nos pátios da Havan e Centro!
for _, pc in ipairs({
	{ 1140, -250, 0 }, { 1156, -250, 0 }, { 1172, -250, 0 }, { 1188, -250, 0 }, { 1204, -250, 0 },
	{ 515, -162, 90 }, { 515, -178, 90 }, { 605, -162, 90 }, { 605, -178, 90 },
	{ -285, -278, 8 }, { -268, -276, 8 }, { 185, -295, 0 }, { 205, -295, 0 },
}) do
	makeParkedCar(pc[1], pc[2], pc[3])
end

-- 2. Checagem geométrica estrita por 5 pontos (ZERO invasão de ruas, rio, trilho ou marcos!)
local function pointToSegDist(px, pz, ax, az, bx, bz)
	local abx, abz = bx - ax, bz - az
	local lenSq = abx * abx + abz * abz
	local t = lenSq > 0 and math.clamp(((px - ax) * abx + (pz - az) * abz) / lenSq, 0, 1) or 0
	local cx, cz = ax + abx * t, az + abz * t
	local dx, dz = px - cx, pz - cz
	return math.sqrt(dx * dx + dz * dz)
end

local function isSpotClear(x, z, halfSize)
	if x - halfSize < LIMITS.minX + 18 or x + halfSize > LIMITS.maxX - 18 or z - halfSize < LIMITS.minZ + 18 or z + halfSize > LIMITS.maxZ - 18 then
		return false
	end
	if math.abs(z - OsascoConfig.GetRiverZ(x)) < halfSize + 68 then
		return false
	end
	if math.abs(z - OsascoConfig.GetCptmZ(x)) < halfSize + 26 then
		return false
	end
	for _, rz in ipairs(reservedZones) do
		local dx, dz = x - rz.x, z - rz.z
		if (dx * dx + dz * dz) < (rz.r + halfSize) ^ 2 then
			return false
		end
	end
	local c = halfSize * 0.72
	local testPts = {
		{ x, z }, { x - c, z - c }, { x + c, z - c }, { x - c, z + c }, { x + c, z + c },
	}
	for _, road in ipairs(OsascoConfig.ROADS) do
		local pts = road.points
		local minClear = road.width * 0.5 + 12.5
		for i = 1, #pts - 1 do
			local ax, az, bx, bz = pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2]
			for _, tp in ipairs(testPts) do
				if pointToSegDist(tp[1], tp[2], ax, az, bx, bz) < minClear then
					return false
				end
			end
		end
	end
	for _, sp in ipairs(placedSpots) do
		local dx, dz = x - sp.x, z - sp.z
		if (dx * dx + dz * dz) < (sp.r + halfSize + 3.5) ^ 2 then
			return false
		end
	end
	return true
end

local function findNearestRoadPt(x, z)
	local bestD, bx, bz, bestRoad = math.huge, x, z + 50, nil
	for _, road in ipairs(OsascoConfig.ROADS) do
		local pts = road.points
		for i = 1, #pts - 1 do
			local ax, az, cx2, cz2 = pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2]
			local abx, abz = cx2 - ax, cz2 - az
			local lenSq = abx * abx + abz * abz
			local t = lenSq > 0 and math.clamp(((x - ax) * abx + (z - az) * abz) / lenSq, 0, 1) or 0
			local rx, rz = ax + abx * t, az + abz * t
			local d = (x - rx) ^ 2 + (z - rz) ^ 2
			if d < bestD then
				bestD, bx, bz, bestRoad = d, rx, rz, road
			end
		end
	end
	return bx, bz, bestRoad
end

-- 3. Arquitetura Realista (55% Modelos 3D + 45% Construções Brasileiras com Relevo, Varandas e Luz Quente!)
local wallPalettes = {
	Color3.fromRGB(224, 212, 192), Color3.fromRGB(210, 216, 224), Color3.fromRGB(228, 198, 178),
	Color3.fromRGB(198, 214, 206), Color3.fromRGB(218, 206, 214), Color3.fromRGB(226, 216, 182),
	Color3.fromRGB(196, 188, 176),
}
local roofColors = { Color3.fromRGB(152, 68, 42), Color3.fromRGB(132, 58, 36), Color3.fromRGB(164, 78, 46), Color3.fromRGB(92, 96, 106) }
local shopNames = {
	"DOGÃO DO ZÉ", "PADARIA PÃO QUENTE", "AÇAÍ DO KM 18", "FARMÁCIA POPULAR", "BARBEARIA RÉGUA",
	"MERCADINHO BOM PREÇO", "PIZZARIA TURBO", "CAFÉ DO CORRE", "SORVETERIA GELADÃO", "LOJÃO 10",
	"LANCHONETE X-TUDO", "BORRACHARIA 24H", "AUTO PEÇAS OSA", "PET SHOP AU-AU", "ÓTICA CENTRAL",
}
local shopColors = {
	Color3.fromRGB(198, 48, 42), Color3.fromRGB(38, 102, 158), Color3.fromRGB(102, 42, 138),
	Color3.fromRGB(36, 128, 92), Color3.fromRGB(208, 98, 28), Color3.fromRGB(48, 56, 72),
}
local warmGlow = Color3.fromRGB(255, 222, 156)
local glassDay = Color3.fromRGB(72, 108, 144)

local function place3DBuilding(tpl, x, z, lookAtX, lookAtZ, w, d, maxH)
	local clone = tpl:Clone()
	clone.Name = tpl.Name .. "_Osasco"
	local core = clone.PrimaryPart
	local sz = core.Size
	local scaleXZ = math.min(w / math.max(sz.X, 1), d / math.max(sz.Z, 1))
	local scaleY = maxH and (maxH / math.max(sz.Y, 1)) or scaleXZ
	local factor = math.min(scaleXZ, scaleY)
	local ok = pcall(function()
		clone:ScaleTo(clone:GetScale() * factor)
	end)
	if not ok then
		clone:Destroy()
		return false
	end
	local newSz = clone.PrimaryPart.Size
	local cf = CFrame.lookAt(Vector3.new(x, 1.0 + newSz.Y * 0.5, z), Vector3.new(lookAtX, 1.0 + newSz.Y * 0.5, lookAtZ))
	clone.Parent = folder
	clone:PivotTo(cf)
	return true
end

local function buildAlignedBuilding(style, x, z, lookAtX, lookAtZ, w, d)
	local baseCF = CFrame.lookAt(Vector3.new(x, 1.0, z), Vector3.new(lookAtX, 1.0, lookAtZ))
	local col = wallPalettes[rng:NextInteger(1, #wallPalettes)]

	-- Tenta usar modelo 3D realista para torres (~60%) e sobrados (~42%)
	if style == "torre" and #towerTemplates > 0 and rng:NextNumber() < 0.62 then
		local tpl = towerTemplates[rng:NextInteger(1, #towerTemplates)]
		if place3DBuilding(tpl, x, z, lookAtX, lookAtZ, w * 0.98, d * 0.98, rng:NextInteger(72, 138)) then
			buildingCount += 1
			return
		end
	elseif style == "sobrado" and #houseTemplates > 0 and rng:NextNumber() < 0.42 then
		local tpl = houseTemplates[rng:NextInteger(1, #houseTemplates)]
		if place3DBuilding(tpl, x, z, lookAtX, lookAtZ, w * 0.96, d * 0.96, 30) then
			buildingCount += 1
			return
		end
	end

	if style == "sobrado" then
		local twoFloor = rng:NextNumber() < 0.62
		local h = twoFloor and 21 or 12.5
		local wallMat = rng:NextNumber() < 0.35 and Enum.Material.Brick or Enum.Material.Concrete
		-- Muro frontal + portão de garagem
		makePart("MuroCasa", Vector3.new(w * 0.96, 4.8, 0.8), baseCF * CFrame.new(0, 2.4, -d / 2 + 0.8), Color3.fromRGB(205, 200, 192), Enum.Material.Concrete, true)
		makePart("PortaoGaragem", Vector3.new(w * 0.42, 4.6, 0.95), baseCF * CFrame.new(-w * 0.18, 2.3, -d / 2 + 0.8), Color3.fromRGB(68, 74, 84), Enum.Material.Metal, false)
		-- Corpo principal
		makePart("CorpoCasa", Vector3.new(w * 0.9, h, d * 0.82), baseCF * CFrame.new(0, h / 2, d * 0.06), col, wallMat, true)
		-- Telhado com beiral saliente
		makeGableRoofCF("TelhadoTelha", baseCF * CFrame.new(0, h, d * 0.06), w * 0.9 + 3.2, d * 0.82 + 3.2, 5.4, roofColors[rng:NextInteger(1, #roofColors)], Enum.Material.Slate)
		-- Esquadria + vidro com luz quente em ~35%
		local winLit = rng:NextNumber() < 0.35
		makePart("MolduraJan", Vector3.new(w * 0.46, 4.8, 0.5), baseCF * CFrame.new(w * 0.12, 7.2, -d * 0.35 - 0.15), Color3.fromRGB(48, 52, 60), Enum.Material.Metal, false)
		makePart("JanelaCasa", Vector3.new(w * 0.40, 4.0, 0.6), baseCF * CFrame.new(w * 0.12, 7.2, -d * 0.35 - 0.2), winLit and warmGlow or glassDay, winLit and Enum.Material.Neon or Enum.Material.Glass, false, winLit and 0 or 0.35)
		if twoFloor then
			makePart("CornijaCasa", Vector3.new(w * 0.94, 1.0, d * 0.86), baseCF * CFrame.new(0, 11.4, d * 0.06), Color3.fromRGB(238, 236, 230), Enum.Material.Concrete, false)
			makePart("SacadaCasa", Vector3.new(w * 0.52, 0.8, 3.6), baseCF * CFrame.new(0, 11.6, -d * 0.35 - 1.8), Color3.fromRGB(215, 212, 206), Enum.Material.Concrete, false)
			makePart("GuardaSacada", Vector3.new(w * 0.52, 2.4, 0.35), baseCF * CFrame.new(0, 13.0, -d * 0.35 - 3.4), Color3.fromRGB(78, 128, 168), Enum.Material.Glass, false, 0.3)
			makePart("JanelaSup", Vector3.new(w * 0.44, 4.2, 0.55), baseCF * CFrame.new(0, 15.8, -d * 0.35 - 0.18), glassDay, Enum.Material.Glass, false, 0.35)
		end
		-- Caixa d'água azul típica BR!
		if rng:NextNumber() < 0.45 then
			local tank = makePart("CaixaDagua", Vector3.new(2.8, 3.4, 3.4), baseCF * CFrame.new(w * 0.22, h + 1.4, d * 0.18) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(36, 118, 198), Enum.Material.SmoothPlastic, false)
			tank.Shape = Enum.PartType.Cylinder
		end

	elseif style == "galpao" then
		local h = rng:NextInteger(19, 26)
		local band = shopColors[rng:NextInteger(1, #shopColors)]
		makePart("CorpoGalpao", Vector3.new(w, h, d), baseCF * CFrame.new(0, h / 2, 0), Color3.fromRGB(196, 200, 206), Enum.Material.Concrete, true)
		makePart("FaixaGalpao", Vector3.new(w + 0.8, 3.0, d + 0.8), baseCF * CFrame.new(0, h - 2.4, 0), band, Enum.Material.Metal, false)
		makePart("PortaoGalpao", Vector3.new(w * 0.42, 11, 0.6), baseCF * CFrame.new(0, 5.5, -d / 2 - 0.2), Color3.fromRGB(98, 104, 114), Enum.Material.DiamondPlate, false)
		makeGableRoofCF("TelhadoGalpao", baseCF * CFrame.new(0, h, 0), w + 2.0, d + 2.0, 5.0, Color3.fromRGB(132, 138, 148), Enum.Material.Metal)

	elseif style == "torre" then
		local floors = rng:NextInteger(5, 10)
		local h = 16 + (floors - 1) * 10.5
		makePart("EmbasamentoTorre", Vector3.new(w * 0.96, 11, d * 0.96), baseCF * CFrame.new(0, 5.5, 0), Color3.fromRGB(178, 182, 188), Enum.Material.Concrete, true)
		makePart("TorreCorpo", Vector3.new(w * 0.84, h - 11, d * 0.84), baseCF * CFrame.new(0, 11 + (h - 11) / 2, 0), col, Enum.Material.Concrete, true)
		-- Pilastras verticais de concreto
		for _, sx in ipairs({ -w * 0.41, 0, w * 0.41 }) do
			makePart("PilastraTorre", Vector3.new(2.0, h - 10, 1.8), baseCF * CFrame.new(sx, 11 + (h - 11) / 2, -d * 0.42 - 0.4), Color3.fromRGB(224, 226, 232), Enum.Material.Concrete, false)
		end
		-- Lajes e janelas/sacadas com luz quente interna
		for f = 2, floors do
			local fy = 11 + (f - 2) * 10.5 + 4.5
			if f % 2 == 0 then
				makePart("LajeTorre", Vector3.new(w * 0.88, 0.8, d * 0.88), baseCF * CFrame.new(0, fy - 4.0, 0), Color3.fromRGB(218, 220, 226), Enum.Material.Concrete, false)
			end
			local lit = rng:NextNumber() < 0.34
			makePart("JanelaTorre", Vector3.new(w * 0.68, 4.4, 0.45), baseCF * CFrame.new(0, fy, -d * 0.42 - 0.2), lit and warmGlow or glassDay, lit and Enum.Material.Neon or Enum.Material.Glass, false, lit and 0 or 0.42)
			if f % 2 == 1 then
				makePart("SacadaTorre", Vector3.new(w * 0.48, 0.6, 2.4), baseCF * CFrame.new(0, fy - 2.2, -d * 0.42 - 1.2), Color3.fromRGB(218, 222, 228), Enum.Material.Concrete, false)
				makePart("SacadaVidro", Vector3.new(w * 0.48, 2.0, 0.3), baseCF * CFrame.new(0, fy - 0.9, -d * 0.42 - 2.3), Color3.fromRGB(108, 172, 215), Enum.Material.Glass, false, 0.35)
			end
		end
		-- Topo realista: casa de máquinas + antena
		makePart("TorreTopo", Vector3.new(w * 0.42, 7.2, d * 0.42), baseCF * CFrame.new(0, h + 3.6, 0), Color3.fromRGB(68, 76, 88), Enum.Material.Concrete, false)
		makePart("AntenaTorre", Vector3.new(0.45, 14, 0.45), baseCF * CFrame.new(w * 0.14, h + 14, 0), Color3.fromRGB(165, 170, 178), Enum.Material.Metal, false)

	elseif style == "pracinha" then
		makePart("PracinhaChao", Vector3.new(w, 0.3, d), baseCF * CFrame.new(0, 0.15, 0), Color3.fromRGB(178, 174, 166), Enum.Material.Cobblestone, false)
		makePart("CanteiroPracinha", Vector3.new(w * 0.62, 0.55, d * 0.62), baseCF * CFrame.new(0, 0.28, 0), Color3.fromRGB(82, 152, 74), Enum.Material.LeafyGrass, false)
		placeTree(x - w * 0.14, z - d * 0.12, 0.95, rng:NextNumber() < 0.4)
		placeTree(x + w * 0.16, z + d * 0.14, 0.85, rng:NextNumber() < 0.5)

	else -- comercio brasileiro detalhado!
		local twoFloor = rng:NextNumber() < 0.72
		local h = twoFloor and rng:NextInteger(22, 30) or rng:NextInteger(14, 18)
		local sCol = shopColors[rng:NextInteger(1, #shopColors)]
		makePart("CorpoPredio", Vector3.new(w, h, d), baseCF * CFrame.new(0, h / 2, 0), col, Enum.Material.Concrete, true)
		makePart("PlatibandaLoja", Vector3.new(w + 1.0, 2.2, d + 1.0), baseCF * CFrame.new(0, h + 0.8, 0), Color3.fromRGB(192, 196, 202), Enum.Material.Concrete, false)
		-- Vitrine recuada + pilares + marquise/toldo
		makePart("MolduraVitrine", Vector3.new(w * 0.76, 8.2, 0.55), baseCF * CFrame.new(0, 4.4, -d / 2 - 0.12), Color3.fromRGB(40, 44, 52), Enum.Material.Metal, false)
		makePart("Vitrine", Vector3.new(w * 0.68, 7.2, 0.6), baseCF * CFrame.new(0, 4.4, -d / 2 - 0.2), warmGlow, Enum.Material.Glass, false, 0.35)
		makePart("ToldoLoja", Vector3.new(w * 0.9, 1.0, 4.6), baseCF * CFrame.new(0, 9.6, -d / 2 - 2.2) * CFrame.Angles(math.rad(-10), 0, 0), sCol, Enum.Material.SmoothPlastic, false)
		for _, px in ipairs({ -w * 0.42, w * 0.42 }) do
			makePart("PilarLoja", Vector3.new(1.6, 10, 1.6), baseCF * CFrame.new(px, 5.0, -d / 2 - 0.5), Color3.fromRGB(224, 226, 232), Enum.Material.Concrete, false)
		end
		local sign = makePart("Letreiro", Vector3.new(w * 0.86, 3.8, 0.65), baseCF * CFrame.new(0, 12.6, -d / 2 - 0.38), sCol, Enum.Material.SmoothPlastic, false)
		addSignText(sign, Enum.NormalId.Front, shopNames[rng:NextInteger(1, #shopNames)])
		if twoFloor then
			for _, jx in ipairs({ -w * 0.24, 0, w * 0.24 }) do
				local lit = rng:NextNumber() < 0.36
				makePart("JanelaCom2", Vector3.new(w * 0.16, 4.6, 0.45), baseCF * CFrame.new(jx, 18.8, -d / 2 - 0.22), lit and warmGlow or glassDay, lit and Enum.Material.Neon or Enum.Material.Glass, false, lit and 0 or 0.38)
			end
		end
		-- Condicionador de ar na lateral
		makePart("ArCond", Vector3.new(0.8, 2.2, 2.8), baseCF * CFrame.new(w / 2 + 0.35, 16, 0), Color3.fromRGB(218, 222, 228), Enum.Material.Metal, false)
	end

	buildingCount += 1
	if buildingCount % 25 == 0 then
		task.wait()
	end
end

local function pickStyleForZone(x, z, roadId)
	if roadId == "CastelloBranco_SP280" or (x < -550 and z < -280) then
		return rng:NextNumber() < 0.55 and "galpao" or "sobrado"
	elseif x > 660 and z > -140 then
		local r = rng:NextNumber()
		return r < 0.58 and "torre" or (r < 0.88 and "comercio" or "pracinha")
	elseif x > 140 and x < 680 and z > -240 and z < 180 then
		local r = rng:NextNumber()
		return r < 0.44 and "torre" or (r < 0.90 and "comercio" or "pracinha")
	elseif roadId == "Av_Eucalipto_DasFlores" or roadId == "Av_Hildebrando_Feijo" or (x < 0 and z > -180) then
		local r = rng:NextNumber()
		return r < 0.10 and "pracinha" or (r < 0.72 and "sobrado" or "comercio")
	elseif roadId == "Av_Autonomistas" or roadId == "Corredor_Central" or roadId == "Av_Brasil_Bonfim" then
		local r = rng:NextNumber()
		return r < 0.38 and "torre" or "comercio"
	end
	local r = rng:NextNumber()
	return r < 0.10 and "pracinha" or (r < 0.60 and "sobrado" or (r < 0.86 and "comercio" or "torre"))
end

-- PASSO 1: Frente de Rua Densa em TODAS as avenidas e ruas (exceto Rodoanel)
local organicCount = 0
local MAX_ROAD_BUILDINGS = 155
for _, road in ipairs(OsascoConfig.ROADS) do
	if road.id ~= "Rodoanel_SP021" then
		local pts = road.points
		for i = 1, #pts - 1 do
			local ax, az = pts[i][1], pts[i][2]
			local bx, bz = pts[i + 1][1], pts[i + 1][2]
			local dx, dz = bx - ax, bz - az
			local len = math.sqrt(dx * dx + dz * dz)
			if len >= 75 then
				local ux, uz = dx / len, dz / len
				local nx, nz = -uz, ux
				local step = 52
				local steps = math.max(1, math.floor(len / step))
				for s = 1, steps do
					if organicCount >= MAX_ROAD_BUILDINGS then break end
					local t = (s - 0.5) / steps
					local rx, rz = ax + dx * t, az + dz * t
					for _, side in ipairs({ -1, 1 }) do
						if organicCount >= MAX_ROAD_BUILDINGS then break end
						if road.id == "CastelloBranco_SP280" and side == 1 then
							-- Pula lado sul da Castello (margem do rio)
						else
							local bw = rng:NextInteger(38, 50)
							local bd = rng:NextInteger(32, 42)
							local offset = road.width * 0.5 + bd * 0.5 + 10.5
							local px = rx + nx * side * offset
							local pz = rz + nz * side * offset
							local rad = math.max(bw, bd) * 0.52
							if isSpotClear(px, pz, rad) then
								local style = pickStyleForZone(px, pz, road.id)
								buildAlignedBuilding(style, px, pz, rx, rz, bw, bd)
								table.insert(placedSpots, { x = px, z = pz, r = rad })
								organicCount += 1
							elseif isSpotClear(px, pz, 8) and rng:NextNumber() < 0.45 then
								placeTree(px, pz, rng:NextNumber(0.85, 1.15), rng:NextNumber() < 0.35)
							end
						end
					end
				end
			end
		end
	end
end

-- PASSO 2: Preenchimento Interno de Quarteirões (Neighborhood Infill — mata o vazio!)
local MAX_TOTAL_ORGANIC = 240
local gridStep = 62
for gx = -980, 1240, gridStep do
	if organicCount >= MAX_TOTAL_ORGANIC then break end
	for gz = -860, 820, gridStep do
		if organicCount >= MAX_TOTAL_ORGANIC then break end
		local px = gx + rng:NextNumber(-10, 10)
		local pz = gz + rng:NextNumber(-10, 10)
		local bw = rng:NextInteger(36, 48)
		local bd = rng:NextInteger(32, 42)
		local rad = math.max(bw, bd) * 0.52
		if isSpotClear(px, pz, rad) then
			local rx, rz, nearestRoad = findNearestRoadPt(px, pz)
			local style = pickStyleForZone(px, pz, nearestRoad and nearestRoad.id or "")
			buildAlignedBuilding(style, px, pz, rx, rz, bw, bd)
			table.insert(placedSpots, { x = px, z = pz, r = rad })
			organicCount += 1
		elseif isSpotClear(px, pz, 9) and rng:NextNumber() < 0.32 then
			placeTree(px, pz, rng:NextNumber(0.85, 1.2), rng:NextNumber() < 0.30)
		end
	end
end

print(string.format("Corre Maluco V7.5: urbanismo denso + 3D/PBR pronto (%d construcoes, %d arvores, %d carros estacionados)", buildingCount, treeCount, parkedCount))