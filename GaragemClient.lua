-- Corre Maluco Osasco V4 — Garagem (3 Abas: 🚗 VEÍCULOS, 🎨 SKINS, 🔧 UPGRADES) (Client)
-- Colar em: StarterPlayer > StarterPlayerScripts > LocalScript (nome sugerido: GaragemClient)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local garagemEvent = ReplicatedStorage:WaitForChild("CorreMalucoGaragemEvent")

local oldGui = playerGui:FindFirstChild("CorreMalucoGaragemHUD")
if oldGui then
	oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "CorreMalucoGaragemHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = playerGui

local openBtn = Instance.new("TextButton")
openBtn.Name = "BotaoGaragem"
openBtn.Size = UDim2.fromOffset(128, 32)
openBtn.Position = UDim2.new(1, -142, 0.30, 0)
openBtn.BackgroundColor3 = Color3.fromRGB(245, 185, 30)
openBtn.TextColor3 = Color3.fromRGB(20, 24, 32)
openBtn.Font = Enum.Font.GothamBlack
openBtn.TextScaled = true
openBtn.Text = "🚗 GARAGEM"
openBtn.Parent = gui
local openCorner = Instance.new("UICorner")
openCorner.CornerRadius = UDim.new(0, 10)
openCorner.Parent = openBtn

local panel = Instance.new("Frame")
panel.Name = "PainelGaragem"
panel.Size = UDim2.fromOffset(476, 376)
panel.Position = UDim2.new(0.5, -238, 0.5, -188)
panel.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
panel.BackgroundTransparency = 0.05
panel.Visible = false
panel.Parent = gui
local pCorner = Instance.new("UICorner")
pCorner.CornerRadius = UDim.new(0, 16)
pCorner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 32)
title.Position = UDim2.fromOffset(14, 8)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 220, 75)
title.TextScaled = true
title.Text = "CONCESSIONÁRIA & OFICINA DE OSASCO"
title.Parent = panel

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(32, 32)
closeBtn.Position = UDim2.new(1, -42, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 55, 55)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextScaled = true
closeBtn.Text = "X"
closeBtn.Parent = panel
local cCorner = Instance.new("UICorner")
cCorner.CornerRadius = UDim.new(0, 8)
cCorner.Parent = closeBtn

local function makeTab(text, x, w)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(w, 30)
	b.Position = UDim2.fromOffset(x, 46)
	b.Font = Enum.Font.GothamBlack
	b.TextScaled = true
	b.Text = text
	b.Parent = panel
	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0, 8)
	bc.Parent = b
	return b
end

local tabVeh = makeTab("🚗 VEÍCULOS (5)", 14, 144)
local tabSkin = makeTab("🎨 SKINS (8)", 166, 144)
local tabUpg = makeTab("🔧 UPGRADES", 318, 144)

local toastLabel = Instance.new("TextLabel")
toastLabel.Size = UDim2.new(1, -28, 0, 22)
toastLabel.Position = UDim2.fromOffset(14, 80)
toastLabel.BackgroundTransparency = 1
toastLabel.Font = Enum.Font.GothamBold
toastLabel.TextXAlignment = Enum.TextXAlignment.Left
toastLabel.TextColor3 = Color3.fromRGB(120, 240, 150)
toastLabel.TextScaled = true
toastLabel.Text = "Compre veículos, skins ou melhore seu carro na oficina!"
toastLabel.Parent = panel

local listFrame = Instance.new("ScrollingFrame")
listFrame.Size = UDim2.new(1, -24, 1, -114)
listFrame.Position = UDim2.fromOffset(12, 106)
listFrame.BackgroundTransparency = 1
listFrame.ScrollBarThickness = 6
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
listFrame.Parent = panel

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.fromOffset(216, 80)
grid.CellPadding = UDim2.fromOffset(10, 10)
grid.Parent = listFrame

local activeTab = "vehicles"
local lastData = nil

local function styleTab(btn, active)
	if active then
		btn.BackgroundColor3 = Color3.fromRGB(245, 185, 30)
		btn.TextColor3 = Color3.fromRGB(20, 24, 32)
	else
		btn.BackgroundColor3 = Color3.fromRGB(36, 44, 58)
		btn.TextColor3 = Color3.fromRGB(220, 228, 240)
	end
end

local function clearCards()
	for _, ch in ipairs(listFrame:GetChildren()) do
		if ch:IsA("Frame") then
			ch:Destroy()
		end
	end
end

local function findVehicleName(vehId)
	for _, v in ipairs((lastData and lastData.vehicles) or {}) do
		if v.id == vehId then
			return v.name
		end
	end
	return "Veículo Atual"
end

