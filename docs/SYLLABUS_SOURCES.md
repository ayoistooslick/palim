# Syllabus sources

PALIM maps its sections to the published WAEC 2026/2027 outline. Each subject pack in
`data/subjects/*.json` carries the same provenance block (`syllabus`) that is reproduced here, and
the app shows the status in the subject header.

All sources were retrieved on **2026-12-04**.

## General Mathematics (Core) — 37 topics

Sections: Number and Numeration · Algebraic Processes · Mensuration · Plane Geometry · Coordinate
Geometry · Trigonometry · Introductory Calculus · Statistics and Probability · Vectors and
Transformation

- https://waecsyllabus.com/mathematics
- https://waeccbt.com/pdf/mathematics-waec-syllabus.pdf
- https://waec2027.com/wp-content/uploads/2026/09/GENERAL-MATHEMATICS.pdf

Status: section outline verified against the published syllabus copies. The topic split inside each
section is PALIM's own teaching order, not an official WAEC subdivision.

## English Language — 31 topics

Sections: Lexis · Structure · Comprehension and Summary · Continuous Writing · Oral English

- https://waecsyllabus.com/english-language/
- https://waeccbt.com/pdf/english-language-waec-syllabus.pdf
- https://waec2027.com/wp-content/uploads/2026/08/ENGLISH-LANGUAGE.pdf

Status: papers and section outline verified against the published syllabus copies. Oral English
topics are authored as written instruction and practice, since PALIM records no audio.

## Physics — 32 topics

Sections: Mechanics · Thermal Physics · Waves · Electricity and Magnetism · Modern Physics

- https://waecsyllabus.com/physics/
- https://myschool.ng/classroom/waec-syllabus/physics
- https://waec2027.com/wp-content/uploads/ (publisher PDF link recorded generically)

Status: section outline verified against the published outline. The publisher PDF link is generic
and should be re-checked against a physical copy before a print run.

## Biology — 28 topics

Sections: Cell Biology · Nutrition · Transport · Respiration and Excretion · Coordination and
Control · Reproduction · Genetics and Evolution · Ecology · Health and Microbiology

- https://waecsyllabus.com/biology/
- https://myschool.ng/classroom/waec-syllabus/biology
- https://waeccbt.com/pdf/biology-waec-syllabus.pdf

Status: section outline verified against the published outline. The PDF copy was not re-fetched
during the final build; treat the stored link as a citation, not as a live check.

## Chemistry — 29 topics

Sections: Atomic Structure and Bonding · Stoichiometry and States of Matter · Acids, Bases and
Salts · Redox and Electrochemistry · Energetics and Kinetics · Organic Chemistry · Metals and
Environmental Chemistry

- https://waecsyllabus.com/chemistry/
- https://myschool.ng/classroom/waec-syllabus/chemistry
- https://waeccbt.com/pdf/chemistry-waec-syllabus.pdf

Status: section outline verified against the published outline. As with Biology, the PDF copy was
not re-fetched during the final build.

## What "verified" means here

It means the section headings and the subject's examinable scope were checked against at least two
independent published copies at authoring time. It does **not** mean every objective in the official
document has its own PALIM topic one-for-one; the episodes group objectives into teachable units and
the grouping is recorded per section in `curriculum.json`.

## Corrections

If a section heading or examinable scope is wrong, edit the relevant `content_src/<subject>.py`
`syllabus` block and section list, then rebuild:

```bash
python3 tools/build_content.py && python3 tools/validate_content.py
```

The validator rejects topics placed in undeclared sections, so a stale heading cannot survive a
rebuild.
