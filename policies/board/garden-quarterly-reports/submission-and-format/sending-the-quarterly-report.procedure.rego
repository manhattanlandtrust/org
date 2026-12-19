# METADATA
# title: "Sending the quarterly report"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "sending-the-quarterly-report"
#     title: "Sending the quarterly report"
#     purpose: "file://./comments.md#sending-the-quarterly-report"
#     trigger: "A quarter of MLT’s fiscal year ends:
#       July 31, October 31, January 31 or April 30"
#     outcome: "MLT has the garden’s report for the quarter"
#     steps:
#       - id: "gather"
#         actor: "The Treasurer"
#         action: "gathers the quarter’s income and expenses,
#           with every check and receipt, and the petty cash ledger"
#         policies: []
#       - id: "reconcile"
#         actor: "The Treasurer"
#         action: "checks them against the garden’s own records
#           and what MLT can see in the account, and notes anything unusual"
#         policies: []
#       - id: "send"
#         actor: "The Treasurer"
#         action: "sends the report, as MLT’s template or one PDF,
#           within 30 days of the end of the quarter"
#         policies: [{policy: "garden-quarterly-report"}]
#     setIn: "pnp/garden-quarterly-reports/submission-and-format"
package handbook.mlt.procedures["sending-the-quarterly-report"]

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
#   So MLT sees every sponsored garden’s money, with its receipts, each quarter.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps
set_in := record.setIn

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "sending-the-quarterly-report-gather":
#       says: "Sending the quarterly report: gathers the quarter’s income
#         and expenses, with every check and receipt, and the petty cash ledger"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "sending-the-quarterly-report-reconcile":
#       says: "Sending the quarterly report: checks them against the garden’s
#         own records and what MLT can see in the account,
#         and notes anything unusual"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "sending-the-quarterly-report-send":
#       says: "Sending the quarterly report: sends the report,
#         as MLT’s template or one PDF, within 30 days of the end of
#         the quarter"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
