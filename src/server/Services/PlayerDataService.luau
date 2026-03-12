local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Players = game:GetService("Players")

local Knit = require(ReplicatedStorage.Packages.Knit)
local Trove = require(ReplicatedStorage.Packages.Trove)
local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)
local ReplicaService = require(ServerScriptService.ServerPackages.ReplicaService)

local PROFILE_TEMPLATE = {
	Coins = 0,
	Level = 1,
	Exp = 0,
	Inventory = {},
	Quests = {},
}

local PlayerDataService = Knit.CreateService({
	Name = "PlayerDataService",
	Client = {
		DataReady = Knit.CreateSignal(),
	},
})

-- Internal state
PlayerDataService._profiles = {}
PlayerDataService._replicas = {}
PlayerDataService._playerTroves = {}

function PlayerDataService:KnitInit()
	self._store = ProfileStore.New("PlayerData", PROFILE_TEMPLATE)

	local replicaTokenClass = ReplicaService.NewClassToken("PlayerData")
	self._replicaTokenClass = replicaTokenClass
end

function PlayerDataService:KnitStart()
	Players.PlayerAdded:Connect(function(player)
		self:_loadProfile(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		self:_releaseProfile(player)
	end)

	-- Handle players already in-game (late server script start)
	for _, player in Players:GetPlayers() do
		task.spawn(function()
			self:_loadProfile(player)
		end)
	end
end

function PlayerDataService:_loadProfile(player: Player)
	local profile = self._store:StartSessionAsync(
		tostring(player.UserId),
		{ Cancel = player.AncestryChanged }
	)

	if not profile then
		player:Kick("Failed to load data. Please rejoin.")
		return
	end

	profile:AddUserId(player.UserId)
	profile:Reconcile()

	-- Create a Trove for this player's lifetime
	local trove = Trove.new()
	self._playerTroves[player] = trove

	-- Create replica for client replication
	local replica = ReplicaService.NewReplica({
		ClassToken = self._replicaTokenClass,
		Data = profile.Data,
		Replication = player,
	})

	self._profiles[player] = profile
	self._replicas[player] = replica

	-- Listen for session end
	trove:Add(profile.OnSessionEnd:Connect(function()
		self:_releaseProfile(player)
	end))

	self.Client.DataReady:Fire(player)
end

function PlayerDataService:_releaseProfile(player: Player)
	local profile = self._profiles[player]
	if profile then
		profile:EndSession()
	end

	local replica = self._replicas[player]
	if replica then
		replica:Destroy()
	end

	local trove = self._playerTroves[player]
	if trove then
		trove:Destroy()
	end

	self._profiles[player] = nil
	self._replicas[player] = nil
	self._playerTroves[player] = nil
end

function PlayerDataService:GetPlayerData(player: Player): {}?
	local profile = self._profiles[player]
	if profile then
		return profile.Data
	end
	return nil
end

function PlayerDataService:UpdateData(player: Player, key: string, value: any)
	local profile = self._profiles[player]
	local replica = self._replicas[player]
	if profile and replica then
		profile.Data[key] = value
		replica:SetValue({ key }, value)
	end
end

return PlayerDataService
