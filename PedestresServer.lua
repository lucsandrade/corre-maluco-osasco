-- Corre Maluco Osasco V4 — Pedestres migrados para o Cliente (zero tráfego de rede!)
-- Colar em: ServerScriptService > Script (nome sugerido: PedestresServer)
-- Os pedestres agora são renderizados e animados localmente em StarterPlayerScripts/AmbienteClient.

local Workspace = game:GetService("Workspace")

local oldFolder = Workspace:FindFirstChild("PedestresOsasco")
if oldFolder then
	oldFolder:Destroy()
end

Workspace:SetAttribute("OsascoPedestresClientMode", true)
print("Corre Maluco V4: pedestres em modo cliente (economia de rede ativa)")
