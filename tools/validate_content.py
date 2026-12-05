#!/usr/bin/env python3
"""Validate the shipping content packs. Exit code 1 on any problem.

Checks structure, completeness, quiz integrity and banned placeholder text.
Run by CI, by tools/build_content.sh and by the headless Godot suite.
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
REQUIRED_BEATS = [
    "intro", "conflict", "mission", "concept", "diagram", "example",
    "worked", "guided", "challenge", "quiz", "resolution", "recall",
]
BANNED = re.compile(r"\b(todo|tbd|lorem|placeholder|fixme|xxx|insert here)\b", re.I)
MIN_TOPICS = 25
MIN_BODY = 40
MIN_EXPLAIN = 8
ID_PREFIX = {
    "mathematics": "math",
    "english": "engl",
    "physics": "phys",
    "biology": "bio",
    "chemistry": "chem",
}


def fail(errors, message):
    errors.append(message)


def main() -> int:
    errors = []
    curriculum_path = DATA / "curriculum.json"
    if not curriculum_path.exists():
        print("FATAL: data/curriculum.json missing. Run tools/build_content.py")
        return 1
    curriculum = json.loads(curriculum_path.read_text(encoding="utf-8"))

    subjects = curriculum.get("subjects", [])
    if len(subjects) != 5:
        fail(errors, f"expected 5 subjects, found {len(subjects)}")

    seen_ids = set()
    total_topics = 0
    total_quiz = 0
    used_by_subject = {}
    used_metaphors = set()

    for subject in subjects:
        sid = subject.get("id", "?")
        pack_path = DATA / "subjects" / f"{sid}.json"
        if not pack_path.exists():
            fail(errors, f"{sid}: pack missing")
            continue
        pack = json.loads(pack_path.read_text(encoding="utf-8"))
        topics = pack.get("topics", [])
        total_topics += len(topics)
        if len(topics) < MIN_TOPICS:
            fail(errors, f"{sid}: only {len(topics)} topics (need >= {MIN_TOPICS})")
        if not pack.get("syllabus", {}).get("source"):
            fail(errors, f"{sid}: syllabus source not recorded")
        declared_sections = {s["name"] for s in pack.get("sections", [])}
        if not declared_sections:
            fail(errors, f"{sid}: no sections declared")

        for topic in topics:
            tid = topic.get("id", "?")
            if tid in seen_ids:
                fail(errors, f"{tid}: duplicate topic id")
            seen_ids.add(tid)
            expected_prefix = ID_PREFIX.get(sid, sid[:4])
            if not tid.startswith(expected_prefix + "."):
                fail(errors, f"{tid}: id does not start with {expected_prefix}.")
            if topic.get("section") not in declared_sections:
                fail(errors, f"{tid}: section {topic.get('section')!r} not declared")
            for field in ["title", "explanation"]:
                if len(str(topic.get(field, "")).strip()) < 3:
                    fail(errors, f"{tid}: empty {field}")
            if len(str(topic.get("explanation", ""))) < MIN_BODY:
                fail(errors, f"{tid}: explanation too short to teach")
            if len(topic.get("objectives", [])) < 2:
                fail(errors, f"{tid}: needs 2+ objectives")
            if len(topic.get("key_ideas", [])) != 3:
                fail(errors, f"{tid}: needs exactly 3 key ideas")
            if not topic.get("examples"):
                fail(errors, f"{tid}: no example")
            worked = topic.get("worked_example", {})
            if len(worked.get("steps", [])) < 3 or not worked.get("answer"):
                fail(errors, f"{tid}: worked example needs 3+ steps and an answer")
            guided = topic.get("guided", {})
            if not guided.get("prompt") or not guided.get("answer"):
                fail(errors, f"{tid}: guided practice incomplete")
            pairs = topic.get("challenge", {}).get("pairs", [])
            if len(pairs) != 4:
                fail(errors, f"{tid}: challenge needs exactly 4 pairs")
            for pair in pairs:
                if not pair.get("term") or not pair.get("definition"):
                    fail(errors, f"{tid}: empty challenge pair")

            quiz = topic.get("quiz", [])
            total_quiz += len(quiz)
            if len(quiz) < 3:
                fail(errors, f"{tid}: needs 3+ quiz items")
            kinds = {q.get("kind") for q in quiz}
            if "retrieval" not in kinds or "exam" not in kinds:
                fail(errors, f"{tid}: quiz needs retrieval and exam items")
            for q in quiz:
                options = q.get("options", [])
                if len(options) < 3:
                    fail(errors, f"{q.get('id')}: fewer than 3 options")
                answer = q.get("answer", -1)
                if not isinstance(answer, int) or not 0 <= answer < len(options):
                    fail(errors, f"{q.get('id')}: answer index invalid")
                if len(set(options)) != len(options):
                    fail(errors, f"{q.get('id')}: duplicate options")
                if len(str(q.get("explain", ""))) < MIN_EXPLAIN:
                    fail(errors, f"{q.get('id')}: missing explanation")

            episode = topic.get("episode", {})
            for field in ["world", "mentor", "hook", "conflict", "mission", "resolution"]:
                if len(str(episode.get(field, "")).strip()) < 12:
                    fail(errors, f"{tid}: episode.{field} too thin")
            beats = [b.get("id") for b in episode.get("beats", [])]
            if beats != REQUIRED_BEATS:
                fail(errors, f"{tid}: beats {beats} != required {REQUIRED_BEATS}")

            mission = topic.get("mission", {})
            if not mission:
                fail(errors, f"{tid}: no mission sheet")
            else:
                for field in ["codename", "name", "stakes", "objective", "district", "giver", "crew"]:
                    if len(str(mission.get(field, "")).strip()) < 2:
                        fail(errors, f"{tid}: mission.{field} missing")
                dialogue = mission.get("dialogue", [])
                if len(dialogue) < 3:
                    fail(errors, f"{tid}: mission dialogue needs 3+ lines")
                for line in dialogue:
                    if not line.get("who") or not line.get("line"):
                        fail(errors, f"{tid}: empty dialogue line")
                decision = mission.get("decision", {})
                options = decision.get("options", [])
                if not decision.get("prompt") or len(options) != 3:
                    fail(errors, f"{tid}: mission decision needs a prompt and 3 options")
                for option in options:
                    if not option.get("label") or not option.get("line"):
                        fail(errors, f"{tid}: decision option incomplete")
                    effect = option.get("effect", {})
                    if not isinstance(effect, dict) or not set(effect) >= {"xp", "focus", "bond"}:
                        fail(errors, f"{tid}: decision effect incomplete")
                    reply = option.get("reply", {})
                    if not reply.get("who") or not reply.get("line"):
                        fail(errors, f"{tid}: decision reply incomplete")
                metaphor = mission.get("metaphor", {})
                if len(str(metaphor.get("name", "")).strip()) < 2:
                    fail(errors, f"{tid}: metaphor.name missing")
                for field in ["street", "science"]:
                    if len(str(metaphor.get(field, "")).strip()) < 60:
                        fail(errors, f"{tid}: metaphor.{field} too thin")
                for stage in ["apply", "test"]:
                    item = metaphor.get(stage, {})
                    stage_options = item.get("options", [])
                    if not item.get("prompt") or not item.get("why"):
                        fail(errors, f"{tid}: metaphor.{stage} incomplete")
                    if len(stage_options) < 3:
                        fail(errors, f"{tid}: metaphor.{stage} needs 3+ options")
                    answer = item.get("answer", -1)
                    if not isinstance(answer, int) or not 0 <= answer < len(stage_options):
                        fail(errors, f"{tid}: metaphor.{stage} answer invalid")
                debrief = mission.get("debrief", {})
                for field in ["giver", "crew", "next"]:
                    if len(str(debrief.get(field, "")).strip()) < 2:
                        fail(errors, f"{tid}: debrief.{field} missing")
                if not mission.get("reward", {}).get("item"):
                    fail(errors, f"{tid}: mission reward missing")
                metaphor_id = str(metaphor.get("id", ""))
                used_by_subject.setdefault(sid, set()).add(metaphor_id)
                used_metaphors.add(metaphor_id)

            blob = json.dumps(topic, ensure_ascii=False)
            if BANNED.search(blob):
                fail(errors, f"{tid}: placeholder text found")

    world_path = DATA / "world.json"
    if not world_path.exists():
        fail(errors, "data/world.json missing. Run tools/build_content.py")
    else:
        world_doc = json.loads(world_path.read_text(encoding="utf-8"))
        districts = world_doc.get("districts", [])
        characters = world_doc.get("characters", {})
        metaphors = world_doc.get("metaphors", {})
        if len(districts) != 5:
            fail(errors, f"world: expected 5 districts, found {len(districts)}")
        if len(characters) < 8:
            fail(errors, f"world: expected 8+ characters, found {len(characters)}")
        if len(metaphors) < 20:
            fail(errors, f"world: expected 20+ metaphors, found {len(metaphors)}")
        for district in districts:
            if district.get("mentor") not in characters:
                fail(errors, f"world: district {district.get('id')} has unknown mentor")
            if district.get("crew") not in characters:
                fail(errors, f"world: district {district.get('id')} has unknown crew")
            if not district.get("blurb") or not district.get("stakes"):
                fail(errors, f"world: district {district.get('id')} is thin")
            if len(district.get("landmarks", [])) < 3:
                fail(errors, f"world: district {district.get('id')} needs 3+ landmarks")
            if len(str(district.get("conflict", ""))) < 40:
                fail(errors, f"world: district {district.get('id')} has no local conflict")
            if len(str(district.get("link", ""))) < 20:
                fail(errors, f"world: district {district.get('id')} is not placed in the city geography")
        all_lines = {}
        for cid, character in characters.items():
            if not character.get("voice") or len(character.get("lines", {})) < 2:
                fail(errors, f"world: character {cid} has no voice guide")
            for group in character.get("lines", {}).values():
                for line in group:
                    if line in all_lines:
                        fail(errors, f"world: {cid} repeats a line used by {all_lines[line]}")
                    all_lines[line] = cid
        for mid, metaphor in metaphors.items():
            if mid not in used_metaphors:
                fail(errors, f"world: metaphor {mid} is not attached to any topic")
            for stage in ["apply", "test"]:
                item = metaphor.get(stage, {})
                if len(str(item.get("why", ""))) < 40:
                    fail(errors, f"world: metaphor {mid}.{stage} has no reasoning")
        for sid, ids in used_by_subject.items():
            if len(ids) < 4:
                fail(errors, f"world: {sid} draws on only {len(ids)} metaphors; topics are being forced into one frame")
        streets = [m.get("street") for m in metaphors.values()]
        if len(set(streets)) != len(streets):
            fail(errors, "world: two metaphors share the same street scene")

    counts = curriculum.get("counts", {})
    if counts.get("topics") != total_topics:
        fail(errors, "curriculum topic count does not match packs")

    print(f"subjects: {len(subjects)}")
    print(f"topics:   {total_topics}")
    print(f"quiz:     {total_quiz} items")
    if errors:
        print(f"\n{len(errors)} problem(s):")
        for err in errors[:60]:
            print("  -", err)
        if len(errors) > 60:
            print(f"  ... and {len(errors) - 60} more")
        return 1
    print("world:   districts, characters and metaphors OK")
    print("content OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
