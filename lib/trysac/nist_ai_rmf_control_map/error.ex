defmodule Trysac.NistAiRmfControlMap.Error do
  @moduledoc """
  Error of this library. `code` is a stable machine-readable atom
  (`:too_large`, `:invalid_encoding`, `:invalid_yaml`).
  """

  defexception [:code, :message]

  @type t :: %__MODULE__{code: atom(), message: String.t()}

  @doc "Builds an error; the message is truncated to 200 characters."
  @spec new(atom(), String.t()) :: t()
  def new(code, message) when is_atom(code) and is_binary(message) do
    %__MODULE__{code: code, message: String.slice(message, 0, 200)}
  end
end