local function render()
	styleTab(tabVeh, activeTab == "vehicles")
	styleTab(tabSkin, activeTab == "skins")
	styleTab(tabUpg, activeTab == "upgrades")
	clearCards()
	if not lastData then
		return
	end

	if activeTab == "vehicles" then
		grid.CellSize = UDim2.fromOffset(216, 80)
		for _, v in ipairs(lastData.vehicles or {}) do
			local isOwned = lastData.ownedVehicles and lastData.ownedVehicles[v.id]
			local isEquipped = lastData.equippedVehicle == v.id

			local card = Instance.new("Frame")
			card.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
			card.Parent = listFrame
			local cc = Instance.new("UICorner")
			cc.CornerRadius = UDim.new(0, 10)
			cc.Parent = card

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.new(1, -14, 0, 22)
			nameLbl.Position = UDim2.fromOffset(7, 5)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBlack
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextColor3 = Color3.fromRGB(248, 250, 255)
			nameLbl.TextScaled = true
			nameLbl.Text = v.name
			nameLbl.Parent = card

			local descLbl = Instance.new("TextLabel")
			descLbl.Size = UDim2.new(1, -14, 0, 16)
			descLbl.Position = UDim2.fromOffset(7, 26)
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.GothamBold
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextColor3 = Color3.fromRGB(185, 198, 220)
			descLbl.TextScaled = true
			descLbl.Text = v.desc
			descLbl.Parent = card

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -14, 0, 28)
			btn.Position = UDim2.fromOffset(7, 46)
			btn.Font = Enum.Font.GothamBlack
			btn.TextScaled = true
			btn.Parent = card
			local bc = Instance.new("UICorner")
			bc.CornerRadius = UDim.new(0, 8)
			bc.Parent = btn

			if isEquipped then
				btn.Text = "EQUIPADO ✓"
				btn.BackgroundColor3 = Color3.fromRGB(55, 175, 95)
				btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			elseif isOwned then
				btn.Text = "DIRIGIR ESTE"
				btn.BackgroundColor3 = Color3.fromRGB(50, 125, 220)
				btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			else
				btn.Text = "COMPRAR R$ " .. tostring(v.price)
				btn.BackgroundColor3 = Color3.fromRGB(240, 175, 35)
				btn.TextColor3 = Color3.fromRGB(20, 24, 32)
			end

			btn.MouseButton1Click:Connect(function()
				garagemEvent:FireServer("SelectOrBuyVehicle", v.id)
			end)
		end

	elseif activeTab == "skins" then
		grid.CellSize = UDim2.fromOffset(216, 82)
		for _, sk in ipairs(lastData.catalog or {}) do
			local isOwned = lastData.owned and lastData.owned[sk.id]
			local isEquipped = lastData.equipped == sk.id

			local card = Instance.new("Frame")
			card.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
			card.Parent = listFrame
			local cc = Instance.new("UICorner")
			cc.CornerRadius = UDim.new(0, 10)
			cc.Parent = card

			local swatch = Instance.new("Frame")
			swatch.Size = UDim2.fromOffset(24, 62)
			swatch.Position = UDim2.fromOffset(8, 10)
			swatch.BackgroundColor3 = sk.color
			swatch.Parent = card
			local sc = Instance.new("UICorner")
			sc.CornerRadius = UDim.new(0, 6)
			sc.Parent = swatch

			local accentBar = Instance.new("Frame")
			accentBar.Size = UDim2.new(1, 0, 0, 10)
			accentBar.Position = UDim2.new(0, 0, 0.5, -5)
			accentBar.BackgroundColor3 = sk.accent
			accentBar.BorderSizePixel = 0
			accentBar.Parent = swatch

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.fromOffset(170, 24)
			nameLbl.Position = UDim2.fromOffset(38, 6)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBlack
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextColor3 = Color3.fromRGB(245, 248, 252)
			nameLbl.TextScaled = true
			nameLbl.Text = sk.name .. (sk.hasGlow and " ✨" or "")
			nameLbl.Parent = card

			local tagLbl = Instance.new("TextLabel")
			tagLbl.Size = UDim2.fromOffset(170, 14)
			tagLbl.Position = UDim2.fromOffset(38, 28)
			tagLbl.BackgroundTransparency = 1
			tagLbl.Font = Enum.Font.GothamBold
			tagLbl.TextXAlignment = Enum.TextXAlignment.Left
			tagLbl.TextColor3 = sk.unlockChallenge and Color3.fromRGB(255, 210, 90) or Color3.fromRGB(160, 175, 200)
			tagLbl.TextScaled = true
			tagLbl.Text = sk.unlockChallenge and "🏆 Grátis ao concluir desafio" or (sk.hasGlow and "Pintura metálica + neon" or "Pintura especial")
			tagLbl.Parent = card

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.fromOffset(168, 28)
			btn.Position = UDim2.fromOffset(38, 46)
			btn.Font = Enum.Font.GothamBlack
			btn.TextScaled = true
			btn.Parent = card
			local ac = Instance.new("UICorner")
			ac.CornerRadius = UDim.new(0, 8)
			ac.Parent = btn

			if isEquipped then
				btn.Text = "EQUIPADA ✓"
				btn.BackgroundColor3 = Color3.fromRGB(55, 175, 95)
				btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			elseif isOwned then
				btn.Text = "EQUIPAR"
				btn.BackgroundColor3 = Color3.fromRGB(50, 125, 220)
				btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			else
				btn.Text = "COMPRAR R$ " .. tostring(sk.price)
				btn.BackgroundColor3 = Color3.fromRGB(240, 175, 35)
				btn.TextColor3 = Color3.fromRGB(20, 24, 32)
			end

			btn.MouseButton1Click:Connect(function()
				garagemEvent:FireServer("SelectOrBuy", sk.id)
			end)
		end

	else -- UPGRADES
		grid.CellSize = UDim2.fromOffset(442, 74)
		local eqName = findVehicleName(lastData.equippedVehicle)
		local upgLevels = lastData.upgrades or {}
		local defs = lastData.upgradeDefs or OsascoConfig.UPGRADES

		local headerCard = Instance.new("Frame")
		headerCard.BackgroundColor3 = Color3.fromRGB(32, 42, 58)
		headerCard.Parent = listFrame
		local hc = Instance.new("UICorner")
		hc.CornerRadius = UDim.new(0, 10)
		hc.Parent = headerCard
		local hLbl = Instance.new("TextLabel")
		hLbl.Size = UDim2.new(1, -16, 1, -12)
		hLbl.Position = UDim2.fromOffset(8, 6)
		hLbl.BackgroundTransparency = 1
		hLbl.Font = Enum.Font.GothamBlack
		hLbl.TextColor3 = Color3.fromRGB(255, 225, 85)
		hLbl.TextScaled = true
		hLbl.Text = "🔧 Melhorias para: " .. eqName .. "\n(Salvas permanentemente por veículo!)"
		hLbl.Parent = headerCard

		for _, u in ipairs(defs) do
			local lv = upgLevels[u.id] or 0
			local nextPrice = lv < 3 and u.prices[lv + 1] or nil
			local bars = string.rep("■", lv) .. string.rep("□", 3 - lv)

			local card = Instance.new("Frame")
			card.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
			card.Parent = listFrame
			local cc = Instance.new("UICorner")
			cc.CornerRadius = UDim.new(0, 10)
			cc.Parent = card

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.fromOffset(250, 24)
			nameLbl.Position = UDim2.fromOffset(12, 8)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBlack
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextColor3 = Color3.fromRGB(248, 250, 255)
			nameLbl.TextScaled = true
			nameLbl.Text = string.format("%s  %s (%d/3)", u.name, bars, lv)
			nameLbl.Parent = card

			local descLbl = Instance.new("TextLabel")
			descLbl.Size = UDim2.fromOffset(250, 22)
			descLbl.Position = UDim2.fromOffset(12, 36)
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.GothamBold
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextColor3 = Color3.fromRGB(185, 200, 225)
			descLbl.TextScaled = true
			descLbl.Text = u.desc
			descLbl.Parent = card

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.fromOffset(156, 42)
			btn.Position = UDim2.new(1, -168, 0.5, -21)
			btn.Font = Enum.Font.GothamBlack
			btn.TextScaled = true
			btn.Parent = card
			local bc = Instance.new("UICorner")
			bc.CornerRadius = UDim.new(0, 8)
			bc.Parent = btn

			if nextPrice then
				btn.Text = "MELHORAR\nR$ " .. tostring(nextPrice)
				btn.BackgroundColor3 = Color3.fromRGB(240, 175, 35)
				btn.TextColor3 = Color3.fromRGB(20, 24, 32)
			else
				btn.Text = "MÁXIMO ✓"
				btn.BackgroundColor3 = Color3.fromRGB(55, 175, 95)
				btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			end

			btn.MouseButton1Click:Connect(function()
				if nextPrice then
					garagemEvent:FireServer("BuyUpgrade", u.id)
				end
			end)
		end
	end
end

tabVeh.MouseButton1Click:Connect(function() activeTab = "vehicles"; render() end)
tabSkin.MouseButton1Click:Connect(function() activeTab = "skins"; render() end)
tabUpg.MouseButton1Click:Connect(function() activeTab = "upgrades"; render() end)

openBtn.MouseButton1Click:Connect(function()
	panel.Visible = not panel.Visible
	if panel.Visible then
		garagemEvent:FireServer("RequestSync")
	end
end)
closeBtn.MouseButton1Click:Connect(function()
	panel.Visible = false
end)

garagemEvent.OnClientEvent:Connect(function(data)
	if data.kind == "Sync" then
		lastData = data
		render()
		if data.toast then
			toastLabel.Text = data.toast
			if string.find(data.toast, "Comprou") or string.find(data.toast, "atualizado") then
				OsascoConfig.PlaySFX("DinheiroCash", 0.45, 1.05)
			end
		end
	end
end)
garagemEvent:FireServer("RequestSync")

OsascoConfig.SetupResponsiveHUD(gui)

print("Corre Maluco V4: HUD da garagem (5 veiculos, 8 skins, upgrades) pronto")
