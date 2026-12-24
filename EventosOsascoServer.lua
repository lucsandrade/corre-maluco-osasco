-- Corre Maluco Osasco — Atividades Extras: Dogões Dourados, Rampas de Salto, Desafios e Hora do Rush (Server)
-- Colar em: ServerScriptService > Script (nome sugerido: EventosOsascoServer)
-- Adiciona muito mais coisa pra fazer em Osasco antes de publicar:
-- 1. 16 Dogões Dourados coletáveis girando pela cidade (+R$ 10 cada, respawn 25s)
-- 2. 4 Rampas de Salto Maluco em pontos icônicos (+R$ 15 ao pular!)
-- 3. 4 Desafios de Osasco com recompensas em R$ (Primeiro Corre, Caçador de Dogão, Piloto da Ponte, Combo x3)
-- 4. Evento global "HORA DO RUSH 2x!" a cada 90s (dobra ganhos de Dogões por 30s e anima o servidor multiplayer!)

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FOLDER_NAME = "EventosOsasco"
local oldFolder = Workspace:FindFirstChild(FOLDER_NAME)
if oldFolder then
	oldFolder:Destroy()
end

local eventsFolder = Instance.new("Folder")
eventsFolder.Name = FOLDER_NAME
eventsFolder.Parent = Workspace

local oldEvent = ReplicatedStorage:FindFirstChild("CorreMalucoEventosEvent")
if oldEvent then
	oldEvent:Destroy()
end
local eventosEvent = Instance.new("RemoteEvent")
eventosEvent.Name = "CorreMalucoEventosEvent"
eventosEvent.Parent = ReplicatedStorage

local rushMultiplier = 1

local function addMoney(player, amount)
	local ls = player:FindFirstChild("leaderstats")
	local money = ls and ls:FindFirstChild("Dinheiro")
	if money then
		money.Value += amount
	end
end

-- ============================================================================
-- 1. DESAFIOS DE OSASCO POR JOGADOR (objetivos claros com recompensa)
-- ============================================================================
local CHALLENGES = {
	{ id = "corrida1", title = "Primeiro Corre (1 corrida)", goal = 1, reward = 30 },
	{ id = "dogao5", title = "Caçador de Dogão (5 Dogões)", goal = 5, reward = 50 },
	{ id = "ponte", title = "Cruzar a Ponte Metálica", goal = 1, reward = 40 },
	{ id = "salto2", title = "Piloto Acrobata (2 saltos)", goal = 2, reward = 45 },
}

local playerProgress = {}

local function syncChallenges(player, toast)
	local prog = playerProgress[player]
	if not prog then
		return
	end
	local list = {}
	for _, ch in ipairs(CHALLENGES) do
		table.insert(list, {
			id = ch.id,
			title = ch.title,
			cur = math.min(prog.counts[ch.id] or 0, ch.goal),
			goal = ch.goal,
			reward = ch.reward,
			done = prog.done[ch.id] == true,
		})
	end
	eventosEvent:FireClient(player, {
		kind = "Challenges",
		list = list,
		toast = toast,
		rushActive = rushMultiplier > 1,
	})
end

local function incrementChallenge(player, chId, amount)
	local prog = playerProgress[player]
	if not prog or prog.done[chId] then
		return
	end
	local def = nil
	for _, ch in ipairs(CHALLENGES) do
		if ch.id == chId then
			def = ch
			break
		end
	end
	if not def then
		return
	end

	prog.counts[chId] = (prog.counts[chId] or 0) + (amount or 1)
	if prog.counts[chId] >= def.goal then
		prog.done[chId] = true
		addMoney(player, def.reward)
		syncChallenges(player, string.format("🏆 DESAFIO CONCLUÍDO: %s (+R$ %d!)", def.title, def.reward))
	else
		syncChallenges(player, nil)
	end
end

