---
name: review
description: Fresh-eyes review of finished work against its spec by the read-only reviewer agent; reports only problems that would block shipping.
disable-model-invocation: true
argument-hint: "[spec path] [diff range or files]"
---
# Review

1. Find the spec (argument, `docs/specs/`, or STATE.md) and the work: for code `git diff --merge-base <base>` plus
   untracked files; for documents the output files.
2. Dispatch the `reviewer` agent with: spec path, plan path and its Review focus, the diff range or file list, the
   Rulings, and this instruction: "Report only problems you would block on: requirement missing or wrong, incorrect
   results, broken edge cases from Review focus, security issues, uncited claims. File and line, why it's wrong, how to
   show it fails. Skip style."
3. Re-grade each finding by its effect on the person using the work. Fix critical and important ones (test-first for
   code), list the rest as deferred, and report.
