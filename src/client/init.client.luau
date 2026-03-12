local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Knit = require(ReplicatedStorage.Packages.Knit)

-- Auto-require all controllers in the Controllers folder
local controllersFolder = Players.LocalPlayer.PlayerScripts.Client.Controllers
for _, module in controllersFolder:GetChildren() do
	if module:IsA("ModuleScript") then
		require(module)
	end
end

Knit.Start():andThen(function()
	print("[Client] Knit started successfully")
end):catch(function(err)
	warn("[Client] Knit start error:", err)
end)
