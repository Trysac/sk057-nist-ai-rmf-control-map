# nist-ai-rmf-control-map

Map an AI project to NIST AI RMF functions (Govern, Map, Measure, Manage) with controls and
repo evidence, and list gaps. Deterministic, no network, no environment reads.

Not legal advice. Framework data last verified: 2026-12-03. The tool never certifies
conformity; it says what the project file covers and what needs a human review.

## Install

Elixir 1.20+ with Erlang/OTP 29:

```sh
mix deps.get
mix compile
```

The Lite skill needs no build: `sh skill/nist-ai-rmf-control-map/scripts/gaps.sh ai-project.yaml`.

## Use it in an agent

The skill is the folder `skill/nist-ai-rmf-control-map/`. Copy it to where your agent looks for skills; for Claude Code:

```sh
git clone --depth 1 https://github.com/Trysac/sk057-nist-ai-rmf-control-map.git
mkdir -p ~/.claude/skills
cp -r sk057-nist-ai-rmf-control-map/skill/nist-ai-rmf-control-map ~/.claude/skills/
```

Start a new session and ask for the task ("Map this project to the NIST AI RMF.") or call it by name: `/nist-ai-rmf-control-map`.

## Usage

```sh
mix run -e 'Trysac.NistAiRmfControlMap.CLI.main(System.argv())' -- map ai-project.yaml --repo .
```

Commands (`rmfmap` is the name used in the docs for this entry point):

- `map <file> [--repo DIR] [--format json|md] [--as-of YYYY-MM-DD]`
- `report <file>` (Markdown matrix with a questionnaire draft)
- `rules`

With a project that lacks monitoring, the JSON output contains (abridged):

```json
"gaps":[{"category":"MANAGE 4","control":"MAN-MONITOR","function":"MANAGE",
"message":"no post-deployment monitoring","proposed_control":"Define what is monitored
after deployment and who reviews it in monitoring.plan.","rule":"SK057-R06"}]
```

Every report covers the four functions and carries the notice and the verification date.
See `docs/usage.md` and `docs/rules.md`.

## Exit codes

| Code | Meaning |
|---|---|
| 0 | No gaps |
| 1 | Gaps found |
| 2 | Usage error (bad arguments, unreadable file, invalid YAML) |
