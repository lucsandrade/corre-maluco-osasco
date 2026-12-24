-- Corre Maluco Osasco — Etapa 2: Prédios, Lojas e Skyline 2x de Osasco
-- Colar em: ServerScriptService > Script (nome sugerido: PrediosServer)
-- Alinhado com a malha 2x do MapaLimpoServer:
-- - Km 18 / Quitaúna: comércio baixo, oficinas, padarias e sobrados
-- - Centro / Autonomistas / Bela Vista: comércio forte + torres residenciais com caixa d'água
-- - Prefeitura de Osasco no quarteirão (-60, 155)
-- - Shopping de Osasco (estilo Shopping União / SuperShopping) em Vila Yara (770, 155)
-- - Proteção matemática contra sobreposição com o Calçadão, Parque e ruas/calçadas.

local Workspace = game:GetService("Workspace")

local FOLDER_NAME = "PrediosOsasco"
local old = Workspace:FindFirstChild(FOLDER_NAME)
if old then
	old:Destroy()
end

local folder = Instance.new("Folder")
folder.Name = FOLDER_NAME
folder.Parent = Workspace

local rng = Random.new(2026042)

-- Exatamente as mesmas colunas e fileiras do MapaLimpoServer 2x (com 6 studs de recuo interno das calçadas)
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
	{ id = 1, z1 = -206, z2 = -5, frontZ = 1 },   -- Olha para Av. dos Autonomistas (z = 40)
	{ id = 2, z1 = 85, z2 = 226, frontZ = -1 },   -- Olha para Av. dos Autonomistas (z = 40)
	{ id = 3, z1 = 294, z2 = 407, frontZ = -1 },  -- Olha para Av. Santo Antônio (z = 260)
}

-- Quarteirões com marcos especiais (não recebem prédios genéricos)
local specialBlocks = {
	["3,3"] = "Parque",     -- Parque de Osasco / Borboletário (já montado no MapaLimpoServer)
	["4,2"] = "Prefeitura", -- Paço Municipal / Prefeitura de Osasco
	["7,2"] = "Shopping",   -- Shopping de Osasco (Vila Yara / saída da Ponte Metálica)
}

-- Proteção matemática contra o Calçadão (mesmo CFrame do MapaLimpoServer 2x)
local calcadaoCF = CFrame.new(395, 0.75, 110) * CFrame.Angles(0, math.rad(-18), 0)
local CALCADAO_HALF_X = 24
local CALCADAO_HALF_Z = 146

local function overlapsCalcadao(cx, cz, sx, sz)
	local hx = sx / 2 + 5
	local hz = sz / 2 + 5
	local pts = {
		Vector3.new(cx, 0.75, cz),
		Vector3.new(cx - hx, 0.75, cz - hz),
		Vector3.new(cx + hx, 0.75, cz - hz),
		Vector3.new(cx - hx, 0.75, cz + hz),
		Vector3.new(cx + hx, 0.75, cz + hz),
	}
	for _, pt in ipairs(pts) do
		local loc = calcadaoCF:PointToObjectSpace(pt)
		if math.abs(loc.X) < CALCADAO_HALF_X and math.abs(loc.Z) < CALCADAO_HALF_Z then
			return true
		end
	end
	return false
end

local function makePart(name, size, pos, color, material, canCollide)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CFrame.new(pos)
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = canCollide == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = folder
	return p
end

local function addSignText(board, face, text)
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
	lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Parent = gui
end

