extends Node
## Progress — the durable learner record. Offline first: everything writes to
## user://profile.json immediately; Net.sync_profile() mirrors it when online.

signal changed
signal mastery_gained(topic_id: String, before: int, after: int)
signal badge_unlocked(badge: Dictionary)
signal streak_updated(days: int)

const PROFILE_PATH: String = "user://profile.json"
const SCHEMA: int = 4
const DAY_SECONDS: int = 86400
const MASTERED_AT: int = 80
const DAILY_GOAL: int = 8

var profile: Dictionary = {}
var _unlocked: Array[String] = []


func _ready() -> void:
	if not load_profile():
		create_profile()


# --------------------------------------------------------------------------
# Time
# --------------------------------------------------------------------------

func today() -> int:
	return int(floor(Time.get_unix_time_from_system() / float(DAY_SECONDS)))


func day_iso(day: int) -> String:
	return Time.get_date_string_from_unix_time(day * DAY_SECONDS)


func due_label(day: int) -> String:
	var delta: int = day - today()
	if delta <= 0:
		return "due now"
	if delta == 1:
		return "tomorrow"
	return "in %d days" % delta


# --------------------------------------------------------------------------
# Profile lifecycle
# --------------------------------------------------------------------------

func create_profile(display_name: String = "") -> void:
	var rng := Crypto.new()
	var raw: PackedByteArray = rng.generate_random_bytes(4)
	var token := ""
	for b in raw:
		token += "%02x" % b
	profile = {
		"schema": SCHEMA,
		"id": "PAL-" + token.to_upper(),
		"name": display_name if display_name != "" else "Learner",
		"created": today(),
		"xp": 0,
		"streak": {"current": 0, "best": 0, "last_active": 0},
		"topics": {},
		"recall": {},
		"completed": [],
		"daily": {"day": today(), "reviewed": 0, "episodes": 0},
		"coop": {"rooms": 0, "rounds": 0, "wins": 0},
		"settings": {"reminder": true, "reduce_motion": false},
		"look": {"accent": "lime", "fit": "jacket"},
		"crew": {},
		"mission_log": {},
		"inventory": [],
		"levels": {},
		"campaign": {"character": "adaeze", "last": "", "seen": [], "outfit": "jacket"},
	}
	_unlocked.clear()
	save()
	changed.emit()


func load_profile() -> bool:
	if not FileAccess.file_exists(PROFILE_PATH):
		return false
	var file := FileAccess.open(PROFILE_PATH, FileAccess.READ)
	if file == null:
		return false
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	profile = parsed as Dictionary
	_migrate()
	return not profile.is_empty()


func _migrate() -> void:
	var version: int = int(profile.get("schema", 1))
	if version < 2:
		if not profile.has("coop"):
			profile["coop"] = {"rooms": 0, "rounds": 0, "wins": 0}
		if not profile.has("settings"):
			profile["settings"] = {"reminder": true, "reduce_motion": false}
		profile["schema"] = SCHEMA
	if version < 3:
		if not profile.has("look"):
			profile["look"] = {"accent": "lime", "fit": "jacket"}
		if not profile.has("crew"):
			profile["crew"] = {}
		if not profile.has("mission_log"):
			profile["mission_log"] = {}
		if not profile.has("inventory"):
			profile["inventory"] = []
		profile["schema"] = SCHEMA
	for key in ["topics", "recall", "daily", "streak"]:
		if not profile.has(key):
			profile[key] = {} if key in ["topics", "recall"] else {}
	if not profile.has("completed"):
		profile["completed"] = []
	if version < 4:
		if not profile.has("levels"):
			profile["levels"] = {}
		if not profile.has("campaign") or typeof(profile.get("campaign")) != TYPE_DICTIONARY:
			profile["campaign"] = {"character": "adaeze", "last": "", "seen": [], "outfit": "jacket"}
		else:
			var campaign: Dictionary = profile["campaign"]
			campaign["character"] = str(campaign.get("character", "adaeze"))
			campaign["last"] = str(campaign.get("last", ""))
			campaign["seen"] = campaign.get("seen", [])
			campaign["outfit"] = str(campaign.get("outfit", "jacket"))
			profile["campaign"] = campaign
		profile["schema"] = SCHEMA
	if not profile.get("daily", {}).has("day"):
		profile["daily"] = {"day": today(), "reviewed": 0, "episodes": 0}
	_roll_daily()
	save()


