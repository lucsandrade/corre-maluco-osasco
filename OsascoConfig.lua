-- Corre Maluco Osasco V4 — Configuração Compartilhada (ModuleScript)
-- Colar em: ReplicatedStorage > ModuleScript (nome exato: OsascoConfig)
-- Fonte única de verdade para veículos, skins, upgrades, pontos de Osasco, desafios, vias e HUD responsiva.

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")

local OsascoConfig = {}

-- 0. Assets gratuitos validados da Creator Store (Áudio + Textura de Asfalto)
OsascoConfig.SOUNDS = {
	MotorLoop = "rbxassetid://80317022777602",
	DriftSkid = "rbxassetid://9120399077",
	Buzina = "rbxassetid://127513531122725",
	TurboBoost = "rbxassetid://94512269839771",
	Impacto = "rbxassetid://129190394997533",
	SirenePatrulha = "rbxassetid://9117810961",
	FlashRadar = "rbxassetid://17208312548",
	DinheiroCash = "rbxassetid://1319346243",
	MoedaPickup = "rbxassetid://93529351909119",
	RadioOsasco = "rbxassetid://9047766540",
}

OsascoConfig.TEXTURES = {
	-- Enum.Material.Asphalt nativo usado diretamente (sem Decal ID incompatível com Texture)
	asphalt = nil,
}

function OsascoConfig.PlaySFX(soundKey, volume, pitch)
	if workspace:GetAttribute("OsascoAudioMode") == "MUDO" then
		return
	end
	local audioFolder = ReplicatedStorage:FindFirstChild("OsascoAudio")
	local tpl = audioFolder and audioFolder:FindFirstChild(soundKey)
	local sfx
	if tpl and tpl:IsA("Sound") then
		sfx = tpl:Clone()
	elseif OsascoConfig.SOUNDS[soundKey] then
		sfx = Instance.new("Sound")
		sfx.SoundId = OsascoConfig.SOUNDS[soundKey]
	else
		return
	end
	sfx.Name = "SFX_" .. tostring(soundKey)
	sfx.Looped = false
	sfx.Volume = math.clamp(tonumber(volume) or 0.4, 0, 1)
	sfx.PlaybackSpeed = math.clamp(tonumber(pitch) or 1.0, 0.4, 2.5)
	sfx.Parent = SoundService
	sfx:Play()
	sfx.Ended:Connect(function()
		if sfx.Parent then
			sfx:Destroy()
		end
	end)
	Debris:AddItem(sfx, 8)
end

-- 1. Grade de vias, limites físicos e Delegacia do mapa expandido V5 (Osasco + Castello Branco + Zona Norte)
OsascoConfig.ROAD_GRID = {
	horizontalZ = { -1180, -960, -700, -240, 40, 260, 440 },
	verticalX = { -760, -480, -200, 80, 340, 620, 920, 1180 },
	bounds = {
		minX = -1200,
		maxX = 1340,
		minZ = -1240,
		maxZ = 520,
	},
}

OsascoConfig.MAP_LIMITS = {
	minX = -1170,
	maxX = 1310,
	minZ = -1215,
	maxZ = 495,
}

OsascoConfig.JAIL = {
	cellPos = Vector3.new(-76, 4.2, -318),
	releasePos = Vector3.new(-120, 3.5, -284),
	carPos = Vector3.new(-145, 4.2, -252),
	triggerPos = Vector3.new(-120, 3.0, -296),
	bailCost = 60,
}

-- 2. Os 5 veículos oficiais (IDs preservados para retrocompatibilidade do DataStore)
OsascoConfig.VEHICLES = {
	{
		id = "taxi",
		name = "🚕 Táxi Clássico",
		desc = "Equilibrado e confiável",
		price = 0,
		color = Color3.fromRGB(248, 198, 28),
		specs = { maxSpeed = 72, reverse = 32, accel = 72, turn = 2.25, driftTurn = 3.10, boost = 14, jumpMult = 1.05 },
	},
	{
		id = "moto",
		name = "🛵 Moto Dogão Express",
		desc = "Super ágil no trânsito!",
		price = 150,
		color = Color3.fromRGB(220, 48, 42),
		specs = { maxSpeed = 82, reverse = 26, accel = 94, turn = 2.85, driftTurn = 3.70, boost = 16, jumpMult = 1.15 },
	},
	{
		id = "esportivo",
		name = "🏎️ Esportivo Autonomistas",
		desc = "Mais rápido + drift turbo!",
		price = 320,
		color = Color3.fromRGB(38, 125, 230),
		specs = { maxSpeed = 96, reverse = 38, accel = 102, turn = 2.55, driftTurn = 3.55, boost = 20, jumpMult = 1.12 },
	},
	{
		id = "camionete",
		name = "🚙 4x4 Ponte Metálica",
		desc = "Alta, forte e salta longe!",
		price = 480,
		color = Color3.fromRGB(58, 165, 88),
		specs = { maxSpeed = 84, reverse = 35, accel = 82, turn = 2.20, driftTurn = 3.00, boost = 16, jumpMult = 1.28 },
	},
	{
		id = "onibus",
		name = "🚌 Ônibus de Osasco",
		desc = "Gigante e hilário!",
		price = 650,
		color = Color3.fromRGB(235, 240, 248),
		specs = { maxSpeed = 66, reverse = 26, accel = 56, turn = 1.80, driftTurn = 2.35, boost = 12, jumpMult = 0.85 },
	},
}

