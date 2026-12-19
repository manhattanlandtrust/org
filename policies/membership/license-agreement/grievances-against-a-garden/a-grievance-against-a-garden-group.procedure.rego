# METADATA
# title: "A grievance against a garden group"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "a-grievance-against-a-garden-group"
#     title: "A grievance against a garden group"
#     purpose: "file://./comments.md#a-grievance-against-a-garden-group"
#     trigger: "A garden group is not taking part in MLT,
#       or not complying with its license or MLT’s bylaws"
#     outcome: "The group improves and is in good standing again,
#       or loses its rights, or is replaced"
#     steps:
#       - id: "informal"
#         actor: "MLT"
#         action: "talks informally with the garden group’s chair or contact,
#           in person or by phone, about what is wrong and how to put it right"
#         policies: [{policy: "member-garden-in-good-standing"}]
#       - id: "formal"
#         actor: "The chair of the Garden Operations and Maintenance Committee"
#         action: "sends the group a letter explaining the situation,
#           and talks it through with them formally"
#         policies: []
#       - id: "warning"
#         actor: "The Garden Operations and Maintenance Committee"
#         action: "writes to every member of the group
#           that it may be put on probation, and why,
#           and hears the group at a committee meeting"
#         details: "Steps one to three are done within 30 days,
#           or 45 with an extension the committee approves."
#         policies: [{policy: "mlt-grievance-steps-in-time"}]
#       - id: "probation"
#         actor: "The Board of Directors"
#         action: "writes to every member of the group,
#           and to every Member Garden, about the vote, hears the group,
#           and votes whether to put it on probation, and for how long"
#         details: "On probation, the Board may leave the garden out
#           when counting a quorum of the Members."
#         policies: []
#       - id: "loss-of-rights"
#         actor: "The Board of Directors"
#         action: "if the group has not improved within two weeks,
#           hears it again and may suspend its membership and vote,
#           MLT’s financial help, and MLT’s support with other greening groups"
#         details: "The Board may require a key to every gate,
#           shed and water system, and change the locks if none is given."
#         policies: []
#       - id: "replacement"
#         actor: "The Board of Directors"
#         action: "if the garden is still run as a private club,
#           hears the group and may vote to replace it,
#           recruiting a new garden group under the Garden Operations
#           and Maintenance Committee"
#         details: "A private club gives little public access,
#           keeps the public from joining, or does not govern itself by
#           elections and votes. Replacing the group ends its license."
#         policies: []
#     setIn: "pnp/license-agreement/grievances-against-a-garden"
package handbook.mlt.procedures["a-grievance-against-a-garden-group"]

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
#   To keep MLT’s gardens public and well run, a garden group
#   that is not doing its part is told so, heard,
#   and given time to improve before anything is taken from it.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps
set_in := record.setIn

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "a-grievance-against-a-garden-group-informal":
#       says: "A grievance against a garden group:
#         talks informally with the garden group’s chair or contact,
#         in person or by phone, about what is wrong and how to put it right"
#       outcome: "mlt"
#       label: "MLT"
#     "a-grievance-against-a-garden-group-formal":
#       says: "A grievance against a garden group:
#         sends the group a letter explaining the situation,
#         and talks it through with them formally"
#       outcome: "garden-operations-chairperson"
#       label: "the chair of the Garden Operations and Maintenance Committee"
#       authority: "position:garden-operations-chairperson"
#     "a-grievance-against-a-garden-group-warning":
#       says: "A grievance against a garden group:
#         writes to every member of the group that it may be put on probation,
#         and why, and hears the group at a committee meeting"
#       outcome: "garden-operations"
#       label: "the Garden Operations and Maintenance Committee"
#       authority: "committee:garden-operations"
#     "a-grievance-against-a-garden-group-probation":
#       says: "A grievance against a garden group:
#         writes to every member of the group, and to every Member Garden,
#         about the vote, hears the group, and votes whether to put it on
#         probation, and for how long"
#       outcome: "board"
#       label: "the Board of Directors"
#       authority: "board"
#     "a-grievance-against-a-garden-group-loss-of-rights":
#       says: "A grievance against a garden group:
#         if the group has not improved within two weeks,
#         hears it again and may suspend its membership and vote,
#         MLT’s financial help, and MLT’s support with other greening groups"
#       outcome: "board"
#       label: "the Board of Directors"
#       authority: "board"
#     "a-grievance-against-a-garden-group-replacement":
#       says: "A grievance against a garden group:
#         if the garden is still run as a private club,
#         hears the group and may vote to replace it,
#         recruiting a new garden group under the Garden Operations
#         and Maintenance Committee"
#       outcome: "board"
#       label: "the Board of Directors"
#       authority: "board"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