func save() -> void:
	var file := FileAccess.open(PROFILE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not write profile")
		return
	file.store_string(JSON.stringify(profile, "\t"))
	file.close()


func reset() -> void:
	create_profile()
	Net.call("clear_cache")


func display_name() -> String:
	return str(profile.get("name", "Learner"))


func set_display_name(value: String) -> void:
	var clean: String = value.strip_edges()
	if clean.is_empty():
		return
	profile["name"] = clean.substr(0, 24)
	save()
	changed.emit()


func profile_id() -> String:
	return str(profile.get("id", "PAL-0000"))


# --------------------------------------------------------------------------
# Daily roll
# --------------------------------------------------------------------------

func _roll_daily() -> void:
	var daily: Dictionary = profile.get("daily", {})
	if int(daily.get("day", 0)) == today():
		return
	profile["daily"] = {"day": today(), "reviewed": 0, "episodes": 0}


func daily() -> Dictionary:
	_roll_daily()
	return profile.get("daily", {})


func daily_done_today() -> int:
	var daily: Dictionary = daily()
	return int(daily.get("reviewed", 0)) + int(daily.get("episodes", 0))


func goal_met_today() -> bool:
	return daily_done_today() >= DAILY_GOAL


# --------------------------------------------------------------------------
# Topic state
# --------------------------------------------------------------------------

func topic_state(topic_id: String) -> Dictionary:
	var all_topics: Dictionary = profile.get("topics", {})
	if not all_topics.has(topic_id):
		all_topics[topic_id] = {
			"mastery": 0,
			"attempts": 0,
			"correct": 0,
			"seen": false,
			"episode_done": false,
			"best_quiz": 0,
			"last_seen": 0,
		}
		profile["topics"] = all_topics
	return all_topics[topic_id]


func mastery(topic_id: String) -> int:
	return int(topic_state(topic_id).get("mastery", 0))


func is_mastered(topic_id: String) -> bool:
	return mastery(topic_id) >= MASTERED_AT


func is_new(topic_id: String) -> bool:
	return not bool(topic_state(topic_id).get("seen", false))


func completed_episodes() -> int:
	return int(profile.get("completed", []).size())


func subject_mastery(subject_id: String) -> int:
	var list: Array[Dictionary] = Content.topics_for(subject_id)
	if list.is_empty():
		return 0
	var total: float = 0.0
	for t in list:
		total += float(mastery(str(t.get("id", ""))))
	return int(round(total / float(list.size())))


func subject_started(subject_id: String) -> int:
	var count: int = 0
	for t in Content.topics_for(subject_id):
		if not is_new(str(t.get("id", ""))):
			count += 1
	return count


func xp() -> int:
	return int(profile.get("xp", 0))


func level() -> int:
	return 1 + int(sqrt(float(xp()) / 120.0))


func level_progress() -> float:
	var current_floor: float = pow(float(level() - 1), 2.0) * 120.0
	var next_floor: float = pow(float(level()), 2.0) * 120.0
	if next_floor <= current_floor:
		return 0.0
	return clampf((float(xp()) - current_floor) / (next_floor - current_floor), 0.0, 1.0)


func add_xp(amount: int) -> void:
	if amount <= 0:
		return
	profile["xp"] = xp() + amount
	save()


# --------------------------------------------------------------------------
# Runner look, crew and abilities
# --------------------------------------------------------------------------

func look() -> Dictionary:
	var doc: Dictionary = profile.get("look", {})
	if doc.is_empty():
		return {"accent": "lime", "fit": "jacket"}
	return doc


func accent_name() -> String:
	return str(look().get("accent", "lime"))


func accent() -> Color:
	return PalimKit.accent_color(accent_name())


func fit_id() -> String:
	return str(look().get("fit", "jacket"))


func set_accent(name: String) -> bool:
	if not _look_unlocked("accents", name):
		return false
	var doc: Dictionary = look()
	doc["accent"] = name
	profile["look"] = doc
	save()
	changed.emit()
	return true


func set_fit(fit: String) -> bool:
	if not _look_unlocked("fits", fit):
		return false
	var doc: Dictionary = look()
	doc["fit"] = fit
	profile["look"] = doc
	save()
	changed.emit()
	return true


func _look_unlocked(group: String, id: String) -> bool:
	for raw in Content.looks().get(group, []):
		var item: Dictionary = raw
		if str(item.get("id", "")) == id:
			return level() >= int(item.get("level", 1))
	return false


func bond(crew_id: String) -> int:
	return int(profile.get("crew", {}).get(crew_id, 0))


func add_bond(crew_id: String, amount: int = 1) -> void:
	if crew_id.is_empty() or amount <= 0:
		return
	var crew: Dictionary = profile.get("crew", {})
	crew[crew_id] = bond(crew_id) + amount
	profile["crew"] = crew
	save()
	changed.emit()


func mission_choice(topic_id: String) -> String:
	return str(profile.get("mission_log", {}).get(topic_id, {}).get("choice", ""))


func inventory() -> Array[String]:
	var out: Array[String] = []
	for raw in profile.get("inventory", []):
		out.append(str(raw))
	return out


func skill_unlocked(skill_id: String) -> bool:
	for raw in Content.skills():
		var skill: Dictionary = raw
		if str(skill.get("id", "")) == skill_id:
			return level() >= int(skill.get("level", 99))
	return false


func skill_sheet() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for raw in Content.skills():
		var skill: Dictionary = (raw as Dictionary).duplicate(true)
		skill["unlocked"] = level() >= int(skill.get("level", 99))
		out.append(skill)
	return out


func district_progress(district_id: String) -> Dictionary:
	var list: Array[Dictionary] = Content.topics_for(district_id)
	var done: int = 0
	var seen: int = 0
	for topic in list:
		var state: Dictionary = topic_state(str(topic.get("id", "")))
		if bool(state.get("episode_done", false)):
			done += 1
		if bool(state.get("seen", false)):
			seen += 1
	return {
		"mastery": subject_mastery(district_id),
		"done": done,
		"started": seen,
		"total": list.size(),
	}


func recommended_district() -> String:
	var best_id: String = ""
	var best_score: float = -1.0
	for district in Content.districts():
		var id: String = str(district.get("id", ""))
		var progress: Dictionary = district_progress(id)
		var total: int = maxi(int(progress["total"]), 1)
		var remaining: int = total - int(progress["done"])
		if remaining <= 0:
			continue
		var score: float = float(progress["mastery"]) - float(progress["done"]) * 2.0
		if best_id.is_empty() or score > best_score:
			best_id = id
			best_score = score
	if best_id.is_empty() and not Content.districts().is_empty():
		best_id = str(Content.districts()[0].get("id", ""))
	return best_id


# --------------------------------------------------------------------------
# Streak
# --------------------------------------------------------------------------

func _touch_streak() -> void:
	var streak: Dictionary = profile.get("streak", {"current": 0, "best": 0, "last_active": 0})
	var last: int = int(streak.get("last_active", 0))
	var now: int = today()
	if last == now:
		return
	var current: int = int(streak.get("current", 0))
	if last == now - 1:
		current += 1
	else:
		current = 1
	streak["current"] = current
	streak["last_active"] = now
	streak["best"] = maxi(int(streak.get("best", 0)), current)
	profile["streak"] = streak
	streak_updated.emit(current)


func streak_days() -> int:
	return int(profile.get("streak", {}).get("current", 0))


func best_streak() -> int:
	return int(profile.get("streak", {}).get("best", 0))


# --------------------------------------------------------------------------
# Recording results
# --------------------------------------------------------------------------

## Called when an episode is finished. accuracy is 0..1 over the exam questions.
func record_episode(topic_id: String, accuracy: float, guided_ok: bool, challenge_ok: bool,
		bonus_xp: int = 0, choice_id: String = "") -> Dictionary:
	var state: Dictionary = topic_state(topic_id)
	var before: int = int(state.get("mastery", 0))
	var performance: float = 42.0 + 43.0 * clampf(accuracy, 0.0, 1.0)
	if guided_ok:
		performance += 7.0
	if challenge_ok:
		performance += 8.0
	performance = clampf(performance, 0.0, 100.0)
	var blended: float = float(before) * 0.35 + performance * 0.65
	if performance >= float(before):
		blended = maxf(blended, performance * 0.86)
	var after: int = clampi(int(round(blended)), 0, 100)
	if after < before:
		after = maxi(before - 8, 0)
	state["mastery"] = after
	state["attempts"] = int(state.get("attempts", 0)) + 1
	state["seen"] = true
	state["episode_done"] = true
	state["last_seen"] = today()
	state["best_quiz"] = maxi(int(state.get("best_quiz", 0)), int(round(accuracy * 100.0)))

	var completed: Array = profile.get("completed", [])
	if not completed.has(topic_id):
		completed.append(topic_id)
	profile["completed"] = completed

	_touch_streak()
	_roll_daily()
	var daily: Dictionary = profile["daily"]
	daily["episodes"] = int(daily.get("episodes", 0)) + 1

	var xp_gain: int = 24 + int(round(accuracy * 40.0)) + (12 if challenge_ok else 0) + (8 if guided_ok else 0)
	xp_gain += maxi(bonus_xp, 0)
	if skill_unlocked("street_cred"):
		xp_gain = int(round(float(xp_gain) * 1.1))
	profile["xp"] = xp() + xp_gain
	var reward: Dictionary = Content.mission(topic_id).get("reward", {})
	var item: String = str(reward.get("item", ""))
	if not item.is_empty():
		var inventory: Array = profile.get("inventory", [])
		if not inventory.has(item):
			inventory.append(item)
		profile["inventory"] = inventory
	if not choice_id.is_empty():
		var log: Dictionary = profile.get("mission_log", {})
		var prior: Dictionary = log.get(topic_id, {})
		prior["choice"] = choice_id
		prior["runs"] = int(prior.get("runs", 0)) + 1
		log[topic_id] = prior
		profile["mission_log"] = log
	schedule(topic_id, 2 if accuracy >= 0.7 else 1)
	save()
	_evaluate_badges()
	changed.emit()
	if after > before:
		mastery_gained.emit(topic_id, before, after)
	return {"mastery": after, "before": before, "xp": xp_gain, "accuracy": accuracy}


## A recall rep: grade 0 = forgot, 1 = hard, 2 = good, 3 = easy.
func record_recall(topic_id: String, grade: int, correct: bool) -> void:
	var state: Dictionary = topic_state(topic_id)
	var before: int = int(state.get("mastery", 0))
	state["seen"] = true
	state["last_seen"] = today()
	state["attempts"] = int(state.get("attempts", 0)) + 1
	var delta: int = 3 if correct else -6
	var after: int = clampi(before + delta, 0, 100)
	state["mastery"] = after
	if correct:
		state["correct"] = int(state.get("correct", 0)) + 1
	_touch_streak()
	_roll_daily()
	var daily: Dictionary = profile["daily"]
	daily["reviewed"] = int(daily.get("reviewed", 0)) + 1
	profile["xp"] = xp() + (6 if correct else 2)
	schedule(topic_id, grade)
	save()
	_evaluate_badges()
	changed.emit()
	if after > before:
		mastery_gained.emit(topic_id, before, after)


# --------------------------------------------------------------------------
# Spaced recall (SM-2 flavoured)
# --------------------------------------------------------------------------

func schedule(topic_id: String, grade: int) -> void:
	var recall: Dictionary = profile.get("recall", {})
	var record: Dictionary = recall.get(topic_id, {"interval": 0, "ease": 2.4, "due": today(), "lapses": 0})
	var ease: float = float(record.get("ease", 2.4))
	var interval: int = int(record.get("interval", 0))

	if grade <= 1:
		interval = 1 if grade == 1 else 0
		ease = maxf(1.3, ease - 0.2)
		record["lapses"] = int(record.get("lapses", 0)) + 1
	elif interval <= 0:
		interval = 2 if grade == 2 else 4
		ease = minf(2.8, ease + 0.05)
	else:
		interval = int(round(float(interval) * ease))
		ease = clampf(ease + (0.12 if grade == 3 else -0.04), 1.3, 2.8)
	interval = clampi(interval, 0, 180)
	if interval <= 0:
		interval = 1

	record["interval"] = interval
	record["ease"] = ease
	record["due"] = today() + interval
	record["last"] = today()
	recall[topic_id] = record
	profile["recall"] = recall


func next_due_day(topic_id: String) -> int:
	var record: Dictionary = profile.get("recall", {}).get(topic_id, {})
	if record.is_empty():
		return 0
	return int(record.get("due", 0))


## Topics that should be revisited today, most overdue and weakest first.
func due_topics(limit: int = 12) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var recall: Dictionary = profile.get("recall", {})
	var now: int = today()
	for raw_id in recall.keys():
		var topic_id: String = str(raw_id)
		var record: Dictionary = recall[raw_id]
		var due: int = int(record.get("due", 0))
		if due > now:
			continue
		var t: Dictionary = Content.topic(topic_id)
		if t.is_empty():
			continue
		out.append({
			"topic_id": topic_id,
			"title": str(t.get("title", "")),
			"subject": str(t.get("subject", "")),
			"overdue": now - due,
			"mastery": mastery(topic_id),
			"due": due,
		})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["overdue"]) == int(b["overdue"]):
			return int(a["mastery"]) < int(b["mastery"])
		return int(a["overdue"]) > int(b["overdue"]))
	if out.size() < limit:
		# Fill with started-but-unscheduled or weakest topics so recall never dead-ends.
		var extras: Array[Dictionary] = []
		for raw_id2 in profile.get("topics", {}).keys():
			var tid: String = str(raw_id2)
			if recall.has(tid):
				continue
			var st: Dictionary = profile["topics"][raw_id2]
			if not bool(st.get("seen", false)):
				continue
			var t2: Dictionary = Content.topic(tid)
			if t2.is_empty():
				continue
			extras.append({
				"topic_id": tid,
				"title": str(t2.get("title", "")),
				"subject": str(t2.get("subject", "")),
				"overdue": 0,
				"mastery": int(st.get("mastery", 0)),
				"due": 0,
			})
		extras.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return int(a["mastery"]) < int(b["mastery"]))
		for e in extras:
			if out.size() >= limit:
				break
			out.append(e)
	return out


