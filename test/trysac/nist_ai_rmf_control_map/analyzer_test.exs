Code.require_file("fixtures.exs", __DIR__)

defmodule Trysac.NistAiRmfControlMap.AnalyzerTest do
  use ExUnit.Case, async: true

  alias Trysac.NistAiRmfControlMap.{Analyzer, Catalog, Fixtures, Yaml}

  setup do
    dir = Fixtures.tmp_dir()
    on_exit(fn -> File.rm_rf!(dir) end)
    {:ok, dir: dir}
  end

  defp analyze(text, opts \\ []) do
    {:ok, doc} = Yaml.parse(text)
    Analyzer.analyze(doc, opts)
  end

  test "catalogue has seven rules and four functions" do
    assert length(Catalog.rules()) == 7
    assert Catalog.functions() == ["GOVERN", "MAP", "MEASURE", "MANAGE"]
    assert Catalog.verified_string() == "2026-12-03"
    assert Catalog.max_age_days() == 180
    assert Catalog.notice() == "Not legal advice."
  end

  test "a complete project has no gaps and covers the four functions" do
    result = analyze(Fixtures.complete())
    assert result.gaps == []
    assert Enum.map(result.functions, & &1.name) == ["GOVERN", "MAP", "MEASURE", "MANAGE"]
    assert Enum.all?(result.functions, &(&1.covered == &1.total))
    assert result.project == "Demo Assistant"
    assert result.notice == "Not legal advice."
  end

  for rule <- Fixtures.rule_ids() do
    test "#{rule} is a gap only when its section is missing" do
      result = analyze(Fixtures.without(unquote(rule)))
      assert [gap] = result.gaps
      assert gap.rule == unquote(rule)
      assert gap.proposed_control != ""
      assert gap.message != ""
      refute unquote(rule) in Enum.map(analyze(Fixtures.complete()).gaps, & &1.rule)
    end
  end

  test "blank values count as missing" do
    result = analyze("governance:\n  owner: \"  \"\nrisks:\nmetrics: none\n")
    rules = Enum.map(result.gaps, & &1.rule)
    assert "SK057-R01" in rules
    assert "SK057-R03" in rules
    refute "SK057-R04" in rules
  end

  test "unnamed project and non-map path values" do
    result = analyze("governance: Jane\n")
    assert result.project == "(unnamed)"
    assert "SK057-R01" in Enum.map(result.gaps, & &1.rule)
  end

  test "SK057-R07 fires only when the data is older than 180 days" do
    positive = analyze(Fixtures.complete(), as_of: ~D[2027-06-02])
    assert [%{rule: "SK057-R07", function: "GOVERN", message: message}] = positive.gaps
    assert message =~ "181 days"
    assert positive.as_of == "2027-06-02"
    assert analyze(Fixtures.complete(), as_of: ~D[2027-06-01]).gaps == []
    assert analyze(Fixtures.complete(), as_of: ~D[2026-12-03]).gaps == []
    assert analyze(Fixtures.complete()).gaps == []
  end

  test "links evidence that exists in the repo", %{dir: dir} do
    Fixtures.write(dir, "docs/incident-response.md", "# plan\n")
    result = analyze(Fixtures.complete(), repo: dir)
    assert result.repo_scanned
    assert %{control: "MAN-INCIDENT", path: "docs/incident-response.md", found: true} in result.evidence
    assert %{control: "MAN-MONITOR", path: "docs/monitoring.md", found: false} in result.evidence
  end

  test "never follows paths outside the repo", %{dir: dir} do
    Fixtures.write(Path.dirname(dir), "outside-rmfmap.md", "x\n")
    on_exit(fn -> File.rm(Path.join(Path.dirname(dir), "outside-rmfmap.md")) end)
    text = "monitoring:\n  plan: ../outside-rmfmap.md\n  other: /etc/hosts.txt\n"
    result = analyze(text, repo: dir)
    assert Enum.all?(result.evidence, &(&1.found == false))
    assert length(result.evidence) == 2
  end

  test "without a repo no evidence is listed" do
    result = analyze(Fixtures.complete())
    assert result.evidence == []
    refute result.repo_scanned
  end
end
