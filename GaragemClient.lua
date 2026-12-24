-- Corre Maluco Osasco V3 — Interface da Garagem (Abas: 🚗 VEÍCULOS e 🎨 SKINS) (Client)
-- Colar em: StarterPlayer > StarterPlayerScripts > LocalScript (nome sugerido: GaragemClient)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local garagemEvent = ReplicatedStorage:WaitForChild("CorreMalucoGaragemEvent")

local oldGui = playerGui:FindFirstChild("CorreMalucoGaragemHUD")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CorreMalucoGaragemHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 20
gui.Parent = playerGui

local openBtn = Instance.new("TextButton")
openBtn.Name = "BotaoGaragem"
openBtn.Size = UDim2.fromOffset(128, 32)
openBtn.Position = UDim2.new(1, -142, 0.34, 0)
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
panel.Size = UDim2.fromOffset(460, 360)
panel.Position = UDim2.new(0.5, -230, 0.5, -180)
panel.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
panel.BackgroundTransparency = 0.05
panel.Visible = false
panel.Parent = gui
local pCorner = Instance.new("UICorner")
pCorner.CornerRadius = UDim.new(0, 16)
pCorner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 34)
title.Position = UDim2.fromOffset(14, 8)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 220, 75)
title.TextScaled = true
title.Text = "CONCESSIONÁRIA & GARAGEM DE OSASCO"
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

-- Abas: VEÍCULOS | SKINS
local tabVeh = Instance.new("TextButton")
tabVeh.Size = UDim2.fromOffset(208, 30)
tabVeh.Position = UDim2.fromOffset(14, 46)
tabVeh.Font = Enum.Font.GothamBlack
tabVeh.TextScaled = true
tabVeh.Text = "🚗 VEÍCULOS (5)"
tabVeh.Parent = panel
local tvC = Instance.new("UICorner"); tvC.CornerRadius = UDim.new(0, 8); tvC.Parent = tabVeh

local tabSkin = Instance.new("TextButton")
tabSkin.Size = UDim2.fromOffset(208, 30)
tabSkin.Position = UDim2.fromOffset(238, 46)
tabSkin.Font = Enum.Font.GothamBlack
tabSkin.TextScaled = true
tabSkin.Text = "🎨 SKINS (6)"
tabSkin.Parent = panel
local tsC = Instance.new("UICorner"); tsC.CornerRadius = UDim.new(0, 8); tsC.Parent = tabSkin

local toastLabel = Instance.new("TextLabel")
toastLabel.Size = UDim2.new(1, -28, 0, 22)
toastLabel.Position = UDim2.fromOffset(14, 80)
toastLabel.BackgroundTransparency = 1
toastLabel.Font = Enum.Font.GothamBold
toastLabel.TextXAlignment = Enum.TextXAlignment.Left
toastLabel.TextColor3 = Color3.fromRGB(120, 240, 150)
toastLabel.TextScaled = true
toastLabel.Text = "Compre novos veículos ou troque a pintura do seu carro!"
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
grid.CellSize = UDim2.fromOffset(208, 78)
grid.CellPadding = UDim2.fromOffset(10, 10)
grid.Parent = listFrame

local activeTab = "vehicles"
local lastData = nil

local function styleTabs()
	if activeTab == "vehicles" then
		tabVeh.BackgroundColor3 = Color3.fromRGB(245, 185, 30)
		tabVeh.TextColor3 = Color3.fromRGB(20, 24, 32)
		tabSkin.BackgroundColor3 = Color3.fromRGB(36, 44, 58)
		tabSkin.TextColor3 = Color3.fromRGB(220, 228, 240)
	else
		tabSkin.BackgroundColor3 = Color3.fromRGB(245, 185, 30)
		tabSkin.TextColor3 = Color3.fromRGB(20, 24, 32)
		tabVeh.BackgroundColor3 = Color3.fromRGB(36, 44, 58)
		tabVeh.TextColor3 = Color3.fromRGB(220, 228, 240)
	end
end

