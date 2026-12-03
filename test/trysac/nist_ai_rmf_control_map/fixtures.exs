defmodule Trysac.NistAiRmfControlMap.Fixtures do
  @moduledoc false
  # Inert sample project files, never executed.

  @sections [
    {"SK057-R01", "governance:\n  owner: Jane Roe\n"},
    {"SK057-R02", "context:\n  intended_use: Internal drafting aid for support agents\n"},
    {"SK057-R03", "risks:\n  - Hallucinated answers reach customers\n  - Training data bias\n"},
    {"SK057-R04", "metrics:\n  - Accuracy on the held-out evaluation set\n"},
    {"SK057-R05", "incident_response:\n  plan: docs/incident-response.md\n"},
    {"SK057-R06", "monitoring:\n  plan: docs/monitoring.md\n"}
  ]

  def rule_ids, do: Enum.map(@sections, &elem(&1, 0))

  def complete, do: build([])

  def without(rule_id), do: build([rule_id])

  def tmp_dir do
    dir = Path.join(System.tmp_dir!(), "rmfmap-#{System.unique_integer([:positive])}")
    File.rm_rf!(dir)
    File.mkdir_p!(dir)
    dir
  end

  def write(dir, name, content) do
    path = Path.join(dir, name)
    File.mkdir_p!(Path.dirname(path))
    File.write!(path, content)
    path
  end

  defp build(skip) do
    "project: Demo Assistant\n" <>
      Enum.map_join(@sections, fn {id, text} -> if id in skip, do: "", else: text end)
  end
end
