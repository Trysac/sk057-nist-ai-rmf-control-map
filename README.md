# nist-ai-rmf-control-map

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![CI](https://github.com/Trysac/sk057-nist-ai-rmf-control-map/actions/workflows/ci.yml/badge.svg)](https://github.com/Trysac/sk057-nist-ai-rmf-control-map/actions/workflows/ci.yml)

Map an AI project to NIST AI RMF functions (Govern, Map, Measure, Manage) with controls and repo evidence, and list gaps. Not legal advice; framework data carries a verification date

## Problem

Describe in two or three sentences the concrete problem this utility solves, who hits it, and what
they do today without it. Replace this paragraph when the first real feature lands.

## Install

```elixir
# mix.exs
def deps do
  [{:trysac_nist_ai_rmf_control_map, "~> 0.1"}]
end
```

Until it is published on Hex, point the dependency at a release tag:
`{:trysac_nist_ai_rmf_control_map, git: "https://github.com/Trysac/sk057-nist-ai-rmf-control-map", tag: "v0.1.0"}`. Requires Elixir 1.20 or newer on
Erlang/OTP 29. No dependencies outside the Elixir standard library.

## Usage

```elixir
# normalize trims surrounding whitespace and lower-cases the text.
Trysac.NistAiRmfControlMap.Text.normalize("  Hello World ")
#=> "hello world"

# Blank input is rejected explicitly instead of returning an empty string.
Trysac.NistAiRmfControlMap.Text.normalize("   ")
#=> ** (Trysac.NistAiRmfControlMap.BlankInputError) input is blank
```

## Documentation

- [Architecture](docs/ARCHITECTURE.md) and [decisions](docs/decisions/)
- [Testing](docs/TESTING.md) and [security](docs/SECURITY.md)
- [Project record](docs/PROJECT.md) and [stack](docs/STACK.md)
- [Changelog](CHANGELOG.md) and [contributing guide](CONTRIBUTING.md)

## License

[MIT](LICENSE) (c) 2026 Miguel Gomez