func due_count() -> int:
	return due_topics(999).size()


func next_up_topic(subject_id: String) -> Dictionary:
	var best: Dictionary = {}
	var best_score: float = -1.0
	for t in Content.topics_for(subject_id):
		var tid: String = str(t.get("id", ""))
		var st: Dictionary = topic_state(tid)
		if bool(st.get("episode_done", false)):
			continue
		var score: float = float(st.get("mastery", 0)) + (0.5 if bool(st.get("seen", false)) else 0.0)
		if best.is_empty() or score < best_score:
			best = t
			best_score = score
	return best


# --------------------------------------------------------------------------
# Badges
# --------------------------------------------------------------------------

func unlocked_badges() -> Array[String]:
	if _unlocked.is_empty():
		for raw in profile.get("badges", []):
			_unlocked.append(str(raw))
	return _unlocked


func _evaluate_badges() -> void:
	var catalog: Array[Dictionary] = Content.badge_catalog()
	for badge in catalog:
		var badge_id: String = str(badge.get("id", ""))
		if badge_id.is_empty() or _unlocked.has(badge_id):
			continue
		if _badge_condition_met(badge):
			_unlocked.append(badge_id)
			var stored: Array = profile.get("badges", [])
			stored.append(badge_id)
			profile["badges"] = stored
			badge_unlocked.emit(badge)
	save()


