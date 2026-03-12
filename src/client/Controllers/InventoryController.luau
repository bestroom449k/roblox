local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Trove = require(ReplicatedStorage.Packages.Trove)

local InventoryController = Knit.CreateController({
	Name = "InventoryController",
})

function InventoryController:KnitInit()
	self._trove = Trove.new()
	self._inventory = {}
	self._isOpen = false
end

function InventoryController:KnitStart()
	local inventoryService = Knit.GetService("InventoryService")

	self._trove:Add(inventoryService.InventoryUpdated:Connect(function(inventory)
		self._inventory = inventory
		self:_refreshUI()
	end))

	-- Fetch initial inventory
	inventoryService:GetInventory():andThen(function(inventory)
		if inventory then
			self._inventory = inventory
			self:_refreshUI()
		end
	end)
end

function InventoryController:Toggle()
	self._isOpen = not self._isOpen
	self:_refreshUI()
end

function InventoryController:GetInventory()
	return self._inventory
end

function InventoryController:_refreshUI()
	-- Roact UI update will be implemented here
	-- Uses UIController:MountElement to render inventory panel
end

return InventoryController
