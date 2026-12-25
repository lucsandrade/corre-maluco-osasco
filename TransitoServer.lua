-- Corre Maluco Osasco V7 — Trânsito Orgânico Seguindo as Curvas Reais (Polyline Waypoints)
-- Colar em: ServerScriptService > Script (nome sugerido: TransitoServer)

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local OsascoConfig = require(ReplicatedStorage:WaitForChild("OsascoConfig"))
local vehAssets = ServerStorage:FindFirstChild("OsascoAssets") and ServerStorage.OsascoAssets:FindFirstChild("Vehicles")
local trafficTpl = vehAssets and vehAssets:FindFirstChild("traffic")
local busTpl = vehAssets and vehAssets:FindFirstChild("onibus")

local FOLDER_NAME = "TransitoOsasco"
local oldFolder = Workspace:FindFirstChild(FOLDER_NAME)
if oldFolder then
	oldFolder:Destroy()
end
local trafficFolder = Instance.new("Folder")
trafficFolder.Name = FOLDER_NAME
trafficFolder.Parent = Workspace

local roadById = {}
for _, r in ipairs(OsascoConfig.ROADS) do
	roadById[r.id] = r
end

local function makePart(parent, name, size, relCF, rootCF, color, material, canCollide, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Shape = shape or Enum.PartType.Block
	p.CFrame = rootCF * relCF
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = canCollide == true
	p.CanQuery = (canCollide == true)
	p.CanTouch = (canCollide == true)
	if canCollide == true then
		p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.08, 0.0, 100, 100)
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function addBusSign(board, face, text)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 22
	gui.Parent = board
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(0.95, 0.85)
	lbl.Position = UDim2.fromScale(0.025, 0.075)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = Color3.fromRGB(255, 225, 65)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Parent = gui
end

local function createTrafficCar(index, color)
	local model = Instance.new("Model")
	model.Name = "CarroTransito_" .. tostring(index)
	model.Parent = trafficFolder
	local rootCF = CFrame.new(0, 3, 0)
	local body = makePart(model, "Corpo", Vector3.new(6.8, 2.6, 13.4), CFrame.new(), rootCF, color, Enum.Material.SmoothPlastic, true)
	model.PrimaryPart = body
	if trafficTpl and trafficTpl:IsA("Model") and trafficTpl.PrimaryPart then
		body.Transparency = 1
		local shell = trafficTpl:Clone()
		shell.Name = "Carroceria3D"
		local halfH = shell:GetAttribute("HalfHeight") or 2.15
		for _, d in ipairs(shell:GetDescendants()) do
			if d:IsA("WeldConstraint") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
				if d:GetAttribute("SkinRole") == "Primary" then
					d.Color = color
					local sa = d:IsA("MeshPart") and d:FindFirstChildOfClass("SurfaceAppearance") or nil
					if sa then sa.Color = color end
					d.Reflectance = 0.25
				end
			end
		end
		shell.Parent = model
		shell:PivotTo(rootCF * CFrame.new(0, -1.3 + halfH, 0))
		makePart(model, "Farol", Vector3.new(4.4, 0.45, 0.2), CFrame.new(0, -0.1, -6.7), rootCF, Color3.fromRGB(255, 248, 200), Enum.Material.Neon, false)
		makePart(model, "Lanterna", Vector3.new(4.4, 0.45, 0.2), CFrame.new(0, -0.1, 6.7), rootCF, Color3.fromRGB(215, 35, 35), Enum.Material.Neon, false)
		return model
	end
	makePart(model, "Cabine", Vector3.new(6.0, 2.0, 6.2), CFrame.new(0, 1.9, 0.5), rootCF, color, Enum.Material.SmoothPlastic, false)
	makePart(model, "Vidros", Vector3.new(6.15, 1.4, 5.4), CFrame.new(0, 1.95, 0.5), rootCF, Color3.fromRGB(65, 105, 145), Enum.Material.Glass, false)
	makePart(model, "Farol", Vector3.new(5.6, 0.6, 0.25), CFrame.new(0, 0.15, -6.55), rootCF, Color3.fromRGB(255, 248, 200), Enum.Material.Neon, false)
	makePart(model, "Lanterna", Vector3.new(5.6, 0.6, 0.25), CFrame.new(0, 0.15, 6.55), rootCF, Color3.fromRGB(215, 35, 35), Enum.Material.Neon, false)
	makePart(model, "RodasF", Vector3.new(7.2, 2.2, 2.2), CFrame.new(0, -1.0, -4.0), rootCF, Color3.fromRGB(32, 34, 38), Enum.Material.SmoothPlastic, false, Enum.PartType.Cylinder)
	makePart(model, "RodasT", Vector3.new(7.2, 2.2, 2.2), CFrame.new(0, -1.0, 4.0), rootCF, Color3.fromRGB(32, 34, 38), Enum.Material.SmoothPlastic, false, Enum.PartType.Cylinder)
	return model
