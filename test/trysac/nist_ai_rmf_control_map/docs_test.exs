defmodule Trysac.NistAiRmfControlMap.DocsTest do
  use ExUnit.Case, async: true

  alias Trysac.NistAiRmfControlMap.Catalog

  @description "Map an AI project to NIST AI RMF functions (Govern, Map, Measure, Manage) with controls and repo evidence, and list gaps. Not legal advice; framework data carries a verification date. Use when mapping a project to the NIST AI RMF or answering a customer's AI questionnaire."

  test "README has the required sections, the notice, the date and at most 70 lines" do
    readme = File.read!("README.md")
    lines = readme |> String.trim_trailing("\n") |> String.split("\n")
    assert length(lines) <= 70

    for heading <- ["## Install", "## Usage", "## Exit codes"] do
      assert readme =~ heading
    end

    assert readme =~ "Not legal advice."
    assert readme =~ Catalog.verified_string()
  end

  test "the Lite SKILL.md has the verbatim description, the notice and the date" do
    skill = File.read!("skill/nist-ai-rmf-control-map/SKILL.md")
    assert skill =~ "name: nist-ai-rmf-control-map\n"
    assert skill =~ "description: \"" <> @description <> "\"\n"
    assert skill =~ "Not legal advice."
    assert skill =~ Catalog.verified_string()
  end

  test "docs/rules.md has one section per rule and docs/usage.md exists" do
    rules = File.read!("docs/rules.md")

    for rule <- Catalog.rules() do
      assert rules =~ "## #{rule.id}"
    end

    assert File.read!("docs/usage.md") =~ "Exit codes"
  end

  test "Lite scripts avoid uppercase variables and network commands" do
    script = File.read!("skill/nist-ai-rmf-control-map/scripts/gaps.sh")
    refute script =~ ~r/\$\{?[A-Z_]+/
    refute script =~ ~r/\b(curl|wget|nc|ssh|printenv|ENVIRON)\b/
  end
end