local shopCatalog = {
	{ name = "DOGÃO DO ZÉ", color = Color3.fromRGB(220, 58, 48), awning = Color3.fromRGB(245, 195, 40) },
	{ name = "DOGÃO DA AUTONOMISTAS", color = Color3.fromRGB(208, 52, 42), awning = Color3.fromRGB(255, 222, 65) },
	{ name = "PADARIA PÃO QUENTINHO", color = Color3.fromRGB(215, 145, 55), awning = Color3.fromRGB(165, 90, 35) },
	{ name = "AÇAÍ DO KM 18", color = Color3.fromRGB(115, 45, 155), awning = Color3.fromRGB(150, 75, 195) },
	{ name = "PASTEL & CALDO DE CANA", color = Color3.fromRGB(235, 150, 35), awning = Color3.fromRGB(55, 160, 85) },
	{ name = "FARMÁCIA SÓ REMÉDIO", color = Color3.fromRGB(45, 155, 115), awning = Color3.fromRGB(235, 245, 240) },
	{ name = "BARBEARIA RÉGUA MÁXIMA", color = Color3.fromRGB(45, 75, 130), awning = Color3.fromRGB(205, 55, 65) },
	{ name = "MERCADINHO PREÇO BOM", color = Color3.fromRGB(50, 145, 70), awning = Color3.fromRGB(245, 200, 45) },
	{ name = "PIZZARIA FORNO TURBO", color = Color3.fromRGB(195, 50, 45), awning = Color3.fromRGB(55, 145, 65) },
	{ name = "LOJÃO TUDO POR 10", color = Color3.fromRGB(235, 115, 35), awning = Color3.fromRGB(50, 115, 215) },
	{ name = "CAFÉ DO CORRE", color = Color3.fromRGB(115, 72, 48), awning = Color3.fromRGB(230, 190, 135) },
	{ name = "SORVETERIA GELADÃO", color = Color3.fromRGB(65, 175, 225), awning = Color3.fromRGB(245, 120, 165) },
	{ name = "PET SHOP AU-AU OSASCO", color = Color3.fromRGB(55, 140, 205), awning = Color3.fromRGB(245, 185, 50) },
	{ name = "ACADEMIA SÓ AMANHÃ", color = Color3.fromRGB(55, 60, 72), awning = Color3.fromRGB(240, 110, 35) },
	{ name = "OFICINA DO TIO BETO", color = Color3.fromRGB(65, 85, 120), awning = Color3.fromRGB(235, 175, 40) },
	{ name = "LANCHONETE X-TUDO", color = Color3.fromRGB(205, 70, 40), awning = Color3.fromRGB(245, 210, 60) },
	{ name = "ÓTICA OLHO VIVO", color = Color3.fromRGB(45, 125, 185), awning = Color3.fromRGB(235, 240, 248) },
	{ name = "PAPELARIA NOTA 10", color = Color3.fromRGB(220, 80, 115), awning = Color3.fromRGB(250, 210, 65) },
	{ name = "AÇOUGUE BOI FELIZ", color = Color3.fromRGB(175, 45, 45), awning = Color3.fromRGB(245, 245, 245) },
	{ name = "QUITANDA DA VÓ", color = Color3.fromRGB(70, 160, 75), awning = Color3.fromRGB(240, 160, 45) },
	{ name = "GALERIA CENTRO OSASCO", color = Color3.fromRGB(55, 95, 175), awning = Color3.fromRGB(235, 185, 45) },
	{ name = "CHURRASCARIA BRASA BOA", color = Color3.fromRGB(155, 50, 35), awning = Color3.fromRGB(225, 145, 45) },
	{ name = "CASA DO BOLO FOFO", color = Color3.fromRGB(225, 115, 140), awning = Color3.fromRGB(250, 230, 195) },
	{ name = "AUTO PEÇAS AUTONOMISTAS", color = Color3.fromRGB(55, 75, 115), awning = Color3.fromRGB(235, 185, 40) },
	{ name = "RESTAURANTE PRATO CHEIO", color = Color3.fromRGB(195, 85, 35), awning = Color3.fromRGB(245, 215, 80) },
	{ name = "BANCA DO SEU JORGE", color = Color3.fromRGB(45, 130, 110), awning = Color3.fromRGB(240, 200, 60) },
}

