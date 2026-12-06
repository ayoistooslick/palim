class_name PalimTeaching
extends RefCounted
## In-world lessons. A guide runs ahead of the player, demonstrates the idea with
## a prop in the level, says two or three lines, and then the player meets the
## WAEC gate for that exact concept. The body of every lesson is read from the
## syllabus (key ideas and formula), so the teaching can never drift away from
## the question that follows.

const GUIDES: Dictionary = {
	"mathematics": "tunde",
	"english": "amaka",
	"physics": "chidi",
	"chemistry": "sadiq",
	"biology": "nneka",
}

const DEMOS: Dictionary = {
	"mathematics": "tally",
	"english": "banner",
	"physics": "slope",
	"chemistry": "flask",
	"biology": "leaf",
}

## The opening line is the personality. The next line is the syllabus. The last
## line points at the gate so the player knows what the lesson is for.
const OPENERS: Dictionary = {
	"mathematics": [
		"Hold on — before that gate, small something.",
		"Numbers no dey lie. People dey use them anyhow.",
	],
	"english": [
		"Two seconds. This one go save you at the gate.",
		"Same sentence, different room, different meaning.",
	],
	"physics": [
		"See am? Watch the way e move.",
		"Everything get momentum — even you, when you start well.",
	],
	"chemistry": [
		"Mind your hands. This one reacts.",
		"Reaction no dey wait for permission.",
	],
	"biology": [
		"Look the leaf well. E dey tell you something.",
		"Everything wey live dey linked. No cell dey work alone.",
	],
}

const GATE_LINES: Dictionary = {
	"mathematics": "The gate go ask you exactly this. Check the place value before you answer.",
	"english": "The gate go ask who the sentence is for. Read the room before you pick.",
	"physics": "The gate go ask you to use am. Name the law, then use am.",
	"chemistry": "The gate go ask you to pick the reagent. Read the colour first.",
	"biology": "The gate go ask you to explain am. Follow the chain, no shortcut.",
}


static func _content() -> Node:
	var loop := Engine.get_main_loop() as SceneTree
	if loop == null:
		return null
	return loop.root.get_node_or_null("Content")


static func _first(list: Variant) -> String:
	if list is Array and not (list as Array).is_empty():
		return str((list as Array)[0])
	return ""


static func lesson(topic_id: String) -> Dictionary:
	var content := _content()
	var topic: Dictionary = {}
	if content != null:
		topic = content.call("topic", topic_id)
	var subject := str(topic.get("subject", ""))
	if subject.is_empty():
		subject = str(topic_id).split(".")[0]
	var guide := str(GUIDES.get(subject, "adaeze"))
	var ideas: Array = topic.get("key_ideas", [])
	var objectives: Array = topic.get("objectives", [])
	var opener: Array = OPENERS.get(subject, ["Before that gate — listen."])
	var lines: Array[String] = []
	lines.append(str(opener[int(abs(str(topic_id).hash())) % opener.size()]))
	var idea := _first(ideas)
	if not idea.is_empty():
		lines.append(idea)
	else:
		lines.append(str(topic.get("explanation", "")).split(".")[0] + ".")
	var goal := _first(objectives)
	var formula := str(topic.get("formula", ""))
	if not formula.is_empty():
		lines.append("Formula: %s. %s" % [formula, str(GATE_LINES.get(subject, ""))])
	elif not goal.is_empty():
		lines.append("At the gate: %s" % goal)
	else:
		lines.append(str(GATE_LINES.get(subject, "")))
	return {
		"topic": topic_id,
		"title": str(topic.get("title", "Field note")),
		"section": str(topic.get("section", "")),
		"guide": guide,
		"demo": str(DEMOS.get(subject, "tally")),
		"lines": lines,
		"recall": _first(ideas),
		"formula": formula,
	}


static func subtitle(demo: String) -> String:
	match demo:
		"slope":
			return "A ball on a slope keeps what it gained."
		"flask":
			return "Colour is the reading. Read before you pour."
		"leaf":
			return "Light in, sugar out."
		"banner":
			return "Same words, different room."
		_:
			return "Tally the places, then the digits."
