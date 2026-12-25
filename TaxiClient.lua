-- Corre Maluco Osasco V4 — Seta 3D Crazy Taxi + Marcadores Privados + Badges VIP/Dogão + HUD Limpa (Client)
-- Colar em: StarterPlayer > StarterPlayerScripts > LocalScript (nome sugerido: TaxiClient)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local taxiEvent = ReplicatedStorage:WaitForChild("CorreMalucoTaxiEvent")

for _, oldName in ipairs({ "SetaGPS3D_Local", "MarcadorTaxi_Local" }) do
	local old = workspace:FindFirstChild(oldName)
	if old then
		old:Destroy()
	end
end
local oldGui = playerGui:FindFirstChild("CorreMalucoTaxiHUD")
if oldGui then
	oldGui:Destroy()
end

local arrowModel = Instance.new("Model")
arrowModel.Name = "SetaGPS3D_Local"
arrowModel.Parent = workspace

local arrowParts = {}
local function makeArrowPart(name, size, relCF)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Color = Color3.fromRGB(45, 235, 115)
	p.Material = Enum.Material.Neon
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.Parent = arrowModel
	table.insert(arrowParts, { part = p, offset = relCF })
end
makeArrowPart("Haste", Vector3.new(1.8, 0.9, 5.0), CFrame.new(0, 0, 1.8))
makeArrowPart("PontaEsq", Vector3.new(1.4, 0.95, 4.4), CFrame.new(-1.35, 0, -1.5) * CFrame.Angles(0, math.rad(-40), 0))
makeArrowPart("PontaDir", Vector3.new(1.4, 0.95, 4.4), CFrame.new(1.35, 0, -1.5) * CFrame.Angles(0, math.rad(40), 0))
makeArrowPart("PontaBico", Vector3.new(1.9, 0.95, 1.9), CFrame.new(0, 0, -2.9) * CFrame.Angles(0, math.rad(45), 0))

local function setArrowColor(col)
	for _, item in ipairs(arrowParts) do
		item.part.Color = col
	end
end
local function setArrowVisible(visible)
	local t = visible and 0.08 or 1
	for _, item in ipairs(arrowParts) do
		item.part.Transparency = t
	end
end
setArrowVisible(false)

local activeMarker = nil
local function buildLocalMarker(pos, isPickup, labelText, shirtColor, accentOverride)
	if activeMarker and activeMarker.Parent then
		activeMarker:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = "MarcadorTaxi_Local"
	model.Parent = workspace
	activeMarker = model
	local mainColor = accentOverride or (isPickup and Color3.fromRGB(45, 235, 115) or Color3.fromRGB(255, 190, 40))

	local ring = Instance.new("Part")
	ring.Name = "Anel"
	ring.Shape = Enum.PartType.Cylinder
	ring.Size = Vector3.new(0.45, isPickup and 18 or 22, isPickup and 18 or 22)
	ring.CFrame = CFrame.new(pos.X, pos.Y + 0.3, pos.Z) * CFrame.Angles(0, 0, math.rad(90))
	ring.Color = mainColor
	ring.Material = Enum.Material.Neon
	ring.Transparency = 0.42
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.Parent = model

	local beam = Instance.new("Part")
	beam.Name = "Feixe"
	beam.Shape = Enum.PartType.Cylinder
	beam.Size = Vector3.new(130, 5.5, 5.5)
	beam.CFrame = CFrame.new(pos.X, pos.Y + 65, pos.Z) * CFrame.Angles(0, 0, math.rad(90))
	beam.Color = mainColor
	beam.Material = Enum.Material.Neon
	beam.Transparency = 0.8
	beam.Anchored = true
	beam.CanCollide = false
	beam.CanQuery = false
	beam.CanTouch = false
	beam.Parent = model

	if isPickup then
		local shirt = shirtColor or Color3.fromRGB(230, 75, 65)
		local function pPart(pName, size, offset, col)
			local p = Instance.new("Part")
			p.Name = pName
			p.Size = size
			p.CFrame = CFrame.new(pos + offset)
			p.Color = col
			p.Material = Enum.Material.SmoothPlastic
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Parent = model
			return p
		end
		pPart("Pernas", Vector3.new(1.8, 2.4, 1.0), Vector3.new(0, 1.3, 0), Color3.fromRGB(50, 65, 95))
		pPart("Torso", Vector3.new(2.2, 2.4, 1.2), Vector3.new(0, 3.7, 0), shirt)
		pPart("Cabeca", Vector3.new(1.5, 1.5, 1.5), Vector3.new(0, 5.7, 0), Color3.fromRGB(238, 195, 158))
		local arm = pPart("BracoAceno", Vector3.new(0.7, 2.2, 0.7), Vector3.new(1.5, 5.2, 0), shirt)
		arm.CFrame = CFrame.new(pos + Vector3.new(1.5, 5.2, 0)) * CFrame.Angles(0, 0, math.rad(-25))
		pPart("BracoEsq", Vector3.new(0.7, 2.0, 0.7), Vector3.new(-1.45, 3.7, 0), shirt)
	end

	local bill = Instance.new("BillboardGui")
	bill.Size = UDim2.fromOffset(165, 34)
	bill.StudsOffset = Vector3.new(0, 9.5, 0)
	bill.AlwaysOnTop = false
	bill.MaxDistance = 280
	bill.Parent = ring
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
	lbl.BackgroundTransparency = 0.16
	lbl.TextColor3 = mainColor
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Text = labelText
	lbl.Parent = bill
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = lbl
end

