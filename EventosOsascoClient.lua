-- Corre Maluco Osasco — HUD de Desafios, Banners de Recompensa e Hora do Rush (Client)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local eventosEvent = ReplicatedStorage:WaitForChild("CorreMalucoEventosEvent")

local oldGui = playerGui:FindFirstChild("CorreMalucoEventosHUD")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "CorreMalucoEventosHUD"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "BotaoDesafios"
toggleBtn.Size = UDim2.fromOffset(128, 32)
toggleBtn.Position = UDim2.new(1, -142, 0.34, 38)
toggleBtn.BackgroundColor3 = Color3.fromRGB(32, 42, 60)
toggleBtn.TextColor3 = Color3.fromRGB(255, 220, 75)
toggleBtn.Font = Enum.Font.GothamBlack
toggleBtn.TextScaled = true
toggleBtn.Text = "🏆 DESAFIOS (0/4)"
toggleBtn.Parent = gui
local tCorner = Instance.new("UICorner"); tCorner.CornerRadius = UDim.new(0, 10); tCorner.Parent = toggleBtn

local panel = Instance.new("Frame")
panel.Name = "PainelDesafios"
panel.Size = UDim2.fromOffset(250, 168)
panel.Position = UDim2.new(1, -264, 0.34, 76)
panel.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
panel.BackgroundTransparency = 0.14
panel.Visible = false
panel.Parent = gui
local pCorner = Instance.new("UICorner"); pCorner.CornerRadius = UDim.new(0, 12); pCorner.Parent = panel

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6); layout.HorizontalAlignment = Enum.HorizontalAlignment.Center; layout.Parent = panel
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 8); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8); pad.Parent = panel

toggleBtn.MouseButton1Click:Connect(function() panel.Visible = not panel.Visible end)

local banner = Instance.new("TextLabel")
banner.Name = "BannerEvento"
banner.Size = UDim2.fromOffset(420, 40)
banner.Position = UDim2.new(0.5, -210, 0, 152)
banner.BackgroundColor3 = Color3.fromRGB(20, 26, 36)
banner.BackgroundTransparency = 0.1
banner.Font = Enum.Font.GothamBlack
banner.TextColor3 = Color3.fromRGB(255, 225, 70)
banner.TextScaled = true
banner.Visible = false
banner.Parent = gui
local bCorner = Instance.new("UICorner"); bCorner.CornerRadius = UDim.new(0, 10); bCorner.Parent = banner

local bannerNonce = 0
local function showBanner(text, color, duration)
	bannerNonce += 1
	local myNonce = bannerNonce
	banner.Text = text
	banner.TextColor3 = color or Color3.fromRGB(255, 225, 70)
	banner.Visible = true
	task.delay(duration or 3.0, function() if bannerNonce == myNonce then banner.Visible = false end end)
end

local function renderChallenges(list)
	for _, ch in ipairs(panel:GetChildren()) do if ch:IsA("TextLabel") then ch:Destroy() end end
	local doneCount = 0
	for _, item in ipairs(list or {}) do
		if item.done then doneCount += 1 end
		local row = Instance.new("TextLabel")
		row.Size = UDim2.new(1, 0, 0, 32)
		row.BackgroundColor3 = item.done and Color3.fromRGB(35, 75, 50) or Color3.fromRGB(30, 36, 48)
		row.Font = Enum.Font.GothamBold; row.TextScaled = true
		row.TextColor3 = item.done and Color3.fromRGB(130, 245, 160) or Color3.fromRGB(235, 240, 248)
		row.Text = item.done and ("✓ " .. item.title) or string.format("%s (%d/%d) +R$%d", item.title, item.cur, item.goal, item.reward)
		row.Parent = panel
		local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 8); rc.Parent = row
	end
	toggleBtn.Text = string.format("🏆 DESAFIOS (%d/%d)", doneCount, #(list or {}))
end

eventosEvent.OnClientEvent:Connect(function(data)
	if data.kind == "Challenges" then
		renderChallenges(data.list)
		if data.toast then showBanner(data.toast, Color3.fromRGB(115, 245, 150), 4.0) end
	elseif data.kind == "Banner" then
		showBanner(data.text, data.color, 2.5)
	elseif data.kind == "Rush" then
		showBanner(data.text, data.active and Color3.fromRGB(255, 195, 45) or Color3.fromRGB(190, 210, 235), 4.5)
	end
end)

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

print("Corre Maluco: HUD de eventos e desafios pronto")
