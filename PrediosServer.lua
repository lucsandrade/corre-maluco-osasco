-- Corre Maluco Osasco V6 (Fase 1) — Arquitetura Brasileira Variada & Urbanismo Realista
-- Colar em: ServerScriptService > Script (nome sugerido: PrediosServer)
-- 6 estilos reais: Sobrados com telhado de telha, Galpões Industriais, 3 Postos de Gasolina transitáveis,
-- Torres Residenciais modernas com sacada de vidro, Comércios Paulistas e Pracinhas arborizadas.

local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")

local FOLDER_NAME = "PrediosOsasco"
local old = Workspace:FindFirstChild(FOLDER_NAME)
if old then old:Destroy() end

local folder = Instance.new("Folder")
folder.Name = FOLDER_NAME
folder.Parent = Workspace

local assetsFolder = ServerStorage:FindFirstChild("OsascoAssets")
local oakTpl = assetsFolder and assetsFolder:FindFirstChild("TreeOakTemplate")
local palmTpl = assetsFolder and assetsFolder:FindFirstChild("TreePalmTemplate")

local rng = Random.new(2026042)

local colDefs = {
	{ id = 1, x1 = -1006, x2 = -794, district = "Km18" },
	{ id = 2, x1 = -726, x2 = -514, district = "Km18" },
	{ id = 3, x1 = -446, x2 = -234, district = "BelaVista" },
	{ id = 4, x1 = -166, x2 = 46, district = "BelaVista" },
	{ id = 5, x1 = 114, x2 = 306, district = "Centro" },
	{ id = 6, x1 = 374, x2 = 586, district = "Centro" },
	{ id = 7, x1 = 654, x2 = 886, district = "VilaYara" },
	{ id = 8, x1 = 954, x2 = 1146, district = "VilaYara" },
}

local rowDefs = {
	{ id = 1, z1 = -206, z2 = -5, frontZ = 1 },
	{ id = 2, z1 = 85, z2 = 226, frontZ = -1 },
	{ id = 3, z1 = 294, z2 = 407, frontZ = -1 },
	{ id = 4, z1 = -922, z2 = -748, frontZ = 1, isZN = true },
	{ id = 5, z1 = -1148, z2 = -998, frontZ = 1, isZN = true },
}

local specialBlocks = {
	["3,3"] = "Parque",
	["4,2"] = "Prefeitura",
	["6,2"] = "Calcadao",
	["7,2"] = "Shopping",
	["3,4"] = "ParqueBonfim",
	["5,5"] = "ArenaOsasco",
	["7,4"] = "AtacadaoZN",
}

local gasStationBlocks = {
	["1,1"] = 1,
	["4,3"] = 2,
	["4,4"] = 3,
}

local plazaBlocks = {
	["2,3"] = true,
	["6,3"] = true,
	["2,5"] = true,
	["6,5"] = true,
}

local function makePart(name, size, pos, color, material, canCollide, rot)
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

local function makeWedge(name, size, pos, color, material, rot)
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Size = size
	w.CFrame = CFrame.new(pos) * (rot or CFrame.new())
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

local function makeGableRoof(name, cx, cz, yBase, widthX, depthZ, peakH, color, material)
	-- Telhado de duas águas orientado no eixo X (cumeeira ao longo de X)
	local halfZ = depthZ / 2
	makeWedge(name, Vector3.new(widthX, peakH, halfZ), Vector3.new(cx, yBase + peakH / 2, cz - halfZ / 2), color, material, CFrame.Angles(0, math.rad(180), 0))
	makeWedge(name, Vector3.new(widthX, peakH, halfZ), Vector3.new(cx, yBase + peakH / 2, cz + halfZ / 2), color, material, CFrame.new())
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
		local targetH = (usePalm and 17.0 or 15.5) * s
		local factor = targetH / math.max(baseSz.Y, 1)
		local okScale = pcall(function()
			clone:ScaleTo(clone:GetScale() * factor)
		end)
		if okScale then
			clone.Parent = folder
			clone:PivotTo(CFrame.new(x, 1.0, z) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0))
			local cfNow, szNow = clone:GetBoundingBox()
			local bottomY = cfNow.Position.Y - szNow.Y / 2
			clone:PivotTo(clone:GetPivot() + Vector3.new(0, 1.0 - bottomY, 0))
			return
		end
		clone:Destroy()
	end
	makePart("TroncoPraca", Vector3.new(1.3 * s, 6.5 * s, 1.3 * s), Vector3.new(x, 1 + 3.25 * s, z), Color3.fromRGB(108, 72, 46), Enum.Material.Wood, false)
	makePart("CopaPraca", Vector3.new(6.8 * s, 5.8 * s, 6.8 * s), Vector3.new(x, 1 + 7.8 * s, z), Color3.fromRGB(56, 148, 68), Enum.Material.LeafyGrass, false)
