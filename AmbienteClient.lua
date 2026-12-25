-- Corre Maluco Osasco V4 — Pedestres Locais + Seletor de Qualidade Gráfica (Client)
-- Colar em: StarterPlayer > StarterPlayerScripts > LocalScript (nome sugerido: AmbienteClient)
-- Anima 27 pedestres localmente (zero lag de rede!) e oferece modo ALTO / MÉDIO / BAIXO.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local UserInputService = game:GetService("UserInputService")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local FOLDER_NAME = "PedestresOsasco_Local"
local oldFolder = Workspace:FindFirstChild(FOLDER_NAME)
if oldFolder then
	oldFolder:Destroy()
end
local pedFolder = Instance.new("Folder")
pedFolder.Name = FOLDER_NAME
pedFolder.Parent = Workspace

local oldGui = playerGui:FindFirstChild("CorreMalucoQualidadeHUD")
if oldGui then
	oldGui:Destroy()
end

-- 1. Pedestres locais (corredor central do Calçadão corrigido: livre de barracas e colunas!)
local rng = Random.new(202606)

local shirtColors = {
	Color3.fromRGB(225, 70, 60), Color3.fromRGB(52, 132, 215), Color3.fromRGB(62, 175, 88),
	Color3.fromRGB(240, 185, 45), Color3.fromRGB(160, 82, 205), Color3.fromRGB(235, 115, 45),
	Color3.fromRGB(235, 95, 155), Color3.fromRGB(240, 242, 246),
}
local pantsColors = {
	Color3.fromRGB(45, 62, 95), Color3.fromRGB(38, 40, 46), Color3.fromRGB(85, 72, 58), Color3.fromRGB(62, 78, 108),
}
local skinColors = {
	Color3.fromRGB(240, 200, 165), Color3.fromRGB(215, 165, 125), Color3.fromRGB(165, 112, 78), Color3.fromRGB(115, 74, 48),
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
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = false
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
		index = pedIdx,
		model = model,
		a = pointA,
		b = pointB,
		t = t,
		dir = dir,
		rate = speed / dist,
		phase = rng:NextNumber(0, math.pi * 2),
		visible = true,
	})
end

-- 33 pedestres locais nos pontos reais de Osasco (Calçadão, Parque Ecológico, Catedral, Largo e Autonomistas)
for _, lx in ipairs({ -7.5, -4.0, -1.8, 1.8, 4.0, 7.5, -5.8, 5.8 }) do
	addWalker(Vector3.new(560 + lx, 1.15, -138), Vector3.new(560 + lx, 1.15, -72), rng:NextNumber(7.5, 11.0))
end
for _, span in ipairs({
	{ Vector3.new(-740, 1.0, -286), Vector3.new(-350, 1.0, -214) },
	{ Vector3.new(-290, 1.0, -208), Vector3.new(80, 1.0, -166) },
	{ Vector3.new(135, 1.0, -162), Vector3.new(455, 1.0, -86) },
	{ Vector3.new(505, 1.0, -82), Vector3.new(700, 1.0, 148) },
	{ Vector3.new(745, 1.0, 152), Vector3.new(955, 1.0, 405) },
}) do
	addWalker(span[1], span[2], rng:NextNumber(8.2, 11.5))
	addWalker(span[1] + Vector3.new(0, 0, -64), span[2] + Vector3.new(0, 0, -64), rng:NextNumber(8.2, 11.5))
