-- Shared type definitions for player data

export type PlayerData = {
	Coins: number,
	Level: number,
	Exp: number,
	Inventory: { [string]: number },
	Quests: { [string]: QuestProgress },
}

export type QuestProgress = {
	QuestId: string,
	Status: string, -- "active" | "completed" | "failed"
	Progress: { [string]: number },
}

return nil