OsascoConfig.VEHICLE_BY_ID = {}
for _, v in ipairs(OsascoConfig.VEHICLES) do
	OsascoConfig.VEHICLE_BY_ID[v.id] = v
end

-- 3. Skins (6 originais preservadas + 2 de conquista/progressão)
OsascoConfig.SKINS = {
	{
		id = "classico",
		name = "Táxi Clássico Osasco",
		price = 0,
		primary = Color3.fromRGB(248, 198, 28),
		accent = Color3.fromRGB(25, 27, 32),
		material = Enum.Material.SmoothPlastic,
		signText = "CORRE MALUCO",
		signColor = Color3.fromRGB(255, 232, 95),
		plate = "OSA-18",
		underglow = nil,
	},
	{
		id = "dogao",
		name = "Dogão Turbo",
		price = 80,
		primary = Color3.fromRGB(215, 48, 42),
		accent = Color3.fromRGB(252, 210, 45),
		material = Enum.Material.SmoothPlastic,
		signText = "DOGÃO TURBO",
		signColor = Color3.fromRGB(255, 215, 50),
		plate = "DOG-01",
		underglow = nil,
	},
	{
		id = "ponte",
		name = "Ponte Metálica Gold",
		price = 160,
		primary = Color3.fromRGB(240, 185, 35),
		accent = Color3.fromRGB(58, 64, 74),
		material = Enum.Material.Metal,
		signText = "PONTE GOLD",
		signColor = Color3.fromRGB(255, 225, 80),
		plate = "PNT-90",
		underglow = Color3.fromRGB(255, 200, 40),
	},
	{
		id = "autonomistas",
		name = "Expresso Autonomistas",
		price = 260,
		primary = Color3.fromRGB(38, 118, 225),
		accent = Color3.fromRGB(240, 244, 250),
		material = Enum.Material.Metal,
		signText = "EXPRESSO OSA",
		signColor = Color3.fromRGB(115, 215, 255),
		plate = "AUT-60",
		underglow = Color3.fromRGB(60, 175, 255),
	},
	{
		id = "acai",
		name = "Açaí do Km 18",
		price = 400,
		primary = Color3.fromRGB(118, 42, 168),
		accent = Color3.fromRGB(215, 115, 255),
		material = Enum.Material.Metal,
		signText = "AÇAÍ KM 18",
		signColor = Color3.fromRGB(220, 130, 255),
		plate = "KM-018",
		underglow = Color3.fromRGB(185, 75, 255),
	},
	{
		id = "lenda",
		name = "Lenda de Osasco VIP",
		price = 650,
		primary = Color3.fromRGB(24, 26, 32),
		accent = Color3.fromRGB(255, 205, 45),
		material = Enum.Material.Metal,
		signText = "LENDA OSASCO",
		signColor = Color3.fromRGB(255, 215, 55),
		plate = "LENDA",
		underglow = Color3.fromRGB(255, 205, 45),
	},
	{
		id = "dogao_supremo",
		name = "Rei do Dogão",
		price = 450,
		unlockChallenge = "dogao15",
		primary = Color3.fromRGB(225, 42, 42),
		accent = Color3.fromRGB(255, 210, 45),
		material = Enum.Material.Metal,
		signText = "REI DO DOGÃO",
		signColor = Color3.fromRGB(255, 220, 70),
		plate = "DOG-15",
		underglow = Color3.fromRGB(255, 175, 40),
	},
	{
		id = "patrulha_ouro",
		name = "Fugitivo de Osasco",
		price = 520,
		unlockChallenge = "fuga3",
		primary = Color3.fromRGB(22, 34, 62),
		accent = Color3.fromRGB(255, 208, 52),
		material = Enum.Material.Metal,
		signText = "FUGITIVO OSA",
		signColor = Color3.fromRGB(95, 210, 255),
		plate = "FUGA-3",
		underglow = Color3.fromRGB(65, 195, 255),
	},
}