end
-- Praça da Catedral de Santo Antônio (V7.5: 480, 265)
addWalker(Vector3.new(438, 1.1, 226), Vector3.new(522, 1.1, 226), 8.0)
addWalker(Vector3.new(438, 1.1, 304), Vector3.new(522, 1.1, 304), 8.4)
addWalker(Vector3.new(444, 1.1, 232), Vector3.new(444, 1.1, 298), 7.8)
-- Parque Ecológico Dionísio Alvarez (V7.5: -15, 615)
addWalker(Vector3.new(-80, 1.2, 578), Vector3.new(55, 1.2, 578), 10.2)
addWalker(Vector3.new(-75, 1.2, 652), Vector3.new(50, 1.2, 652), 9.6)
addWalker(Vector3.new(-62, 1.2, 586), Vector3.new(-62, 1.2, 646), 8.8)
-- Largo da Estação Osasco
addWalker(Vector3.new(515, 1.0, -225), Vector3.new(605, 1.0, -225), 9.0)
addWalker(Vector3.new(520, 1.0, -142), Vector3.new(600, 1.0, -142), 8.5)
addWalker(Vector3.new(165, 1.0, 195), Vector3.new(285, 1.0, 195), 8.8)
addWalker(Vector3.new(170, 1.0, 245), Vector3.new(280, 1.0, 245), 8.2)
addWalker(Vector3.new(1010, 1.0, -450), Vector3.new(1110, 1.0, -450), 9.2)
addWalker(Vector3.new(1010, 1.0, -495), Vector3.new(1110, 1.0, -495), 8.8)
addWalker(Vector3.new(-860, 1.0, -480), Vector3.new(-790, 1.0, -480), 9.5)
addWalker(Vector3.new(-830, 1.0, 110), Vector3.new(-750, 1.0, 110), 9.0)
addWalker(Vector3.new(595, 1.0, -830), Vector3.new(685, 1.0, -830), 9.8)

-- 2. Seletor de Qualidade Gráfica (ALTO / MÉDIO / BAIXO)
local QUALITY_ORDER = { "BAIXO", "MEDIO", "ALTO" }
local QUALITY_PRESETS = {
	BAIXO = {
		label = "⚙️ BAIXO",
		shadows = false,
		bloom = false,
		sunRays = false,
		clouds = false,
		atmoDensity = 0.14,
		lightsEnabled = false,
		pedLimit = 8,
		smokeRate = 10,
		specScale = 0.0,
	},
	MEDIO = {
		label = "⚙️ MÉDIO",
		shadows = true,
		bloom = true,
		sunRays = false,
		clouds = true,
		atmoDensity = 0.22,
		lightsEnabled = true,
		pedLimit = 18,
		smokeRate = 22,
		specScale = 0.5,
	},
	ALTO = {
		label = "⚙️ ALTO",
		shadows = true,
		bloom = true,
		sunRays = true,
		clouds = true,
		atmoDensity = 0.25,
		lightsEnabled = true,
		pedLimit = 33,
		smokeRate = 34,
		specScale = 1.0,
	},
}

local currentQualityIdx = UserInputService.TouchEnabled and 1 or 3

local gui = Instance.new("ScreenGui")
gui.Name = "CorreMalucoQualidadeHUD"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local qBtn = Instance.new("TextButton")
qBtn.Name = "BotaoQualidade"
qBtn.Size = UDim2.fromOffset(128, 28)
qBtn.Position = UDim2.new(1, -142, 0.30, 76)
qBtn.BackgroundColor3 = Color3.fromRGB(26, 32, 46)
qBtn.TextColor3 = Color3.fromRGB(220, 232, 248)
qBtn.Font = Enum.Font.GothamBlack
qBtn.TextScaled = true
qBtn.Parent = gui
local qc = Instance.new("UICorner")
qc.CornerRadius = UDim.new(0, 10)
qc.Parent = qBtn

local function applyQualityPreset(key)
	local preset = QUALITY_PRESETS[key] or QUALITY_PRESETS.MEDIO
	qBtn.Text = preset.label
	Workspace:SetAttribute("OsascoQualityPreset", key)

	pcall(function()
		Lighting.GlobalShadows = preset.shadows
		Lighting.EnvironmentSpecularScale = preset.specScale or 0.5
	end)
	local bloom = Lighting:FindFirstChild("OsascoBloom")
	if bloom and bloom:IsA("BloomEffect") then
		bloom.Enabled = preset.bloom
	end
	local sunRays = Lighting:FindFirstChild("OsascoSunRays")
	if sunRays and sunRays:IsA("SunRaysEffect") then
		sunRays.Enabled = preset.sunRays
	end
	local dof = Lighting:FindFirstChild("OsascoDOF")
	if dof and dof:IsA("DepthOfFieldEffect") then
		dof.Enabled = (key == "ALTO")
	end
	local atmo = Lighting:FindFirstChild("OsascoAtmosfera")
	if atmo and atmo:IsA("Atmosphere") then
		atmo.Density = preset.atmoDensity
	end
	local terrain = Workspace:FindFirstChildOfClass("Terrain")
	local clouds = terrain and terrain:FindFirstChild("OsascoNuvens")
	if clouds and clouds:IsA("Clouds") then
		clouds.Enabled = preset.clouds
	end

	-- Luzes de postes / Calçadão / Ponte
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("PointLight") and desc:GetAttribute("VisualLight") then
			desc.Enabled = preset.lightsEnabled
		elseif desc:IsA("ParticleEmitter") and string.find(desc.Name, "DriftSmoke_") then
			desc.Rate = preset.smokeRate
		end
	end

	for _, ped in ipairs(peds) do
		local shouldShow = ped.index <= preset.pedLimit
		ped.visible = shouldShow
		if ped.model and ped.model.Parent then
			for _, part in ipairs(ped.model:GetChildren()) do
				if part:IsA("BasePart") then
					part.Transparency = shouldShow and 0 or 1
				end
			end
		end
	end