end

local shopCatalog = {
	{ name = "DOGÃO DO ZÉ", color = Color3.fromRGB(215, 52, 44), awning = Color3.fromRGB(245, 195, 40) },
	{ name = "DOGÃO DA AUTONOMISTAS", color = Color3.fromRGB(205, 48, 38), awning = Color3.fromRGB(255, 222, 65) },
	{ name = "PADARIA PÃO QUENTINHO", color = Color3.fromRGB(208, 138, 48), awning = Color3.fromRGB(155, 82, 32) },
	{ name = "AÇAÍ DO KM 18", color = Color3.fromRGB(115, 45, 155), awning = Color3.fromRGB(150, 75, 195) },
	{ name = "PASTEL & CALDO DE CANA", color = Color3.fromRGB(228, 140, 32), awning = Color3.fromRGB(55, 152, 82) },
	{ name = "FARMÁCIA SÓ REMÉDIO", color = Color3.fromRGB(42, 148, 108), awning = Color3.fromRGB(235, 245, 240) },
	{ name = "BARBEARIA RÉGUA MÁXIMA", color = Color3.fromRGB(42, 72, 125), awning = Color3.fromRGB(200, 52, 62) },
	{ name = "MERCADINHO PREÇO BOM", color = Color3.fromRGB(48, 140, 68), awning = Color3.fromRGB(245, 198, 45) },
	{ name = "PIZZARIA FORNO TURBO", color = Color3.fromRGB(190, 48, 42), awning = Color3.fromRGB(52, 140, 62) },
	{ name = "LOJÃO TUDO POR 10", color = Color3.fromRGB(228, 108, 32), awning = Color3.fromRGB(48, 110, 208) },
	{ name = "CAFÉ DO CORRE", color = Color3.fromRGB(112, 68, 46), awning = Color3.fromRGB(225, 185, 130) },
	{ name = "SORVETERIA GELADÃO", color = Color3.fromRGB(58, 165, 218), awning = Color3.fromRGB(240, 115, 160) },
	{ name = "PET SHOP AU-AU OSASCO", color = Color3.fromRGB(52, 135, 198), awning = Color3.fromRGB(242, 182, 48) },
	{ name = "ACADEMIA SÓ AMANHÃ", color = Color3.fromRGB(52, 58, 70), awning = Color3.fromRGB(235, 105, 32) },
	{ name = "OFICINA DO TIO BETO", color = Color3.fromRGB(62, 82, 118), awning = Color3.fromRGB(232, 172, 38) },
	{ name = "LANCHONETE X-TUDO", color = Color3.fromRGB(198, 66, 38), awning = Color3.fromRGB(242, 206, 58) },
	{ name = "ÓTICA OLHO VIVO", color = Color3.fromRGB(42, 118, 178), awning = Color3.fromRGB(232, 238, 246) },
	{ name = "PAPELARIA NOTA 10", color = Color3.fromRGB(215, 76, 110), awning = Color3.fromRGB(248, 206, 62) },
	{ name = "AÇOUGUE BOI FELIZ", color = Color3.fromRGB(170, 42, 42), awning = Color3.fromRGB(240, 240, 240) },
	{ name = "QUITANDA DA VÓ", color = Color3.fromRGB(66, 152, 72), awning = Color3.fromRGB(235, 155, 42) },
	{ name = "GALERIA CENTRO OSASCO", color = Color3.fromRGB(52, 92, 168), awning = Color3.fromRGB(232, 182, 42) },
	{ name = "CHURRASCARIA BRASA BOA", color = Color3.fromRGB(150, 48, 32), awning = Color3.fromRGB(220, 140, 42) },
	{ name = "CASA DO BOLO FOFO", color = Color3.fromRGB(220, 110, 136), awning = Color3.fromRGB(248, 226, 192) },
	{ name = "AUTO PEÇAS AUTONOMISTAS", color = Color3.fromRGB(52, 72, 112), awning = Color3.fromRGB(232, 182, 38) },
	{ name = "RESTAURANTE PRATO CHEIO", color = Color3.fromRGB(190, 82, 32), awning = Color3.fromRGB(242, 210, 76) },
	{ name = "BANCA DO SEU JORGE", color = Color3.fromRGB(42, 125, 106), awning = Color3.fromRGB(235, 195, 58) },
}