-- ============================================================================
-- 2. DOGÕES DOURADOS COLETÁVEIS ESPALHADOS POR OSASCO (16 pontos)
-- ============================================================================
local DOGAO_SPOTS = {
	Vector3.new(-880, 4.0, 40),   -- Autonomistas Oeste
	Vector3.new(-620, 4.0, 40),   -- Km 18
	Vector3.new(-340, 4.0, 40),   -- Jardim das Flores
	Vector3.new(-60, 4.0, 40),    -- Prefeitura
	Vector3.new(210, 4.0, 40),    -- Centro
	Vector3.new(480, 4.0, 40),    -- Saída Centro
	Vector3.new(770, 4.0, 40),    -- Vila Yara / Shopping
	Vector3.new(1050, 4.0, 40),   -- Vila Yara Leste
	Vector3.new(620, 25.0, 40),   -- NO TOPO DA PONTE METÁLICA!
	Vector3.new(395, 4.2, 110),   -- Calçadão de Osasco
	Vector3.new(340, 4.0, -240),  -- Estação Osasco
	Vector3.new(545, 4.0, -240),  -- Rodoviária
	Vector3.new(-760, 4.0, -240), -- Estação Cmte. Sampaio
	Vector3.new(-340, 4.2, 308),  -- Parque de Osasco / Borboletário
	Vector3.new(-160, 4.0, 260),  -- Av. Santo Antônio
	Vector3.new(920, 4.0, 260),   -- Vila Yara Sul
}

local collectibles = {}

for i, pos in ipairs(DOGAO_SPOTS) do
	local p = Instance.new("Part")
	p.Name = "DogaoDourado_" .. tostring(i)
	p.Size = Vector3.new(4.2, 2.0, 2.0)
	p.CFrame = CFrame.new(pos)
	p.Color = Color3.fromRGB(255, 205, 35)
	p.Material = Enum.Material.Neon
	p.Anchored = true
	p.CanCollide = false
	p.Parent = eventsFolder

	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(110, 30)
	bill.StudsOffset = Vector3.new(0, 3.2, 0)
	bill.MaxDistance = 260
	bill.Parent = p

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextColor3 = Color3.fromRGB(255, 230, 80)
	lbl.TextStrokeTransparency = 0.2
	lbl.TextScaled = true
	lbl.Text = "🌭 +R$ 10"
	lbl.Parent = bill

	table.insert(collectibles, {
		part = p,
		basePos = pos,
		active = true,
		respawnAt = 0,
	})
end

-- ============================================================================
-- 3. RAMPAS DE SALTO MALUCO (4 rampas arcade divertidas)
-- ============================================================================
local RAMP_SPOTS = {
	{ pos = Vector3.new(-480, 1.0, 155), rotY = 0, name = "Salto do Km 18" },
	{ pos = Vector3.new(80, 1.0, -110), rotY = 0, name = "Salto do Centro" },
	{ pos = Vector3.new(920, 1.0, 155), rotY = 0, name = "Salto da Vila Yara" },
	{ pos = Vector3.new(-200, 1.0, 350), rotY = 90, name = "Salto do Parque" },
}

local jumpCooldowns = {}

for i, r in ipairs(RAMP_SPOTS) do
	local rot = CFrame.Angles(0, math.rad(r.rotY), 0)
	local ramp = Instance.new("WedgePart")
	ramp.Name = "RampaSalto_" .. tostring(i)
	ramp.Size = Vector3.new(16, 6.5, 22)
	ramp.CFrame = CFrame.new(r.pos + Vector3.new(0, 3.25, 0)) * rot
	ramp.Color = Color3.fromRGB(245, 130, 30)
	ramp.Material = Enum.Material.SmoothPlastic
	ramp.Anchored = true
	ramp.CanCollide = true
	ramp.Parent = eventsFolder

	local stripe = Instance.new("Part")
	stripe.Name = "FaixaSalto"
	stripe.Size = Vector3.new(16.2, 0.5, 2.2)
	stripe.CFrame = CFrame.new(r.pos + Vector3.new(0, 6.6, 0)) * rot * CFrame.new(0, 0, -9.8)
	stripe.Color = Color3.fromRGB(255, 225, 55)
	stripe.Material = Enum.Material.Neon
	stripe.Anchored = true
	stripe.CanCollide = false
	stripe.Parent = eventsFolder

	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(170, 36)
	bill.StudsOffset = Vector3.new(0, 8, 0)
	bill.MaxDistance = 300
	bill.Parent = stripe

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextColor3 = Color3.fromRGB(255, 215, 55)
	lbl.TextStrokeTransparency = 0.2
	lbl.TextScaled = true
	lbl.Text = "🚀 " .. r.name
	lbl.Parent = bill

	ramp.Touched:Connect(function(hit)
		local model = hit:FindFirstAncestorOfClass("Model")
		if not model then
			return
		end
		local ownerId = model:GetAttribute("OwnerUserId")
		if not ownerId or ownerId == 0 then
			return
		end
		local plr = Players:GetPlayerByUserId(ownerId)
		if not plr then
			return
		end
		local now = os.clock()
		if (jumpCooldowns[plr] or 0) + 4.0 > now then
			return
		end
		local chassis = model:FindFirstChild("Chassi")
		if chassis and chassis.AssemblyLinearVelocity.Magnitude >= 32 then
			jumpCooldowns[plr] = now
			local prize = 15 * rushMultiplier
			addMoney(plr, prize)
			incrementChallenge(plr, "salto2", 1)
			eventosEvent:FireClient(plr, {
				kind = "Banner",
				text = string.format("🚀 SALTO MALUCO! +R$ %d", prize),
				color = Color3.fromRGB(255, 190, 40),
			})
		end
	end)