func _badge_condition_met(badge: Dictionary) -> bool:
	var kind: String = str(badge.get("kind", ""))
	var threshold: int = int(badge.get("threshold", 0))
	match kind:
		"episodes":
			return completed_episodes() >= threshold
		"streak":
			return best_streak() >= threshold
		"mastered":
			var count: int = 0
			for raw_id in profile.get("topics", {}).keys():
				if mastery(str(raw_id)) >= 90:
					count += 1
			return count >= threshold
		"recalls":
			var reviewed: int = int(profile.get("recall_total", 0))
			var sum: int = 0
			for raw_id2 in profile.get("recall", {}).keys():
				sum += int(profile["recall"][raw_id2].get("reps", 0))
			return maxi(reviewed, sum) >= threshold
		"subject_complete":
			var subject_id: String = str(badge.get("subject", ""))
			var total: int = Content.topics_for(subject_id).size()
			if total == 0:
				return false
			var done: int = 0
			for tid in Content.all_topic_ids():
				var t: Dictionary = Content.topic(tid)
				if str(t.get("subject", "")) != subject_id:
					continue
				if bool(topic_state(tid).get("episode_done", false)):
					done += 1
			return done >= total
		"coop":
			return int(profile.get("coop", {}).get("rounds", 0)) >= threshold
		"level":
			return level() >= threshold
		_:
			return false


