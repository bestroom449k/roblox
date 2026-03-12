local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Roact = require(ReplicatedStorage.Packages.Roact)
local Trove = require(ReplicatedStorage.Packages.Trove)

local UIController = Knit.CreateController({
	Name = "UIController",
})

function UIController:KnitInit()
	self._trove = Trove.new()
	self._mountedElements = {}
end

function UIController:KnitStart()
	-- Mount initial UI elements here
end

function UIController:MountElement(name: string, element: any, parent: Instance)
	if self._mountedElements[name] then
		Roact.unmount(self._mountedElements[name])
	end
	self._mountedElements[name] = Roact.mount(element, parent, name)
end

function UIController:UnmountElement(name: string)
	local handle = self._mountedElements[name]
	if handle then
		Roact.unmount(handle)
		self._mountedElements[name] = nil
	end
end

return UIController
