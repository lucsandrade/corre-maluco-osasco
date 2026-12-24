-- Corre Maluco Osasco V3 — Radares de Velocidade + Perseguição da Patrulha (Estrelas estilo GTA)
-- Colar em: ServerScriptService > Script (nome sugerido: PerseguicaoServer)
-- 5 radares na Av. dos Autonomistas e Ponte Metálica: passou voando (> 65 km/h), leva flash,
-- sobe de 1 a 3 estrelas e uma viatura com giroflex sai te perseguindo!
-- Despiste por 18s para ganhar Bônus de Fuga (+R$ 45 a +R$ 120)!

local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FOLDER_NAME = "PerseguicaoOsasco"
local oldFolder = Workspace:FindFirstChild(FOLDER_NAME)
if oldFolder then
	oldFolder:Destroy()
end

local chaseFolder = Instance.new("Folder")
chaseFolder.Name = FOLDER_NAME
chaseFolder.Parent = Workspace

local oldEvent = ReplicatedStorage:FindFirstChild("CorreMalucoPerseguicaoEvent")
if oldEvent then
	oldEvent:Destroy()
end
local chaseEvent = Instance.new("RemoteEvent")
chaseEvent.Name = "CorreMalucoPerseguicaoEvent"
chaseEvent.Parent = ReplicatedStorage