end

-- ============================================================================
-- 4. SETUP DOS JOGADORES + DETECÇÃO DE DOGÕES, PONTE METÁLICA E CORRIDAS
-- ============================================================================
local function setupPlayer(player)
	playerProgress[player] = {
		counts = {},
		done = {},
	}

	task.spawn(function()
		local ls = player:WaitForChild("leaderstats", 15)
		local rides = ls and ls:WaitForChild("Corridas", 10)
		if rides then
			rides.Changed:Connect(function(val)
				if val >= 1 then
					incrementChallenge(player, "corrida1", 1)
				end
			end)
		end
		task.wait(1.5)
		if player.Parent then
			syncChallenges(player, nil)
		end
	end)
end

Players.PlayerAdded:Connect(setupPlayer)
Players.PlayerRemoving:Connect(function(player)
	playerProgress[player] = nil
	jumpCooldowns[player] = nil
end)
for _, plr in ipairs(Players:GetPlayers()) do
	task.spawn(setupPlayer, plr)
end

-- Loop leve (0.12s): gira Dogões Dourados, checa coleta e checa travessia da Ponte Metálica
task.spawn(function()
	local angle = 0
	while eventsFolder.Parent do
		local dt = task.wait(0.12)
		angle += dt * 2.4
		local now = os.clock()

		for _, item in ipairs(collectibles) do
			if not item.active and now >= item.respawnAt then
				item.active = true
				item.part.Transparency = 0
			end
			if item.active then
				local bob = math.sin(angle * 1.3 + item.basePos.X * 0.01) * 0.6
				item.part.CFrame = CFrame.new(item.basePos.X, item.basePos.Y + bob, item.basePos.Z) * CFrame.Angles(0, angle, 0)
			end
		end

		for _, plr in ipairs(Players:GetPlayers()) do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root then
				local p = root.Position

				-- Checa travessia no topo da Ponte Metálica (x ~ 620, y > 18, z entre -20 e 100)
				if math.abs(p.X - 620) < 22 and p.Y > 18 and p.Z > -20 and p.Z < 100 then
					incrementChallenge(plr, "ponte", 1)
				end

				-- Checa coleta de Dogão Dourado
				for _, item in ipairs(collectibles) do
					if item.active and (p - item.basePos).Magnitude <= 12 then
						item.active = false
						item.part.Transparency = 1
						item.respawnAt = now + 25
						local prize = 10 * rushMultiplier
						addMoney(plr, prize)
						incrementChallenge(plr, "dogao5", 1)
						eventosEvent:FireClient(plr, {
							kind = "Banner",
							text = string.format("🌭 DOGÃO COLETADO! +R$ %d", prize),
							color = Color3.fromRGB(255, 225, 65),
						})
					end
				end
			end
		end
	end
end)

-- ============================================================================
-- 5. EVENTO DINÂMICO DO SERVIDOR: "HORA DO RUSH EM OSASCO (2x R$)"
-- ============================================================================
task.spawn(function()
	while eventsFolder.Parent do
		task.wait(75)
		if not eventsFolder.Parent then
			break
		end
		rushMultiplier = 2
		eventosEvent:FireAllClients({
			kind = "Rush",
			active = true,
			text = "⚡ HORA DO RUSH EM OSASCO! Dogões e Saltos valem 2x R$ por 30s!",
		})
		task.wait(30)
		rushMultiplier = 1
		eventosEvent:FireAllClients({
			kind = "Rush",
			active = false,
			text = "Hora do Rush encerrada — continue no corre!",
		})
	end
end)

print("Corre Maluco: eventos, dogoes, rampas e desafios prontos")