local function render()
	styleTabs()
	for _, ch in ipairs(listFrame:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end
	if not lastData then return end

	if activeTab == "vehicles" then
		for _, v in ipairs(lastData.vehicles or {}) do
			local isOwned = lastData.ownedVehicles and lastData.ownedVehicles[v.id]
			local isEquipped = lastData.equippedVehicle == v.id

			local card = Instance.new("Frame")
			card.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
			card.Parent = listFrame
			local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 10); cc.Parent = card

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.new(1, -14, 0, 22)
			nameLbl.Position = UDim2.fromOffset(7, 4)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBlack
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextColor3 = Color3.fromRGB(248, 250, 255)
			nameLbl.TextScaled = true
			nameLbl.Text = v.name
			nameLbl.Parent = card

			local descLbl = Instance.new("TextLabel")
			descLbl.Size = UDim2.new(1, -14, 0, 16)
			descLbl.Position = UDim2.fromOffset(7, 25)
			descLbl.BackgroundTransparency = 1
			descLbl.Font = Enum.Font.GothamBold
			descLbl.TextXAlignment = Enum.TextXAlignment.Left
			descLbl.TextColor3 = Color3.fromRGB(185, 198, 220)
			descLbl.TextScaled = true
			descLbl.Text = v.desc
			descLbl.Parent = card

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(1, -14, 0, 28)
			btn.Position = UDim2.fromOffset(7, 45)
			btn.Font = Enum.Font.GothamBlack
			btn.TextScaled = true
			btn.Parent = card
			local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 8); bc.Parent = btn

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
	else
		for _, sk in ipairs(lastData.catalog or {}) do
			local isOwned = lastData.owned and lastData.owned[sk.id]
			local isEquipped = lastData.equipped == sk.id

			local card = Instance.new("Frame")
			card.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
			card.Parent = listFrame
			local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 10); cc.Parent = card

			local swatch = Instance.new("Frame")
			swatch.Size = UDim2.fromOffset(24, 58)
			swatch.Position = UDim2.fromOffset(8, 10)
			swatch.BackgroundColor3 = sk.color
			swatch.Parent = card
			local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 6); sc.Parent = swatch

			local accentBar = Instance.new("Frame")
			accentBar.Size = UDim2.new(1, 0, 0, 10)
			accentBar.Position = UDim2.new(0, 0, 0.5, -5)
			accentBar.BackgroundColor3 = sk.accent
			accentBar.BorderSizePixel = 0
			accentBar.Parent = swatch

			local nameLbl = Instance.new("TextLabel")
			nameLbl.Size = UDim2.fromOffset(162, 26)
			nameLbl.Position = UDim2.fromOffset(38, 6)
			nameLbl.BackgroundTransparency = 1
			nameLbl.Font = Enum.Font.GothamBlack
			nameLbl.TextXAlignment = Enum.TextXAlignment.Left
			nameLbl.TextColor3 = Color3.fromRGB(245, 248, 252)
			nameLbl.TextScaled = true
			nameLbl.Text = sk.name .. (sk.hasGlow and " ✨" or "")
			nameLbl.Parent = card

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.fromOffset(160, 30)
			btn.Position = UDim2.fromOffset(38, 40)
			btn.Font = Enum.Font.GothamBlack
			btn.TextScaled = true
			btn.Parent = card
			local ac = Instance.new("UICorner"); ac.CornerRadius = UDim.new(0, 8); ac.Parent = btn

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
	end
end

tabVeh.MouseButton1Click:Connect(function() activeTab = "vehicles"; render() end)
tabSkin.MouseButton1Click:Connect(function() activeTab = "skins"; render() end)

openBtn.MouseButton1Click:Connect(function()
	panel.Visible = not panel.Visible
	if panel.Visible then garagemEvent:FireServer("RequestSync") end
end)
closeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)

garagemEvent.OnClientEvent:Connect(function(data)
	if data.kind == "Sync" then
		lastData = data
		render()
		if data.toast then toastLabel.Text = data.toast end
	end
end)
garagemEvent:FireServer("RequestSync")

-- Escala responsiva + borda elegante
local uiScale = Instance.new("UIScale")
uiScale.Parent = gui
local function refreshScale()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	uiScale.Scale = math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.62, 1.05)
end
refreshScale()
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refreshScale)
end
for _, d in ipairs({ openBtn, panel }) do
	local st = Instance.new("UIStroke")
	st.Thickness = 2
	st.Transparency = 0.35
	st.Color = Color3.fromRGB(255, 210, 65)
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = d
end

print("Corre Maluco: HUD da garagem V3 pronto")
