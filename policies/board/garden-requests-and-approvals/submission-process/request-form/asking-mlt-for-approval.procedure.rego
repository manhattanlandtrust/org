# METADATA
# title: "Asking MLT for approval"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "asking-mlt-for-approval"
#     title: "Asking MLT for approval"
#     purpose: "file://./comments.md#asking-mlt-for-approval"
#     trigger: "The garden wants to do something that needs MLT’s approval"
#     outcome: "MLT has approved it in writing, or said why not"
#     steps:
#       - id: "write"
#         actor: "The Treasurer"
#         action: "writes a short request: the garden, the kind of request,
#           the cost or revenue, why, and when, with any receipts or invoices"
#         policies: [{policy: "garden-complete-request-to-mlt"}]
#       - id: "send"
#         actor: "The Treasurer"
#         action: "emails it to MLT’s financial address,
#           starting the subject with “[Urgent]” if it cannot wait"
#         policies: []
#       - id: "answer"
#         actor: "MLT"
#         action: "answers within 10 business days,
#           or asks for what more it needs"
#         policies: [{policy: "garden-how-mlt-answers-a-request"}]
#       - id: "confirm"
#         actor: "MLT"
#         action: "confirms its approval in writing"
#         policies:
#           - policy: "garden-approval-from-mlt"
#             otherwise: "Wait for MLT’s written approval,
#               or ask again if the request has changed."
#             goTo: "end"
#       - id: "keep"
#         actor: "The Treasurer"
#         action: "keeps the receipts and records,
#           and tells MLT if the scope or cost changes significantly"
#         policies: []
#     setIn: "pnp/garden-requests-and-approvals/submission-process/request-form"
package handbook.mlt.procedures["asking-mlt-for-approval"]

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
#   So the garden gets a clear, written answer before it spends,
#   charges or raises money under MLT’s name.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps
set_in := record.setIn

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "asking-mlt-for-approval-write":
#       says: "Asking MLT for approval: writes a short request:
#         the garden, the kind of request, the cost or revenue, why, and when,
#         with any receipts or invoices"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "asking-mlt-for-approval-send":
#       says: "Asking MLT for approval: emails it to MLT’s financial address,
#         starting the subject with “[Urgent]” if it cannot wait"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
#     "asking-mlt-for-approval-answer":
#       says: "Asking MLT for approval: answers within 10 business days,
#         or asks for what more it needs"
#       outcome: "mlt"
#       label: "MLT"
#     "asking-mlt-for-approval-confirm":
#       says: "Asking MLT for approval: confirms its approval in writing"
#       outcome: "mlt"
#       label: "MLT"
#     "asking-mlt-for-approval-keep":
#       says: "Asking MLT for approval: keeps the receipts and records,
#         and tells MLT if the scope or cost changes significantly"
#       outcome: "treasurer"
#       label: "the Treasurer"
#       authority: "position:treasurer"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
