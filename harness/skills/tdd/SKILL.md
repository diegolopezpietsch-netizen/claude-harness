---
name: tdd
description: Test-first development for features, bug fixes and behaviour changes in code. Red, then green, one vertical slice at a time.
---
# Test-driven development

Adapted from obra/superpowers `test-driven-development` and mattpocock/skills `tdd` (MIT).

## Seams first
Before the first test, name the public interface (seam) you will test through and what each seam catches and misses.
Prefer the highest seam that exercises real behaviour (CLI output, function API, HTTP endpoint, generated file). State
the seams in one line and continue; the user can redirect.

## The loop, one slice at a time
1. **Red:** write one test for one behaviour, with expected values from an independent source (a worked example, the
   spec, a hand calculation, a standard's table), never recomputed the way the code computes them.
2. Run it and watch it fail for the right reason (missing behaviour, not a typo or import error).
3. **Green:** write the minimal code that passes. Run it; run the whole suite before calling the task done.
4. Commit. Next slice. Refactor only with all tests green.

A test that passes before the code exists is testing the wrong thing: fix the test.
Code written before its test gets rewritten from the test; keeping it "as reference" is testing after.

## Good tests
- Assert behaviour through the public interface; they survive refactors.
- Mock only at true boundaries (network, clock, paid APIs), with behaviour copied from real responses or docs.
- One behaviour per test; the name states it ("rejects beam span over 12 m").
- Engineering calcs: include a hand-checked case, a units check, and a boundary case.

## Exceptions
Throwaway spikes, generated code and pure config skip TDD; say so in one line. A kept spike gets tests before it ships.