local gui = Instance.new("ScreenGui")
gui.Name = "CorreMalucoTaxiHUD"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local topFrame = Instance.new("Frame")
topFrame.Name = "PainelCorrida"
topFrame.Size = UDim2.fromOffset(346, 54)
topFrame.Position = UDim2.new(0.5, -173, 0, 8)
topFrame.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
topFrame.BackgroundTransparency = 0.16
topFrame.Parent = gui
local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 14)
topCorner.Parent = topFrame

local dirBadge = Instance.new("TextLabel")
dirBadge.Size = UDim2.fromOffset(64, 40)
dirBadge.Position = UDim2.fromOffset(7, 7)
dirBadge.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
dirBadge.Font = Enum.Font.GothamBlack
dirBadge.Text = "SIGA\n▲"
dirBadge.TextColor3 = Color3.fromRGB(55, 230, 115)
dirBadge.TextScaled = true
dirBadge.Parent = topFrame
local dirCorner = Instance.new("UICorner")
dirCorner.CornerRadius = UDim.new(0, 10)
dirCorner.Parent = dirBadge

local missionTitle = Instance.new("TextLabel")
missionTitle.Size = UDim2.fromOffset(192, 16)
missionTitle.Position = UDim2.fromOffset(78, 5)
missionTitle.BackgroundTransparency = 1
missionTitle.Font = Enum.Font.GothamBlack
missionTitle.TextXAlignment = Enum.TextXAlignment.Left
missionTitle.TextColor3 = Color3.fromRGB(55, 230, 115)
missionTitle.TextScaled = true
missionTitle.Text = "PEGUE O PASSAGEIRO"
missionTitle.Parent = topFrame

local placeLabel = Instance.new("TextLabel")
placeLabel.Size = UDim2.fromOffset(192, 16)
placeLabel.Position = UDim2.fromOffset(78, 21)
placeLabel.BackgroundTransparency = 1
placeLabel.Font = Enum.Font.GothamBold
placeLabel.TextXAlignment = Enum.TextXAlignment.Left
placeLabel.TextColor3 = Color3.fromRGB(240, 244, 250)
placeLabel.TextScaled = true
placeLabel.Text = "Carregando corrida..."
placeLabel.Parent = topFrame

