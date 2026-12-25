-- Corre Maluco Osasco V4 — HUD de 8 Desafios Persistentes, Recordes e Eventos Globais (Client)
-- Colar em: StarterPlayer > StarterPlayerScripts > LocalScript (nome sugerido: EventosOsascoClient)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local eventosEvent = ReplicatedStorage:WaitForChild("CorreMalucoEventosEvent")

local oldGui = playerGui:FindFirstChild("CorreMalucoEventosHUD")
if oldGui then
	oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "CorreMalucoEventosHUD"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "BotaoDesafios"
toggleBtn.Size = UDim2.fromOffset(128, 32)
toggleBtn.Position = UDim2.new(1, -142, 0.30, 38)
toggleBtn.BackgroundColor3 = Color3.fromRGB(32, 42, 60)
toggleBtn.TextColor3 = Color3.fromRGB(255, 220, 75)
toggleBtn.Font = Enum.Font.GothamBlack
toggleBtn.TextScaled = true
toggleBtn.Text = "🏆 DESAFIOS (0/12)"
toggleBtn.Parent = gui
local tCorner = Instance.new("UICorner")
tCorner.CornerRadius = UDim.new(0, 10)
tCorner.Parent = toggleBtn

local panel = Instance.new("Frame")
panel.Name = "PainelDesafios"
panel.Size = UDim2.fromOffset(276, 290)
panel.Position = UDim2.new(1, -290, 0.30, 112)
panel.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
panel.BackgroundTransparency = 0.08
panel.Visible = false
panel.Parent = gui
local pCorner = Instance.new("UICorner")
pCorner.CornerRadius = UDim.new(0, 12)
pCorner.Parent = panel

local panelTitle = Instance.new("TextLabel")
panelTitle.Size = UDim2.new(1, -16, 0, 22)
panelTitle.Position = UDim2.fromOffset(8, 6)
panelTitle.BackgroundTransparency = 1
panelTitle.Font = Enum.Font.GothamBlack
panelTitle.TextColor3 = Color3.fromRGB(255, 220, 75)
panelTitle.TextScaled = true
panelTitle.Text = "🏆 DESAFIOS DE OSASCO"
panelTitle.Parent = panel

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -12, 0, 178)
scroll.Position = UDim2.fromOffset(6, 30)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 5
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 5)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Parent = scroll

local recordsBox = Instance.new("TextLabel")
recordsBox.Name = "MeusRecordes"
recordsBox.Size = UDim2.new(1, -12, 0, 68)
recordsBox.Position = UDim2.fromOffset(6, 214)
recordsBox.BackgroundColor3 = Color3.fromRGB(28, 36, 50)
recordsBox.Font = Enum.Font.GothamBold
recordsBox.TextColor3 = Color3.fromRGB(220, 232, 248)
recordsBox.TextScaled = true
recordsBox.Text = "📊 MEUS RECORDES\nCombo: x0 | Dogões: 0 | VIP: 0\nSaltos: 0 | Fugas: 0 | Anéis: 0"
recordsBox.Parent = panel
local recCorner = Instance.new("UICorner")
recCorner.CornerRadius = UDim.new(0, 8)
recCorner.Parent = recordsBox

toggleBtn.MouseButton1Click:Connect(function()
	panel.Visible = not panel.Visible
end)

-- Banner posicionado em y = 130 (zero colisão com FalaPassageiro em y=100 e PerseguicaoClient em y=168!)
local banner = Instance.new("TextLabel")
banner.Name = "BannerEvento"
banner.Size = UDim2.fromOffset(420, 32)
banner.Position = UDim2.new(0.5, -210, 0, 130)
banner.BackgroundColor3 = Color3.fromRGB(20, 26, 36)
banner.BackgroundTransparency = 0.1
banner.Font = Enum.Font.GothamBlack
banner.TextColor3 = Color3.fromRGB(255, 225, 70)
banner.TextScaled = true
banner.Visible = false
banner.Parent = gui
local bCorner = Instance.new("UICorner")
bCorner.CornerRadius = UDim.new(0, 10)
bCorner.Parent = banner

