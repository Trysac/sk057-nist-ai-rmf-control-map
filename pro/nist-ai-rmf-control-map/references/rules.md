# Rules with before/after examples

Not legal advice. Framework data verified 2026-12-03.

## SK057-R01 no governance owner

Before:

```yaml
governance:
  owner:
```

After:

```yaml
governance:
  owner: Jane Roe, Head of AI Risk
```

## SK057-R02 context and intended uses undocumented

Before:

```yaml
context:
```

After:

```yaml
context:
  intended_use: Drafting aid for support agents; not for legal or medical decisions
```

## SK057-R03 risks not identified

Before:

```yaml
risks:
```

After:

```yaml
risks:
  - Hallucinated answers reach customers (owner: product)
```

## SK057-R04 no evaluation metrics

Before:

```yaml
metrics:
```

After:

```yaml
metrics:
  - Accuracy on the held-out set, target 0.9
```

## SK057-R05 no incident response plan

Before:

```yaml
incident_response:
```

After:

```yaml
incident_response:
  plan: docs/incident-response.md
```

## SK057-R06 no post-deployment monitoring

Before:

```yaml
monitoring:
```

After:

```yaml
monitoring:
  plan: docs/monitoring.md
```

## SK057-R07 framework data not verified within 180 days

Before: review date 2027-06-02 against data verified 2026-12-03 (181 days).

After: re-check the data against the current published framework, update the verification date, then rerun.
