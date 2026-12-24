-- Corre Maluco Osasco — Etapa 6: Pedestres nas Calçadas e no Calçadão
-- Colar em: ServerScriptService > Script (nome sugerido: PedestresServer)
-- Pedestres estilizados andando exclusivamente pelas calçadas da Av. dos Autonomistas,
-- Calçadão de Osasco (Rua Antônio Agu), Largo da Estação/Rodoviária e Parque de Osasco,
-- sem jamais atravessar prédios ou invadir a pista.

local Workspace = game:GetService("Workspace")

local FOLDER_NAME = "PedestresOsasco"
local oldFolder = Workspace:FindFirstChild(FOLDER_NAME)
if oldFolder then
	oldFolder:Destroy()
end

local pedFolder = Instance.new("Folder")
pedFolder.Name = FOLDER_NAME
pedFolder.Parent = Workspace

local rng = Random.new(202606)

local shirtColors = {
	Color3.fromRGB(225, 70, 60),
	Color3.fromRGB(52, 132, 215),
	Color3.fromRGB(62, 175, 88),
	Color3.fromRGB(240, 185, 45),
	Color3.fromRGB(160, 82, 205),
	Color3.fromRGB(235, 115, 45),
	Color3.fromRGB(235, 95, 155),
	Color3.fromRGB(240, 242, 246),
}

local pantsColors = {
	Color3.fromRGB(45, 62, 95),
	Color3.fromRGB(38, 40, 46),
	Color3.fromRGB(85, 72, 58),
	Color3.fromRGB(62, 78, 108),
}

local skinColors = {
	Color3.fromRGB(240, 200, 165),
	Color3.fromRGB(215, 165, 125),
	Color3.fromRGB(165, 112, 78),
	Color3.fromRGB(115, 74, 48),
}

local function createPedestrian(index, startPos)
	local model = Instance.new("Model")
	model.Name = "Pedestre_" .. tostring(index)
	model.Parent = pedFolder

	local shirt = shirtColors[rng:NextInteger(1, #shirtColors)]
	local pants = pantsColors[rng:NextInteger(1, #pantsColors)]
	local skin = skinColors[rng:NextInteger(1, #skinColors)]

	local function part(name, size, relPos, col)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size
		p.CFrame = CFrame.new(startPos + relPos)
		p.Color = col
		p.Material = Enum.Material.SmoothPlastic
		p.Anchored = true
		p.CanCollide = false
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		p.Parent = model
		return p
	end

	local torso = part("Torso", Vector3.new(2.0, 2.2, 1.0), Vector3.new(0, 3.2, 0), shirt)
	model.PrimaryPart = torso
	part("Pernas", Vector3.new(1.7, 2.2, 0.9), Vector3.new(0, 1.1, 0), pants)
	part("Cabeca", Vector3.new(1.35, 1.35, 1.35), Vector3.new(0, 5.05, 0), skin)
	part("BracoE", Vector3.new(0.6, 1.9, 0.6), Vector3.new(-1.35, 3.15, 0), shirt)
	part("BracoD", Vector3.new(0.6, 1.9, 0.6), Vector3.new(1.35, 3.15, 0), shirt)

	return model
end

-- Cada pedestre caminha em linha reta segura entre pointA e pointB (ida e volta)
local peds = {}
local pedIdx = 0

local function addWalker(pointA, pointB, speed)
	pedIdx += 1
	local t = rng:NextNumber(0.05, 0.95)
	local dir = rng:NextNumber() < 0.5 and 1 or -1
	local startPos = pointA:Lerp(pointB, t)
	local model = createPedestrian(pedIdx, startPos)
	local dist = math.max((pointB - pointA).Magnitude, 1)
	table.insert(peds, {
		model = model,
		a = pointA,
		b = pointB,
		t = t,
		dir = dir,
		rate = speed / dist,
		phase = rng:NextNumber(0, math.pi * 2),
	})
end

-- 1. Calçadas da Av. dos Autonomistas (z = 7.5 norte e z = 72.5 sul, entre quarteirões)
local autonomistasSpans = {
	{ -990, -805 }, -- Quitaúna / Km 18 Oeste
	{ -715, -525 }, -- Km 18
	{ -435, -245 }, -- Jardim das Flores
	{ -155, 35 },   -- Bela Vista / Prefeitura
	{ 125, 295 },   -- Centro Oeste
	{ 665, 875 },   -- Vila Yara / Shopping
	{ 965, 1135 },  -- Vila Yara Leste
}

for _, span in ipairs(autonomistasSpans) do
	addWalker(Vector3.new(span[1], 0.85, 7.5), Vector3.new(span[2], 0.85, 7.5), rng:NextNumber(8, 12))
	addWalker(Vector3.new(span[1], 0.85, 72.5), Vector3.new(span[2], 0.85, 72.5), rng:NextNumber(8, 12))
end

-- 2. Calçadão de Osasco (Rua Antônio Agu — diagonal -18°, 8 pedestres passeando)
local calcCF = CFrame.new(395, 1.35, 110) * CFrame.Angles(0, math.rad(-18), 0)
local calcLanes = { -12, -6, 0, 6, 12, -9, 3, 10 }
for _, lx in ipairs(calcLanes) do
	local pA = (calcCF * CFrame.new(lx, 0, -112)).Position
	local pB = (calcCF * CFrame.new(lx, 0, 112)).Position
	addWalker(pA, pB, rng:NextNumber(7.5, 11.5))
end

-- 3. Largo da Estação Osasco e Rodoviária (calçada norte z = -262.5)
addWalker(Vector3.new(265, 0.85, -262.5), Vector3.new(415, 0.85, -262.5), 9.5)
addWalker(Vector3.new(275, 0.85, -265.0), Vector3.new(405, 0.85, -265.0), 8.5)
addWalker(Vector3.new(485, 0.85, -262.5), Vector3.new(605, 0.85, -262.5), 9.0)

-- 4. Parque de Osasco / Borboletário (pista de caminhada z = 308)
addWalker(Vector3.new(-425, 1.5, 308), Vector3.new(-255, 1.5, 308), 11.0)
addWalker(Vector3.new(-420, 1.5, 311), Vector3.new(-260, 1.5, 311), 8.5)

-- Loop único leve (20 FPS) para movimentar todos os pedestres com passinho animado
task.spawn(function()
	local elapsed = 0
	while pedFolder.Parent do
		local dt = task.wait(0.05)
		elapsed += dt
		for _, ped in ipairs(peds) do
			if ped.model.Parent then
				ped.t += ped.dir * ped.rate * dt
				if ped.t >= 1 then
					ped.t = 1
					ped.dir = -1
				elseif ped.t <= 0 then
					ped.t = 0
					ped.dir = 1
				end

				local pos = ped.a:Lerp(ped.b, ped.t)
				local target = ped.dir > 0 and ped.b or ped.a
				local bob = math.abs(math.sin(elapsed * 7 + ped.phase)) * 0.35
				local rootPos = Vector3.new(pos.X, pos.Y + 3.2 + bob, pos.Z)
				local lookPos = Vector3.new(target.X, rootPos.Y, target.Z)
				ped.model:PivotTo(CFrame.lookAt(rootPos, lookPos))
			end
		end
	end
end)

print("Corre Maluco: pedestres prontos (" .. tostring(#peds) .. " pedestres)")