local distLabel = Instance.new("TextLabel")
distLabel.Size = UDim2.fromOffset(192, 14)
distLabel.Position = UDim2.fromOffset(78, 37)
distLabel.BackgroundTransparency = 1
distLabel.Font = Enum.Font.GothamBlack
distLabel.TextXAlignment = Enum.TextXAlignment.Left
distLabel.TextColor3 = Color3.fromRGB(255, 220, 75)
distLabel.TextScaled = true
distLabel.Text = "-- m"
distLabel.Parent = topFrame

local timerLabel = Instance.new("TextLabel")
timerLabel.Size = UDim2.fromOffset(62, 40)
timerLabel.Position = UDim2.new(1, -69, 0, 7)
timerLabel.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
timerLabel.Font = Enum.Font.GothamBlack
timerLabel.TextColor3 = Color3.fromRGB(255, 220, 75)
timerLabel.TextScaled = true
timerLabel.Text = "LIVRE"
timerLabel.Parent = topFrame
local timerCorner = Instance.new("UICorner")
timerCorner.CornerRadius = UDim.new(0, 10)
timerCorner.Parent = timerLabel

-- Fala do passageiro em y = 100 (sem sobrepor BarraEstrelas em y=68 nem BannerEvento em y=130!)
local quoteLabel = Instance.new("TextLabel")
quoteLabel.Name = "FalaPassageiro"
quoteLabel.Size = UDim2.fromOffset(360, 26)
quoteLabel.Position = UDim2.new(0.5, -180, 0, 100)
quoteLabel.Visible = false
quoteLabel.BackgroundColor3 = Color3.fromRGB(24, 28, 38)
quoteLabel.BackgroundTransparency = 0.16
quoteLabel.Font = Enum.Font.GothamBold
quoteLabel.TextColor3 = Color3.fromRGB(255, 245, 210)
quoteLabel.TextScaled = true
quoteLabel.Text = ""
quoteLabel.Parent = gui
local quoteCorner = Instance.new("UICorner")
quoteCorner.CornerRadius = UDim.new(0, 10)
quoteCorner.Parent = quoteLabel

local summaryFrame = Instance.new("Frame")
summaryFrame.Name = "ResumoCorrida"
summaryFrame.Size = UDim2.fromOffset(370, 168)
summaryFrame.Position = UDim2.new(0.5, -185, 0.30, 0)
summaryFrame.BackgroundColor3 = Color3.fromRGB(18, 24, 34)
summaryFrame.BackgroundTransparency = 0.06
summaryFrame.Visible = false
summaryFrame.Parent = gui
local sumCorner = Instance.new("UICorner")
sumCorner.CornerRadius = UDim.new(0, 16)
sumCorner.Parent = summaryFrame

local sumTitle = Instance.new("TextLabel")
sumTitle.Size = UDim2.new(1, -16, 0, 36)
sumTitle.Position = UDim2.fromOffset(8, 8)
sumTitle.BackgroundTransparency = 1
sumTitle.Font = Enum.Font.GothamBlack
sumTitle.TextColor3 = Color3.fromRGB(95, 240, 130)
sumTitle.TextScaled = true
sumTitle.Parent = summaryFrame

local sumStars = Instance.new("TextLabel")
sumStars.Size = UDim2.new(1, -16, 0, 30)
sumStars.Position = UDim2.fromOffset(8, 44)
sumStars.BackgroundTransparency = 1
sumStars.Font = Enum.Font.GothamBlack
sumStars.TextColor3 = Color3.fromRGB(255, 215, 50)
sumStars.TextScaled = true
sumStars.Parent = summaryFrame

local sumPay = Instance.new("TextLabel")
sumPay.Size = UDim2.new(1, -16, 0, 28)
sumPay.Position = UDim2.fromOffset(8, 76)
sumPay.BackgroundTransparency = 1
sumPay.Font = Enum.Font.GothamBold
sumPay.TextColor3 = Color3.fromRGB(235, 242, 250)
sumPay.TextScaled = true
sumPay.Parent = summaryFrame

