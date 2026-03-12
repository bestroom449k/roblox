local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Trove = require(ReplicatedStorage.Packages.Trove)

local DialogueController = Knit.CreateController({
	Name = "DialogueController",
})

function DialogueController:KnitInit()
	self._trove = Trove.new()
	self._isDialogueActive = false
end

function DialogueController:KnitStart()
	local dialogueService = Knit.GetService("DialogueService")

	self._trove:Add(dialogueService.DialogueStarted:Connect(function(npcId)
		self._isDialogueActive = true
		self:_showDialogueUI(npcId)
	end))

	self._trove:Add(dialogueService.DialogueEnded:Connect(function(_npcId)
		self._isDialogueActive = false
		self:_hideDialogueUI()
	end))
end

function DialogueController:_showDialogueUI(npcId: string)
	-- DialogueMaker client integration + Roact UI will go here
	print("[DialogueController] Starting dialogue with:", npcId)
end

function DialogueController:_hideDialogueUI()
	print("[DialogueController] Dialogue ended")
end

return DialogueController
