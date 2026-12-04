defmodule Trysac.NistAiRmfControlMap.JsonTest do
  use ExUnit.Case, async: true

  alias Trysac.NistAiRmfControlMap.Json

  test "encodes scalars" do
    assert Json.encode(nil) == "null"
    assert Json.encode(true) == "true"
    assert Json.encode(false) == "false"
    assert Json.encode(42) == "42"
    assert Json.encode(:ok) == "\"ok\""
  end

  test "escapes special and control characters" do
    input = "a\"b\\c\n\r\t" <> <<1>>
    assert Json.encode(input) == "\"a\\\"b\\\\c\\n\\r\\t\\u0001\""
  end

  test "keeps multibyte text and sorts object keys" do
    assert Json.encode(%{b: [1, "é"], a: %{}}) == "{\"a\":{},\"b\":[1,\"é\"]}"
  end

  test "output round-trips through the OTP decoder" do
    term = %{"x" => [true, false, "q\""], "y" => 3}
    assert :json.decode(Json.encode(term)) == term
  end
end