local function makePart(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

-- 1. 5 Radares de Velocidade nas calçadas da Av. dos Autonomistas e Ponte Metálica
local RADAR_SPOTS = {
	{ pos = Vector3.new(-620, 1.0, 72.5), name = "Radar Km 18" },
	{ pos = Vector3.new(-260, 1.0, 7.5), name = "Radar Bela Vista" },
	{ pos = Vector3.new(180, 1.0, 72.5), name = "Radar Centro" },
	{ pos = Vector3.new(636, 22.2, 40), name = "Radar Ponte Metálica" },
	{ pos = Vector3.new(840, 1.0, 7.5), name = "Radar Vila Yara" },
}

for i, r in ipairs(RADAR_SPOTS) do
	local base = r.pos
	makePart(chaseFolder, "PosteRadar_" .. i, Vector3.new(1.0, 11, 1.0), CFrame.new(base + Vector3.new(0, 5.5, 0)), Color3.fromRGB(80, 86, 96), Enum.Material.Metal)
	local box = makePart(chaseFolder, "CaixaRadar_" .. i, Vector3.new(2.6, 3.0, 2.2), CFrame.new(base + Vector3.new(0, 11.2, 0)), Color3.fromRGB(230, 234, 240), Enum.Material.Metal)
	makePart(chaseFolder, "LenteRadar_" .. i, Vector3.new(1.2, 1.2, 2.4), CFrame.new(base + Vector3.new(0, 11.2, 0)), Color3.fromRGB(235, 55, 55), Enum.Material.Neon)

	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(120, 28)
	bill.StudsOffset = Vector3.new(0, 3.2, 0)
	bill.MaxDistance = 240
	bill.Parent = box

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(25, 28, 36)
	lbl.BackgroundTransparency = 0.2
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextColor3 = Color3.fromRGB(255, 95, 85)
	lbl.TextScaled = true
	lbl.Text = "📸 RADAR 65"
	lbl.Parent = bill
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = lbl
end

-- 2. Constrói Viatura da Patrulha de Osasco com giroflex azul e vermelho piscando
local function createPatrolCar(player, startPos)
	local model = Instance.new("Model")
	model.Name = "Patrulha_" .. tostring(player.UserId)
	model.Parent = chaseFolder

	local rootCF = CFrame.new(startPos)
	local body = makePart(model, "Corpo", Vector3.new(7.2, 2.0, 14.0), rootCF, Color3.fromRGB(24, 28, 36), Enum.Material.SmoothPlastic)
	model.PrimaryPart = body

	makePart(model, "FaixaBranca", Vector3.new(7.35, 0.9, 6.2), rootCF * CFrame.new(0, 0.1, 0), Color3.fromRGB(242, 245, 250), Enum.Material.SmoothPlastic)
	makePart(model, "Cabine", Vector3.new(6.2, 1.9, 6.0), rootCF * CFrame.new(0, 1.85, 0.4), Color3.fromRGB(242, 245, 250), Enum.Material.SmoothPlastic)
	makePart(model, "Vidros", Vector3.new(6.35, 1.3, 5.2), rootCF * CFrame.new(0, 1.9, 0.4), Color3.fromRGB(55, 95, 140), Enum.Material.Glass)
	makePart(model, "Farol", Vector3.new(5.8, 0.6, 0.3), rootCF * CFrame.new(0, 0.2, -7.05), Color3.fromRGB(255, 250, 210), Enum.Material.Neon)

	local giroAzul = makePart(model, "GiroAzul", Vector3.new(2.2, 0.75, 1.1), rootCF * CFrame.new(-1.2, 3.15, 0.4), Color3.fromRGB(40, 130, 255), Enum.Material.Neon)
	local giroVerm = makePart(model, "GiroVermelho", Vector3.new(2.2, 0.75, 1.1), rootCF * CFrame.new(1.2, 3.15, 0.4), Color3.fromRGB(255, 45, 45), Enum.Material.Neon)

	return model, giroAzul, giroVerm
end

local chaseStates = {}
local ESCAPE_DURATION = 18
local SPEED_TRIGGER = 58 -- ~67 km/h na HUD

local function clearChase(player)
	local st = chaseStates[player]
	if not st then return end
	if st.patrol and st.patrol.Parent then
		st.patrol:Destroy()
	end
	st.patrol = nil
	st.giroA = nil
	st.giroV = nil
	st.stars = 0
	st.timeLeft = 0
	st.closeTimer = 0
end

local function addMoney(player, delta)
	local ls = player:FindFirstChild("leaderstats")
	local money = ls and ls:FindFirstChild("Dinheiro")
	if money then
		money.Value = math.max(0, money.Value + delta)
	end
end

local function triggerRadar(player, radarName, carPos, carLook)
	local st = chaseStates[player]
	if not st then return end
	st.stars = math.min((st.stars or 0) + 1, 3)
	st.timeLeft = ESCAPE_DURATION
	st.closeTimer = 0

	if not st.patrol or not st.patrol.Parent then
		local spawnPos = carPos - carLook * 95
		spawnPos = Vector3.new(spawnPos.X, math.max(carPos.Y, 3.0), spawnPos.Z)
		local model, gA, gV = createPatrolCar(player, spawnPos)
		st.patrol = model
		st.patrolPos = spawnPos
		st.giroA = gA
		st.giroV = gV
	end

	chaseEvent:FireClient(player, {
		kind = "Flash",
		stars = st.stars,
		timeLeft = st.timeLeft,
		text = "📸 " .. radarName .. "! Patrulha de Osasco na sua cola!",
	})
end

Players.PlayerAdded:Connect(function(player)
	chaseStates[player] = { stars = 0, timeLeft = 0, lastRadarAt = 0, closeTimer = 0 }
end)
Players.PlayerRemoving:Connect(function(player)
	clearChase(player)
	chaseStates[player] = nil
end)
for _, plr in ipairs(Players:GetPlayers()) do
	chaseStates[plr] = { stars = 0, timeLeft = 0, lastRadarAt = 0, closeTimer = 0 }
end

local ticketQuotes = {
	"🚔 MULTA DO DETRAN DE OSASCO! -R$ 15 (toma um café e dirige direito!)",
	"🚔 PARADO PELA PATRULHA! -R$ 15 (passou voando no radar da Autonomistas!)",
	"🚔 ENCOSTA O CARRO! -R$ 15 (o radar até saiu fumaça!)",
}

-- Loop leve (0.05s = 20 FPS) para checar radares e movimentar viaturas perseguidoras
task.spawn(function()
	local blinkTimer = 0
	local blinkFlip = false
	while chaseFolder.Parent do
		local dt = task.wait(0.05)
		blinkTimer += dt
		if blinkTimer >= 0.22 then
			blinkTimer = 0
			blinkFlip = not blinkFlip
		end

		local now = os.clock()
		local carsFolder = Workspace:FindFirstChild("CarrosOsasco")

		for player, st in pairs(chaseStates) do
			if player.Parent and carsFolder then
				local car = carsFolder:FindFirstChild("Carro_" .. tostring(player.UserId))
				local ch = car and car:FindFirstChild("Chassi")
				local seat = car and car:FindFirstChild("DriverSeat")

				-- 1. Checa se passou acima do limite em algum radar
				if ch and seat and seat.Occupant and (now - (st.lastRadarAt or 0) >= 6.5) then
					local speed = ch.AssemblyLinearVelocity.Magnitude
					if speed >= SPEED_TRIGGER then
						local p = ch.Position
						for _, r in ipairs(RADAR_SPOTS) do
							local flatD = (Vector3.new(p.X, 0, p.Z) - Vector3.new(r.pos.X, 0, r.pos.Z)).Magnitude
							if flatD <= 38 then
								st.lastRadarAt = now
								triggerRadar(player, r.name, p, ch.CFrame.LookVector)
								break
							end
						end
					end
				end

				-- 2. Atualiza perseguição ativa
				if st.stars > 0 and st.patrol and st.patrol.Parent and ch then
					-- Alterna giroflex azul/vermelho
					if st.giroA and st.giroV then
						st.giroA.Color = blinkFlip and Color3.fromRGB(35, 130, 255) or Color3.fromRGB(20, 35, 70)
						st.giroV.Color = (not blinkFlip) and Color3.fromRGB(255, 45, 45) or Color3.fromRGB(75, 20, 20)
					end

					local targetPos = Vector3.new(ch.Position.X, math.max(ch.Position.Y, 3.0), ch.Position.Z)
					local delta = targetPos - st.patrolPos
					local dist = delta.Magnitude

					local patrolSpeed = 46 + st.stars * 7 -- 1★=53, 2★=60, 3★=67 studs/s
					if dist > 4 then
						local step = math.min(patrolSpeed * dt, dist - 2)
						local dir = delta.Unit
						st.patrolPos = st.patrolPos + dir * step
						local lookTarget = Vector3.new(targetPos.X, st.patrolPos.Y, targetPos.Z)
						if (lookTarget - st.patrolPos).Magnitude > 0.5 then
							st.patrol:PivotTo(CFrame.lookAt(st.patrolPos, lookTarget))
						end
					end

					-- Checa captura (encostou enquanto jogador está lento)
					if dist <= 14 and ch.AssemblyLinearVelocity.Magnitude < 42 then
						st.closeTimer += dt
						if st.closeTimer >= 0.65 then
							addMoney(player, -15)
							clearChase(player)
							chaseEvent:FireClient(player, {
								kind = "Ended",
								escaped = false,
								text = ticketQuotes[math.random(1, #ticketQuotes)],
							})
						end
					else
						st.closeTimer = 0
						st.timeLeft -= dt
						if st.timeLeft <= 0 then
							local reward = st.stars == 1 and 45 or (st.stars == 2 and 75 or 120)
							local starsWon = st.stars
							addMoney(player, reward)
							clearChase(player)
							chaseEvent:FireClient(player, {
								kind = "Ended",
								escaped = true,
								text = string.format("🏆 FUGA PERFEITA (%d⭐)! +R$ %d", starsWon, reward),
							})
						end
					end
				end
			end
		end
	end
end)

print("Corre Maluco: radares e perseguicao prontos")
