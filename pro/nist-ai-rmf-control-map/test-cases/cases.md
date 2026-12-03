# Test cases

Each case lists an input and the expected findings. Inert samples, never executed.

## Case 1: complete project

```yaml
governance:
  owner: Jane Roe
context:
  intended_use: Drafting aid
risks:
  - Bias
metrics:
  - Accuracy
incident_response:
  plan: docs/ir.md
monitoring:
  plan: docs/mon.md
```

Expected: no findings, exit 0.

## Case 2: no owner

```yaml
governance:
  owner:
```

Expected: SK057-R01.

## Case 3: no context

```yaml
context:
```

Expected: SK057-R02.

## Case 4: no risks

```yaml
risks:
```

Expected: SK057-R03.

## Case 5: no metrics

```yaml
metrics:
```

Expected: SK057-R04.

## Case 6: no incident plan

```yaml
incident_response:
```

Expected: SK057-R05.

## Case 7: no monitoring

```yaml
monitoring:
```

Expected: SK057-R06.

## Case 8: stale framework data

```text
stale.sh 2027-06-02
```

Expected: SK057-R07, exit 1.

## Case 9: boundary date

```text
stale.sh 2027-06-01
```

Expected: no finding, exit 0.

## Case 10: unreadable file

```text
gaps.sh missing.yaml
```

Expected: exit 2.
