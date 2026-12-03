defmodule Trysac.NistAiRmfControlMap.Yaml do
  @moduledoc """
  Parser for the small YAML subset used by `ai-project.yaml`.

  Supported: nested mappings (space indentation), lists of scalars (`- item`), scalars
  (plain or quoted), and `#` comments. Not supported: anchors, flow style, multi-line
  scalars, tabs. Limits: 1,000,000 bytes, 10,000 lines, indentation of at most 32 spaces.
  """

  alias Trysac.NistAiRmfControlMap.Error

  @max_bytes 1_000_000
  @max_lines 10_000
  @max_indent 32

  @doc """
  Parses the text into a map with string keys, lists and string scalars (`nil` for empty values).
  """
  @spec parse(String.t()) :: {:ok, map()} | {:error, Error.t()}
  def parse(text) when is_binary(text) do
    cond do
      byte_size(text) > @max_bytes ->
        {:error, Error.new(:too_large, "input exceeds #{@max_bytes} bytes")}

      not String.valid?(text) ->
        {:error, Error.new(:invalid_encoding, "input is not valid UTF-8")}

      true ->
        split_and_parse(text)
    end
  end

  defp split_and_parse(text) do
    raw = String.split(text, ~r/\r?\n/)

    if length(raw) > @max_lines do
      {:error, Error.new(:too_large, "input exceeds #{@max_lines} lines")}
    else
      build(raw)
    end
  end

  defp build(raw) do
    lines = raw |> Enum.with_index(1) |> Enum.flat_map(&token/1)
    {:ok, document(lines)}
  catch
    {:yaml, no, message} -> {:error, Error.new(:invalid_yaml, "line #{no}: #{message}")}
  end

  defp document([]), do: %{}

  defp document(lines) do
    case block(lines) do
      {value, []} when is_map(value) -> value
      {_, [{_, _, no} | _]} -> throw({:yaml, no, "unexpected content"})
      {_, []} -> throw({:yaml, 1, "top level must be a mapping"})
    end
  end

  defp token({raw, no}) do
    trimmed = String.trim(raw)

    if trimmed == "" or String.starts_with?(trimmed, "#") do
      []
    else
      content = String.trim_leading(raw, " ")
      indent = byte_size(raw) - byte_size(content)
      check_line(content, indent, no)
      [{indent, content |> strip_comment() |> String.trim_trailing(), no}]
    end
  end

  defp check_line(content, indent, no) do
    cond do
      String.starts_with?(content, "\t") -> throw({:yaml, no, "tabs are not allowed for indentation"})
      indent > @max_indent -> throw({:yaml, no, "indentation is too deep"})
      true -> :ok
    end
  end

  defp strip_comment(content), do: content |> String.split(" #", parts: 2) |> hd()

  defp block([{indent, "- " <> _, _} | _] = lines), do: list(lines, indent, [])
  defp block([{indent, _, _} | _] = lines), do: map(lines, indent, %{})

  defp list([{indent, "- " <> item, _} | rest], indent, acc) do
    list(rest, indent, [scalar(item) | acc])
  end

  defp list([{deeper, _, no} | _], indent, _acc) when deeper > indent do
    throw({:yaml, no, "unexpected indentation"})
  end

  defp list(rest, _indent, acc), do: {Enum.reverse(acc), rest}

  defp map([{indent, text, no} | rest], indent, acc) do
    case split_key(text) do
      nil -> throw({:yaml, no, "expected key: value"})
      {key, ""} -> nested(key, rest, indent, acc, no)
      {key, value} -> map(rest, indent, put_key(acc, key, scalar(value), no))
    end
  end

  defp map([{deeper, _, no} | _], indent, _acc) when deeper > indent do
    throw({:yaml, no, "unexpected indentation"})
  end

  defp map(rest, _indent, acc), do: {acc, rest}

  defp nested(key, [{child, _, _} | _] = rest, indent, acc, no) when child > indent do
    {value, remaining} = block(rest)
    map(remaining, indent, put_key(acc, key, value, no))
  end

  defp nested(key, rest, indent, acc, no) do
    map(rest, indent, put_key(acc, key, nil, no))
  end

  defp put_key(acc, key, value, no) do
    if Map.has_key?(acc, key) do
      throw({:yaml, no, "duplicate key"})
    else
      Map.put(acc, key, value)
    end
  end

  defp split_key(text) do
    case Regex.run(~r/\A([A-Za-z0-9_-]+):(?:[ ]+(.*))?\z/, text) do
      [_, key] -> {key, ""}
      [_, key, value] -> {key, value}
      nil -> nil
    end
  end

  defp scalar(value) do
    value = String.trim(value)
    length = String.length(value)

    cond do
      length >= 2 and String.starts_with?(value, "\"") and String.ends_with?(value, "\"") ->
        String.slice(value, 1, length - 2)

      length >= 2 and String.starts_with?(value, "'") and String.ends_with?(value, "'") ->
        String.slice(value, 1, length - 2)

      true ->
        value
    end
  end
end
