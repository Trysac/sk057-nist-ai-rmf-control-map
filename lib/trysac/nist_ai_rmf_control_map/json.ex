defmodule Trysac.NistAiRmfControlMap.Json do
  @moduledoc """
  Minimal deterministic JSON encoder: object keys are sorted, output is compact.
  """

  @doc "Encodes nil, booleans, integers, atoms, strings, lists and maps."
  @spec encode(term()) :: String.t()
  def encode(nil), do: "null"
  def encode(true), do: "true"
  def encode(false), do: "false"
  def encode(number) when is_integer(number), do: Integer.to_string(number)
  def encode(atom) when is_atom(atom), do: encode(Atom.to_string(atom))
  def encode(string) when is_binary(string), do: "\"" <> escape(string) <> "\""
  def encode(list) when is_list(list), do: "[" <> Enum.map_join(list, ",", &encode/1) <> "]"

  def encode(%{} = map) do
    pairs =
      map
      |> Enum.sort_by(fn {key, _} -> to_string(key) end)
      |> Enum.map_join(",", fn {key, value} -> encode(to_string(key)) <> ":" <> encode(value) end)

    "{" <> pairs <> "}"
  end

  defp escape(string), do: for(<<byte <- string>>, into: "", do: esc(byte))

  defp esc(?"), do: "\\\""
  defp esc(?\\), do: "\\\\"
  defp esc(?\n), do: "\\n"
  defp esc(?\r), do: "\\r"
  defp esc(?\t), do: "\\t"
  defp esc(byte) when byte < 32, do: "\\u" <> (byte |> Integer.to_string(16) |> String.pad_leading(4, "0"))
  defp esc(byte), do: <<byte>>
end
