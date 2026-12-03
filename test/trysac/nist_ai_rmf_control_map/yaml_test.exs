Code.require_file("fixtures.exs", __DIR__)

defmodule Trysac.NistAiRmfControlMap.YamlTest do
  use ExUnit.Case, async: true

  alias Trysac.NistAiRmfControlMap.{Error, Fixtures, Yaml}

  test "parses nested mappings, lists, comments and quotes" do
    text =
      "# header\nproject: \"Demo\" # trailing\ngovernance:\n  owner: 'Jane Roe'\nrisks:\n  - a\n  - b: c\nempty:\n"

    assert {:ok, doc} = Yaml.parse(text)
    assert doc["project"] == "Demo"
    assert doc["governance"] == %{"owner" => "Jane Roe"}
    assert doc["risks"] == ["a", "b: c"]
    assert doc["empty"] == nil
  end

  test "parses the complete fixture and CRLF input" do
    assert {:ok, doc} = Yaml.parse(String.replace(Fixtures.complete(), "\n", "\r\n"))
    assert doc["monitoring"] == %{"plan" => "docs/monitoring.md"}
  end

  test "empty input is an empty mapping and an empty quoted value is kept" do
    assert Yaml.parse("") == {:ok, %{}}
    assert Yaml.parse("a: \"\"\n") == {:ok, %{"a" => ""}}
    assert Yaml.parse("a: b: c\n") == {:ok, %{"a" => "b: c"}}
  end

  test "rejects malformed input with invalid_yaml" do
    for text <- [
          "just text\n",
          "key:value\n",
          "a: 1\na: 2\n",
          "- a\n- b\n",
          "a:\n\tb: 1\n",
          "a:\n  b: 1\n c: 2\n",
          "a:\n  - x\n  y: 1\n",
          "a:\n  - x\n      - y\n",
          "  a: 1\nb: 2\n",
          "a: 1\n  b: 2\n",
          "-\n"
        ] do
      assert {:error, %Error{code: :invalid_yaml}} = Yaml.parse(text)
    end
  end

  test "enforces size, line, indentation and encoding limits" do
    assert {:error, %Error{code: :too_large}} = Yaml.parse(String.duplicate("a", 1_000_001))
    assert {:error, %Error{code: :too_large}} = Yaml.parse(String.duplicate("\n", 10_001))
    assert {:error, %Error{code: :invalid_yaml}} = Yaml.parse(String.duplicate(" ", 33) <> "a: 1\n")
    assert {:error, %Error{code: :invalid_encoding}} = Yaml.parse(<<255, 254>>)
  end

  test "error messages stay short" do
    {:error, error} = Yaml.parse(String.duplicate("x", 5_000) <> "\n")
    assert String.length(error.message) <= 200
    assert Exception.message(error) == error.message
  end
end