OsascoConfig.SKIN_BY_ID = {}
for _, sk in ipairs(OsascoConfig.SKINS) do
	OsascoConfig.SKIN_BY_ID[sk.id] = sk
end

-- 4. Trilhas de upgrade por veículo (níveis 0..3)
OsascoConfig.UPGRADES = {
	{
		id = "motor",
		name = "⚡ Motor",
		desc = "+6% Vel. Máx e +8% Aceleração/nv",
		prices = { 90, 180, 320 },
	},
	{
		id = "turbo",
		name = "🔥 Turbo Drift",
		desc = "+18% Turbo e +12% Carga/nv",
		prices = { 80, 160, 280 },
	},
	{
		id = "grip",
		name = "🛞 Pneus & Freio",
		desc = "+8% Curva e +10% Aderência/nv",
		prices = { 75, 150, 260 },
	},
}

OsascoConfig.UPGRADE_BY_ID = {}
for _, u in ipairs(OsascoConfig.UPGRADES) do
	OsascoConfig.UPGRADE_BY_ID[u.id] = u
end

function OsascoConfig.ComputeVehicleSpecs(vehicleId, upgradeLevels)
	local def = OsascoConfig.VEHICLE_BY_ID[vehicleId] or OsascoConfig.VEHICLES[1]
	local base = def.specs
	local lv = type(upgradeLevels) == "table" and upgradeLevels or {}
	local motorLv = math.clamp(math.floor(tonumber(lv.motor) or 0), 0, 3)
	local turboLv = math.clamp(math.floor(tonumber(lv.turbo) or 0), 0, 3)
	local gripLv = math.clamp(math.floor(tonumber(lv.grip) or 0), 0, 3)

	return {
		maxSpeed = math.floor(base.maxSpeed * (1 + motorLv * 0.06) + 0.5),
		reverse = math.floor(base.reverse * (1 + motorLv * 0.05) + 0.5),
		accel = math.floor(base.accel * (1 + motorLv * 0.08) + 0.5),
		turn = base.turn * (1 + gripLv * 0.08),
		driftTurn = base.driftTurn * (1 + gripLv * 0.08),
		boost = math.floor(base.boost * (1 + turboLv * 0.18) + 0.5),
		jumpMult = base.jumpMult or 1.0,
		driftChargeMult = 1 + turboLv * 0.12,
		gripMult = 1 + gripLv * 0.10,
	}
end

-- 5. Os 20 pontos oficiais de Osasco (14 originais + 6 Castello Branco / Zona Norte)
OsascoConfig.LOCATIONS = {
	{ name = "Km 18 (Av. dos Autonomistas)", pos = Vector3.new(-720, 1.0, 66) },
	{ name = "Estação Cmte. Sampaio (Km 18)", pos = Vector3.new(-760, 1.0, -258) },
	{ name = "Quitaúna (Autonomistas Oeste)", pos = Vector3.new(-980, 1.0, 14) },
	{ name = "Jardim das Flores", pos = Vector3.new(-440, 1.0, 14) },
	{ name = "Parque de Osasco / Borboletário", pos = Vector3.new(-340, 1.0, 276) },
	{ name = "Prefeitura de Osasco (Bela Vista)", pos = Vector3.new(-60, 1.0, 66) },
	{ name = "Av. Santo Antônio (Bela Vista)", pos = Vector3.new(-160, 1.0, 244) },
	{ name = "Centro — Av. Primitiva Vianco", pos = Vector3.new(115, 1.0, 14) },
	{ name = "Calçadão de Osasco (Rua Antônio Agu)", pos = Vector3.new(480, 1.0, 66) },
	{ name = "Estação Osasco (Linhas 8 & 9)", pos = Vector3.new(340, 1.0, -258) },
	{ name = "Rodoviária de Osasco", pos = Vector3.new(545, 1.0, -258) },
	{ name = "Shopping de Osasco (Vila Yara)", pos = Vector3.new(770, 1.0, 66) },
	{ name = "Estação Presidente Altino", pos = Vector3.new(920, 1.0, -258) },
	{ name = "Vila Yara Sul", pos = Vector3.new(960, 1.0, 244) },
	{ name = "Rod. Castello Branco — Acesso Km 18", pos = Vector3.new(-480, 1.0, -736) },
	{ name = "Parque do Bonfim (Zona Norte)", pos = Vector3.new(-340, 1.0, -934) },
	{ name = "Rod. Castello Branco — Centro / Bonfim", pos = Vector3.new(80, 1.0, -736) },
	{ name = "Arena Osasco (Rochdale)", pos = Vector3.new(210, 1.0, -986) },
	{ name = "Atacadão da Zona Norte (Rocha)", pos = Vector3.new(770, 1.0, -934) },
	{ name = "Rochdale / Mutinga (Zona Norte)", pos = Vector3.new(-620, 1.0, -1158) },
}

