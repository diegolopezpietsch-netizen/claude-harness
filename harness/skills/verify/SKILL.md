---
name: verify
description: Evidence before any claim that work is done, fixed, passing, correct or ready. Use before reporting completion, committing or handing off.
---
# Verify

Adapted from obra/superpowers `verification-before-completion` (MIT). A claim without fresh evidence is a guess.

## Gate
1. Name the check that proves the claim.
2. Run it fresh, in full, now.
3. Read the whole output: exit code, failure count, warnings.
4. State the result with the evidence. If it fails, state the real status.

| Claim | Evidence | Not enough |
|---|---|---|
| Tests pass | test run, 0 failures | an earlier run, "should pass" |
| Bug fixed | the original symptom now passes | code changed |
| Document ready | rendered to PDF/PNG and inspected; page count, headings, tables, citations correct | the script ran |
| Figures correct | totals reconcile; spot-check against the source | looks plausible |
| Research claim | source link opened and says it | remembered it |
| Requirements met | spec done-means checklist ticked item by item | tests pass |
| Subagent finished | diff / files inspected, sample verified | its report |

## Documents
Render office files to check them: `soffice --headless --convert-to pdf <file>` (LibreOffice is installed; if
`soffice` isn't on PATH use `"/c/Program Files/LibreOffice/program/soffice.exe"`), then view
pages as images or read the PDF text. Fix layout issues before reporting.

## Wording
Words like "should", "probably", "seems to" mean the check hasn't run. Run it, then report.
