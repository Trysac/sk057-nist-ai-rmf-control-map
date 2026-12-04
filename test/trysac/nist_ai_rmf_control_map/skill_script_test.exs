Code.require_file("fixtures.exs", __DIR__)

defmodule Trysac.NistAiRmfControlMap.SkillScriptTest do
  use ExUnit.Case, async: true

  alias Trysac.NistAiRmfControlMap.{Analyzer, Fixtures, Yaml}

  @script Path.expand("skill/nist-ai-rmf-control-map/scripts/gaps.sh")
  @runnable System.find_executable("sh") != nil and System.find_executable("awk") != nil
  @moduletag skip: not @runnable

  setup do
    dir = Fixtures.tmp_dir()
    on_exit(fn -> File.rm_rf!(dir) end)
    {:ok, dir: dir}
  end

  defp run(dir, content) do
    file = Fixtures.write(dir, "ai-project.yaml", content)
    {out, code} = System.cmd("sh", [@script, file], env: [{"LC_ALL", "C"}])
    {file, String.split(out, "\n", trim: true), code}
  end

  defp messages(lines) do
    Enum.map(lines, fn line -> line |> String.split(": ", parts: 2) |> List.last() end)
  end

  defp analyzer_messages(content) do
    {:ok, doc} = Yaml.parse(content)

    for gap <- Analyzer.analyze(doc).gaps, gap.rule != "SK057-R07" do
      "#{gap.rule} #{gap.message}"
    end
  end

  test "a complete project prints nothing and exits 0", %{dir: dir} do
    assert {_, [], 0} = run(dir, Fixtures.complete())
  end

  for rule <- Fixtures.rule_ids() -- ["SK057-R07"] do
    test "#{rule} is reported as file:line: RULE message", %{dir: dir} do
      {file, lines, code} = run(dir, Fixtures.without(unquote(rule)))
      assert code == 1
      assert [line] = lines
      assert String.starts_with?(line, "#{file}:1: #{unquote(rule)} ")
      assert line =~ ~r/^.+:\d+: SK057-R0\d .+$/
    end
  end

  test "an empty section is reported at its header line", %{dir: dir} do
    content = String.replace(Fixtures.complete(), "  owner: Jane Roe\n", "  owner:\n")
    {file, lines, 1} = run(dir, content)
    assert ["#{file}:2: SK057-R01 no governance owner declared"] == lines
  end

  test "findings match the Elixir analyzer", %{dir: dir} do
    variants =
      [
        Fixtures.complete(),
        "project: Only\n",
        String.replace(Fixtures.complete(), "  plan: docs/monitoring.md\n", "  plan:\n"),
        String.replace(Fixtures.complete(), "  owner: Jane Roe\n", "  owner: \"\"\n")
      ] ++ Enum.map(Fixtures.rule_ids(), &Fixtures.without/1)

    for content <- variants do
      {_, lines, _} = run(dir, content)
      assert messages(lines) == analyzer_messages(content)
    end
  end

  test "usage errors exit 2", %{dir: dir} do
    opts = [stderr_to_stdout: true, env: [{"LC_ALL", "C"}]]
    assert {out, 2} = System.cmd("sh", [@script], opts)
    assert out =~ "usage"
    assert {out, 2} = System.cmd("sh", [@script, Path.join(dir, "nope.yaml")], opts)
    assert out =~ "cannot read"
    assert {_, 2} = System.cmd("sh", [@script, dir], opts)
  end
end
