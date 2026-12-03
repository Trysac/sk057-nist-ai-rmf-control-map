defmodule Trysac.NistAiRmfControlMap do
  @moduledoc """
  Map an AI project to NIST AI RMF functions (Govern, Map, Measure, Manage) with controls and repo evidence, and list gaps. Not legal advice; framework data carries a verification date

  The entry point of the library: its public modules live under `Trysac.NistAiRmfControlMap`.
  """

  @doc """
  The library's version, read from the application specification (the release manager sets it in `mix.exs`).
  """
  @spec version() :: String.t()
  def version do
    :trysac_nist_ai_rmf_control_map |> Application.spec(:vsn) |> to_string()
  end
end
