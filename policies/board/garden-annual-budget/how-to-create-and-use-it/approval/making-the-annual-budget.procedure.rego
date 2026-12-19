# METADATA
# title: "Making the annual budget"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "making-the-annual-budget"
#     title: "Making the annual budget"
#     purpose: "file://./comments.md#making-the-annual-budget"
#     trigger: "The new fiscal year, May 1, is a few months away"
#     outcome: "The garden has an approved budget, and MLT has a copy"
#     steps:
#       - id: "review"
#         actor: "The Treasurer or finance committee"
#         action: "reviews last year’s quarterly reports,
#           and asks members what they want to do this year"
#         policies: []
#       - id: "draft"
#         actor: "The Treasurer or finance committee"
#         action: "drafts projected income, expenses by category,
#           the surplus or deficit, and the reasons behind them"
#         policies: []
#       - id: "vote"
#         actor: "The members"
#         action: "discuss it at a garden meeting and vote on it"
#         policies: []
#       - id: "send"
#         actor: "The Treasurer"
#         action: "sends the approved budget to MLT by the date in the garden’s
#           financial controls, and files a copy"
#         policies: [{policy: "garden-annual-budget"}]
#     setIn: "pnp/garden-annual-budget/how-to-create-and-use-it/approval"
package handbook.mlt.procedures["making-the-annual-budget"]

import rego.v1

# The procedure, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.procedure
}

id := record.id
title := record.title

# METADATA
# description: >-
#   So the garden plans its year together, and MLT has its budget in good time.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps
set_in := record.setIn

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "making-the-annual-budget-review":
#       says: "Making the annual budget: reviews last year’s quarterly reports,
#         and asks members what they want to do this year"
#       outcome: "the-treasurer-or-finance-committee"
#       label: "the Treasurer or finance committee"
#     "making-the-annual-budget-draft":
#       says: "Making the annual budget: drafts projected income,
#         expenses by category, the surplus or deficit,
#         and the reasons behind them"
#       outcome: "the-treasurer-or-finance-committee"
#       label: "the Treasurer or finance committee"
#     "making-the-annual-budget-vote":
#       says: "Making the annual budget: discuss it at a garden meeting
#         and vote on it"
#       outcome: "membership"
#       label: "the members"
#       authority: "membership"
#     "making-the-annual-budget-send":
#       says: "Making the annual budget: sends the approved budget to MLT by the
#         date in the garden’s financial controls, and files a copy"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
