defmodule Trysac.NistAiRmfControlMap.Render do
  @moduledoc """
  Renders analysis results and the rule list as JSON or Markdown. Output is deterministic.
  """

  alias Trysac.NistAiRmfControlMap.{Catalog, Json}

  @doc "Renders a result as `\"json\"` or `\"md\"`; `report?` adds the questionnaire section to Markdown."
  @spec render(map(), String.t(), boolean()) :: String.t()
  def render(result, "json", _report?), do: Json.encode(result) <> "\n"
  def render(result, "md", report?), do: markdown(result, report?)

  @doc "Renders the Markdown report."
  @spec markdown(map(), boolean()) :: String.t()
  def markdown(result, questionnaire?) do
    sections =
      [header(result), functions(result), controls(result), evidence(result), gaps(result)] ++
        if(questionnaire?, do: [questionnaire(result)], else: [])

    Enum.join(sections, "\n\n") <> "\n"
  end

  @doc "Renders the rule catalogue as `\"json\"` or `\"md\"`."
  @spec rules(String.t()) :: String.t()
  def rules("json") do
    rules = Enum.map(Catalog.rules(), &Map.drop(&1, [:path]))

    Json.encode(%{
      framework_verified: Catalog.verified_string(),
      notice: Catalog.notice(),
      rules: rules
    }) <> "\n"
  end

  def rules("md") do
    lines =
      Enum.map(Catalog.rules(), fn r ->
        "- #{r.id} (#{r.function}, #{r.control}): #{r.message}. Proposed control: #{r.proposal}"
      end)

    Enum.join(
      ["# Rules", "", "Framework data verified: #{Catalog.verified_string()}. #{Catalog.notice()}", ""] ++
        lines,
      "\n"
    ) <> "\n"
  end

  defp header(result) do
    Enum.join(
      [
        "# NIST AI RMF control map",
        "",
        "Project: #{result.project}",
        "Framework data verified: #{result.framework_verified}",
        "As of: #{result.as_of || "not provided"}",
        "",
        "#{result.notice} This map is a self-assessment aid, not a certification or a statement of conformity; a human must review it."
      ],
      "\n"
    )
  end

  defp functions(result) do
    rows =
      Enum.map(result.functions, fn f ->
        gaps = if f.gaps == [], do: "none", else: Enum.join(f.gaps, ", ")
        "| #{f.name} | #{Enum.join(f.controls, ", ")} | #{f.covered}/#{f.total} | #{gaps} |"
      end)

    Enum.join(["## Functions", "", "| Function | Controls | Covered | Gaps |", "|---|---|---|---|"] ++ rows, "\n")
  end

  defp controls(result) do
    rows =
      Enum.map(result.controls, fn c ->
        "| #{c.id} | #{c.rule} | #{c.category} | #{c.status} |"
      end)

    Enum.join(["## Controls", "", "| Control | Rule | Category | Status |", "|---|---|---|---|"] ++ rows, "\n")
  end

  defp evidence(%{repo_scanned: false}) do
    "## Evidence\n\nNo repository scanned (pass --repo DIR)."
  end

  defp evidence(%{evidence: []}) do
    "## Evidence\n\nNo file references found in the project file."
  end

  defp evidence(%{evidence: entries}) do
    lines =
      Enum.map(entries, fn e ->
        "- #{e.control}: #{e.path} (#{if e.found, do: "found", else: "not found"})"
      end)

    Enum.join(["## Evidence", ""] ++ lines, "\n")
  end

  defp gaps(%{gaps: []}), do: "## Gaps\n\nNone."

  defp gaps(%{gaps: gaps}) do
    lines =
      Enum.map(gaps, fn g ->
        "- #{g.rule} (#{g.function}, #{g.control}): #{g.message}. Proposed control: #{g.proposed_control}"
      end)

    Enum.join(["## Gaps", ""] ++ lines, "\n")
  end

  defp questionnaire(result) do
    lines =
      Enum.map(result.controls, fn c ->
        proposal = proposal_for(result, c.rule)

        case c.status do
          "covered" ->
            "- #{c.name} (#{c.category}): documented in the project file; attach evidence before sending."

          _ ->
            "- #{c.name} (#{c.category}): not yet in place. Planned minimum control: #{proposal}"
        end
      end)

    Enum.join(["## Questionnaire draft", ""] ++ lines, "\n")
  end

  defp proposal_for(result, rule) do
    case Enum.find(result.gaps, &(&1.rule == rule)) do
      nil -> ""
      gap -> gap.proposed_control
    end
  end
end