local sumComment = Instance.new("TextLabel")
sumComment.Size = UDim2.new(1, -16, 0, 40)
sumComment.Position = UDim2.fromOffset(8, 114)
sumComment.BackgroundTransparency = 1
sumComment.Font = Enum.Font.GothamBold
sumComment.TextColor3 = Color3.fromRGB(255, 235, 170)
sumComment.TextScaled = true
sumComment.Parent = summaryFrame

-- Novo UID dedicado de Dinheiro (acima do botão GARAGEM) + pop-up animado +R$ / -R$
local moneyCard = Instance.new("Frame")
moneyCard.Name = "PainelDinheiro"
moneyCard.Size = UDim2.fromOffset(146, 50)
moneyCard.Position = UDim2.new(1, -160, 0.30, -58)
moneyCard.BackgroundColor3 = Color3.fromRGB(16, 22, 30)
moneyCard.BackgroundTransparency = 0.08
moneyCard.Parent = gui
local mcCorner = Instance.new("UICorner")
mcCorner.CornerRadius = UDim.new(0, 12)
mcCorner.Parent = moneyCard

local moneyValueLabel = Instance.new("TextLabel")
moneyValueLabel.Name = "ValorDinheiro"
moneyValueLabel.Size = UDim2.new(1, -14, 0, 28)
moneyValueLabel.Position = UDim2.fromOffset(7, 3)
moneyValueLabel.BackgroundTransparency = 1
moneyValueLabel.Font = Enum.Font.GothamBlack
moneyValueLabel.TextXAlignment = Enum.TextXAlignment.Right
moneyValueLabel.TextColor3 = Color3.fromRGB(95, 245, 138)
moneyValueLabel.TextScaled = true
moneyValueLabel.Text = "💵 R$ 0"
moneyValueLabel.Parent = moneyCard

local moneySubLabel = Instance.new("TextLabel")
moneySubLabel.Name = "SubDinheiro"
moneySubLabel.Size = UDim2.new(1, -14, 0, 16)
moneySubLabel.Position = UDim2.fromOffset(7, 30)
moneySubLabel.BackgroundTransparency = 1
moneySubLabel.Font = Enum.Font.GothamBold
moneySubLabel.TextXAlignment = Enum.TextXAlignment.Right
moneySubLabel.TextColor3 = Color3.fromRGB(220, 232, 248)
moneySubLabel.TextScaled = true
moneySubLabel.Text = "🚕 0 corridas"
moneySubLabel.Parent = moneyCard

local function spawnMoneyDelta(delta)
	if delta == 0 then return end
	local pop = Instance.new("TextLabel")
	pop.Size = UDim2.fromOffset(110, 24)
	pop.Position = UDim2.new(1, -142, 0.30, -84)
	pop.BackgroundTransparency = 1
	pop.Font = Enum.Font.GothamBlack
	pop.TextXAlignment = Enum.TextXAlignment.Right
	pop.TextScaled = true
	pop.TextStrokeTransparency = 0.25
	pop.Text = delta > 0 and ("+R$ " .. tostring(delta)) or ("-R$ " .. tostring(math.abs(delta)))
	pop.TextColor3 = delta > 0 and Color3.fromRGB(100, 255, 145) or Color3.fromRGB(255, 95, 85)
	pop:SetAttribute("NoAutoStroke", true)
	pop.Parent = gui

	task.spawn(function()
		for i = 1, 20 do
			if not pop.Parent then break end
			pop.Position = UDim2.new(1, -142, 0.30, -84 - i * 1.4)
			pop.TextTransparency = i / 20
			pop.TextStrokeTransparency = 0.25 + (i / 20) * 0.75
			task.wait(0.05)
		end
		if pop.Parent then pop:Destroy() end
	end)
end

