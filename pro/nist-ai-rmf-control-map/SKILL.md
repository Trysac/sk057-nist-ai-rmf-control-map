---
name: nist-ai-rmf-control-map
description: "Map an AI project to NIST AI RMF functions (Govern, Map, Measure, Manage) with controls and repo evidence, and list gaps. Not legal advice; framework data carries a verification date. Use when mapping a project to the NIST AI RMF or answering a customer's AI questionnaire."
---

# NIST AI RMF control map (PRO)

Not legal advice. Framework data last verified: 2026-12-03 (re-check before each delivery).
Never claim certification or conformity; a human reviews every mapping.

## When to use

Mapping a project to the NIST AI RMF, asking which Govern controls are missing, answering a US customer AI questionnaire, or gathering evidence for Measure and Manage.

## Flow

1. Follow `flows/map-project.md` to collect `ai-project.yaml`.
2. Run `scripts/gaps.sh ai-project.yaml` (R01-R06) and `scripts/stale.sh YYYY-MM-DD` (R07).
3. For each finding read `references/rules.md` for the before/after fix.
4. Fill `templates/report.md` with the four functions, controls, evidence and gaps.
5. Draft questionnaire answers with `flows/questionnaire.md`.
6. Compare with `test-cases/cases.md` and the pairs in `examples/` when unsure.
7. Cite the verification date and "Not legal advice." in every deliverable.

Scripts read one file you own, use no network and no environment values.
