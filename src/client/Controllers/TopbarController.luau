local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Trove = require(ReplicatedStorage.Packages.Trove)
local TopbarPlus = require(ReplicatedStorage.Packages.TopbarPlus)

local TopbarController = Knit.CreateController({
	Name = "TopbarController",
})

function TopbarController:KnitInit()
	self._trove = Trove.new()
	self._icons = {}
end

function TopbarController:KnitStart()
	local inventoryController = Knit.GetController("InventoryController")

	-- Inventory icon
	local inventoryIcon = TopbarPlus.new()
	inventoryIcon:setName("Inventory")
	inventoryIcon:setLabel("Inventory")
	inventoryIcon:setOrder(1)
	inventoryIcon.toggled:Connect(function(_icon, isSelected)
		if isSelected then
			inventoryController:Toggle()
		else
			inventoryController:Toggle()
		end
	end)

	self._icons.Inventory = inventoryIcon
	self._trove:Add(inventoryIcon)
end

return TopbarController
