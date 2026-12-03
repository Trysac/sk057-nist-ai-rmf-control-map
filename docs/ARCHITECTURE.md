# Architecture

## Purpose

The Hex package `trysac_nist_ai_rmf_control_map` is a small, dependency-free Elixir library: Map an AI project to NIST AI RMF functions (Govern, Map, Measure, Manage) with controls and repo evidence, and list gaps. Not legal advice; framework data carries a verification date

## Shape

```text
caller code --> Trysac.NistAiRmfControlMap (lib/trysac/nist_ai_rmf_control_map.ex)
                    |
                    +-- Trysac.NistAiRmfControlMap.* (lib/trysac/nist_ai_rmf_control_map/)
                          +-- modules of pure functions; no processes, no I/O, no global state
                          +-- @moduledoc false / @doc false helpers (private, optional)
```

- **Public API**: every module of `lib/` with a `@moduledoc` and its public functions and macros.
  Modules marked `@moduledoc false` and functions marked `@doc false` are private and may change
  without a major version.
- **Errors**: invalid input raises an exception of the library (such as `BlankInputError`,
  defined with `defexception`) documented in the function's `@doc`, or the function returns
  `{:ok, value} | {:error, reason}` when failure is an expected outcome. The library never prints,
  halts the VM, starts processes or changes application environment.
- **Side effects**: none. If a feature needs I/O, accept data or a small behaviour instead of
  opening files, and record the choice in an ADR.

## Quality contract

`scripts/check.exs` is the single definition of the gates; `fabrica.json` tells the factory and CI
how to run it. See [TESTING.md](TESTING.md).

## Decisions

Architecture decisions are recorded in [decisions/](decisions/) as numbered ADRs.
