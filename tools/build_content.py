#!/usr/bin/env python3
"""Build PALIM content: content_src/*.py -> data/subjects/*.json + data/curriculum.json.

The authored sources are the single source of truth. The emitted JSON is what the
game reads at runtime, so content stays data, not code.
"""
import importlib
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "content_src"))

import world  # noqa: E402

SUBJECT_MODULES = ["mathematics", "english", "physics", "biology", "chemistry"]
CURRICULUM_VERSION = "PALIM-WAEC-2027.2"
CURRICULUM_YEAR = "2026/2027"


def main() -> int:
    data_dir = ROOT / "data" / "subjects"
    data_dir.mkdir(parents=True, exist_ok=True)

    packs = []
    for module_name in SUBJECT_MODULES:
        module = importlib.import_module(module_name)
        pack = module.build()
        world.enrich_pack(pack)
        packs.append(pack)
        out = data_dir / f"{pack['id']}.json"
        out.write_text(json.dumps(pack, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"  {pack['id']:<12} {len(pack['topics']):>3} topics -> {out.relative_to(ROOT)}")

    subjects_index = []
    total = 0
    for pack in packs:
        ids = [t["id"] for t in pack["topics"]]
        total += len(ids)
        subjects_index.append({
            "id": pack["id"],
            "name": pack["name"],
            "tagline": pack["tagline"],
            "exam": pack["exam"],
            "accent": pack["accent"],
            "syllabus": pack["syllabus"],
            "sections": pack["sections"],
            "topic_ids": ids,
            "topic_count": len(ids),
            "district": pack.get("district", {}),
        })

    curriculum = {
        "name": "PALIM",
        "tagline": "NOTHING LEARNED DISAPPEARS.",
        "version": CURRICULUM_VERSION,
        "curriculum_year": CURRICULUM_YEAR,
        "generated_by": "tools/build_content.py",
        "subjects": subjects_index,
        "counts": {
            "subjects": len(subjects_index),
            "topics": total,
            "quiz_items": sum(len(t["quiz"]) for p in packs for t in p["topics"]),
            "episodes": total,
            "missions": sum(1 for p in packs for t in p["topics"] if t.get("mission")),
            "metaphors": len(world.METAPHORS),
        },
    }
    (ROOT / "data" / "curriculum.json").write_text(
        json.dumps(curriculum, indent=1, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    world_doc = world.world_document(packs)
    (ROOT / "data" / "world.json").write_text(
        json.dumps(world_doc, indent=1, ensure_ascii=False) + "\n", encoding="utf-8"
    )
    print(f"curriculum.json: {len(subjects_index)} subjects, {total} topics")
    print(f"world.json: {len(world_doc['districts'])} districts, {len(world_doc['characters'])} characters")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
