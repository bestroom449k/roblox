local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Knit = require(ReplicatedStorage.Packages.Knit)

-- Auto-require all services in the Services folder
local servicesFolder = ServerScriptService.Server.Services
for _, module in servicesFolder:GetChildren() do
	if module:IsA("ModuleScript") then
		require(module)
	end
end

Knit.Start():andThen(function()
	print("[Server] Knit started successfully")
end):catch(function(err)
	warn("[Server] Knit start error:", err)
end)