-- Pill discreto para Hora do Rush / Corrida Relâmpago ativos (canto superior direito abaixo do playerlist)
local globalPill = Instance.new("TextLabel")
globalPill.Name = "EventoGlobalPill"
globalPill.Size = UDim2.fromOffset(220, 26)
globalPill.Position = UDim2.new(1, -234, 0.30, -34)
globalPill.BackgroundColor3 = Color3.fromRGB(48, 30, 12)
globalPill.BackgroundTransparency = 0.12
globalPill.Font = Enum.Font.GothamBlack
globalPill.TextColor3 = Color3.fromRGB(255, 220, 65)
globalPill.TextScaled = true
globalPill.Visible = false
globalPill.Parent = gui
local gpC = Instance.new("UICorner")
gpC.CornerRadius = UDim.new(0, 8)
gpC.Parent = globalPill

local bannerNonce = 0
local function showBanner(text, color, duration)
	bannerNonce += 1
	local myNonce = bannerNonce
	banner.Text = text
	banner.TextColor3 = color or Color3.fromRGB(255, 225, 70)
	banner.Visible = true
	task.delay(duration or 3.0, function()
		if bannerNonce == myNonce then
			banner.Visible = false
		end
	end)
end

local function renderChallenges(list, records)
	for _, ch in ipairs(scroll:GetChildren()) do
		if ch:IsA("TextLabel") then
			ch:Destroy()
		end
	end
	local doneCount = 0
	for _, item in ipairs(list or {}) do
		if item.done then
			doneCount += 1
		end
		local row = Instance.new("TextLabel")
		row.Size = UDim2.new(1, -8, 0, 28)
		row.BackgroundColor3 = item.done and Color3.fromRGB(35, 75, 50) or Color3.fromRGB(30, 36, 48)
		row.Font = Enum.Font.GothamBold
		row.TextScaled = true
		row.TextColor3 = item.done and Color3.fromRGB(130, 245, 160) or Color3.fromRGB(235, 240, 248)
		row.Text = item.done and ("✓ " .. item.title) or string.format("%s (%d/%d) +R$%d", item.title, item.cur, item.goal, item.reward)
		row.Parent = scroll
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(0, 7)
		rc.Parent = row
	end
	toggleBtn.Text = string.format("🏆 DESAFIOS (%d/%d)", doneCount, #(list or {}))

	if type(records) == "table" then
		recordsBox.Text = string.format(
			"📊 MEUS RECORDES\nCombo: x%d | Dogões: %d | VIP: %d\nSaltos: %d | Fugas: %d | Anéis: %d",
			records.bestCombo or 0,
			records.totalDogoes or 0,
			records.totalVipRides or 0,
			records.totalJumps or 0,
			records.totalEscapes or 0,
			records.totalRings or 0
		)
	end
end

eventosEvent.OnClientEvent:Connect(function(data)
	if data.kind == "Challenges" then
		renderChallenges(data.list, data.records)
		if data.toast then
			OsascoConfig.PlaySFX("MoedaPickup", 0.45, 1.12)
			showBanner(data.toast, Color3.fromRGB(115, 245, 150), 4.0)
		end
		if data.rushActive then
			globalPill.Text = "⚡ HORA DO RUSH (2x)"
			globalPill.Visible = true
		end
	elseif data.kind == "Banner" or data.kind == "RampLaunch" then
		if data.kind == "Banner" then
			OsascoConfig.PlaySFX("MoedaPickup", 0.42, 1.05)
		end
		showBanner(data.text, data.color, 2.6)
	elseif data.kind == "Rush" or data.kind == "GlobalStatus" then
		if data.active then
			OsascoConfig.PlaySFX("TurboBoost", 0.4, 1.0)
		end
		showBanner(data.text, data.active and Color3.fromRGB(255, 195, 45) or Color3.fromRGB(190, 210, 235), 4.2)
		if data.active and data.badge and data.badge ~= "" then
			globalPill.Text = data.badge
			globalPill.Visible = true
		else
			globalPill.Visible = false
		end
	end
end)

OsascoConfig.SetupResponsiveHUD(gui)

print("Corre Maluco V4: HUD de desafios persistentes, recordes e eventos globais pronto")
