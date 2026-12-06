class_name PalimCampaign
extends RefCounted
## The campaign: five subject worlds, five authored stages each, laid over the
## existing 157 WAEC topics. A stage is a story place, a slice of the syllabus
## and one playable route. Nothing here duplicates content: every topic in the
## curriculum belongs to exactly one stage.

const SUBJECTS: Array[String] = ["mathematics", "english", "physics", "chemistry", "biology"]
const STAGES_PER_SUBJECT: int = 5

const NAMES: Dictionary = {
	"mathematics": "Mathematics",
	"english": "English",
	"physics": "Physics",
	"chemistry": "Chemistry",
	"biology": "Biology",
}

## Real Nigerian places anchor each world. The fiction is PALIM's; the geography
## is not invented, so a player in Warri recognises Warri.
const WORLDS: Dictionary = {
	"mathematics": {
		"world": "Ọjà-Ìlé",
		"city": "Lagos",
		"stages": [
			{"place": "Balogun Market", "area": "Lagos Island", "title": "The Board That Lied",
				"note": "Every trader's tally is written in a different base. One board is lying."},
			{"place": "Oshodi Interchange", "area": "Oshodi", "title": "Change at Oshodi",
				"note": "The bus conductors price the route in bases nobody agrees on."},
			{"place": "The Yaba Bench", "area": "Yaba", "title": "Bench Maths",
				"note": "A bet on the bench turns into a lesson in place value."},
			{"place": "Computer Village", "area": "Ikeja", "title": "Binary Hustle",
				"note": "The repair kiosk runs on ones and zeroes, and the receipt is wrong."},
			{"place": "Lekki Phase 1", "area": "Lekki", "title": "The Audit", "boss": true,
				"note": "The estate audit lands on your desk. Every figure must balance."},
		],
	},
	"english": {
		"world": "Ìwé Lane",
		"city": "Lagos",
		"stages": [
			{"place": "Yaba Rail Bookshop", "area": "Yaba", "title": "The Secondhand Shelf",
				"note": "A shelf of stolen sentences. Put the register back where it belongs."},
			{"place": "Freedom Park", "area": "Lagos Island", "title": "Open Mic",
				"note": "The crowd came for poetry. Somebody brought a memo."},
			{"place": "Ìganmu Grove", "area": "National Theatre", "title": "The Script Doctor",
				"note": "A play with three endings and no audience. Choose the one that lands."},
			{"place": "Surulere Notice Board", "area": "Surulere", "title": "Read the Room",
				"note": "Every poster on the board is talking to a different person."},
			{"place": "Akoka Final Edition", "area": "UNILAG", "title": "Final Edition", "boss": true,
				"note": "The paper goes to print in one hour. Edit for the reader, not for yourself."},
		],
	},
	"physics": {
		"world": "Ìnà Ridge",
		"city": "Abuja",
		"stages": [
			{"place": "Wuse 2 Overhead", "area": "Wuse 2", "title": "The Fan That Would Not Fit",
				"note": "The mast cooling fan is jammed on its rail. Move the mass."},
			{"place": "Jabi Lake Jetty", "area": "Jabi", "title": "Jabi, Wet Season",
				"note": "The jetty leans. Measure what the water is doing before you blame the wood."},
			{"place": "Utako Bus Terminal", "area": "Utako", "title": "Terminal Velocity",
				"note": "A loaded bus and an empty one do not stop in the same place."},
			{"place": "Lugbe Transmission", "area": "Lugbe", "title": "Load Shedding",
				"note": "Current, resistance, and a line that refuses to carry everybody at once."},
			{"place": "Kubwa Substation", "area": "Kubwa", "title": "The Grid", "boss": true,
				"note": "One substation, one night, every law at once."},
		],
	},
	"chemistry": {
		"world": "Sábà Works",
		"city": "Delta",
		"stages": [
			{"place": "Warri Waterside", "area": "Warri", "title": "The River Remembers",
				"note": "A vat is off its pH and the outfall is running green."},
			{"place": "Effurun Roundabout", "area": "Effurun", "title": "Roundabout Reaction",
				"note": "Two tankers, one wrong label, and a reaction nobody ordered."},
			{"place": "Enerhen Dye Line", "area": "Enerhen", "title": "Indigo Hour",
				"note": "The dye takes the colour, not the instruction. Fix the bath."},
			{"place": "Aladja Steel Gate", "area": "Aladja", "title": "Rust Never Rests",
				"note": "Oxidation is patient. You are not."},
			{"place": "Escravos Outfall", "area": "Escravos", "title": "The Outfall", "boss": true,
				"note": "The whole works drains here. Neutralise before you pour."},
		],
	},
	"biology": {
		"world": "Ẹgàn Creek",
		"city": "Onitsha",
		"stages": [
			{"place": "Onitsha Main Market", "area": "Onitsha", "title": "The Wilting Plot",
				"note": "The floating farm has gone pale. The light is still there."},
			{"place": "Ochanja Drain", "area": "Onitsha", "title": "Down the Drain",
				"note": "Everything upstream arrives downstream, including the cells that clean it."},
			{"place": "Mile 3 Landing", "area": "Port Harcourt", "title": "Mile 3 Landing",
				"note": "A catch comes in with more than fish in it."},
			{"place": "Diobu Clinic", "area": "Port Harcourt", "title": "The Clinic Board",
				"note": "The clinic draws its sickness on a board. Read the cells, not the names."},
			{"place": "Bonny Island Nursery", "area": "Bonny Island", "title": "The Nursery", "boss": true,
				"note": "A mangrove nursery has one season to prove itself. Everything is connected."},
		],
	},
}