-- 6. Desafios persistentes (8 anteriores preservados + 4 novos)
OsascoConfig.CHALLENGES = {
	{ id = "corrida1", title = "Primeiro Corre (1 corrida)", goal = 1, reward = 30 },
	{ id = "dogao5", title = "Caçador de Dogão (5 Dogões)", goal = 5, reward = 50 },
	{ id = "ponte", title = "Cruzar a Ponte Metálica", goal = 1, reward = 40 },
	{ id = "salto2", title = "Piloto Acrobata (2 saltos)", goal = 2, reward = 45 },
	{ id = "corrida10", title = "Taxista Raiz (10 corridas)", goal = 10, reward = 110 },
	{ id = "combo4", title = "Mestre do Combo (Combo x4)", goal = 4, reward = 85 },
	{ id = "fuga3", title = "Despista Patrulha (3 fugas)", goal = 3, reward = 120 },
	{ id = "dogao15", title = "Rei do Dogão (15 Dogões)", goal = 15, reward = 140 },
	{ id = "drift5", title = "Rei do Drift (5 turbos)", goal = 5, reward = 65 },
	{ id = "vip3", title = "Motorista VIP (3 corridas VIP)", goal = 3, reward = 95 },
	{ id = "ring5", title = "Caçador de Anéis (5 portais)", goal = 5, reward = 70 },
	{ id = "speed1", title = "Pé na Tábua (100+ km/h)", goal = 1, reward = 55 },
}

OsascoConfig.CHALLENGE_BY_ID = {}
for _, ch in ipairs(OsascoConfig.CHALLENGES) do
	OsascoConfig.CHALLENGE_BY_ID[ch.id] = ch
end

-- 7. Utilitário compartilhado de HUD responsiva (PC + Celular), sem duplicar código nem vazar conexões
function OsascoConfig.SetupResponsiveHUD(targetGui, options)
	local opts = type(options) == "table" and options or {}
	local uiScale = targetGui:FindFirstChildOfClass("UIScale")
	if not uiScale then
		uiScale = Instance.new("UIScale")
		uiScale.Parent = targetGui
	end

	local camConn = nil
	local function refreshScale()
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local minS = opts.minScale or 0.62
		local maxS = opts.maxScale or 1.05
		uiScale.Scale = math.clamp(math.min(vp.X / 1280, vp.Y / 720), minS, maxS)
	end

	local function bindCamera()
		if camConn then
			camConn:Disconnect()
			camConn = nil
		end
		local cam = workspace.CurrentCamera
		if cam then
			refreshScale()
			camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(refreshScale)
		end
	end

	bindCamera()
	local wsConn = workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)
	targetGui.Destroying:Connect(function()
		if camConn then
			camConn:Disconnect()
			camConn = nil
		end
		if wsConn then
			wsConn:Disconnect()
			wsConn = nil
		end
	end)

	if opts.applyStrokes ~= false then
		local strokeColor = opts.strokeColor or Color3.fromRGB(255, 210, 65)
		for _, child in ipairs(targetGui:GetChildren()) do
			if (child:IsA("Frame") or child:IsA("TextButton") or child:IsA("TextLabel")) and child.BackgroundTransparency < 0.8 then
				if not child:GetAttribute("NoAutoStroke") and not child:FindFirstChildOfClass("UIStroke") then
					local st = Instance.new("UIStroke")
					st.Thickness = 2
					st.Transparency = 0.35
					st.Color = strokeColor
					st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					st.Parent = child
				end
			end
		end
	end

	if opts.isMiniMapGui and UserInputService.TouchEnabled then
		local mm = targetGui:FindFirstChild("MinimapaOsasco")
		if mm then
			mm.Position = UDim2.new(0, 12, 0.30, 0)
		end
	end

	return uiScale
end

return OsascoConfig