local industrialCatalog = {
	{ name = "LOGÍSTICA OSASCO", band = Color3.fromRGB(38, 102, 188) },
	{ name = "DISTRIBUIDORA TIETÊ", band = Color3.fromRGB(225, 122, 34) },
	{ name = "METALÚRGICA KM 18", band = Color3.fromRGB(48, 138, 78) },
	{ name = "CENTRO LOGÍSTICO SP-280", band = Color3.fromRGB(32, 78, 145) },
	{ name = "TRANSPORTADORA ALTINO", band = Color3.fromRGB(195, 58, 48) },
}

local gasBrands = {
	{ name = "POSTO OSASCÃO 24H", primary = Color3.fromRGB(220, 48, 42), accent = Color3.fromRGB(250, 205, 42) },
	{ name = "AUTO POSTO AUTONOMISTAS", primary = Color3.fromRGB(28, 118, 205), accent = Color3.fromRGB(245, 190, 38) },
	{ name = "POSTO CASTELLO EXPRESS", primary = Color3.fromRGB(34, 148, 78), accent = Color3.fromRGB(248, 212, 48) },
}

local wallPalettes = {
	Color3.fromRGB(236, 224, 202),
	Color3.fromRGB(222, 228, 236),
	Color3.fromRGB(240, 212, 192),
	Color3.fromRGB(212, 230, 220),
	Color3.fromRGB(232, 218, 228),
	Color3.fromRGB(238, 228, 190),
	Color3.fromRGB(214, 218, 224),
	Color3.fromRGB(232, 202, 178),
}

local residentialPalettes = {
	Color3.fromRGB(240, 228, 204),
	Color3.fromRGB(235, 208, 182),
	Color3.fromRGB(208, 224, 235),
	Color3.fromRGB(238, 214, 202),
	Color3.fromRGB(220, 228, 214),
	Color3.fromRGB(228, 226, 220),
}

local roofColors = {
	Color3.fromRGB(162, 72, 44),
	Color3.fromRGB(142, 62, 38),
	Color3.fromRGB(174, 84, 48),
}

