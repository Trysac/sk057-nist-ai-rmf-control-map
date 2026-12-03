# Usage

Not legal advice. Framework data last verified: 2026-12-03.

Run the command through Mix (no network, no environment reads):

```sh
mix run -e 'Trysac.NistAiRmfControlMap.CLI.main(System.argv())' -- <command> [arguments]
```

## Project file

`ai-project.yaml` uses a small YAML subset (nested mappings, lists of scalars, comments):

```yaml
project: Demo Assistant
as_of: 2026-12-10        # optional; used by SK057-R07
governance:
  owner: Jane Roe
context:
  intended_use: Internal drafting aid
risks:
  - Hallucinated answers
metrics:
  - Accuracy on a held-out set
incident_response:
  plan: docs/incident-response.md
monitoring:
  plan: docs/monitoring.md
```

Limits: 1,000,000 bytes, 10,000 lines, 32 spaces of indentation.

## Commands

- `map <file> [--repo DIR] [--format json|md] [--as-of YYYY-MM-DD]` maps the project. JSON keys: `functions`, `controls`, `evidence`, `gaps`, `framework_verified`, `notice`, `project`, `as_of`, `repo_scanned`. Default format is json.
- `report <file> [--repo DIR] [--format json|md] [--as-of DATE]` Markdown matrix with a questionnaire draft (default md).
- `rules [--format json|md]` lists the rules and proposed controls.

`--repo DIR` links file references found in the project file (for example `docs/monitoring.md`) to files under DIR; paths outside DIR are never followed. Missing evidence files are listed as not found and are not gaps.

`--as-of` (or the `as_of` field) sets the review date for SK057-R07. Without a date the rule is not evaluated, because the tool never reads the clock.

## Exit codes

- 0: no gaps
- 1: gaps found
- 2: usage error (unknown command, bad option, unreadable or invalid file, invalid date)

## Lite skill

`sh skill/nist-ai-rmf-control-map/scripts/gaps.sh ai-project.yaml` checks R01 to R06 without building the CLI and prints `file:line: RULE message`.
