# METADATA
# title: "A garden group’s grievance against MLT"
# related_resources:
#   - ref: "file://./comments.md"
#     description: "Comments on it: not binding"
# custom:
#   procedure:
#     id: "a-garden-groups-grievance"
#     title: "A garden group’s grievance against MLT"
#     purpose: "file://./comments.md#a-garden-groups-grievance-against-mlt"
#     trigger: "A garden group has a grievance against MLT"
#     outcome: "The grievance is resolved, or decided by the Board
#       or the Members"
#     steps:
#       - id: "committee"
#         actor: "The garden group"
#         action: "brings the grievance, by word or in writing,
#           to the Garden Operations and Maintenance Committee,
#           whose chair tells MLT’s President"
#         policies: []
#       - id: "president"
#         actor: "The garden group"
#         action: "if it is not resolved, takes it to MLT’s President"
#         policies: []
#       - id: "decided"
#         actor: "The President, the Board of Directors or the Members"
#         action: "decide by majority vote whether to hear it, and what to do;
#           the notice of that meeting names the grievance and the group
#           that brought it"
#         policies: []
#     setIn: "pnp/license-agreement/grievances-of-a-garden"
package handbook.mlt.procedures["a-garden-groups-grievance"]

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
#   A garden group that thinks MLT is not acting in the best interest of its
#   garden, its members or MLT as a whole is heard.
purpose := said.description if said := rego.metadata.rule()

trigger := record.trigger
outcome := record.outcome
steps := record.steps
set_in := record.setIn

# Worked out from it: never read back.

# METADATA
# custom:
#   step_responsibilities:
#     "a-garden-groups-grievance-committee":
#       says: "A garden group’s grievance against MLT:
#         brings the grievance, by word or in writing,
#         to the Garden Operations and Maintenance Committee,
#         whose chair tells MLT’s President"
#       outcome: "the-garden-group"
#       label: "the garden group"
#     "a-garden-groups-grievance-president":
#       says: "A garden group’s grievance against MLT:
#         if it is not resolved, takes it to MLT’s President"
#       outcome: "the-garden-group"
#       label: "the garden group"
#     "a-garden-groups-grievance-decided":
#       says: "A garden group’s grievance against MLT:
#         decide by majority vote whether to hear it, and what to do;
#         the notice of that meeting names the grievance and the group
#         that brought it"
#       outcome: "the-president-the-board-of-directors-or-the-members"
#       label: "the President, the Board of Directors or the Members"
step_responsibilities := said.custom.step_responsibilities if said := rego.metadata.rule()
