# Rules

Not legal advice. Framework data last verified: 2026-12-03. All rules are heuristic checks on the project file; category labels are indicative and need human review.

## SK057-R01

What: no governance owner (`governance.owner`). Why: someone must be accountable for the system (Govern). Fix: name one owner and their role. Caveat: only checks that a value is present, not that the person is suitable.

## SK057-R02

What: context and intended uses not documented (`context.intended_use`). Why: risk work starts from the intended use (Map). Fix: describe uses, users and settings. Caveat: presence only, not quality.

## SK057-R03

What: no risks identified (`risks`). Why: risks must be known before they are managed (Map). Fix: list the main risks with owners. Caveat: one entry satisfies the check.

## SK057-R04

What: no evaluation metrics (`metrics`). Why: claims about the system need measurement (Measure). Fix: define a metric and a target. Caveat: targets are not validated.

## SK057-R05

What: no incident response plan (`incident_response`). Why: failures need a response path (Manage). Fix: write a plan and reference it in `incident_response.plan`. Caveat: referenced files are linked, not read.

## SK057-R06

What: no post-deployment monitoring (`monitoring`). Why: behaviour changes after release (Manage). Fix: define what is monitored and who reviews it. Caveat: presence only.

## SK057-R07

What: the framework data is older than 180 days at the review date (`--as-of` or `as_of`). Why: the mapping depends on a verified reading of the framework. Fix: re-check the data, update the verification date. Caveat: skipped when no review date is given.
