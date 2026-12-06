---
name: nist-ai-rmf-control-map
description: "Map an AI project to NIST AI RMF functions (Govern, Map, Measure, Manage) with controls and repo evidence, and list gaps. Not legal advice; framework data carries a verification date. Use when mapping a project to the NIST AI RMF or answering a customer's AI questionnaire."
metadata:
  version: "1.0.0"
---

# NIST AI RMF control map (Lite)

Not legal advice. Framework data last verified: 2026-12-03 (re-check before each delivery).
This skill is a self-assessment aid. It never certifies conformity; a human reviews every mapping.

## When to use

- "Map this project to the NIST AI RMF."
- "Which Govern controls am I missing?"
- A US customer sends an AI questionnaire.
- The repo has an `ai-project.yaml`.

## When NOT to use

- Legal compliance determinations: the map is not legal advice.
- EU AI Act obligations: use eu-ai-act-classification-dossier.
- Certifiable management system documentation: use iso42001-evidence-pack.
- Threat modelling an agent in detail: use agent-threat-model.
- Framework revisions newer than the verification date in the data file: check the current publication first.

## Agent flow

1. Ask the user for `ai-project.yaml` (project, governance.owner, context.intended_use, risks, metrics, incident_response, monitoring).
2. Run `sh scripts/gaps.sh ai-project.yaml`. It prints `file:line: RULE message` and exits 0 (no gaps), 1 (gaps) or 2 (usage error).
3. Use `references/functions.md` to place each gap under Govern, Map, Measure or Manage.
4. For each gap propose the minimum control from `references/checklist.md`.
5. Draft the questionnaire answers from the covered controls only; mark the rest as planned.
6. Always cite the verification date and the line "Not legal advice."

The scripts run on the user's own project only, read one file and use no network.

## Rules covered by the scripts

SK057-R01 governance owner, R02 context and intended uses, R03 risks, R04 evaluation metrics, R05 incident response plan, R06 post-deployment monitoring.