task.spawn(function()
	local ls = player:WaitForChild("leaderstats", 15)
	if not ls then return end
	local money = ls:WaitForChild("Dinheiro", 10)
	local rides = ls:WaitForChild("Corridas", 10)
	local combo = ls:WaitForChild("Combo", 10)
	local lastMoney = money and money.Value or 0
	local function refresh()
		local m = money and money.Value or 0
		local r = rides and rides.Value or 0
		local c = combo and combo.Value or 0
		moneyValueLabel.Text = "💵 R$ " .. tostring(m)
		local comboStr = c >= 2 and (" • 🔥x" .. tostring(c)) or ""
		moneySubLabel.Text = string.format("🚕 %d corridas%s", r, comboStr)
		if m ~= lastMoney then
			spawnMoneyDelta(m - lastMoney)
			lastMoney = m
		end
	end
	if money then money.Changed:Connect(refresh) end
	if rides then rides.Changed:Connect(refresh) end
	if combo then combo.Changed:Connect(refresh) end
	refresh()
end)

-- Minimapa usando bounds de OsascoConfig (V5 expandido: Sul + Castello Branco + Zona Norte)
local mapFrame = Instance.new("Frame")
mapFrame.Name = "MinimapaOsasco"
mapFrame.Size = UDim2.fromOffset(148, 120)
mapFrame.Position = UDim2.new(0, 12, 1, -132)
mapFrame.BackgroundColor3 = Color3.fromRGB(22, 28, 38)
mapFrame.BackgroundTransparency = 0.12
mapFrame.ClipsDescendants = true
mapFrame.Parent = gui
local mapCorner = Instance.new("UICorner")
mapCorner.CornerRadius = UDim.new(0, 12)
mapCorner.Parent = mapFrame
local mapTitle = Instance.new("TextLabel")
mapTitle.Size = UDim2.new(1, 0, 0, 16)
mapTitle.BackgroundTransparency = 1
mapTitle.Font = Enum.Font.GothamBlack
mapTitle.TextColor3 = Color3.fromRGB(255, 225, 85)
mapTitle.TextScaled = true
mapTitle.Text = "MAPA DE OSASCO"
mapTitle.ZIndex = 4
mapTitle.Parent = mapFrame

local BOUNDS = OsascoConfig.ROAD_GRID.bounds
local function worldToMap(wx, wz)
	return math.clamp((wx - BOUNDS.minX) / (BOUNDS.maxX - BOUNDS.minX), 0.03, 0.97),
		math.clamp((wz - BOUNDS.minZ) / (BOUNDS.maxZ - BOUNDS.minZ), 0.14, 0.96)
end
local function mapLine(u, v, uw, vh, col, zIdx)
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(uw, vh)
	f.Position = UDim2.fromScale(u - uw / 2, v - vh / 2)
	f.BackgroundColor3 = col
	f.BorderSizePixel = 0
	f.ZIndex = zIdx or 1
	f.Parent = mapFrame
end

local _, rv = worldToMap(0, -527)
mapLine(0.5, rv, 1, 0.065, Color3.fromRGB(52, 132, 195), 1)
local _, tv = worldToMap(0, -380)
mapLine(0.5, tv, 1, 0.018, Color3.fromRGB(130, 135, 145), 1)
for _, hz in ipairs({ -1180, -960, -240, 260, 440 }) do
	local _, hv = worldToMap(0, hz)
	mapLine(0.5, hv, 0.94, 0.018, Color3.fromRGB(75, 82, 95), 1)
end
local _, cv = worldToMap(0, -700)
mapLine(0.5, cv, 0.96, 0.042, Color3.fromRGB(68, 155, 98), 2)
local _, av = worldToMap(0, 40)
mapLine(0.5, av, 0.96, 0.040, Color3.fromRGB(105, 112, 128), 2)
local _, vNorth = worldToMap(0, -1180)
local _, vSouth = worldToMap(0, 440)
local vMid = (vNorth + vSouth) / 2
local vSpan = math.abs(vSouth - vNorth)
for _, vx in ipairs(OsascoConfig.ROAD_GRID.verticalX) do
	local vu = worldToMap(vx, 0)
	mapLine(vu, vMid, 0.016, vSpan, Color3.fromRGB(75, 82, 95), 1)