end

local function createOsascoBus(index, mainColor, stripeColor, routeText)
	local model = Instance.new("Model")
	model.Name = "OnibusOsasco_" .. tostring(index)
	model.Parent = trafficFolder
	local rootCF = CFrame.new(0, 5.5, 0)
	local body = makePart(model, "CorpoOnibus", Vector3.new(7.2, 6.4, 23.8), CFrame.new(), rootCF, mainColor, Enum.Material.SmoothPlastic, true)
	model.PrimaryPart = body
	if busTpl and busTpl:IsA("Model") and busTpl.PrimaryPart then
		body.Transparency = 1
		local shell = busTpl:Clone()
		shell.Name = "Carroceria3D"
		local halfH = shell:GetAttribute("HalfHeight") or 2.85
		for _, d in ipairs(shell:GetDescendants()) do
			if d:IsA("WeldConstraint") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored = true
				d.CanCollide = false
				d.CanQuery = false
				d.CanTouch = false
				if d:GetAttribute("SkinRole") == "Primary" then
					d.Color = stripeColor
				end
			end
		end
		shell.Parent = model
		shell:PivotTo(rootCF * CFrame.new(0, -3.2 + halfH, 0))
		local letreiro = makePart(model, "LetreiroLinha", Vector3.new(4.2, 0.85, 0.25), CFrame.new(0, -3.2 + halfH * 1.65, -11.9), rootCF, Color3.fromRGB(20, 22, 28), Enum.Material.SmoothPlastic, false)
		addBusSign(letreiro, Enum.NormalId.Front, routeText)
		return model
	end
	makePart(model, "FaixaOnibus", Vector3.new(8.35, 1.8, 24.6), CFrame.new(0, -1.1, 0), rootCF, stripeColor, Enum.Material.SmoothPlastic, false)
	makePart(model, "JanelasLaterais", Vector3.new(8.35, 2.8, 20.5), CFrame.new(0, 1.3, 0.5), rootCF, Color3.fromRGB(58, 92, 130), Enum.Material.Glass, false)
	makePart(model, "ParaBrisaOnibus", Vector3.new(7.4, 3.2, 0.3), CFrame.new(0, 1.0, -12.3), rootCF, Color3.fromRGB(72, 118, 165), Enum.Material.Glass, false)
	local letreiro = makePart(model, "LetreiroLinha", Vector3.new(6.4, 1.1, 0.3), CFrame.new(0, 2.85, -12.35), rootCF, Color3.fromRGB(20, 22, 28), Enum.Material.SmoothPlastic, false)
	addBusSign(letreiro, Enum.NormalId.Front, routeText)
	return model
end

local carColors = {
	Color3.fromRGB(215, 55, 55), Color3.fromRGB(50, 115, 205), Color3.fromRGB(230, 234, 240),
	Color3.fromRGB(130, 138, 148), Color3.fromRGB(55, 165, 90), Color3.fromRGB(55, 62, 74), Color3.fromRGB(235, 130, 40),
}
local busRoutes = { "KM 18 ↔ CENTRO", "AUTONOMISTAS EXPRESS", "SHOPPING UNIÃO ↔ QUITAÚNA", "CASTELLO EXPRESS" }

local vehicles = {}
local vIndex = 0

local function buildPolylineLength(pts)
	local segs, total = {}, 0
	for i = 1, #pts - 1 do
		local ax, az = pts[i][1], pts[i][2]
		local bx, bz = pts[i + 1][1], pts[i + 1][2]
		local len = math.sqrt((bx - ax) ^ 2 + (bz - az) ^ 2)
		table.insert(segs, { ax = ax, az = az, bx = bx, bz = bz, len = len, startDist = total })
		total += len
	end
	return segs, total
end