func record_coop_round(won: bool) -> void:
	var coop: Dictionary = profile.get("coop", {"rooms": 0, "rounds": 0, "wins": 0})
	coop["rounds"] = int(coop.get("rounds", 0)) + 1
	if won:
		coop["wins"] = int(coop.get("wins", 0)) + 1
	profile["coop"] = coop
	_touch_streak()
	_roll_daily()
	profile["daily"]["reviewed"] = int(profile["daily"].get("reviewed", 0)) + 1
	save()
	_evaluate_badges()
	changed.emit()


# --------------------------------------------------------------------------
# Reporting
# --------------------------------------------------------------------------

func retention() -> int:
	var seen: int = 0
	var total: float = 0.0
	for raw_id in profile.get("topics", {}).keys():
		var st: Dictionary = profile["topics"][raw_id]
		if not bool(st.get("seen", false)):
			continue
		seen += 1
		total += float(st.get("mastery", 0))
	if seen == 0:
		return 0
	return int(round(total / float(seen)))


func recap_line() -> String:
	return "%d episodes \u00b7 %d day streak \u00b7 %d%% average mastery" % [
		completed_episodes(), streak_days(), retention()
	]


# --------------------------------------------------------------------------
# Platformer runs
# --------------------------------------------------------------------------

## A knowledge gate answered inside a route. It writes the same durable topic
## state an episode writes, so mastery keeps one meaning across the product.
func record_gate(topic_id: String, correct: int, total: int, gate_marks: int = 0) -> Dictionary:
	if topic_id.is_empty() or not Content.has_topic(topic_id):
		return {"mastery": 0, "xp": 0}
	var accuracy: float = 0.0 if total <= 0 else clampf(float(correct) / float(total), 0.0, 1.0)
	var state: Dictionary = topic_state(topic_id)
	var before: int = int(state.get("mastery", 0))
	var performance: float = 38.0 + 46.0 * accuracy
	var after: int = clampi(int(round(float(before) * 0.4 + performance * 0.6)), 0, 100)
	if after < before:
		# A correct answer never lowers mastery; a wrong one can only soften it.
		after = before if accuracy >= 1.0 else maxi(before - 4, 0)
	state["mastery"] = after
	state["attempts"] = int(state.get("attempts", 0)) + 1
	state["seen"] = true
	state["last_seen"] = today()
	state["gates"] = int(state.get("gates", 0)) + 1
	profile["topics"][topic_id] = state
	var xp_gain: int = 8 + gate_marks * 6 + int(round(accuracy * 12.0))
	profile["xp"] = xp() + xp_gain
	_touch_streak()
	_roll_daily()
	save()
	changed.emit()
	return {"mastery": after, "xp": xp_gain, "before": before}


