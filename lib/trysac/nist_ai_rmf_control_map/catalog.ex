defmodule Trysac.NistAiRmfControlMap.Catalog do
  @moduledoc """
  Embedded catalogue of the checks: data only, never executed.

  Category labels are indicative short references to the four RMF functions, not the text of
  the framework; a human must review the mapping. Not legal advice.
  """

  @verified ~D[2026-12-03]
  @max_age_days 180
  @notice "Not legal advice."
  @functions ["GOVERN", "MAP", "MEASURE", "MANAGE"]

  @rules [
    %{
      id: "SK057-R01",
      function: "GOVERN",
      category: "GOVERN 2",
      control: "GOV-OWNER",
      name: "Named AI governance owner",
      path: ["governance", "owner"],
      message: "no governance owner declared",
      proposal: "Name one accountable owner in governance.owner and record their role."
    },
    %{
      id: "SK057-R02",
      function: "MAP",
      category: "MAP 1",
      control: "MAP-CONTEXT",
      name: "Documented context and intended uses",
      path: ["context", "intended_use"],
      message: "context and intended uses are not documented",
      proposal: "Describe the intended uses, users and settings in context.intended_use."
    },
    %{
      id: "SK057-R03",
      function: "MAP",
      category: "MAP 5",
      control: "MAP-RISKS",
      name: "Identified risks",
      path: ["risks"],
      message: "no risks identified",
      proposal: "List the main risks to people and the organisation in risks, each with an owner."
    },
    %{
      id: "SK057-R04",
      function: "MEASURE",
      category: "MEASURE 1",
      control: "MEA-METRICS",
      name: "Evaluation metrics",
      path: ["metrics"],
      message: "no evaluation metrics defined",
      proposal: "Define at least one metric and its target in metrics and run it before release."
    },
    %{
      id: "SK057-R05",
      function: "MANAGE",
      category: "MANAGE 4",
      control: "MAN-INCIDENT",
      name: "Incident response plan",
      path: ["incident_response"],
      message: "no incident response plan",
      proposal: "Write a short incident response plan and reference it in incident_response.plan."
    },
    %{
      id: "SK057-R06",
      function: "MANAGE",
      category: "MANAGE 4",
      control: "MAN-MONITOR",
      name: "Post-deployment monitoring",
      path: ["monitoring"],
      message: "no post-deployment monitoring",
      proposal: "Define what is monitored after deployment and who reviews it in monitoring.plan."
    },
    %{
      id: "SK057-R07",
      function: "GOVERN",
      category: "GOVERN 1",
      control: "GOV-FRESH",
      name: "Framework data verified within 180 days",
      path: [],
      message: "framework data not verified within 180 days",
      proposal:
        "Re-check the framework data against the current published text and update the verification date."
    }
  ]

  @doc "Date the framework data was last verified."
  @spec verified() :: Date.t()
  def verified, do: @verified

  @doc "Verification date as an ISO 8601 string."
  @spec verified_string() :: String.t()
  def verified_string, do: Date.to_iso8601(@verified)

  @doc "Maximum age in days of the framework data."
  @spec max_age_days() :: pos_integer()
  def max_age_days, do: @max_age_days

  @doc "The legal notice carried by every report."
  @spec notice() :: String.t()
  def notice, do: @notice

  @doc "The four RMF functions in report order."
  @spec functions() :: [String.t()]
  def functions, do: @functions

  @doc "The rules (one control each) in stable order."
  @spec rules() :: [map()]
  def rules, do: @rules
end
