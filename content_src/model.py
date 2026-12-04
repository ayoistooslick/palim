"""PALIM authoring model.

Every syllabus topic is one T() call. The builder turns these into the shipping
JSON under data/, adding the episode beat sheet that the game plays.

Nothing here is templated prose: world, mentor, hook, conflict, mission,
resolution, explanations, examples and every quiz item are written per topic.
"""

REQUIRED_BEATS = [
    "intro",
    "conflict",
    "mission",
    "concept",
    "diagram",
    "example",
    "worked",
    "guided",
    "challenge",
    "quiz",
    "resolution",
    "recall",
]


def T(tid, title, section, *, obj, ideas, explain, formula, diagram, example,
      worked, guided, story, quiz, terms, recall):
    """Build one topic.

    obj      : 2-3 learning objectives
    ideas    : 3 key ideas
    explain  : the concept, in plain language (2-3 sentences)
    formula  : a formula or "none"
    diagram  : (kind, [labels])
    example  : (prompt, detail)
    worked   : (prompt, answer, [steps])
    guided   : (prompt, hint, answer)
    story    : (world, mentor, hook, conflict, mission, resolution)
    quiz     : [(prompt, [options], answer_index, explanation)] x3-4
    terms    : [(term, definition)] x4
    recall   : one-line retrieval cue kept on the recall card
    """
    if len(story) != 6:
        raise ValueError(f"{tid}: story needs 6 beats, got {len(story)}")
    if len(obj) < 2:
        raise ValueError(f"{tid}: needs at least 2 objectives")
    if len(ideas) != 3:
        raise ValueError(f"{tid}: needs exactly 3 key ideas")
    if len(quiz) < 3:
        raise ValueError(f"{tid}: needs at least 3 quiz items")
    if len(terms) != 4:
        raise ValueError(f"{tid}: needs exactly 4 challenge pairs")
    for q in quiz:
        prompt, options, answer, _why = q
        if not prompt.strip():
            raise ValueError(f"{tid}: empty quiz prompt")
        if len(options) < 3:
            raise ValueError(f"{tid}: quiz needs 3+ options")
        if not 0 <= answer < len(options):
            raise ValueError(f"{tid}: quiz answer out of range")

    world, mentor, hook, conflict, mission, resolution = story
    world = world.strip()
    mentor = mentor.strip()

    quiz_doc = []
    for i, (prompt, options, answer, why) in enumerate(quiz):
        quiz_doc.append({
            "id": f"{tid}.q{i + 1}",
            "kind": "retrieval" if i == 0 else "exam",
            "prompt": prompt.strip(),
            "options": [o.strip() for o in options],
            "answer": int(answer),
            "explain": why.strip(),
            "marks": 1 if i == 0 else 2,
        })

    beats = [
        {"id": "intro", "type": "story", "title": "Cold open", "text": hook.strip()},
        {"id": "conflict", "type": "story", "title": "What breaks", "text": conflict.strip()},
        {"id": "mission", "type": "briefing", "title": "Tonight's mission", "text": mission.strip()},
        {"id": "concept", "type": "concept", "title": "The idea", "text": explain.strip()},
        {"id": "diagram", "type": "diagram", "title": "See it", "text": diagram[0]},
        {"id": "example", "type": "example", "title": "In the field", "text": example[0].strip()},
        {"id": "worked", "type": "worked", "title": "Worked example", "text": worked[0].strip()},
        {"id": "guided", "type": "guided", "title": "Your turn", "text": guided[0].strip()},
        {"id": "challenge", "type": "challenge", "title": "Recall rush", "text": "Match each term before the meter empties."},
        {"id": "quiz", "type": "quiz", "title": "Exam room", "text": "Answer, then read why."},
        {"id": "resolution", "type": "story", "title": "What the town keeps", "text": resolution.strip()},
        {"id": "recall", "type": "recall", "title": "Recall kept", "text": recall.strip()},
    ]

    return {
        "id": tid,
        "title": title.strip(),
        "section": section.strip(),
        "objectives": [o.strip() for o in obj],
        "key_ideas": [i.strip() for i in ideas],
        "explanation": explain.strip(),
        "formula": formula.strip() or "none",
        "diagram": {"kind": diagram[0], "labels": [str(x) for x in diagram[1]]},
        "examples": [{"prompt": example[0].strip(), "detail": example[1].strip()}],
        "worked_example": {
            "prompt": worked[0].strip(),
            "steps": [s.strip() for s in worked[2]],
            "answer": worked[1].strip(),
        },
        "guided": {
            "prompt": guided[0].strip(),
            "hint": guided[1].strip(),
            "answer": str(guided[2]).strip(),
        },
        "challenge": {
            "kind": "recall_rush",
            "pairs": [{"term": t.strip(), "definition": d.strip()} for t, d in terms],
        },
        "quiz": quiz_doc,
        "episode": {
            "world": world,
            "mentor": mentor,
            "hook": hook.strip(),
            "conflict": conflict.strip(),
            "mission": mission.strip(),
            "resolution": resolution.strip(),
            "recall_prompt": recall.strip(),
            "beats": beats,
        },
    }


def subject(*, sid, name, tagline, exam, accent, syllabus, sections, topics):
    """Build one subject pack metadata block."""
    section_names = [s if isinstance(s, str) else s["name"] for s in sections]
    for t in topics:
        if t["section"] not in section_names:
            raise ValueError(f"{sid}: topic {t['id']} uses undeclared section {t['section']!r}")
    return {
        "id": sid,
        "name": name,
        "tagline": tagline,
        "exam": exam,
        "accent": accent,
        "syllabus": syllabus,
        "sections": [
            {"name": s, "topic_ids": [t["id"] for t in topics if t["section"] == s]}
            for s in section_names
        ],
        "topics": topics,
    }
