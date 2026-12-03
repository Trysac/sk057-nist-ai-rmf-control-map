# Embedded catalogue, own YAML subset parser and explicit review date

Status: accepted (generated, pending human review)

## Context

The CLI must be deterministic, offline, free of environment reads and dependency-free, and mix.exs is factory-owned so no escript or Mix task can be added. The ficha asks for data/rmf.yaml, but data/ is not an allowed path. Rule R07 depends on the current date, which would make output time-dependent.

## Decision

The rule catalogue lives in an Elixir module (Catalog). The project file is read by a small purpose-built YAML subset parser with size, line and indentation limits and a typed error. JSON is produced by a tiny sorted-key encoder. R07 compares the catalogue verification date with an explicit as_of field or --as-of flag, so the clock is never read. The entry point is CLI.main/1 run through `mix run`. The Lite sh/awk script reimplements R01-R06, and a parity test compares it with the Elixir analyzer.

## Consequences

Output is byte-identical across runs and no dependency is needed. Only a YAML subset is accepted, so exotic YAML gives exit 2. R07 is silent unless a review date is given. The script and the analyzer can diverge, which the parity test catches. Catalogue changes need a code change instead of a data file edit.