end
local pu, pv = worldToMap(620, 40)
mapLine(pu, pv, 0.030, 0.11, Color3.fromRGB(245, 190, 35), 2)
for _, bx in ipairs({ -480, 80, 1180 }) do
	local bu, bv = worldToMap(bx, -470)
	mapLine(bu, bv, 0.028, 0.13, Color3.fromRGB(245, 190, 35), 3)
end

local playerDot = Instance.new("Frame")
playerDot.Size = UDim2.fromOffset(10, 10)
playerDot.AnchorPoint = Vector2.new(0.5, 0.5)
playerDot.BackgroundColor3 = Color3.fromRGB(75, 195, 255)
playerDot.ZIndex = 5
playerDot.Parent = mapFrame
local pdc = Instance.new("UICorner")
pdc.CornerRadius = UDim.new(1, 0)
pdc.Parent = playerDot

local targetDot = Instance.new("Frame")
targetDot.Size = UDim2.fromOffset(12, 12)
targetDot.AnchorPoint = Vector2.new(0.5, 0.5)
targetDot.BackgroundColor3 = Color3.fromRGB(55, 235, 115)
targetDot.Visible = false
targetDot.ZIndex = 4
targetDot.Parent = mapFrame
local tdc = Instance.new("UICorner")
tdc.CornerRadius = UDim.new(1, 0)
tdc.Parent = targetDot

local targetPos, mode, timeLeft, summaryNonce, quoteNonce = nil, "pickup", 0, 0, 0
local currentAccent = Color3.fromRGB(55, 235, 115)

local function showQuote(text, duration)
	quoteNonce += 1
	local myNonce = quoteNonce
	if text and text ~= "" then
		quoteLabel.Text = text
		quoteLabel.Visible = true
		task.delay(duration or 4.0, function()
			if quoteNonce == myNonce then
				quoteLabel.Visible = false
			end
		end)
	else
		quoteLabel.Visible = false
	end
end

local function getMissionTheme(missionType, isPickup)
	if missionType == "vip" then
		return Color3.fromRGB(205, 125, 255), isPickup and "💎 PEGUE VIP (1.6x)" or "💎 LEVE VIP!"
	elseif missionType == "dogao" then
		return Color3.fromRGB(255, 155, 55), isPickup and "🌭 PEGUE DOGÃO" or "🌭 ENTREGA EXPRESSA!"
	end
	if isPickup then
		return Color3.fromRGB(55, 235, 115), "PEGUE O PASSAGEIRO"
	end
	return Color3.fromRGB(255, 190, 40), "LEVE AO DESTINO!"
end