## A finished platformer route: best time, best haul and the clear itself.
func record_level(level_id: String, summary: Dictionary) -> Dictionary:
	if level_id.is_empty():
		return {"mastery": 0, "xp": 0}
	var levels: Dictionary = profile.get("levels", {})
	var previous: Dictionary = levels.get(level_id, {})
	var time: float = float(summary.get("seconds", 0.0))
	var best_time: float = float(previous.get("best_time", 0.0))
	if time > 0.0 and (best_time <= 0.0 or time < best_time):
		best_time = time
	levels[level_id] = {
		"runs": int(previous.get("runs", 0)) + 1,
		"best_time": best_time,
		"best_coins": maxi(int(previous.get("best_coins", 0)), int(summary.get("coins", 0))),
		"best_shards": maxi(int(previous.get("best_shards", 0)), int(summary.get("shards", 0))),
		"gates": int(summary.get("gates", 0)),
		"stars": maxi(int(previous.get("stars", 0)), _stars(summary)),
		"accuracy": float(summary.get("accuracy", 0.0)),
		"cleared": true,
		"last_run": today(),
	}
	profile["levels"] = levels
	var xp_gain: int = 40 + int(summary.get("shards", 0)) * 6 + int(summary.get("marks", 0)) * 4
	if bool(summary.get("under_par", false)):
		xp_gain += 25
	profile["xp"] = xp() + xp_gain
	_touch_streak()
	_roll_daily()
	save()
	changed.emit()
	var topic_id: String = str(summary.get("topic", ""))
	return {"mastery": mastery(topic_id) if not topic_id.is_empty() else 0, "xp": xp_gain}


