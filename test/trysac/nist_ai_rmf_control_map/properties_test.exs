defmodule Trysac.NistAiRmfControlMap.PropertiesTest do
  use ExUnit.Case, async: true
  use ExUnitProperties

  alias Trysac.NistAiRmfControlMap.{Analyzer, Error, Json, Yaml}

  property "parsing arbitrary text never raises and returns a tagged tuple" do
    check all(text <- StreamData.string(:printable, max_length: 200)) do
      case Yaml.parse(text) do
        {:ok, doc} -> assert is_map(doc)
        {:error, error} -> assert %Error{} = error
      end
    end
  end

  property "a non-blank owner always satisfies SK057-R01" do
    check all(owner <- StreamData.string(:alphanumeric, min_length: 1)) do
      doc = %{"governance" => %{"owner" => owner}}
      result = Analyzer.analyze(doc)
      refute "SK057-R01" in Enum.map(result.gaps, & &1.rule)
      assert Json.encode(result) == Json.encode(Analyzer.analyze(doc))
    end
  end

  property "a blank owner is always a gap" do
    check all(owner <- StreamData.string([?\s, ?\t])) do
      result = Analyzer.analyze(%{"governance" => %{"owner" => owner}})
      assert "SK057-R01" in Enum.map(result.gaps, & &1.rule)
    end
  end

  property "JSON strings round-trip" do
    check all(text <- StreamData.string(:printable, max_length: 100)) do
      assert :json.decode(Json.encode(text)) == text
    end
  end
end