local function sampleRoad(segs, totalLen, dist, laneOffset)
	local d = dist % totalLen
	if d < 0 then d += totalLen end
	for _, s in ipairs(segs) do
		if d <= s.startDist + s.len or s == segs[#segs] then
			local t = s.len > 0 and math.clamp((d - s.startDist) / s.len, 0, 1) or 0
			local cx = s.ax + (s.bx - s.ax) * t
			local cz = s.az + (s.bz - s.az) * t
			local dx, dz = s.bx - s.ax, s.bz - s.az
			local inv = s.len > 0 and (1 / s.len) or 1
			local ux, uz = dx * inv, dz * inv
			local nx, nz = -uz, ux
			return cx + nx * laneOffset, cz + nz * laneOffset, ux, uz
		end
	end
	return 0, 0, 1, 0
end

local function spawnOnRoad(roadId, count, isBus, speed, laneDist)
	local road = roadById[roadId]
	if not road then return end
	local segs, totalLen = buildPolylineLength(road.points)
	for i = 1, count do
		vIndex += 1
		local dir = (i % 2 == 1) and 1 or -1
		local startDist = (i / count) * totalLen
		local model = isBus
			and createOsascoBus(vIndex, Color3.fromRGB(238, 242, 246), dir > 0 and Color3.fromRGB(38, 105, 195) or Color3.fromRGB(48, 158, 78), busRoutes[(vIndex % #busRoutes) + 1])
			or createTrafficCar(vIndex, carColors[(vIndex % #carColors) + 1])
		table.insert(vehicles, {
			model = model,
			segs = segs,
			totalLen = totalLen,
			dist = startDist,
			dir = dir,
			lane = dir * laneDist,
			y = isBus and 5.5 or 2.95,
			speed = speed + (i % 3) * 3,
			curSpeed = speed,
			halfLen = isBus and 13.5 or 7.5,
			px = 0, pz = 0,
		})
	end
end

spawnOnRoad("CastelloBranco_SP280", 10, false, 54, 15)
spawnOnRoad("Av_Autonomistas", 12, false, 36, 12)
spawnOnRoad("Av_Autonomistas", 4, true, 27, 20)
spawnOnRoad("Rodoanel_SP021", 4, false, 48, 13)
spawnOnRoad("Av_Hildebrando_Feijo", 2, false, 30, 8)
spawnOnRoad("Av_Brasil_Bonfim", 2, false, 32, 9)
spawnOnRoad("Av_SantoAntonio", 2, false, 30, 8)
spawnOnRoad("Av_Eucalipto_DasFlores", 2, false, 29, 8)

local cachedCarsFolder = Workspace:FindFirstChild("CarrosOsasco")

task.spawn(function()
	while trafficFolder.Parent do
		local dt = task.wait(0.05)
		if not cachedCarsFolder or not cachedCarsFolder.Parent then
			cachedCarsFolder = Workspace:FindFirstChild("CarrosOsasco")
		end
		for _, v in ipairs(vehicles) do
			if v.model.Parent then
				local targetSpeed = v.speed
				local x, z, ux, uz = sampleRoad(v.segs, v.totalLen, v.dist, v.lane)
				if cachedCarsFolder then
					local fx, fz = ux * v.dir, uz * v.dir
					for _, car in ipairs(cachedCarsFolder:GetChildren()) do
						local ch = car:FindFirstChild("Chassi")
						if ch then
							local dx, dz = ch.Position.X - x, ch.Position.Z - z
							local ahead = dx * fx + dz * fz
							local lat = math.abs(-dx * fz + dz * fx)
							if lat < 9.5 and ahead > v.halfLen and ahead < v.halfLen + 26 then
								targetSpeed = 0
								break
							end
						end
					end
				end
				v.curSpeed = v.curSpeed + (targetSpeed - v.curSpeed) * math.min(dt * 6, 1)
				if v.curSpeed > 0.3 then
					v.dist += v.dir * v.curSpeed * dt
					if v.dist > v.totalLen then
						v.dist = v.totalLen
						v.dir = -1
						v.lane = -math.abs(v.lane)
					elseif v.dist < 0 then
						v.dist = 0
						v.dir = 1
						v.lane = math.abs(v.lane)
					end
				end
				local nx, nz, nux, nuz = sampleRoad(v.segs, v.totalLen, v.dist, v.lane)
				v.px, v.pz = nx, nz
				local pos = Vector3.new(nx, v.y, nz)
				local look = Vector3.new(nx + nux * v.dir * 10, v.y, nz + nuz * v.dir * 10)
				v.model:PivotTo(CFrame.lookAt(pos, look))
			end
		end
	end
end)

print("Corre Maluco V7 (GTA Osasco): transito organico por waypoints pronto (" .. tostring(#vehicles) .. " veiculos)")
