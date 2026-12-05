# Content

Every topic is authored once, in Python, and compiled to the JSON the game ships.

```
content_src/model.py       T() and subject() — the schema plus authoring guards
content_src/mathematics.py 37 topics
content_src/english.py     31 topics
content_src/physics.py     32 topics
content_src/biology.py     28 topics
content_src/chemistry.py   29 topics
tools/build_content.py     writes data/curriculum.json, data/subjects/*.json
tools/validate_content.py  the gate CI runs before anything is exported
```

## One topic, one `T()` call

```python
T(
    "phys.scalars_vectors", "Scalars and Vectors", "Mechanics",
    obj=["Add vectors by the parallelogram and triangle methods", ...],
    ideas=["Scalars have magnitude only; vectors have magnitude and direction.", ...],  # exactly 3
    explain="Two forces of 3 N and 4 N can produce anything from 1 N to 7 N ...",
    formula="R = √(F₁² + F₂² + 2F₁F₂ cos θ)",
    diagram=("vector", ["F₁", "F₂", "resultant", "θ"]),
    example=("Two perpendicular forces of 3 N and 4 N act on a body.", "The resultant is 5 N."),
    worked=("Resolve a 50 N force acting at 30° to the horizontal.",
            "Horizontal 43.3 N, vertical 25 N",
            ["Horizontal component = 50 cos 30° = 43.3 N.", ...]),  # 3+ steps
    guided=("What is the resultant of two equal 6 N forces at 90°?",
            "Use Pythagoras on perpendicular forces.", "8.5 N"),
    story=(world, mentor, hook, conflict, mission, resolution),  # exactly 6
    quiz=[("Which quantity is a vector?", ["Velocity", "Speed", "Mass"], 0, "Velocity carries direction."), ...],
    terms=[(term, definition), ...],  # exactly 4, for the recall rush
    recall="Direction changes the sum; resolve before you add.",
)
```

`T()` fails at build time on structural mistakes: a story that is not six beats, fewer than three
quiz items, an answer index outside its options, or a term list that is not four pairs. Every
subject shares a campaign frame (a place, a mentor) so topics read as episodes of one story rather
than a question bank.

`subject()` declares the syllabus provenance, the accent colour and the ordered sections, and
rejects any topic whose `section` is not declared.

## Generated shape

`data/curriculum.json` holds the catalogue: brand, version, curriculum year, per-subject metadata,
syllabus provenance, ordered sections and topic ids, plus counts. `data/subjects/<id>.json` holds
the full topic objects. Both are committed; CI rebuilds them and fails if the result differs from
what is committed.

Each topic compiles to:

| Field | Used by |
| --- | --- |
| `id`, `title`, `section` | navigation, recall records, stable ids |
| `objectives`, `key_ideas` | concept beat |
| `explanation`, `formula` | concept beat |
| `diagram.kind`, `diagram.labels` | `PalimDiagram` |
| `examples[]` | field example beat |
| `worked_example.prompt/steps/answer` | worked beat, revealed one step at a time |
| `guided.prompt/hint/answer` | guided beat, tolerant answer matching |
| `challenge.pairs[4]` | recall rush |
| `quiz[]` (`id`, `kind`, `prompt`, `options`, `answer`, `explain`, `marks`) | quiz beat, mastery |
| `episode.world/mentor/hook/conflict/mission/resolution/recall_prompt` | story beats |
| `episode.beats[12]` | the authored story sheet |
| `mission` | the player-facing 15-beat mission: title, codename, stakes, objective, giver, crew, decision, dialogue, metaphor, debrief and reward |

## The twelve authored beats

The builder emits the authored story beats in a fixed order; the player never invents one:

`intro → conflict → mission → concept → diagram → example → worked → guided → challenge → quiz →
resolution → recall`

`tools/build_content.py` then wraps this script in a `mission` block for the 15-beat runner. The
authored beats remain the source of truth for the explanation, worked example, quiz and pairs; the
mission block adds the place, cast, choice, five-step metaphor, field note and debrief. A mission
without both is rejected.

The validator rejects a topic whose beat ids/order differ, whose quiz item ids are not
`<topic>.q<n>`, or whose text is too thin to teach (an explanation under eight words, for example).
It also rejects a mission with a missing or malformed metaphor, decision, dialogue or debrief.

## Ids

Ids are permanent. They are the key for mastery, recall scheduling and room answers, so renaming one
silently resets a learner's history for that topic.

- Topic: `<subject-prefix>.<snake_case_name>` — `math.number_bases`, `phys.scalars_vectors`,
  `chem.periodic_table`, `bio.photosynthesis`, `eng.lexis_register`.
- Question: `<topic-id>.q<n>`, starting at `q1`.
- Subject section names come from the published syllabus and are not free text.

## Adding a topic

1. Append a `T(...)` call in the subject file, inside a declared section.
2. Run `python3 tools/build_content.py` — it regenerates `data/`.
3. Run `python3 tools/validate_content.py` — fix everything it reports; it is the gate.
4. Run the headless suite (`tests/test_main.tscn`), which re-checks beats, answers, pairs and the
   worked steps for every topic.

## Provenance

Each subject records its sources, retrieval date, syllabus version and verification status inside
`curriculum.json` under `syllabus`. Those values are surfaced in the app's subject headers and in
[SYLLABUS_SOURCES.md](SYLLABUS_SOURCES.md). Where a source could not be re-checked, the status says
so instead of implying a verification that did not happen.
