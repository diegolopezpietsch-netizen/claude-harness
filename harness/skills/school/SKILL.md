---
name: school
description: University assignments, reports, problem sets, engineering calculations, exam prep and course work. Produces the deliverable while teaching the key ideas.
---
# School

## Intake (from the brief, rubric and course material in the project)
Assignment type, deadline, language, length, format, citation style (APA 7 unless the course says otherwise), rubric
items, allowed tools and any AI-use policy in the brief (if one exists, follow it and point it out). Put these in the
project spec's Constraints; turn rubric items into the done-means checklist.

## Produce and teach at once
- Deliver full-quality work at full speed. Alongside it, keep a short `notes/learning.md`: the key concepts, why each
  method was chosen, common mistakes, and 3-5 self-test questions. Explain decisions in a line as you go.
- Write in the project's language with the course's terminology.

## Engineering calculations
- State the governing standard or method (e.g. the code edition the course uses) and every assumption.
- Do calculations in a Python script or notebook in `calcs/` (uv for packages; `pint` for units when useful), not in
  your head. Each result: formula, inputs with units, result with units, check (hand estimate, order of magnitude,
  limiting case, or equilibrium/ conservation check).
- Figures and tables generated from the script, so changes propagate.

## Finish
Tick every rubric item with where it's satisfied. Check citations against the reference list. Render the document
(PDF) and inspect layout, numbering, figures and page count. Report what was produced and what to review.
