defmodule Trysac.NistAiRmfControlMap.CLI do
  @moduledoc """
  The `rmfmap` command line: `map`, `report` and `rules`.

  Run it with `mix run -e 'Trysac.NistAiRmfControlMap.CLI.main(System.argv())' -- map ai-project.yaml`.
  Exit codes: 0 no gaps, 1 gaps, 2 usage error. No network and no environment reads.
  """

  alias Trysac.NistAiRmfControlMap.{Analyzer, Error, Render, Yaml}

  @max_file_bytes 1_000_000

  @usage """
  usage: rmfmap map <file> [--repo DIR] [--format json|md] [--as-of YYYY-MM-DD]
         rmfmap report <file> [--repo DIR] [--as-of YYYY-MM-DD]
         rmfmap rules [--format json|md]
  exit codes: 0 no gaps, 1 gaps, 2 usage error
  """

  @doc "Runs the command and returns `{exit_code, output}`; output of code 2 belongs on stderr."
  @spec run([String.t()]) :: {0 | 1 | 2, String.t()}
  def run(argv) when is_list(argv) do
    case OptionParser.parse(argv, strict: [format: :string, repo: :string, as_of: :string]) do
      {opts, args, []} -> dispatch(args, opts)
      {_opts, _args, _invalid} -> usage_error("invalid option")
    end
  end

  @doc """
  Runs the command, prints the output and calls `halt` with the exit code when it is not 0.
  """
  @spec main([String.t()], (non_neg_integer() -> any())) :: :ok
  def main(argv, halt \\ &System.halt/1) do
    {code, output} = run(argv)
    IO.write(if(code == 2, do: :stderr, else: :stdio), output)

    if code != 0 do
      _ = halt.(code)
    end

    :ok
  end

  defp dispatch(["rules"], opts) do
    case format(opts, "json") do
      {:ok, fmt} -> {0, Render.rules(fmt)}
      {:error, message} -> usage_error(message)
    end
  end

  defp dispatch(["map", file], opts), do: analyze_file(file, opts, "json", false)
  defp dispatch(["report", file], opts), do: analyze_file(file, opts, "md", true)
  defp dispatch(_args, _opts), do: usage_error("unknown command or wrong arguments")

  defp analyze_file(file, opts, default_format, report?) do
    with {:ok, fmt} <- format(opts, default_format),
         {:ok, text} <- read(file),
         {:ok, doc} <- parse(text),
         {:ok, as_of} <- resolve_as_of(opts, doc) do
      result = Analyzer.analyze(doc, repo: Keyword.get(opts, :repo), as_of: as_of)
      {exit_code(result), Render.render(result, fmt, report?)}
    else
      {:error, message} -> usage_error(message)
    end
  end

  defp exit_code(%{gaps: []}), do: 0
  defp exit_code(_result), do: 1

  defp format(opts, default) do
    case Keyword.get(opts, :format, default) do
      fmt when fmt in ["json", "md"] -> {:ok, fmt}
      _ -> {:error, "format must be json or md"}
    end
  end

  defp read(file) do
    case File.stat(file) do
      {:ok, %File.Stat{type: :regular, size: size}} when size <= @max_file_bytes -> read_file(file)
      {:ok, %File.Stat{type: :regular}} -> {:error, "input file exceeds #{@max_file_bytes} bytes"}
      {:ok, _} -> {:error, "input is not a regular file"}
      {:error, reason} -> {:error, "cannot read input file (#{reason})"}
    end
  end

  defp read_file(file) do
    case File.read(file) do
      {:ok, text} -> {:ok, text}
      {:error, reason} -> {:error, "cannot read input file (#{reason})"}
    end
  end

  defp parse(text) do
    case Yaml.parse(text) do
      {:ok, doc} -> {:ok, doc}
      {:error, %Error{message: message}} -> {:error, "invalid project file: " <> message}
    end
  end

  defp resolve_as_of(opts, doc), do: parse_as_of(Keyword.get(opts, :as_of, Map.get(doc, "as_of")))

  defp parse_as_of(nil), do: {:ok, nil}

  defp parse_as_of(raw) when is_binary(raw) do
    case Date.from_iso8601(raw) do
      {:ok, date} -> {:ok, date}
      {:error, _} -> {:error, "as_of must be an ISO date (YYYY-MM-DD)"}
    end
  end

  defp parse_as_of(_raw), do: {:error, "as_of must be an ISO date (YYYY-MM-DD)"}

  defp usage_error(message), do: {2, "error: #{message}\n" <> @usage}
end
