# Example: Govern owner gap

Before (finding `SK057-R01`):

```yaml
project: Support Assistant
governance:
  owner:
```

After (no finding):

```yaml
project: Support Assistant
governance:
  owner: Jane Roe
```

Model answer: "Accountability for the system sits with the named owner in the project file; the role description is attached."
