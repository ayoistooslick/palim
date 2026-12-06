class_name PalimCharacters
extends RefCounted
## Playable runners. They all move with the same physics — no hidden stats, no
## pay-to-win — so choosing a character is about who you want to ride with, not
## about buying an advantage. Roster unlocks come from campaign progress.

const LIST: Array[Dictionary] = [
	{
		"id": "adaeze",
		"name": "Adaeze",
		"role": "Lead runner",
		"tag": "carries the ledger",
		"tint": "1F2A44",
		"accent": "C6F24E",
		"unlock": 0,
		"lines": [
			"I no dey shout. I just dey arrive.",
			"If the board is wrong, we correct am — with working.",
		],
	},
	{
		"id": "tunde",
		"name": "Tunde",
		"role": "Numbers guy",
		"tag": "counts before he talks",
		"tint": "7A3E12",
		"accent": "F2A03D",
		"unlock": 0,
		"lines": [
			"Base ten is a habit, not a law.",
			"Any number can lie. Check the place value.",
		],
	},
	{
		"id": "amaka",
		"name": "Amaka",
		"role": "Press club",
		"tag": "reads the room first",
		"tint": "2E2A6B",
		"accent": "B49BFF",
		"unlock": 3,
		"lines": [
			"Register na the difference between 'come here' and 'kindly approach'.",
			"Write for the person reading, not the person marking.",
		],
	},
	{
		"id": "chidi",
		"name": "Chidi",
		"role": "Site engineer",
		"tag": "measures twice",
		"tint": "1D3A4F",
		"accent": "6FD3F2",
		"unlock": 6,
		"lines": [
			"Everything get momentum — including your excuses.",
			"Measure am first. Guess later, if you must.",
		],
	},
	{
		"id": "nneka",
		"name": "Nneka",
		"role": "Creek clinic",
		"tag": "keeps things alive",
		"tint": "24402A",
		"accent": "8FE07A",
		"unlock": 9,
		"lines": [
			"No leaf dey photosynthesise for darkness. Light na the job.",
			"Everything wey live dey linked — even the small ones.",
		],
	},
	{
		"id": "sadiq",
		"name": "Sadiq",
		"role": "Works chemist",
		"tag": "never pours blind",
		"tint": "3A2340",
		"accent": "F07AB8",
		"unlock": 12,
		"lines": [
			"Reaction no dey wait for permission. Balance am first.",
			"That colour is not decoration. That colour is a pH.",
		],
	},
]


static func all() -> Array[Dictionary]:
	return LIST


static func get_character(id: String) -> Dictionary:
	for entry in LIST:
		if str(entry.get("id", "")) == id:
			return entry
	return LIST[0]


static func tint(id: String) -> Color:
	return Color(str(get_character(id).get("tint", "1F2A44")))


static func accent(id: String) -> Color:
	return Color(str(get_character(id).get("accent", "C6F24E")))


static func unlocked(id: String, cleared_stages: int) -> bool:
	return cleared_stages >= int(get_character(id).get("unlock", 0))


static func unlock_label(id: String) -> String:
	var need := int(get_character(id).get("unlock", 0))
	if need <= 0:
		return "Ready"
	return "Clear %d stages to unlock" % need