func _stars(summary: Dictionary) -> int:
	var stars: int = 1
	var gates: int = int(summary.get("gates", 0))
	var gate_total: int = int(summary.get("gate_total", 0))
	var trials: int = int(summary.get("trials", 0))
	var trial_total: int = int(summary.get("trial_total", 0))
	if gate_total > 0 and gates >= gate_total:
		stars += 1
	elif gate_total == 0:
		stars += 1
	if bool(summary.get("under_par", false)) and trial_total > 0 and trials >= trial_total:
		stars += 1
	elif bool(summary.get("under_par", false)) and trial_total == 0:
		stars += 1
	return mini(stars, 3)


func level_record(level_id: String) -> Dictionary:
	return profile.get("levels", {}).get(level_id, {})


func stage_cleared(level_id: String) -> bool:
	return bool(level_record(level_id).get("cleared", false))


func stars_for(level_id: String) -> int:
	return int(level_record(level_id).get("stars", 0))


func cleared_stage_count() -> int:
	var count: int = 0
	for id in _campaign_ids():
		if stage_cleared(id):
			count += 1
	return count


func _campaign_ids() -> Array[String]:
	var out: Array[String] = []
	for record_id in profile.get("levels", {}).keys():
		if str(record_id).begins_with("camp."):
			out.append(str(record_id))
	return out


func character_id() -> String:
	return str(_campaign().get("character", "adaeze"))


func set_character(id: String) -> bool:
	if not _character_exists(id):
		return false
	if not PalimCharacters.unlocked(id, cleared_stage_count()):
		return false
	var campaign := _campaign()
	campaign["character"] = id
	profile["campaign"] = campaign
	save()
	changed.emit()
	return true


func outfit_id() -> String:
	return str(_campaign().get("outfit", "jacket"))


func set_outfit(id: String) -> void:
	var campaign := _campaign()
	campaign["outfit"] = id
	profile["campaign"] = campaign
	save()
	changed.emit()


func last_stage() -> String:
	return str(_campaign().get("last", ""))


func set_last_stage(id: String) -> void:
	var campaign := _campaign()
	campaign["last"] = id
	profile["campaign"] = campaign
	save()


func guide_seen(topic_id: String) -> bool:
	return (topic_id in _campaign().get("seen", []))


func mark_guide_seen(topic_id: String) -> void:
	if topic_id.is_empty() or guide_seen(topic_id):
		return
	var campaign := _campaign()
	var seen: Array = campaign.get("seen", [])
	seen.append(topic_id)
	campaign["seen"] = seen
	profile["campaign"] = campaign
	save()


func _campaign() -> Dictionary:
	if typeof(profile.get("campaign")) != TYPE_DICTIONARY:
		profile["campaign"] = {"character": "adaeze", "last": "", "seen": [], "outfit": "jacket"}
	return profile["campaign"]


func _character_exists(id: String) -> bool:
	for entry in PalimCharacters.all():
		if str(entry.get("id", "")) == id:
			return true
	return false


func levels_cleared() -> int:
	var count: int = 0
	for record in profile.get("levels", {}).values():
		if bool(record.get("cleared", false)):
			count += 1
	return count
