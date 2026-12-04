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

            blob = json.dumps(topic, ensure_ascii=False)
            if BANNED.search(blob):
                fail(errors, f"{tid}: placeholder text found")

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
    print("content OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
