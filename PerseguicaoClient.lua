-- Corre Maluco Osasco V4.1 — HUD de Polícia Justa, Sirene e Painel da Cadeia (1º DP + Fiança)
-- Colar em: StarterPlayer > StarterPlayerScripts > LocalScript (nome sugerido: PerseguicaoClient)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local chaseEvent = ReplicatedStorage:WaitForChild("CorreMalucoPerseguicaoEvent")

local oldSiren = SoundService:FindFirstChild("SireneOsasco_Local")
if oldSiren then oldSiren:Destroy() end
local sirenSound = Instance.new("Sound")
sirenSound.Name = "SireneOsasco_Local"
sirenSound.SoundId = (OsascoConfig.SOUNDS and OsascoConfig.SOUNDS.SirenePatrulha) or "rbxassetid://9117810961"
sirenSound.Looped = true
sirenSound.Volume = 0.22
sirenSound.Parent = SoundService

local oldGui = playerGui:FindFirstChild("CorreMalucoPerseguicaoHUD")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CorreMalucoPerseguicaoHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 15
gui.Parent = playerGui

-- Barra de estrelas logo abaixo do GPS (y = 68)
local starPill = Instance.new("TextLabel")
starPill.Name = "BarraEstrelas"
starPill.Size = UDim2.fromOffset(250, 28)
starPill.Position = UDim2.new(0.5, -125, 0, 68)
starPill.BackgroundColor3 = Color3.fromRGB(32, 18, 22)
starPill.BackgroundTransparency = 0.12
starPill.Font = Enum.Font.GothamBlack
starPill.TextColor3 = Color3.fromRGB(255, 215, 55)
starPill.TextScaled = true
starPill.Visible = false
starPill.Parent = gui
local spC = Instance.new("UICorner"); spC.CornerRadius = UDim.new(0, 10); spC.Parent = starPill
local spS = Instance.new("UIStroke"); spS.Thickness = 2; spS.Color = Color3.fromRGB(245, 70, 70); spS.Parent = starPill

-- Toast policial (y = 168 — zero sobreposição com GPS, FalaPassageiro e BannerEvento!)
local toast = Instance.new("TextLabel")
toast.Size = UDim2.fromOffset(420, 32)
toast.Position = UDim2.new(0.5, -210, 0, 168)
toast.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
toast.BackgroundTransparency = 0.1
toast.Font = Enum.Font.GothamBlack
toast.TextColor3 = Color3.fromRGB(255, 225, 75)
toast.TextScaled = true
toast.Visible = false
toast.Parent = gui
local tC = Instance.new("UICorner"); tC.CornerRadius = UDim.new(0, 10); tC.Parent = toast

-- Painel da Cadeia (1º DP de Osasco) com botão de Fiança
local jailFrame = Instance.new("Frame")
jailFrame.Name = "PainelCadeia"
jailFrame.Size = UDim2.fromOffset(340, 150)
jailFrame.Position = UDim2.new(0.5, -170, 0.34, 0)
jailFrame.BackgroundColor3 = Color3.fromRGB(22, 18, 24)
jailFrame.BackgroundTransparency = 0.06
jailFrame.Visible = false
jailFrame.Parent = gui
local jfC = Instance.new("UICorner"); jfC.CornerRadius = UDim.new(0, 16); jfC.Parent = jailFrame
local jfS = Instance.new("UIStroke"); jfS.Thickness = 3; jfS.Color = Color3.fromRGB(235, 70, 70); jfS.Parent = jailFrame

local jailTitle = Instance.new("TextLabel")
jailTitle.Size = UDim2.new(1, -20, 0, 34)
jailTitle.Position = UDim2.fromOffset(10, 10)
jailTitle.BackgroundTransparency = 1
jailTitle.Font = Enum.Font.GothamBlack
jailTitle.TextColor3 = Color3.fromRGB(255, 95, 85)
jailTitle.TextScaled = true
jailTitle.Text = "⛓️ PRESO NO 1º DP DE OSASCO"
jailTitle.Parent = jailFrame

local jailInfo = Instance.new("TextLabel")
jailInfo.Size = UDim2.new(1, -20, 0, 44)
jailInfo.Position = UDim2.fromOffset(10, 44)
jailInfo.BackgroundTransparency = 1
jailInfo.Font = Enum.Font.GothamBold
jailInfo.TextColor3 = Color3.fromRGB(240, 242, 248)
jailInfo.TextScaled = true
jailInfo.Text = "Solto em 12s"
jailInfo.Parent = jailFrame

