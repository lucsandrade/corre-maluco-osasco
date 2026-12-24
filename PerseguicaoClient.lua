-- Corre Maluco Osasco V3 — HUD de Estrelas de Bagunça + Flash de Radar (Client)
-- Colar em: StarterPlayer > StarterPlayerScripts > LocalScript (nome sugerido: PerseguicaoClient)
-- Só aparece na tela quando você dispara um radar (zero poluição visual no modo normal!).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local chaseEvent = ReplicatedStorage:WaitForChild("CorreMalucoPerseguicaoEvent")

local oldGui = playerGui:FindFirstChild("CorreMalucoPerseguicaoHUD")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CorreMalucoPerseguicaoHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 15
gui.Parent = playerGui

-- Flash rápido de câmera quando passa voando no radar
local flashFrame = Instance.new("Frame")
flashFrame.Size = UDim2.fromScale(1, 1)
flashFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
flashFrame.BackgroundTransparency = 1
flashFrame.BorderSizePixel = 0
flashFrame.ZIndex = 10
flashFrame.Parent = gui

-- Barra compacta de estrelas (aparece logo abaixo da barra do GPS só durante a perseguição)
local starPill = Instance.new("TextLabel")
starPill.Name = "BarraEstrelas"
starPill.Size = UDim2.fromOffset(250, 30)
starPill.Position = UDim2.new(0.5, -125, 0, 66)
starPill.BackgroundColor3 = Color3.fromRGB(32, 18, 22)
starPill.BackgroundTransparency = 0.12
starPill.Font = Enum.Font.GothamBlack
starPill.TextColor3 = Color3.fromRGB(255, 215, 55)
starPill.TextScaled = true
starPill.Visible = false
starPill.Parent = gui
local spC = Instance.new("UICorner"); spC.CornerRadius = UDim.new(0, 10); spC.Parent = starPill
local spS = Instance.new("UIStroke"); spS.Thickness = 2; spS.Color = Color3.fromRGB(245, 70, 70); spS.Parent = starPill

local toast = Instance.new("TextLabel")
toast.Size = UDim2.fromOffset(400, 34)
toast.Position = UDim2.new(0.5, -200, 0, 104)
toast.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
toast.BackgroundTransparency = 0.12
toast.Font = Enum.Font.GothamBlack
toast.TextColor3 = Color3.fromRGB(255, 225, 75)
toast.TextScaled = true
toast.Visible = false
toast.Parent = gui
local tC = Instance.new("UICorner"); tC.CornerRadius = UDim.new(0, 10); tC.Parent = toast

local stars = 0
local timeLeft = 0
local toastNonce = 0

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

local function triggerCameraFlash()
	task.spawn(function()
		flashFrame.BackgroundTransparency = 0.35
		for i = 1, 8 do
			task.wait(0.035)
			flashFrame.BackgroundTransparency = 0.35 + i * 0.082
		end
		flashFrame.BackgroundTransparency = 1
	end)
end

chaseEvent.OnClientEvent:Connect(function(data)
	if data.kind == "Flash" then
		stars = data.stars or 1
		timeLeft = data.timeLeft or 18
		starPill.Visible = true
		triggerCameraFlash()
		showToast(data.text, Color3.fromRGB(255, 110, 95), 3.2)
	elseif data.kind == "Ended" then
		stars = 0
		timeLeft = 0
		starPill.Visible = false
		local col = data.escaped and Color3.fromRGB(95, 245, 140) or Color3.fromRGB(255, 100, 90)
		showToast(data.text, col, 4.0)
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if stars > 0 and timeLeft > 0 then
		timeLeft = math.max(0, timeLeft - dt)
		local starStr = string.rep("⭐", stars) .. string.rep("☆", 3 - stars)
		starPill.Text = string.format("%s  |  FUGA: %ds", starStr, math.ceil(timeLeft))
	end
end)

-- Escala responsiva (PC + Celular)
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

print("Corre Maluco: HUD de perseguicao pronto")