local shopIdx = 0
local function nextShop()
	shopIdx = (shopIdx % #shopCatalog) + 1
	return shopCatalog[shopIdx]
end

local indIdx = 0
local function nextInd()
	indIdx = (indIdx % #industrialCatalog) + 1
	return industrialCatalog[indIdx]
end

local buildingCount = 0

-- 1. Sobrado / Casa Paulista com telhado de telha cerâmica, quintal, muro e portão
local function buildSobradoResidencial(cx, cz, sx, sz, frontDirZ)
	local baseY = 1.0
	local floors = rng:NextInteger(1, 2)
	local wallCol = residentialPalettes[rng:NextInteger(1, #residentialPalettes)]
	local roofCol = roofColors[rng:NextInteger(1, #roofColors)]
	local wallMat = rng:NextNumber() < 0.35 and Enum.Material.Brick or Enum.Material.Plaster

	-- Quintal gramado + muro baixo frontal + portão metálico
	makePart("QuintalCasa", Vector3.new(sx - 2, 0.25, sz - 2), Vector3.new(cx, baseY + 0.12, cz), Color3.fromRGB(88, 154, 80), Enum.Material.LeafyGrass, false)
	local frontEdge = cz + frontDirZ * (sz / 2 - 1.2)
	local gateW = math.clamp(sx * 0.34, 12, 18)
	local sideW = (sx - 2 - gateW) / 2
	if sideW > 2 then
		makePart("MuroCasa", Vector3.new(sideW, 5.2, 1.0), Vector3.new(cx - (gateW / 2 + sideW / 2), baseY + 2.6, frontEdge), Color3.fromRGB(185, 178, 170), Enum.Material.Brick, true)
		makePart("MuroCasa", Vector3.new(sideW, 5.2, 1.0), Vector3.new(cx + (gateW / 2 + sideW / 2), baseY + 2.6, frontEdge), Color3.fromRGB(185, 178, 170), Enum.Material.Brick, true)
	end
	makePart("PortaoCasa", Vector3.new(gateW, 4.8, 0.45), Vector3.new(cx, baseY + 2.4, frontEdge), Color3.fromRGB(58, 66, 78), Enum.Material.Metal, true)

	-- Corpo da casa recuado do muro
	local houseW = sx * 0.78
	local houseD = sz * 0.56
	local houseH = floors == 1 and 11.5 or 20.5
	local houseZ = cz - frontDirZ * (sz * 0.10)
	makePart("CorpoCasa", Vector3.new(houseW, houseH, houseD), Vector3.new(cx, baseY + houseH / 2, houseZ), wallCol, wallMat, true)

	-- Telhado de duas águas em telha cerâmica (WedgeParts)
	makeGableRoof("TelhadoTelha", cx, houseZ, baseY + houseH, houseW + 2.8, houseD + 2.8, floors == 1 and 5.2 or 6.2, roofCol, Enum.Material.Slate)

	-- Janelas com esquadria branca + porta
	local faceZ = houseZ + frontDirZ * (houseD / 2 + 0.2)
	makePart("JanelaCasa", Vector3.new(houseW * 0.36, 4.2, 0.4), Vector3.new(cx - houseW * 0.22, baseY + 6.2, faceZ), Color3.fromRGB(72, 118, 158), Enum.Material.Glass, false)
	makePart("PortaCasa", Vector3.new(4.2, 7.2, 0.45), Vector3.new(cx + houseW * 0.22, baseY + 3.6, faceZ), Color3.fromRGB(115, 72, 42), Enum.Material.Wood, false)
	if floors == 2 then
		makePart("JanelaCasa", Vector3.new(houseW * 0.58, 4.0, 0.4), Vector3.new(cx, baseY + 15.2, faceZ), Color3.fromRGB(72, 118, 158), Enum.Material.Glass, false)
	end

	-- Caixa d'água azul clássica nos fundos
	local tank = makePart("CaixaDaguaAzul", Vector3.new(3.2, 3.8, 3.8), Vector3.new(cx - houseW * 0.28, baseY + houseH + 1.8, houseZ - frontDirZ * (houseD * 0.24)), Color3.fromRGB(48, 128, 210), Enum.Material.SmoothPlastic, false, CFrame.Angles(0, 0, math.rad(90)))
	tank.Shape = Enum.PartType.Cylinder
	buildingCount += 1
end

-- 2. Galpão Industrial (Altino / Km 18 / Castello Branco)
local function buildGalpaoIndustrial(cx, cz, sx, sz, frontDirZ)
	local baseY = 1.0
	local info = nextInd()
	local bodyW = sx - 4
	local bodyD = sz * 0.62
	local bodyH = rng:NextInteger(19, 25)
	local bodyZ = cz - frontDirZ * (sz * 0.14)

	-- Pátio frontal asfaltado para caminhões
	makePart("PatioGalpao", Vector3.new(sx - 2, 0.22, sz * 0.34), Vector3.new(cx, baseY + 0.11, cz + frontDirZ * (sz * 0.32)), Color3.fromRGB(52, 54, 60), Enum.Material.Asphalt, false)
	makePart("CorpoGalpao", Vector3.new(bodyW, bodyH, bodyD), Vector3.new(cx, baseY + bodyH / 2, bodyZ), Color3.fromRGB(204, 208, 214), Enum.Material.Concrete, true)
	makePart("FaixaGalpao", Vector3.new(bodyW + 0.8, 3.2, bodyD + 0.8), Vector3.new(cx, baseY + bodyH - 2.4, bodyZ), info.band, Enum.Material.Metal, false)

	-- Telhado metálico inclinado de duas águas
	makeGableRoof("TelhadoGalpao", cx, bodyZ, baseY + bodyH, bodyW + 2.0, bodyD + 2.0, 5.5, Color3.fromRGB(142, 148, 158), Enum.Material.DiamondPlate)

	-- Portões de doca + letreiro industrial
	local frontZ = bodyZ + frontDirZ * (bodyD / 2 + 0.3)
	local frontFace = frontDirZ > 0 and Enum.NormalId.Back or Enum.NormalId.Front
	for _, ox in ipairs({ -bodyW * 0.28, bodyW * 0.22 }) do
		makePart("DocaGalpao", Vector3.new(10.5, 9.5, 0.5), Vector3.new(cx + ox, baseY + 4.75, frontZ), Color3.fromRGB(64, 70, 80), Enum.Material.Metal, false)
	end
	local sign = makePart("LetreiroGalpao", Vector3.new(math.min(bodyW - 6, 46), 4.0, 0.65), Vector3.new(cx, baseY + bodyH - 6.8, frontZ), info.band, Enum.Material.SmoothPlastic, false)
	addSignText(sign, frontFace, info.name)
	buildingCount += 1
end

-- 3. Posto de Gasolina completo e transitável (carro entra debaixo da cobertura!)
local function buildPostoGasolina(cx, cz, sx, sz, frontDirZ, brandIdx)
	local baseY = 1.0
	local brand = gasBrands[brandIdx] or gasBrands[1]
	local frontFace = frontDirZ > 0 and Enum.NormalId.Back or Enum.NormalId.Front

	-- Pátio amplo de asfalto aberto para entrar de carro
	makePart("PatioPosto", Vector3.new(sx - 2, 0.22, sz - 2), Vector3.new(cx, baseY + 0.11, cz), Color3.fromRGB(48, 50, 56), Enum.Material.Asphalt, false)

	-- Loja de conveniência recuada
	local convZ = cz - frontDirZ * (sz * 0.28)
	local convW = math.min(sx * 0.72, 68)
	makePart("ConvenienciaPosto", Vector3.new(convW, 11.5, 22), Vector3.new(cx, baseY + 5.75, convZ), Color3.fromRGB(238, 240, 244), Enum.Material.Concrete, true)
	makePart("VitrinePosto", Vector3.new(convW - 10, 6.2, 0.5), Vector3.new(cx, baseY + 4.2, convZ + frontDirZ * 11.2), Color3.fromRGB(108, 186, 228), Enum.Material.Glass, false)
	local cSign = makePart("LetreiroConv", Vector3.new(convW - 6, 3.0, 0.6), Vector3.new(cx, baseY + 9.8, convZ + frontDirZ * 11.3), brand.primary, Enum.Material.SmoothPlastic, false)
	addSignText(cSign, frontFace, "CONVENIÊNCIA 24H")

	-- Cobertura alta transitável (vão livre de 13.5 studs para qualquer carro/ônibus!)
	local canZ = cz + frontDirZ * (sz * 0.14)
	local canW = math.min(sx * 0.82, 74)
	local canD = 34
	makePart("CoberturaPosto", Vector3.new(canW, 2.2, canD), Vector3.new(cx, baseY + 14.6, canZ), Color3.fromRGB(238, 242, 246), Enum.Material.Metal, false)
	makePart("FaixaPosto", Vector3.new(canW + 0.6, 1.4, canD + 0.6), Vector3.new(cx, baseY + 15.1, canZ), brand.primary, Enum.Material.SmoothPlastic, false)
	makePart("FrisoPosto", Vector3.new(canW + 0.9, 0.55, canD + 0.9), Vector3.new(cx, baseY + 13.8, canZ), brand.accent, Enum.Material.Neon, false)
	local pSign = makePart("LetreiroPosto", Vector3.new(canW - 8, 3.0, 0.7), Vector3.new(cx, baseY + 15.2, canZ + frontDirZ * (canD / 2 + 0.6)), brand.primary, Enum.Material.SmoothPlastic, false)
	addSignText(pSign, frontFace, brand.name)

	-- 4 pilares + 2 ilhas de bombas (com corredor central bem largo!)
	for _, px in ipairs({ -canW * 0.34, canW * 0.34 }) do
		makePart("PilarPosto", Vector3.new(1.8, 13.6, 1.8), Vector3.new(cx + px, baseY + 6.8, canZ - 10), Color3.fromRGB(232, 236, 242), Enum.Material.Metal, true)
		makePart("PilarPosto", Vector3.new(1.8, 13.6, 1.8), Vector3.new(cx + px, baseY + 6.8, canZ + 10), Color3.fromRGB(232, 236, 242), Enum.Material.Metal, true)
		makePart("IlhaBomba", Vector3.new(3.4, 0.6, 16), Vector3.new(cx + px, baseY + 0.3, canZ), Color3.fromRGB(190, 194, 200), Enum.Material.Concrete, false)
		makePart("BombaCombustivel", Vector3.new(2.2, 4.6, 2.2), Vector3.new(cx + px, baseY + 2.9, canZ), brand.primary, Enum.Material.Metal, true)
	end

	-- Totem de preços na calçada
	local totZ = cz + frontDirZ * (sz / 2 - 4)
	local tot = makePart("TotemPosto", Vector3.new(6.8, 14, 1.4), Vector3.new(cx + sx * 0.36, baseY + 7.0, totZ), brand.primary, Enum.Material.SmoothPlastic, true)
	addSignText(tot, frontFace, "GASOLINA\nR$ 5,79", brand.accent)
	buildingCount += 1
end

-- 4. Torre Residencial Moderna com base ajardinada e sacadas de vidro
local function buildTorreResidencial(cx, cz, sx, sz, floors, frontDirZ)
	local baseY = 1.0
	local floorH = 11.5
	local totalH = 14 + (floors - 1) * floorH
	local wallCol = wallPalettes[rng:NextInteger(1, #wallPalettes)]
	local accentCol = Color3.fromRGB(68, 76, 92)

	-- Base ajardinada com recuo moderno
	makePart("JardimTorre", Vector3.new(sx - 2, 0.25, sz - 2), Vector3.new(cx, baseY + 0.12, cz), Color3.fromRGB(84, 152, 78), Enum.Material.LeafyGrass, false)
	local tW = sx * 0.72
	local tD = sz * 0.68
	makePart("TorreCorpo", Vector3.new(tW, totalH, tD), Vector3.new(cx, baseY + totalH / 2, cz), wallCol, Enum.Material.Plaster, true)
	makePart("TorreMoldura", Vector3.new(tW + 1.2, 2.2, tD + 1.2), Vector3.new(cx, baseY + totalH + 1.1, cz), accentCol, Enum.Material.Concrete, false)
	makePart("TorreTopo", Vector3.new(tW * 0.42, 7.5, tD * 0.42), Vector3.new(cx, baseY + totalH + 5.0, cz), accentCol, Enum.Material.Concrete, false)

	local fZ = cz + frontDirZ * (tD / 2)
	local bZ = cz - frontDirZ * (tD / 2)
	local step = floors >= 7 and 2 or 1
	for f = 2, floors, step do
		local fy = baseY + 14 + (f - 2) * floorH + 4.5
		makePart("JanelaTorre", Vector3.new(tW * 0.82, step == 2 and 5.6 or 4.2, 0.4), Vector3.new(cx, fy, fZ + frontDirZ * 0.2), Color3.fromRGB(70, 118, 162), Enum.Material.Glass, false)
		makePart("JanelaTorre", Vector3.new(tW * 0.82, step == 2 and 5.6 or 4.2, 0.4), Vector3.new(cx, fy, bZ - frontDirZ * 0.2), Color3.fromRGB(70, 118, 162), Enum.Material.Glass, false)
		-- Sacada moderna com guarda-corpo de vidro azulado
		makePart("SacadaPiso", Vector3.new(tW * 0.56, 0.7, 3.0), Vector3.new(cx, fy - 2.4, fZ + frontDirZ * 1.5), Color3.fromRGB(220, 224, 230), Enum.Material.Concrete, false)
		makePart("SacadaVidro", Vector3.new(tW * 0.56, 2.2, 0.3), Vector3.new(cx, fy - 1.1, fZ + frontDirZ * 2.9), Color3.fromRGB(115, 190, 235), Enum.Material.Glass, false)
	end
	buildingCount += 1
end

-- 5. Comércio Paulista Variado (1 a 3 andares com texturas reais)
local function buildComercioBairro(cx, cz, sx, sz, floors, frontDirZ)
	local baseY = 1.0
	local totalH = 14 + (floors - 1) * 11
	local wallCol = wallPalettes[rng:NextInteger(1, #wallPalettes)]
	local matChoice = rng:NextNumber() < 0.35 and Enum.Material.Brick or Enum.Material.Plaster
	local trimCol = Color3.new(math.clamp(wallCol.R * 0.74, 0, 1), math.clamp(wallCol.G * 0.74, 0, 1), math.clamp(wallCol.B * 0.74, 0, 1))
	local shop = nextShop()

	makePart("CorpoPredio", Vector3.new(sx, totalH, sz), Vector3.new(cx, baseY + totalH / 2, cz), wallCol, matChoice, true)
	makePart("Platibanda", Vector3.new(sx + 1.0, 1.8, sz + 1.0), Vector3.new(cx, baseY + totalH + 0.9, cz), trimCol, Enum.Material.Concrete, false)

	local frontZ = cz + frontDirZ * (sz / 2)
	local frontFace = frontDirZ > 0 and Enum.NormalId.Back or Enum.NormalId.Front
	local vitrineW = math.clamp(sx * 0.56, 10, sx - 8)
	makePart("Vitrine", Vector3.new(vitrineW, 7.6, 0.5), Vector3.new(cx - 3.3, baseY + 4.6, frontZ + frontDirZ * 0.25), Color3.fromRGB(108, 182, 224), Enum.Material.Glass, false)
	makePart("Porta", Vector3.new(4.6, 8.2, 0.5), Vector3.new(cx + vitrineW / 2 + 1, baseY + 4.1, frontZ + frontDirZ * 0.25), Color3.fromRGB(62, 68, 82), Enum.Material.Metal, false)
	makePart("Toldo", Vector3.new(math.clamp(sx - 3, 12, sx), 0.75, 2.8), Vector3.new(cx, baseY + 10.0, frontZ + frontDirZ * 1.4), shop.awning, Enum.Material.SmoothPlastic, false, CFrame.Angles(math.rad(frontDirZ * 14), 0, 0))
	local signBoard = makePart("Letreiro", Vector3.new(math.clamp(sx - 4, 14, 42), 3.8, 0.65), Vector3.new(cx, baseY + 12.8, frontZ + frontDirZ * 0.35), shop.color, Enum.Material.SmoothPlastic, false)
	addSignText(signBoard, frontFace, shop.name)

	for f = 2, floors do
		local fy = baseY + 14 + (f - 2) * 11 + 5.2
		makePart("Janela", Vector3.new(math.max(sx - 8, 10), 4.2, 0.4), Vector3.new(cx, fy, frontZ + frontDirZ * 0.2), Color3.fromRGB(64, 96, 134), Enum.Material.Glass, false)
	end
	buildingCount += 1
end

-- 6. Pracinha Arborizada de Bairro (respiro urbano com árvores 3D)
local function buildPracinhaBairro(cx, cz, sx, sz)
	local baseY = 1.0
	makePart("PracinhaChao", Vector3.new(sx - 2, 0.3, sz - 2), Vector3.new(cx, baseY + 0.15, cz), Color3.fromRGB(178, 174, 166), Enum.Material.Cobblestone, false)
	makePart("CanteiroPracinha", Vector3.new(sx * 0.56, 0.55, sz * 0.52), Vector3.new(cx, baseY + 0.28, cz), Color3.fromRGB(82, 152, 74), Enum.Material.LeafyGrass, false)
	for _, bx in ipairs({ -sx * 0.22, sx * 0.22 }) do
		makePart("BancoPraca", Vector3.new(6.5, 1.3, 1.8), Vector3.new(cx + bx, baseY + 0.85, cz - sz * 0.34), Color3.fromRGB(132, 86, 48), Enum.Material.WoodPlanks, true)
		makePart("BancoPraca", Vector3.new(6.5, 1.3, 1.8), Vector3.new(cx + bx, baseY + 0.85, cz + sz * 0.34), Color3.fromRGB(132, 86, 48), Enum.Material.WoodPlanks, true)
	end
	makePart("PostePraca", Vector3.new(0.7, 13, 0.7), Vector3.new(cx, baseY + 6.5, cz), Color3.fromRGB(68, 72, 80), Enum.Material.Metal, false)
	makePart("GloboPraca", Vector3.new(1.8, 1.8, 1.8), Vector3.new(cx, baseY + 13.5, cz), Color3.fromRGB(255, 244, 204), Enum.Material.Neon, false)
	placeTree(cx - sx * 0.16, cz, 0.95, false)
	placeTree(cx + sx * 0.16, cz, 0.90, true)
end

local function buildLot(col, row, cx, cz, w, d, frontDirZ, slotIdx)
	if plazaBlocks[string.format("%d,%d", col.id, row.id)] and slotIdx == 1 then
		buildPracinhaBairro(cx, cz, w, d)
		return
	end
	if col.district == "Km18" then
		if row.id == 1 or row.id == 4 then
			if slotIdx == 0 then
				buildGalpaoIndustrial(cx, cz, w, d, frontDirZ)
			else
				buildSobradoResidencial(cx, cz, w, d, frontDirZ)
			end
		elseif row.id == 2 then
			buildComercioBairro(cx, cz, w, d, rng:NextInteger(1, 3), frontDirZ)
		else
			buildSobradoResidencial(cx, cz, w, d, frontDirZ)
		end
	elseif col.district == "BelaVista" then
		if row.id == 1 or row.id == 2 then
			if slotIdx == 1 then
				buildTorreResidencial(cx, cz, w, d, rng:NextInteger(4, 7), frontDirZ)
			else
				buildComercioBairro(cx, cz, w, d, rng:NextInteger(2, 3), frontDirZ)
			end
		else
			buildSobradoResidencial(cx, cz, w, d, frontDirZ)
		end
	elseif col.district == "Centro" then
		if row.id == 1 or row.id == 2 then
			if slotIdx == 1 then
				buildTorreResidencial(cx, cz, w, d, rng:NextInteger(5, 8), frontDirZ)
			else
				buildComercioBairro(cx, cz, w, d, rng:NextInteger(2, 3), frontDirZ)
			end
		elseif row.id == 3 then
			buildComercioBairro(cx, cz, w, d, rng:NextInteger(1, 3), frontDirZ)
		else
			buildSobradoResidencial(cx, cz, w, d, frontDirZ)
		end
	else -- VilaYara / Altino / Rocha
		if row.id == 1 or row.id == 4 then
			if slotIdx ~= 1 then
				buildGalpaoIndustrial(cx, cz, w, d, frontDirZ)
			else
				buildComercioBairro(cx, cz, w, d, 2, frontDirZ)
			end
		elseif row.id == 2 or row.id == 3 then
			buildTorreResidencial(cx, cz, w, d, rng:NextInteger(5, 9), frontDirZ)
		else
			buildSobradoResidencial(cx, cz, w, d, frontDirZ)
		end
	end
end

for _, col in ipairs(colDefs) do
	local availW = col.x2 - col.x1
	for _, row in ipairs(rowDefs) do
		local key = string.format("%d,%d", col.id, row.id)
		local special = specialBlocks[key]
		local gasBrand = gasStationBlocks[key]

		if gasBrand then
			local availD = row.z2 - row.z1
			local cz = (row.z1 + row.z2) / 2
			local stationW = availW * 0.56
			local sideW = availW - stationW - 10
			buildPostoGasolina(col.x1 + stationW / 2, cz, stationW, availD - 6, row.frontZ, gasBrand)
			buildComercioBairro(col.x2 - sideW / 2, cz, sideW, availD - 16, 2, row.frontZ)

		elseif not special then
			local availD = row.z2 - row.z1
			local cz = (row.z1 + row.z2) / 2
			local gapX, gapZ = 10, 10

			if availD >= 135 and not row.isZN then
				local frontD = math.floor((availD - gapZ) * 0.48)
				local backD = availD - gapZ - frontD
				local frontCz = row.frontZ > 0 and (row.z2 - frontD / 2) or (row.z1 + frontD / 2)
				local backCz = row.frontZ > 0 and (row.z1 + backD / 2) or (row.z2 - backD / 2)
				local colsCount = 3
				local w = (availW - gapX * (colsCount - 1)) / colsCount
				for i = 0, colsCount - 1 do
					local cx = col.x1 + w / 2 + i * (w + gapX)
					buildLot(col, row, cx, frontCz, w, frontD - 4, row.frontZ, i)
					buildLot(col, row, cx, backCz, w, backD - 4, -row.frontZ, i)
				end
			else
				local colsCount = 3
				local w = (availW - gapX * (colsCount - 1)) / colsCount
				for i = 0, colsCount - 1 do
					local cx = col.x1 + w / 2 + i * (w + gapX)
					local d = row.isZN and math.min(availD - 18, 108) or (availD - 6)
					buildLot(col, row, cx, cz, w, d, row.frontZ, i)
				end
			end

		elseif special == "Prefeitura" then
			local cx, cz = -60, 165
			makePart("PracaPrefeitura", Vector3.new(200, 1.2, 130), Vector3.new(-60, 0.7, 155.5), Color3.fromRGB(206, 202, 192), Enum.Material.Pavement, true)
			makePart("CorpoPrefeitura", Vector3.new(130, 32, 58), Vector3.new(cx, 17, cz), Color3.fromRGB(238, 240, 244), Enum.Material.Plaster, true)
			makePart("VidroPrefeitura", Vector3.new(112, 20, 1), Vector3.new(cx, 17, cz - 29.3), Color3.fromRGB(85, 165, 220), Enum.Material.Glass, false)
			makePart("MarquisePrefeitura", Vector3.new(72, 2, 10), Vector3.new(cx, 9, cz - 34), Color3.fromRGB(45, 95, 175), Enum.Material.Metal, false)
			local pSign = makePart("LetreiroPrefeitura", Vector3.new(70, 5.5, 1), Vector3.new(cx, 29, cz - 29.6), Color3.fromRGB(35, 85, 165), Enum.Material.SmoothPlastic, false)
			addSignText(pSign, Enum.NormalId.Front, "PREFEITURA DE OSASCO")
			makePart("EspelhoDagua", Vector3.new(54, 0.6, 18), Vector3.new(cx, 1.4, 104), Color3.fromRGB(70, 175, 228), Enum.Material.Glass, false)
			buildingCount += 1

		elseif special == "Shopping" then
			local cx, cz = 770, 162
			makePart("CorpoShopping", Vector3.new(195, 34, 96), Vector3.new(cx, 18, cz), Color3.fromRGB(236, 238, 242), Enum.Material.Concrete, true)
			makePart("PlatibandaShopping", Vector3.new(199, 3, 100), Vector3.new(cx, 36.5, cz), Color3.fromRGB(40, 92, 182), Enum.Material.Metal, false)
			makePart("FachadaVidroShopping", Vector3.new(150, 20, 1), Vector3.new(cx, 14, cz - 48.3), Color3.fromRGB(100, 182, 232), Enum.Material.Glass, false)
			makePart("MarquiseShopping", Vector3.new(96, 1.8, 10), Vector3.new(cx, 11, cz - 53), Color3.fromRGB(238, 155, 35), Enum.Material.Metal, false)
			local sSign = makePart("LetreiroShopping", Vector3.new(88, 6.5, 1), Vector3.new(cx, 29.5, cz - 48.8), Color3.fromRGB(38, 92, 195), Enum.Material.SmoothPlastic, false)
			addSignText(sSign, Enum.NormalId.Front, "SHOPPING DE OSASCO")
			buildingCount += 1
		end
	end
end

print("Corre Maluco V6 (Fase 1): arquitetura brasileira variada pronta (" .. tostring(buildingCount) .. " construcoes)")
