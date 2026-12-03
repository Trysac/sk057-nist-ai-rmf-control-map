# Flow: map a project

Not legal advice. Framework data verified 2026-12-03.

1. Ask for `ai-project.yaml`: project, governance.owner, context.intended_use, risks, metrics, incident_response, monitoring.
2. Run `scripts/gaps.sh ai-project.yaml`.
3. Run `scripts/stale.sh` with today's date for R07.
4. Group findings by function (Govern, Map, Measure, Manage); list the categories without coverage.
5. Propose the minimum control per gap from `references/rules.md`.
6. Link evidence files the project already holds; mark missing files as not found.
7. Fill `templates/report.md` and cite the date and the notice.