end

qBtn.MouseButton1Click:Connect(function()
	currentQualityIdx = (currentQualityIdx % #QUALITY_ORDER) + 1
	applyQualityPreset(QUALITY_ORDER[currentQualityIdx])
end)

applyQualityPreset(QUALITY_ORDER[currentQualityIdx])

-- 3. Botão de Áudio & Rádio Arcade de Osasco (TUDO / SFX / MUDO)
local AUDIO_MODES = {
	{ id = "TUDO", label = "🔊 SOM+RÁDIO", musicVol = 0.16 },
	{ id = "SFX", label = "🔈 SÓ EFEITOS", musicVol = 0 },
	{ id = "MUDO", label = "🔇 MUDO", musicVol = 0 },
}
local audioIdx = 1

local oldRadio = SoundService:FindFirstChild("RadioOsasco_Local")
if oldRadio then
	oldRadio:Destroy()
end
local radioSound = Instance.new("Sound")
radioSound.Name = "RadioOsasco_Local"
radioSound.SoundId = OsascoConfig.SOUNDS and OsascoConfig.SOUNDS.RadioOsasco or "rbxassetid://9047766540"
radioSound.Looped = true
radioSound.Volume = AUDIO_MODES[audioIdx].musicVol
radioSound.Parent = SoundService

local aBtn = Instance.new("TextButton")
aBtn.Name = "BotaoAudio"
aBtn.Size = UDim2.fromOffset(128, 28)
aBtn.Position = UDim2.new(1, -142, 0.30, 110)
aBtn.BackgroundColor3 = Color3.fromRGB(28, 44, 38)
aBtn.TextColor3 = Color3.fromRGB(165, 245, 190)
aBtn.Font = Enum.Font.GothamBlack
aBtn.TextScaled = true
aBtn.Parent = gui
local ac = Instance.new("UICorner")
ac.CornerRadius = UDim.new(0, 10)
ac.Parent = aBtn

local function applyAudioMode(idx)
	local m = AUDIO_MODES[idx] or AUDIO_MODES[1]
	aBtn.Text = m.label
	Workspace:SetAttribute("OsascoAudioMode", m.id)
	radioSound.Volume = m.musicVol
	if m.musicVol > 0 then
		if not radioSound.IsPlaying then
			pcall(function() radioSound:Play() end)
		end
	else
		if radioSound.IsPlaying then
			radioSound:Stop()
		end
	end
end

aBtn.MouseButton1Click:Connect(function()
	audioIdx = (audioIdx % #AUDIO_MODES) + 1
	applyAudioMode(audioIdx)
end)

applyAudioMode(audioIdx)
OsascoConfig.SetupResponsiveHUD(gui)

-- Loop local suave (zero rede!)
task.spawn(function()
	local elapsed = 0
	while pedFolder.Parent do
		local dt = task.wait(0.05)
		elapsed += dt
		for _, ped in ipairs(peds) do
			if ped.visible and ped.model.Parent then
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
				ped.model:PivotTo(CFrame.lookAt(rootPos, Vector3.new(target.X, rootPos.Y, target.Z)))
			end
		end
	end
end)

print("Corre Maluco V4: ambiente cliente e seletor de qualidade prontos (" .. tostring(#peds) .. " pedestres)")
