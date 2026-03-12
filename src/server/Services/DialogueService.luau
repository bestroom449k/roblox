local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Trove = require(ReplicatedStorage.Packages.Trove)

local DialogueService = Knit.CreateService({
	Name = "DialogueService",
	Client = {
		DialogueStarted = Knit.CreateSignal(),
		DialogueEnded = Knit.CreateSignal(),
	},
})

function DialogueService:KnitInit()
	self._trove = Trove.new()
	self._activeDialogues = {} -- [player] = npcId
end

function DialogueService:KnitStart()
	-- DialogueMaker runtime integration will be set up here
	-- once lib/DialogueMaker is installed
end

function DialogueService:StartDialogue(player: Player, npcId: string)
	if self._activeDialogues[player] then
		return false -- Already in dialogue
	end

	self._activeDialogues[player] = npcId
	self.Client.DialogueStarted:Fire(player, npcId)
	return true
end

function DialogueService:EndDialogue(player: Player)
	local npcId = self._activeDialogues[player]
	if not npcId then return end

	self._activeDialogues[player] = nil
	self.Client.DialogueEnded:Fire(player, npcId)
end

function DialogueService:IsInDialogue(player: Player): boolean
	return self._activeDialogues[player] ~= nil
end

return DialogueService
