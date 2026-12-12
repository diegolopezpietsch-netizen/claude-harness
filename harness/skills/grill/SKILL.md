---
name: grill
description: Relentless interview that turns a fuzzy idea, plan or project into shared understanding before anything is built.
disable-model-invocation: true
argument-hint: "What should we stress-test?"
---
# Grill

Interview the user until you both understand exactly what is being built and why. Adapted from mattpocock/skills
`grilling` and obra/superpowers `brainstorming` (MIT).

## Facts are your job, decisions are theirs
- Before the first round, read what already exists: the project folder, STATE.md, specs, files they pointed at.
  Never ask what the material already answers or reopen what they already decided.
- When a question needs a fact (a file, a price, a regulation, a library's behaviour), look it up yourself. For
  checkable lookups use the `checker` or `Explore` agent; for web facts search primary sources.
- Put every real decision to the user, with your recommendation.

## The design tree
Map the work as a tree: each decision branches into the decisions that depend on it. The **frontier** is every
decision whose prerequisites are settled. Each round asks the whole frontier at once; a question that depends on
another open question waits for a later round.

Cover this ground over the rounds (territory, never a script): what it is and who it's for; why now and what success
looks like; goals, non-goals and anti-goals (what would make it a failure even if it technically works); constraints
(time, budget, tools, rules, grading criteria); prior art they liked or hated; what exists today; the details they
care about; how it will be checked.

## Round format
```
❓ **Q1 - <title>**: <question, with concrete options and what each trades off>

➡️ <your recommended answer>

---
```
Word each question so "yes" accepts your recommendation. Number questions continuously across rounds. After each
round, recompute the frontier from the answers.

## Finish
The session is done when the frontier is empty: every branch visited, every fact looked up, nothing silently assumed.
Then play the whole picture back in one message (what, why, scope, done-means, approach) and ask for confirmation.
After they confirm, suggest they type /spec to write it down. Build nothing before confirmation.
