Code.require_file("fixtures.exs", __DIR__)

defmodule Trysac.NistAiRmfControlMap.CLITest do
  use ExUnit.Case, async: true

  import ExUnit.CaptureIO

  alias Trysac.NistAiRmfControlMap.{CLI, Fixtures}

  setup do
    dir = Fixtures.tmp_dir()
    on_exit(fn -> File.rm_rf!(dir) end)
    {:ok, dir: dir}
  end

  defp project(dir, content), do: Fixtures.write(dir, "ai-project.yaml", content)
  defp decode(out), do: :json.decode(out)

  test "a complete project exits 0 with the four functions", %{dir: dir} do
    file = project(dir, Fixtures.complete())
    assert {0, out} = CLI.run(["map", file])
    data = decode(out)
    assert data["gaps"] == []
    assert Enum.map(data["functions"], & &1["name"]) == ["GOVERN", "MAP", "MEASURE", "MANAGE"]
    assert data["framework_verified"] == "2026-12-03"
    assert data["notice"] == "Not legal advice."
    assert length(data["controls"]) == 7
  end

  for rule <- Fixtures.rule_ids() do
    test "missing #{rule} exits 1 in json and md", %{dir: dir} do
      file = project(dir, Fixtures.without(unquote(rule)))
      assert {1, out} = CLI.run(["map", file, "--format", "json"])
      assert [gap] = decode(out)["gaps"]
      assert gap["rule"] == unquote(rule)
      assert gap["proposed_control"] != ""

      assert {1, md} = CLI.run(["map", file, "--format", "md"])
      assert md =~ unquote(rule)
      assert md =~ "Not legal advice."
      assert md =~ "2026-12-03"

      for name <- ["GOVERN", "MAP", "MEASURE", "MANAGE"] do
        assert md =~ "| #{name} |"
      end
    end
  end

  test "SK057-R07 uses the as_of field or the --as-of flag", %{dir: dir} do
    stale = project(dir, Fixtures.complete() <> "as_of: 2027-06-02\n")
    assert {1, out} = CLI.run(["map", stale])
    assert [%{"rule" => "SK057-R07"}] = decode(out)["gaps"]
    assert {0, _} = CLI.run(["map", stale, "--as-of", "2027-06-01"])

    fresh = Fixtures.write(dir, "fresh.yaml", Fixtures.complete())
    assert {1, _} = CLI.run(["map", fresh, "--as-of", "2027-06-02"])
    assert {0, _} = CLI.run(["map", fresh])
  end

  test "invalid as_of values exit 2", %{dir: dir} do
    bad = project(dir, Fixtures.complete() <> "as_of: yesterday\n")
    assert {2, out} = CLI.run(["map", bad])
    assert out =~ "as_of must be an ISO date"
    nested = Fixtures.write(dir, "nested.yaml", Fixtures.complete() <> "as_of:\n  x: 1\n")
    assert {2, _} = CLI.run(["map", nested])
    assert {2, _} = CLI.run(["map", Path.join(dir, "ai-project.yaml"), "--as-of", "2027-13-01"])
  end

  test "links evidence with --repo", %{dir: dir} do
    Fixtures.write(dir, "docs/incident-response.md", "# plan\n")
    file = project(dir, Fixtures.complete())
    assert {0, out} = CLI.run(["map", file, "--repo", dir])
    evidence = decode(out)["evidence"]
    assert %{"control" => "MAN-INCIDENT", "found" => true, "path" => "docs/incident-response.md"} in evidence
    assert %{"control" => "MAN-MONITOR", "found" => false, "path" => "docs/monitoring.md"} in evidence
    assert {0, md} = CLI.run(["map", file, "--repo", dir, "--format", "md"])
    assert md =~ "MAN-INCIDENT: docs/incident-response.md (found)"
    assert md =~ "MAN-MONITOR: docs/monitoring.md (not found)"
  end

  test "markdown evidence section without references", %{dir: dir} do
    file = project(dir, "governance:\n  owner: Jane Roe\n")
    assert {1, md} = CLI.run(["map", file, "--repo", dir, "--format", "md"])
    assert md =~ "No file references found"
    assert {1, md2} = CLI.run(["map", file, "--format", "md"])
    assert md2 =~ "No repository scanned"
  end

  test "output is byte-identical across runs", %{dir: dir} do
    Fixtures.write(dir, "docs/monitoring.md", "# m\n")
    file = project(dir, Fixtures.without("SK057-R04"))

    for args <- [["map", file, "--repo", dir], ["map", file, "--format", "md"], ["report", file], ["rules"]] do
      assert CLI.run(args) == CLI.run(args)
    end
  end

  test "report is Markdown with the questionnaire draft", %{dir: dir} do
    file = project(dir, Fixtures.without("SK057-R06"))
    assert {1, md} = CLI.run(["report", file])
    assert md =~ "## Questionnaire draft"
    assert md =~ "Planned minimum control:"
    assert md =~ "documented in the project file"
    assert md =~ "Not legal advice."
    assert {0, md_ok} = CLI.run(["report", project(dir, Fixtures.complete())])
    assert md_ok =~ "None."

    assert {0, json} =
             CLI.run([
               "report",
               file
               |> Path.dirname()
               |> Path.join("ai-project.yaml")
               |> then(fn _ -> project(dir, Fixtures.complete()) end),
               "--format",
               "json"
             ])

    assert decode(json)["gaps"] == []
  end

  test "rules lists the seven rules" do
    assert {0, json} = CLI.run(["rules"])
    data = decode(json)
    assert length(data["rules"]) == 7
    assert data["framework_verified"] == "2026-12-03"
    assert {0, md} = CLI.run(["rules", "--format", "md"])
    assert md =~ "SK057-R07"
    assert md =~ "Not legal advice."
  end

  test "invalid yaml exits 2", %{dir: dir} do
    file = project(dir, "this is not: valid: yaml\n- x\n")
    assert {2, out} = CLI.run(["map", file])
    assert out =~ "error: invalid project file"
  end

  test "usage errors exit 2", %{dir: dir} do
    file = project(dir, Fixtures.complete())

    for args <- [
          [],
          ["bogus"],
          ["map"],
          ["map", file, "extra"],
          ["rules", "--format", "xml"],
          ["map", file, "--format", "xml"],
          ["map", file, "--nope"],
          ["map", Path.join(dir, "missing.yaml")],
          ["map", dir]
        ] do
      assert {2, out} = CLI.run(args)
      assert out =~ "usage:"
    end
  end

  test "oversized input files exit 2", %{dir: dir} do
    file = Fixtures.write(dir, "big.yaml", String.duplicate("# x\n", 250_001))
    assert {2, out} = CLI.run(["map", file])
    assert out =~ "exceeds"
  end

  test "main prints the output and halts with the exit code", %{dir: dir} do
    halt = fn code -> send(self(), {:halt, code}) end

    ok = project(dir, Fixtures.complete())
    assert capture_io(fn -> CLI.main(["map", ok], halt) end) =~ "framework_verified"
    refute_received {:halt, _}

    gaps = Fixtures.write(dir, "gaps.yaml", Fixtures.without("SK057-R01"))
    assert capture_io(fn -> CLI.main(["map", gaps], halt) end) =~ "SK057-R01"
    assert_received {:halt, 1}

    assert capture_io(:stderr, fn -> CLI.main(["bogus"], halt) end) =~ "usage:"
    assert_received {:halt, 2}
  end
end