taxiEvent.OnClientEvent:Connect(function(data)
	if data.kind == "Hint" then
		showQuote(data.text, 3.2)
		return
	end

	if data.kind == "State" then
		mode = data.mode
		targetPos = data.targetPos
		timeLeft = data.timeLeft or 0
		placeLabel.Text = data.targetName or ""
		showQuote(data.quote, 4.2)
		setArrowVisible(targetPos ~= nil)

		local mType = data.missionType or "normal"
		local isPickup = (mode == "pickup")
		local accent, titleText = getMissionTheme(mType, isPickup)
		currentAccent = accent
		missionTitle.Text = titleText
		missionTitle.TextColor3 = accent
		dirBadge.TextColor3 = accent
		setArrowColor(accent)

		if isPickup then
			timerLabel.Text = "LIVRE"
			timerLabel.TextColor3 = accent
			local tag = mType == "vip" and "💎 VIP: " or (mType == "dogao" and "🌭 " or "PASSAGEIRO: ")
			buildLocalMarker(targetPos, true, tag .. (data.passengerName or "") .. "\n" .. (data.targetName or ""), data.shirtColor, accent)
		else
			OsascoConfig.PlaySFX("MoedaPickup", 0.35, 1.15)
			buildLocalMarker(targetPos, false, "DESTINO\n" .. (data.targetName or ""), nil, accent)
		end

	elseif data.kind == "Summary" then
		summaryNonce += 1
		local myNonce = summaryNonce
		if data.success then
			OsascoConfig.PlaySFX("DinheiroCash", 0.5, 1.0)
			local comboTag = (data.combo or 0) >= 2 and (" (COMBO x" .. tostring(data.combo) .. "!)") or ""
			sumTitle.Text = "CORRIDA CONCLUÍDA! +R$ " .. tostring(data.totalPay)
			sumTitle.TextColor3 = Color3.fromRGB(95, 240, 130)
			sumStars.Text = string.rep("★", data.stars) .. string.rep("☆", 5 - data.stars) .. comboTag

			local parts = { string.format("Base R$%d + Gorjeta R$%d", data.basePay, data.tip) }
			if (data.extraPay or 0) > 0 then
				table.insert(parts, "Extra R$" .. tostring(data.extraPay))
			end
			if (data.comboBonus or 0) > 0 then
				table.insert(parts, "Combo R$" .. tostring(data.comboBonus))
			end
			if (data.rushBonus or 0) > 0 then
				table.insert(parts, "Rush R$" .. tostring(data.rushBonus))
			end
			sumPay.Text = table.concat(parts, " + ")
		else
			sumTitle.Text = "TEMPO ESGOTADO!"
			sumTitle.TextColor3 = Color3.fromRGB(245, 90, 80)
			sumStars.Text = "★☆☆☆☆"
			sumPay.Text = "Sem pagamento desta vez"
		end
		sumComment.Text = data.comment or ""
		summaryFrame.Visible = true
		task.delay(3.8, function()
			if summaryNonce == myNonce then
				summaryFrame.Visible = false
			end
		end)
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if mode == "dropoff" and timeLeft > 0 then
		timeLeft = math.max(0, timeLeft - dt)
		local secs = math.ceil(timeLeft)
		timerLabel.Text = tostring(secs) .. "s"
		timerLabel.TextColor3 = secs <= 10 and Color3.fromRGB(255, 75, 75) or Color3.fromRGB(255, 220, 75)
	end
	if not targetPos then
		return
	end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local cam = workspace.CurrentCamera
	if not root or not cam then
		return
	end

	local refPos = root.Position
	local refForward = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
	local hoverHeight = 9.5
	local seat = hum and hum.SeatPart
	if seat and seat:IsA("VehicleSeat") then
		local car = seat.Parent
		local chassis = car and car:FindFirstChild("Chassi")
		if chassis then
			refPos = chassis.Position
			refForward = Vector3.new(chassis.CFrame.LookVector.X, 0, chassis.CFrame.LookVector.Z)
			hoverHeight = 11.5
		end
	end

	local flatDelta = Vector3.new(targetPos.X - refPos.X, 0, targetPos.Z - refPos.Z)
	local flatDist = flatDelta.Magnitude
	local distM = math.floor(flatDist / 3.5)
	if flatDist <= 28 then
		distLabel.Text = string.format("🎯 %d m — PARE AQUI!", distM)
	else
		distLabel.Text = tostring(distM) .. " m"
	end
	local puNow, pvNow = worldToMap(refPos.X, refPos.Z)
	playerDot.Position = UDim2.fromScale(puNow, pvNow)
	local tuNow, tvNow = worldToMap(targetPos.X, targetPos.Z)
	targetDot.Position = UDim2.fromScale(tuNow, tvNow)
	targetDot.BackgroundColor3 = currentAccent
	targetDot.Visible = true
	local pulse = 10 + math.sin(os.clock() * 6) * 2.5
	targetDot.Size = UDim2.fromOffset(pulse, pulse)

	-- GPS com aviso antecipado de curva na grade de Osasco ("DIREITA EM 45m" / "ESQUERDA EM 30m")
	local aimTarget = targetPos
	local earlyTurnText = nil
	if refForward.Magnitude > 0.01 and flatDist > 35 then
		local fwd = refForward.Unit
		local onHorizontal = math.abs(fwd.X) >= math.abs(fwd.Z)
		local hList = OsascoConfig.ROAD_GRID.horizontalZ
		local vList = OsascoConfig.ROAD_GRID.verticalX
		if onHorizontal and math.abs(targetPos.Z - refPos.Z) > 70 then
			-- Encontra o próximo cruzamento vertical à frente que aproxima do destino
			local bestX, bestDist = nil, math.huge
			for _, vx in ipairs(vList) do
				local along = (vx - refPos.X) * (fwd.X >= 0 and 1 or -1)
				if along >= 24 and along <= 340 and math.abs(targetPos.X - vx) < math.abs(targetPos.X - refPos.X) + 90 then
					if along < bestDist then bestDist = along; bestX = vx end
				end
			end
			if bestX then
				local turnDir = Vector3.new(0, 0, targetPos.Z > refPos.Z and 1 or -1)
				local crossY = fwd.X * turnDir.Z - fwd.Z * turnDir.X
				local turnWord = crossY > 0 and "➡\nDIREITA" or "⬅\nESQUERDA"
				earlyTurnText = string.format("%s\nEM %dm", turnWord, math.max(5, math.floor(bestDist / 3.5)))
				if bestDist <= 190 then aimTarget = Vector3.new(bestX, refPos.Y, refPos.Z) end
			end
		elseif (not onHorizontal) and math.abs(targetPos.X - refPos.X) > 70 then
			local bestZ, bestDist = nil, math.huge
			for _, hz in ipairs(hList) do
				local along = (hz - refPos.Z) * (fwd.Z >= 0 and 1 or -1)
				if along >= 24 and along <= 340 and math.abs(targetPos.Z - hz) < math.abs(targetPos.Z - refPos.Z) + 90 then
					if along < bestDist then bestDist = along; bestZ = hz end
				end
			end
			if bestZ then
				local turnDir = Vector3.new(targetPos.X > refPos.X and 1 or -1, 0, 0)
				local crossY = fwd.X * turnDir.Z - fwd.Z * turnDir.X
				local turnWord = crossY > 0 and "➡\nDIREITA" or "⬅\nESQUERDA"
				earlyTurnText = string.format("%s\nEM %dm", turnWord, math.max(5, math.floor(bestDist / 3.5)))
				if bestDist <= 190 then aimTarget = Vector3.new(refPos.X, refPos.Y, bestZ) end
			end
		end
	end

	if flatDist > 2 then
		local bob = math.sin(os.clock() * 4.5) * 0.45
		local arrowPos = Vector3.new(refPos.X, refPos.Y + hoverHeight + bob, refPos.Z)
		local baseCF = CFrame.lookAt(arrowPos, Vector3.new(aimTarget.X, arrowPos.Y, aimTarget.Z))
		for _, item in ipairs(arrowParts) do
			item.part.CFrame = baseCF * item.offset
		end
	end

	if flatDist <= 28 then
		dirBadge.Text = "🎯\nCHEGANDO"
	elseif earlyTurnText then
		dirBadge.Text = earlyTurnText
	elseif refForward.Magnitude > 0.01 and flatDist > 2 then
		local fwd = refForward.Unit
		local dir = flatDelta.Unit
		local dot = math.clamp(fwd:Dot(dir), -1, 1)
		local crossY = fwd.X * dir.Z - fwd.Z * dir.X
		local deg = math.deg(math.atan2(crossY, dot))
		if math.abs(deg) <= 25 then
			dirBadge.Text = "⬆\nRETO"
		elseif math.abs(deg) >= 140 then
			dirBadge.Text = "⬇\nVOLTA"
		elseif deg > 0 then
			dirBadge.Text = "➡\nDIREITA"
		else
			dirBadge.Text = "⬅\nESQUERDA"
		end
	end
end)

OsascoConfig.SetupResponsiveHUD(gui, { isMiniMapGui = true })

print("Corre Maluco V4: seta 3D, badges VIP/Dogao e HUD limpa prontos")
