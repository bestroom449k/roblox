-- Item definitions for the RPG
-- Add items here as the game develops

export type ItemDef = {
	Id: string,
	Name: string,
	Description: string,
	Type: string, -- "weapon" | "armor" | "consumable" | "material" | "quest"
	Rarity: string, -- "common" | "uncommon" | "rare" | "epic" | "legendary"
	MaxStack: number,
	Properties: { [string]: any }?,
}

local Items: { [string]: ItemDef } = {
	-- Example item (replace with real items)
	["wooden_sword"] = {
		Id = "wooden_sword",
		Name = "Wooden Sword",
		Description = "A basic training sword.",
		Type = "weapon",
		Rarity = "common",
		MaxStack = 1,
		Properties = {
			Damage = 5,
			AttackSpeed = 1.0,
		},
	},
}

return Items
