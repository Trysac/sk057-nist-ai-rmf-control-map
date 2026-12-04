defmodule Trysac.NistAiRmfControlMap.Analyzer do
  @moduledoc """
  Maps a parsed project file to the RMF functions, controls, evidence and gaps.

  Pure and deterministic: the only I/O is a file existence check under the given repo root.
  """

  alias Trysac.NistAiRmfControlMap.Catalog

  @doc """
  Analyses a parsed project map.

  Options: `:repo` (directory used to link evidence files) and `:as_of` (a `Date` used by the
  freshness rule SK057-R07; without it that rule is not evaluated).
  """
  @spec analyze(map(), keyword()) :: map()
  def analyze(doc, opts \\ []) when is_map(doc) do
    repo = Keyword.get(opts, :repo)
    as_of = Keyword.get(opts, :as_of)
    controls = Enum.map(Catalog.rules(), &control(&1, doc, as_of))

    controls
    |> summary(doc, repo)
    |> Map.merge(%{
      project: project(doc),
      as_of: as_of && Date.to_iso8601(as_of),
      repo_scanned: repo != nil
    })
  end

  defp summary(controls, doc, repo) do
    %{
      framework_verified: Catalog.verified_string(),
      notice: Catalog.notice(),
      functions: Enum.map(Catalog.functions(), &function_row(&1, controls)),
      controls: Enum.map(controls, &Map.take(&1, [:id, :rule, :function, :category, :name, :status])),
      evidence: evidence(doc, repo),
      gaps: for(c <- controls, c.status == "gap", do: gap(c))
    }
  end

  defp project(doc) do
    case Map.get(doc, "project") do
      name when is_binary(name) and name != "" -> String.slice(name, 0, 200)
      _ -> "(unnamed)"
    end
  end

  defp control(rule, doc, as_of) do
    {status, detail} =
      case check(rule, doc, as_of) do
        :ok -> {"covered", nil}
        {:gap, message} -> {"gap", message}
      end

    %{
      id: rule.control,
      rule: rule.id,
      function: rule.function,
      category: rule.category,
      name: rule.name,
      status: status,
      detail: detail,
      proposal: rule.proposal
    }
  end

  defp check(%{id: "SK057-R07"}, _, nil), do: :ok

  defp check(%{id: "SK057-R07"}, _, as_of) do
    age = Date.diff(as_of, Catalog.verified())

    if age > Catalog.max_age_days() do
      {:gap,
       "framework data verified #{Catalog.verified_string()} is #{age} days old (limit #{Catalog.max_age_days()})"}
    else
      :ok
    end
  end

  defp check(rule, doc, _) do
    if present?(value(doc, rule.path)), do: :ok, else: {:gap, rule.message}
  end

  defp gap(control) do
    %{
      rule: control.rule,
      function: control.function,
      category: control.category,
      control: control.id,
      message: control.detail,
      proposed_control: control.proposal
    }
  end

  defp function_row(name, controls) do
    own = Enum.filter(controls, &(&1.function == name))
    gaps = for c <- own, c.status == "gap", do: c.rule

    %{
      name: name,
      controls: Enum.map(own, & &1.id),
      covered: length(own) - length(gaps),
      total: length(own),
      gaps: gaps
    }
  end

  defp evidence(_, nil), do: []

  defp evidence(doc, repo) do
    entries =
      for rule <- Catalog.rules(),
          rule.path != [],
          path <- doc |> value(rule.path) |> strings() |> Enum.map(&String.trim/1),
          evidence_path?(path) do
        %{control: rule.control, path: path, found: found?(repo, path)}
      end

    Enum.uniq(entries)
  end

  defp evidence_path?(path), do: Regex.match?(~r/\A[\w.\/-]+\.(?:md|yaml|yml|txt|json|rst|pdf)\z/, path)

  defp found?(repo, path) do
    case Path.safe_relative(path) do
      {:ok, relative} -> File.regular?(Path.join(repo, relative))
      :error -> false
    end
  end

  defp value(v, []), do: v
  defp value(%{} = map, [key | rest]), do: value(Map.get(map, key), rest)
  defp value(_, _), do: nil

  defp strings(v) when is_binary(v), do: [v]
  defp strings(v) when is_list(v), do: Enum.flat_map(v, &strings/1)
  defp strings(%{} = map), do: map |> Enum.sort() |> Enum.flat_map(fn {_, x} -> strings(x) end)
  defp strings(_), do: []

  defp present?(v), do: Enum.any?(strings(v), &(String.trim(&1) != ""))
end