local wallPalettes = {
	Color3.fromRGB(238, 226, 204),
	Color3.fromRGB(226, 232, 240),
	Color3.fromRGB(244, 216, 196),
	Color3.fromRGB(216, 234, 224),
	Color3.fromRGB(234, 220, 232),
	Color3.fromRGB(242, 232, 192),
	Color3.fromRGB(214, 218, 224),
	Color3.fromRGB(235, 205, 182),
}

local shopIndex = 0
local function nextShop()
	shopIndex = (shopIndex % #shopCatalog) + 1
	return shopCatalog[shopIndex]
end

local function buildBuilding(cx, cz, sx, sz, floors, frontDirZ)
	local baseY = 1.0
	local floorH = 11
	local groundH = 14
	local totalH = groundH + (floors - 1) * floorH

	local wallColor = wallPalettes[rng:NextInteger(1, #wallPalettes)]
	local trimColor = Color3.new(
		math.clamp(wallColor.R * 0.76, 0, 1),
		math.clamp(wallColor.G * 0.76, 0, 1),
		math.clamp(wallColor.B * 0.76, 0, 1)
	)
	local shop = nextShop()

	-- Corpo principal (colisão sólida)
	makePart("CorpoPredio", Vector3.new(sx, totalH, sz), Vector3.new(cx, baseY + totalH / 2, cz), wallColor, Enum.Material.SmoothPlastic, true)
	makePart("Platibanda", Vector3.new(sx + 1.0, 1.8, sz + 1.0), Vector3.new(cx, baseY + totalH + 0.9, cz), trimColor, Enum.Material.Concrete, false)

	-- Caixa d'água / casa de máquinas no topo (visual bem brasileiro / Osasco!)
	if floors >= 4 then
		makePart(
			"CaixaDagua",
			Vector3.new(math.min(sx * 0.35, 16), 8, math.min(sz * 0.35, 14)),
			Vector3.new(cx + rng:NextInteger(-5, 5), baseY + totalH + 5.5, cz),
			trimColor,
			Enum.Material.Concrete,
			false
		)
	end

	local frontZ = cz + frontDirZ * (sz / 2)
	local backZ = cz - frontDirZ * (sz / 2)
	local frontFace = frontDirZ > 0 and Enum.NormalId.Back or Enum.NormalId.Front

	-- Térreo comercial: vitrine + porta + toldo + letreiro
	local vitrineW = math.clamp(sx * 0.56, 10, sx - 8)
	local doorW = 4.6
	makePart("Vitrine", Vector3.new(vitrineW, 7.6, 0.5), Vector3.new(cx - doorW / 2 - 1, baseY + 4.6, frontZ + frontDirZ * 0.25), Color3.fromRGB(108, 182, 224), Enum.Material.Glass, false)
	makePart("Porta", Vector3.new(doorW, 8.2, 0.5), Vector3.new(cx + vitrineW / 2 + 1, baseY + 4.1, frontZ + frontDirZ * 0.25), Color3.fromRGB(62, 68, 82), Enum.Material.Metal, false)

	local awningW = math.clamp(sx - 3, 12, sx)
	local awningDepth = 2.8
	local awning = Instance.new("Part")
	awning.Name = "Toldo"
	awning.Size = Vector3.new(awningW, 0.75, awningDepth)
	awning.CFrame = CFrame.new(cx, baseY + 10.0, frontZ + frontDirZ * (awningDepth / 2)) * CFrame.Angles(math.rad(frontDirZ * 14), 0, 0)
	awning.Color = shop.awning
	awning.Material = Enum.Material.SmoothPlastic
	awning.Anchored = true
	awning.CanCollide = false
	awning.TopSurface = Enum.SurfaceType.Smooth
	awning.BottomSurface = Enum.SurfaceType.Smooth
	awning.Parent = folder

	local signW = math.clamp(sx - 4, 14, 42)
	local signBoard = makePart("Letreiro", Vector3.new(signW, 3.8, 0.65), Vector3.new(cx, baseY + 12.8, frontZ + frontDirZ * 0.35), shop.color, Enum.Material.SmoothPlastic, false)
	addSignText(signBoard, frontFace, shop.name)

	-- Andares superiores otimizados (faixas de janela + sacadas + ar-condicionado)
	local winW = math.max(sx - 8, 10)
	local hasBalcony = floors >= 3 and rng:NextNumber() < 0.65
	local step = floors >= 7 and 2 or 1 -- prédios muito altos agrupam janelas de 2 em 2 para manter 60 FPS

	for f = 2, floors, step do
		local fy = baseY + groundH + (f - 2) * floorH + 5.5
		local winH = step == 2 and 6.2 or 4.4

		makePart("Janela", Vector3.new(winW, winH, 0.4), Vector3.new(cx, fy, frontZ + frontDirZ * 0.2), Color3.fromRGB(64, 96, 134), Enum.Material.Glass, false)
		makePart("Janela", Vector3.new(winW, winH, 0.4), Vector3.new(cx, fy, backZ - frontDirZ * 0.2), Color3.fromRGB(64, 96, 134), Enum.Material.Glass, false)

		if hasBalcony and (f % 2 == 0) then
			local balcW = math.clamp(sx * 0.44, 10, 22)
			makePart("Sacada", Vector3.new(balcW, 2.3, 2.2), Vector3.new(cx, fy - 2.6, frontZ + frontDirZ * 1.1), trimColor, Enum.Material.Concrete, false)
		end

		if f == 2 or f == 4 then
			local sideSign = (f % 2 == 0) and 1 or -1
			makePart("ArCondicionado", Vector3.new(1.4, 1.9, 2.8), Vector3.new(cx + sideSign * (sx / 2 + 0.7), fy - 1.2, cz + frontDirZ * (sz * 0.2)), Color3.fromRGB(235, 238, 242), Enum.Material.Metal, false)
		end
	end
end

-- Altura realista por bairro de Osasco
local function pickFloors(district, rowId)
	local onAutonomistas = (rowId == 1 or rowId == 2)
	if district == "Centro" then
		return onAutonomistas and rng:NextInteger(4, 9) or rng:NextInteger(3, 6)
	elseif district == "VilaYara" then
		return onAutonomistas and rng:NextInteger(5, 10) or rng:NextInteger(4, 8)
	elseif district == "BelaVista" then
		return onAutonomistas and rng:NextInteger(3, 7) or rng:NextInteger(2, 5)
	else -- Km 18
		return onAutonomistas and rng:NextInteger(2, 4) or rng:NextInteger(1, 3)
	end
end

local buildingCount = 0

for _, col in ipairs(colDefs) do
	local availW = col.x2 - col.x1
	for _, row in ipairs(rowDefs) do
		local key = string.format("%d,%d", col.id, row.id)
		local special = specialBlocks[key]

		if not special then
			local availD = row.z2 - row.z1
			local cz = (row.z1 + row.z2) / 2
			local gapX = 10
			local gapZ = 10

			-- Em quarteirões fundos (fileiras 1 e 2), cria duas fileiras de prédios (frente para Autonomistas + fundos)
			if availD >= 135 then
				local frontD = math.floor((availD - gapZ) * 0.48)
				local backD = availD - gapZ - frontD
				local frontCz = row.frontZ > 0 and (row.z2 - frontD / 2) or (row.z1 + frontD / 2)
				local backCz = row.frontZ > 0 and (row.z1 + backD / 2) or (row.z2 - backD / 2)

				local colsCount = 3
				local w = (availW - gapX * (colsCount - 1)) / colsCount
				for i = 0, colsCount - 1 do
					local cx = col.x1 + w / 2 + i * (w + gapX)
					if not overlapsCalcadao(cx, frontCz, w, frontD) then
						buildBuilding(cx, frontCz, w, frontD - rng:NextInteger(0, 8), pickFloors(col.district, row.id), row.frontZ)
						buildingCount += 1
					end
					if not overlapsCalcadao(cx, backCz, w, backD) then
						buildBuilding(cx, backCz, w, backD - rng:NextInteger(0, 8), pickFloors(col.district, 3), -row.frontZ)
						buildingCount += 1
					end
				end
			else
				-- Fileira sul (mais estreita): 3 prédios lado a lado
				local colsCount = 3
				local w = (availW - gapX * (colsCount - 1)) / colsCount
				for i = 0, colsCount - 1 do
					local cx = col.x1 + w / 2 + i * (w + gapX)
					local d = availD - rng:NextInteger(4, 12)
					if not overlapsCalcadao(cx, cz, w, d) then
						buildBuilding(cx, cz, w, d, pickFloors(col.district, row.id), row.frontZ)
						buildingCount += 1
					end
				end
			end
		elseif special == "Prefeitura" then
			-- Paço Municipal / Prefeitura de Osasco (-60, 155)
			local cx, cz = -60, 165
			makePart("PracaPrefeitura", Vector3.new(200, 1.2, 130), Vector3.new(-60, 0.7, 155.5), Color3.fromRGB(218, 214, 202), Enum.Material.Concrete, true)
			makePart("CorpoPrefeitura", Vector3.new(130, 32, 58), Vector3.new(cx, 17, cz), Color3.fromRGB(238, 240, 244), Enum.Material.Concrete, true)
			makePart("VidroPrefeitura", Vector3.new(112, 20, 1), Vector3.new(cx, 17, cz - 29.3), Color3.fromRGB(85, 165, 220), Enum.Material.Glass, false)
			makePart("MarquisePrefeitura", Vector3.new(72, 2, 10), Vector3.new(cx, 9, cz - 34), Color3.fromRGB(45, 95, 175), Enum.Material.Metal, false)
			local pSign = makePart("LetreiroPrefeitura", Vector3.new(70, 5.5, 1), Vector3.new(cx, 29, cz - 29.6), Color3.fromRGB(35, 85, 165), Enum.Material.SmoothPlastic, false)
			addSignText(pSign, Enum.NormalId.Front, "PREFEITURA DE OSASCO")
			makePart("EspelhoDagua", Vector3.new(54, 0.6, 18), Vector3.new(cx, 1.4, 104), Color3.fromRGB(70, 175, 228), Enum.Material.Glass, false)
			buildingCount += 1
		elseif special == "Shopping" then
			-- Shopping de Osasco (Vila Yara / saída da Ponte Metálica — estilo Shopping União)
			local cx, cz = 770, 162
			makePart("CorpoShopping", Vector3.new(195, 34, 96), Vector3.new(cx, 18, cz), Color3.fromRGB(240, 242, 246), Enum.Material.SmoothPlastic, true)
			makePart("PlatibandaShopping", Vector3.new(199, 3, 100), Vector3.new(cx, 36.5, cz), Color3.fromRGB(40, 92, 182), Enum.Material.Metal, false)
			makePart("FachadaVidroShopping", Vector3.new(150, 20, 1), Vector3.new(cx, 14, cz - 48.3), Color3.fromRGB(100, 182, 232), Enum.Material.Glass, false)
			makePart("MarquiseShopping", Vector3.new(96, 1.8, 10), Vector3.new(cx, 11, cz - 53), Color3.fromRGB(238, 155, 35), Enum.Material.Metal, false)
			local sSign = makePart("LetreiroShopping", Vector3.new(88, 6.5, 1), Vector3.new(cx, 29.5, cz - 48.8), Color3.fromRGB(38, 92, 195), Enum.Material.SmoothPlastic, false)
			addSignText(sSign, Enum.NormalId.Front, "SHOPPING DE OSASCO")
			buildingCount += 1
		end
	end
end

print("Corre Maluco: predios 2x prontos (" .. tostring(buildingCount) .. " construcoes)")
