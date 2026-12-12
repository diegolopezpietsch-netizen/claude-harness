---
name: debug
description: Root-cause-first diagnosis for bugs, failing tests, wrong results and unexpected behaviour, before proposing a fix.
---
# Debug

Adapted from obra/superpowers `systematic-debugging` and mattpocock/skills `diagnosing-bugs` (MIT).

## 1. Build a feedback loop (most of the work)
Get one command that goes red on this exact bug and that you have already run: a failing test, a script with fixture
input diffed against expected output, a curl, a headless browser script, a replayed payload, a bisection harness. Make
it fast and deterministic (seed randomness, pin time, isolate files). For flaky bugs raise the reproduction rate. If no
loop is possible, say what you tried and ask for access, logs or an artifact.

## 2. Find the root cause
- Read the full error and stack trace. Check what changed (`git log`, `git diff`, dependency or data changes).
- Compare against a working example; list every difference.
- At component boundaries, log what enters and leaves each layer to find where it breaks.
- One hypothesis at a time: "X causes it because Y". Test it with the smallest change. Wrong? New hypothesis; never
  stack fixes.

## 3. Fix at the source
Turn the loop into a regression test, fix where the bad value originates, run the whole suite, remove temporary
logging. After three failed fixes, stop and question the design with the user.

Redact secrets in every command and output you show.
