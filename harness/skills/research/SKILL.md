---
name: research
description: Investigations, literature reviews, fact-finding and market studies with cited primary sources, parallel source workers and verified claims.
---
# Research

## 1. Frame
Write the question, decision it informs, scope (region, period, segment), and what a good answer looks like into the
project's spec or `docs/research-brief.md`. Unclear and outcome-changing? Ask; otherwise state assumptions.

## 2. Plan sources
List source clusters (official statistics, regulators and standards, company filings, academic papers, industry
reports, news, forums for demand signals). Primary sources outrank summaries of them.

## 3. Gather
- Fewer than 3 independent clusters: search and read inline.
- 3 or more independent clusters (e.g. one per competitor, country or sub-question): dispatch one `researcher`
  (Sonnet) agent per cluster in parallel. Brief each with the question, its cluster, inclusion rules, and the output
  format below. Keep the synthesis for yourself.
- Worker output format: findings as bullets, each `claim — source URL — access date — quote or table ref — confidence`.

## 4. Verify
Send a sample of key claims (all numbers that drive conclusions) to the `checker` agent to confirm against the cited
source. Drop or label anything unconfirmed. Reconcile conflicting figures and say which you used and why.

## 5. Synthesize
- Lead with the answer, then the evidence. Separate facts, estimates (with method) and opinions.
- Every claim cites its source. Keep `sources/sources.md` (URL, title, publisher, date, access date, APA reference).
  APA 7 shapes: web page `Organization. (2025, March 4). *Title of page*. Site Name. https://...`; report
  `Organization. (2024). *Title* (Report No. X). https://...`; article `Author, A. A., & Author, B. B. (2023). Title.
  *Journal*, *12*(3), 45–67. https://doi.org/...`. Add "Retrieved Month Day, Year, from" only for pages that change.
  In-text: (Organization, 2025) or Author (2023).
- Deliver in the project's format and language (docx/pdf/xlsx via the document skills); render and inspect it.

## Market studies (add to the above)
- Market size top-down and bottom-up; show the arithmetic and assumptions in a spreadsheet; give a range.
- Competitor table: offer, pricing, segment, strengths, weaknesses, source per cell.
- Customer and demand signals, regulation and barriers, trends, risks.
- Finish with implications for the decision and the cheapest next validation step.
