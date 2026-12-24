-- Corre Maluco Osasco — Interface da Garagem de Skins (Client)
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
openBtn.Text = "🎨 SKINS"
openBtn.Parent = gui
local openCorner = Instance.new("UICorner")
openCorner.CornerRadius = UDim.new(0, 10)
openCorner.Parent = openBtn

local panel = Instance.new("Frame")
panel.Name = "PainelGaragem"
panel.Size = UDim2.fromOffset(440, 340)
panel.Position = UDim2.new(0.5, -220, 0.5, -170)
panel.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
panel.BackgroundTransparency = 0.06
panel.Visible = false
panel.Parent = gui
local pCorner = Instance.new("UICorner")
pCorner.CornerRadius = UDim.new(0, 16)
pCorner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 38)
title.Position = UDim2.fromOffset(14, 8)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBlack
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 220, 75)
title.TextScaled = true
title.Text = "GARAGEM DE OSASCO — SKINS"
title.Parent = panel

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(34, 34)
closeBtn.Position = UDim2.new(1, -44, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(200, 55, 55)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextScaled = true
closeBtn.Text = "X"
closeBtn.Parent = panel
local cCorner = Instance.new("UICorner")
cCorner.CornerRadius = UDim.new(0, 8)
cCorner.Parent = closeBtn

local toastLabel = Instance.new("TextLabel")
toastLabel.Size = UDim2.new(1, -28, 0, 24)
toastLabel.Position = UDim2.fromOffset(14, 48)
toastLabel.BackgroundTransparency = 1
toastLabel.Font = Enum.Font.GothamBold
toastLabel.TextXAlignment = Enum.TextXAlignment.Left
toastLabel.TextColor3 = Color3.fromRGB(120, 240, 150)
toastLabel.TextScaled = true
toastLabel.Text = "Ganhe dinheiro nas corridas para desbloquear novas skins!"
toastLabel.Parent = panel

local listFrame = Instance.new("ScrollingFrame")
listFrame.Size = UDim2.new(1, -24, 1, -86)
listFrame.Position = UDim2.fromOffset(12, 76)
listFrame.BackgroundTransparency = 1
listFrame.ScrollBarThickness = 6
listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
listFrame.Parent = panel

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.fromOffset(198, 76)
grid.CellPadding = UDim2.fromOffset(10, 10)
grid.Parent = listFrame

local function renderCatalog(data)
	for _, ch in ipairs(listFrame:GetChildren()) do if ch:IsA("Frame") then ch:Destroy() end end
	for _, sk in ipairs(data.catalog or {}) do
		local isOwned = data.owned and data.owned[sk.id]
		local isEquipped = data.equipped == sk.id

		local card = Instance.new("Frame")
		card.BackgroundColor3 = Color3.fromRGB(30, 36, 48)
		card.Parent = listFrame
		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(0, 10)
		cc.Parent = card

		local swatch = Instance.new("Frame")
		swatch.Size = UDim2.fromOffset(26, 56)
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
		nameLbl.Size = UDim2.fromOffset(152, 28)
		nameLbl.Position = UDim2.fromOffset(40, 6)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Font = Enum.Font.GothamBlack
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextColor3 = Color3.fromRGB(245, 248, 252)
		nameLbl.TextScaled = true
		nameLbl.Text = sk.name .. (sk.hasGlow and " ✨" or "")
		nameLbl.Parent = card

		local actionBtn = Instance.new("TextButton")
		actionBtn.Size = UDim2.fromOffset(148, 30)
		actionBtn.Position = UDim2.fromOffset(40, 38)
		actionBtn.Font = Enum.Font.GothamBlack
		actionBtn.TextScaled = true
		actionBtn.Parent = card
		local ac = Instance.new("UICorner")
		ac.CornerRadius = UDim.new(0, 8)
		ac.Parent = actionBtn

		if isEquipped then
			actionBtn.Text = "EQUIPADA ✓"
			actionBtn.BackgroundColor3 = Color3.fromRGB(55, 175, 95)
			actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		elseif isOwned then
			actionBtn.Text = "EQUIPAR"
			actionBtn.BackgroundColor3 = Color3.fromRGB(50, 125, 220)
			actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		else
			actionBtn.Text = "COMPRAR R$ " .. tostring(sk.price)
			actionBtn.BackgroundColor3 = Color3.fromRGB(240, 175, 35)
			actionBtn.TextColor3 = Color3.fromRGB(20, 24, 32)
		end

		actionBtn.MouseButton1Click:Connect(function()
			garagemEvent:FireServer("SelectOrBuy", sk.id)
		end)
	end
end

openBtn.MouseButton1Click:Connect(function()
	panel.Visible = not panel.Visible
	if panel.Visible then garagemEvent:FireServer("RequestSync") end
end)
closeBtn.MouseButton1Click:Connect(function() panel.Visible = false end)

garagemEvent.OnClientEvent:Connect(function(data)
	if data.kind == "Sync" then
		renderCatalog(data)
		if data.toast then toastLabel.Text = data.toast end
	end
end)
garagemEvent:FireServer("RequestSync")

-- V2.1: Polimento visual responsivo (PC + Celular) com UIScale, UIStroke e safe-zone de touch
local _UIS = game:GetService("UserInputService")
local function _setupResponsiveHUD(targetGui, isMiniMapGui)
	local uiScale = targetGui:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	uiScale.Parent = targetGui
	local function _refreshScale()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		local s = math.clamp(math.min(vp.X / 1280, vp.Y / 720), 0.62, 1.05)
		uiScale.Scale = s
	end
	_refreshScale()
	local cam = workspace.CurrentCamera
	if cam then cam:GetPropertyChangedSignal("ViewportSize"):Connect(_refreshScale) end
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		local c = workspace.CurrentCamera
		if c then _refreshScale(); c:GetPropertyChangedSignal("ViewportSize"):Connect(_refreshScale) end
	end)

	-- Aplica borda elegante (UIStroke) nos painéis e botões principais
	for _, d in ipairs(targetGui:GetDescendants()) do
		if (d:IsA("Frame") or d:IsA("TextButton") or d:IsA("TextLabel")) and d.BackgroundTransparency < 0.8 then
			if d.Parent == targetGui then
				if not d:FindFirstChildOfClass("UIStroke") then
					local st = Instance.new("UIStroke")
					st.Thickness = 2
					st.Transparency = 0.35
					st.Color = Color3.fromRGB(255, 210, 65)
					st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					st.Parent = d
				end
			end
		end
	end

	-- No celular (touch), move o minimapa para o meio-esquerdo para não atrapalhar o joystick virtual
	if isMiniMapGui and _UIS.TouchEnabled then
		local mm = targetGui:FindFirstChild("MinimapaOsasco")
		if mm then
			mm.Position = UDim2.new(0, 12, 0.36, 0)
		end
	end
end

_setupResponsiveHUD(gui, false)

print("Corre Maluco: HUD da garagem pronto")