## The Gen-Z hook per subject. The lesson body still comes from the syllabus, so
## the slang frames the idea instead of replacing it.
const HOOKS: Dictionary = {
	"mathematics": "Numbers no dey lie, but people dey use them anyhow.",
	"english": "Register na the difference between 'come here' and 'kindly approach'.",
	"physics": "Motion get momentum — and so do you, so mind how you start.",
	"chemistry": "Reaction no dey wait for permission. Balance am before you pour.",
	"biology": "Everything wey live dey linked. No cell dey do this one alone.",
}

const DEMOS: Dictionary = {
	"mathematics": "tally",
	"english": "banner",
	"physics": "slope",
	"chemistry": "flask",
	"biology": "leaf",
}


static func _node(path: String) -> Node:
	var loop := Engine.get_main_loop() as SceneTree
	if loop == null:
		return null
	return loop.root.get_node_or_null(path)


static func _content() -> Node:
	return _node("Content")


static func _progress() -> Node:
	return _node("Progress")


static func level_id(subject_id: String, index: int) -> String:
	return "camp.%s.%d" % [subject_id, index + 1]


## The topics for a subject, in curriculum order, split into five contiguous
## slices. Every topic lands in exactly one stage.
static func topics_for_stage(subject_id: String, index: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var content := _content()
	if content == null:
		return out
	var topics: Array = content.call("topics_for", subject_id)
	if topics.is_empty():
		return out
	var per: int = int(ceil(float(topics.size()) / float(STAGES_PER_SUBJECT)))
	var from: int = index * per
	var to: int = mini(from + per, topics.size())
	for i in range(from, to):
		out.append(topics[i])
	return out


static func stages(subject_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var world: Dictionary = WORLDS.get(subject_id, {})
	var places: Array = world.get("stages", [])
	for i in STAGES_PER_SUBJECT:
		var spec: Dictionary = places[i] if i < places.size() else {}
		var topics := topics_for_stage(subject_id, i)
		var ids: Array[String] = []
		for topic in topics:
			ids.append(str(topic.get("id", "")))
		var first: Dictionary = topics[0] if not topics.is_empty() else {}
		out.append({
			"id": level_id(subject_id, i),
			"subject": subject_id,
			"index": i,
			"number": i + 1,
			"title": str(spec.get("title", "Stage %d" % (i + 1))),
			"place": str(spec.get("place", world.get("world", ""))),
			"area": str(spec.get("area", "")),
			"city": str(world.get("city", "")),
			"world": str(world.get("world", "")),
			"note": str(spec.get("note", "")),
			"boss": bool(spec.get("boss", false)),
			"difficulty": i + 1,
			"topic_ids": ids,
			"topic": str(first.get("id", "")),
			"topic_title": str(first.get("title", "")),
			"topic_count": ids.size(),
			"par_seconds": 150 + i * 15,
		})
	return out


static func stage(subject_id: String, index: int) -> Dictionary:
	var all := stages(subject_id)
	if index < 0 or index >= all.size():
		return {}
	return all[index]


static func all_stages() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for subject in SUBJECTS:
		for stage_data in stages(subject):
			out.append(stage_data)
	return out


static func stage_of(id: String) -> Dictionary:
	for stage_data in all_stages():
		if str(stage_data.get("id", "")) == id:
			return stage_data
	return {}


static func state(stage_data: Dictionary) -> Dictionary:
	var progress := _progress()
	var id := str(stage_data.get("id", ""))
	var subject := str(stage_data.get("subject", ""))
	var index := int(stage_data.get("index", 0))
	var record: Dictionary = {}
	var cleared := false
	var stars := 0
	var best := 0.0
	if progress != null:
		record = progress.call("level_record", id)
		cleared = bool(record.get("cleared", false))
		stars = int(record.get("stars", 0))
		best = float(record.get("best_time", 0.0))
	var unlocked := index == 0 or cleared
	if index > 0 and not unlocked and progress != null:
		var previous := stage(subject, index - 1)
		var prev_record: Dictionary = progress.call("level_record", str(previous.get("id", "")))
		unlocked = bool(prev_record.get("cleared", false))
	var prerequisite := ""
	if not unlocked and index > 0:
		var previous := stage(subject, index - 1)
		prerequisite = "Clear %s to open this route" % str(previous.get("title", "the previous stage"))
	return {
		"stage": stage_data,
		"cleared": cleared,
		"stars": stars,
		"best_time": best,
		"unlocked": unlocked,
		"prerequisite": prerequisite,
	}


## First stage in a subject that is unlocked and not yet cleared; otherwise the
## last stage (so a finished world stays replayable).
static func current_stage(subject_id: String) -> Dictionary:
	var all := stages(subject_id)
	var fallback: Dictionary = all[all.size() - 1] if not all.is_empty() else {}
	for stage_data in all:
		var info := state(stage_data)
		if bool(info.get("unlocked", false)) and not bool(info.get("cleared", false)):
			return stage_data
	return fallback


static func state_of(id: String) -> Dictionary:
	var stage_data := stage_of(id)
	if stage_data.is_empty():
		return {}
	return state(stage_data)


static func summary(subject_id: String) -> Dictionary:
	var all := stages(subject_id)
	var cleared := 0
	var total_stars := 0
	for stage_data in all:
		var info := state(stage_data)
		if bool(info.get("cleared", false)):
			cleared += 1
			total_stars += int(info.get("stars", 0))
	var current := current_stage(subject_id)
	var mastery := 0
	var progress := _progress()
	if progress != null:
		mastery = int(progress.call("subject_mastery", subject_id))
	return {
		"subject": subject_id,
		"total": all.size(),
		"cleared": cleared,
		"stars": total_stars,
		"max_stars": all.size() * 3,
		"current": current,
		"mastery": mastery,
		"complete": cleared >= all.size(),
	}


static func recommend() -> Dictionary:
	var progress := _progress()
	if progress != null:
		var last := str(progress.call("last_stage"))
		if not last.is_empty():
			var info := state_of(last)
			if not info.is_empty() and bool(info.get("unlocked", false)) and not bool(info.get("cleared", false)):
				return info
	var best: Dictionary = {}
	for subject in SUBJECTS:
		var info := state(current_stage(subject))
		if info.is_empty():
			continue
		if bool(info.get("cleared", false)):
			continue
		if best.is_empty():
			best = info
			continue
		var a: Dictionary = info.get("stage", {})
		var b: Dictionary = best.get("stage", {})
		if int(_progress_mastery(str(a.get("subject", "")))) > int(_progress_mastery(str(b.get("subject", "")))):
			best = info
	return best


static func _progress_mastery(subject_id: String) -> int:
	var progress := _progress()
	if progress == null:
		return 0
	return int(progress.call("subject_mastery", subject_id))


## How many distinct topics the campaign places on a stage. Must equal the
## curriculum total; the tests assert it.
static func coverage() -> int:
	var seen: Dictionary = {}
	for stage_data in all_stages():
		for id in stage_data.get("topic_ids", []):
			seen[str(id)] = true
	return seen.size()


static func total_stages() -> int:
	return SUBJECTS.size() * STAGES_PER_SUBJECT
