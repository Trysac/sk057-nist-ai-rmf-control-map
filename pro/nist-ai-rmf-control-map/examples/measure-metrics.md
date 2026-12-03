# Example: Measure metrics gap

Before (finding `SK057-R04`):

```yaml
metrics:
```

After (no finding):

```yaml
metrics:
  - Accuracy on the held-out set, target 0.9
  - Rate of escalations to a human
```

Model answer: "Evaluation metrics and targets are defined in the project file; the latest evaluation report is attached."
