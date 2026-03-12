local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Trove = require(ReplicatedStorage.Packages.Trove)

local InventoryService = Knit.CreateService({
	Name = "InventoryService",
	Client = {
		InventoryUpdated = Knit.CreateSignal(),
	},
})

function InventoryService:KnitInit()
	self._trove = Trove.new()
end

function InventoryService:KnitStart()
	-- PlayerDataService is available after KnitStart
	self._playerDataService = Knit.GetService("PlayerDataService")
end

function InventoryService:AddItem(player: Player, itemId: string, quantity: number?)
	local data = self._playerDataService:GetPlayerData(player)
	if not data then return false end

	quantity = quantity or 1
	local inventory = data.Inventory

	if inventory[itemId] then
		inventory[itemId] += quantity
	else
		inventory[itemId] = quantity
	end

	self._playerDataService:UpdateData(player, "Inventory", inventory)
	self.Client.InventoryUpdated:Fire(player, inventory)
	return true
end

function InventoryService:RemoveItem(player: Player, itemId: string, quantity: number?)
	local data = self._playerDataService:GetPlayerData(player)
	if not data then return false end

	quantity = quantity or 1
	local inventory = data.Inventory

	if not inventory[itemId] or inventory[itemId] < quantity then
		return false
	end

	inventory[itemId] -= quantity
	if inventory[itemId] <= 0 then
		inventory[itemId] = nil
	end

	self._playerDataService:UpdateData(player, "Inventory", inventory)
	self.Client.InventoryUpdated:Fire(player, inventory)
	return true
end

function InventoryService:GetInventory(player: Player): {}?
	local data = self._playerDataService:GetPlayerData(player)
	if data then
		return data.Inventory
	end
	return nil
end

-- Client-facing method
function InventoryService.Client:GetInventory(player: Player)
	return self.Server:GetInventory(player)
end

return InventoryService