local bailBtn = Instance.new("TextButton")
bailBtn.Name = "BotaoFianca"
bailBtn.Size = UDim2.fromOffset(240, 42)
bailBtn.Position = UDim2.new(0.5, -120, 1, -54)
bailBtn.BackgroundColor3 = Color3.fromRGB(55, 175, 95)
bailBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
bailBtn.Font = Enum.Font.GothamBlack
bailBtn.TextScaled = true
bailBtn.Text = "💸 PAGAR FIANÇA (R$ 60)"
bailBtn.Parent = jailFrame
local bbC = Instance.new("UICorner"); bbC.CornerRadius = UDim.new(0, 10); bbC.Parent = bailBtn

bailBtn.MouseButton1Click:Connect(function()
	chaseEvent:FireServer("PayBail")
end)

local stars, timeLeft, jailTimeLeft, jailFine, toastNonce = 0, 0, 0, 0, 0

local function showToast(text, col, duration)
	toastNonce += 1
	local myNonce = toastNonce
	toast.Text = text
	toast.TextColor3 = col
	toast.Visible = true
	task.delay(duration or 3.5, function()
		if toastNonce == myNonce then
			toast.Visible = false
		end
	end)
end

chaseEvent.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" then return end
	if data.kind == "Wanted" then
		stars = data.stars or 1
		timeLeft = data.timeLeft or 20
		starPill.Visible = true
		OsascoConfig.PlaySFX("TurboBoost", 0.38, 0.85)
		showToast(data.text, Color3.fromRGB(255, 110, 95), 3.4)
	elseif data.kind == "Warn" then
		showToast(data.text, Color3.fromRGB(255, 210, 75), 3.2)
	elseif data.kind == "Ended" then
		stars = 0
		timeLeft = 0
		starPill.Visible = false
		if sirenSound.IsPlaying then sirenSound:Stop() end
		if data.escaped then OsascoConfig.PlaySFX("DinheiroCash", 0.5, 1.0) end
		showToast(data.text, data.escaped and Color3.fromRGB(95, 245, 140) or Color3.fromRGB(255, 100, 90), 4.0)
	elseif data.kind == "Jailed" then
		stars = 0
		timeLeft = 0
		starPill.Visible = false
		if sirenSound.IsPlaying then sirenSound:Stop() end
		jailTimeLeft = data.duration or 12
		jailFine = data.fine or 40
		bailBtn.Text = string.format("💸 PAGAR FIANÇA (R$ %d)", data.bailCost or 60)
		jailFrame.Visible = true
		OsascoConfig.PlaySFX("Impacto", 0.5, 0.72)
		showToast(data.text, Color3.fromRGB(255, 95, 85), 4.2)
	elseif data.kind == "Released" then
		jailTimeLeft = 0
		jailFrame.Visible = false
		OsascoConfig.PlaySFX("DinheiroCash", 0.42, 1.1)
		showToast(data.text, Color3.fromRGB(95, 245, 140), 3.8)
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if stars > 0 and timeLeft > 0 then
		timeLeft = math.max(0, timeLeft - dt)
		local starStr = string.rep("⭐", stars) .. string.rep("☆", 3 - stars)
		starPill.Text = string.format("%s  |  FUGA: %ds", starStr, math.ceil(timeLeft))
		if workspace:GetAttribute("OsascoAudioMode") == "MUDO" then
			if sirenSound.IsPlaying then sirenSound:Stop() end
		elseif not sirenSound.IsPlaying then
			pcall(function() sirenSound:Play() end)
		end
	elseif sirenSound.IsPlaying then
		sirenSound:Stop()
	end

	if jailTimeLeft > 0 then
		jailTimeLeft = math.max(0, jailTimeLeft - dt)
		jailInfo.Text = string.format("Multa aplicada: -R$ %d\nSolto automaticamente em %ds", jailFine, math.ceil(jailTimeLeft))
	end
end)

OsascoConfig.SetupResponsiveHUD(gui, { applyStrokes = false })

print("Corre Maluco V4.1: HUD de policia justa e cadeia pronto")
