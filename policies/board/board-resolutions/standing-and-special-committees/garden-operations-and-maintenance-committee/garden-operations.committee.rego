# METADATA
# title: "Garden Operations and Maintenance Committee"
# custom:
#   committee:
#     id: "garden-operations"
#     name: "Garden Operations and Maintenance Committee"
#     purpose: "Looks after MLT’s gardens with the garden groups that run them."
#     of: "board"
#     handles:
#       - "Approves construction, utilities and the cutting of tall trees"
#       - "Approves events that need a government permit"
#       - "Hears a garden group that has fallen behind, before the Board does"
#       - "Hears a garden group’s grievance against MLT"
#       - "Supervises recruiting a new garden group"
#     head: "garden-operations-chairperson"
#     setIn: "pnp/board-resolutions/standing-and-special-committees/garden-operations-and-maintenance-committee"
package handbook.mlt.committees["garden-operations"]

import rego.v1

# The committee, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.committee
}

id := record.id
name := record.name
purpose := record.purpose
of := record.of
handles := record.handles
head := record.head
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"approves-construction": {
		"says": "Approves construction",
		"outcome": "garden-operations",
		"label": "the Garden Operations and Maintenance Committee",
		"authority": "committee:garden-operations",
	},
	"utilities-and-the-cutting-of-tall-trees": {
		"says": "Utilities and the cutting of tall trees",
		"outcome": "garden-operations",
		"label": "the Garden Operations and Maintenance Committee",
		"authority": "committee:garden-operations",
	},
	"approves-events-that-need-a-government-permit": {
		"says": "Approves events that need a government permit",
		"outcome": "garden-operations",
		"label": "the Garden Operations and Maintenance Committee",
		"authority": "committee:garden-operations",
	},
	"hears-a-garden-group-that-has-fallen-behind": {
		"says": "Hears a garden group that has fallen behind",
		"outcome": "garden-operations",
		"label": "the Garden Operations and Maintenance Committee",
		"authority": "committee:garden-operations",
	},
	"before-the-board-does": {
		"says": "Before the Board does",
		"outcome": "garden-operations",
		"label": "the Garden Operations and Maintenance Committee",
		"authority": "committee:garden-operations",
	},
	"hears-a-garden-groups-grievance-against-mlt": {
		"says": "Hears a garden group’s grievance against MLT",
		"outcome": "garden-operations",
		"label": "the Garden Operations and Maintenance Committee",
		"authority": "committee:garden-operations",
	},
	"supervises-recruiting-a-new-garden-group": {
		"says": "Supervises recruiting a new garden group",
		"outcome": "garden-operations",
		"label": "the Garden Operations and Maintenance Committee",
		"authority": "committee:garden-operations",
	},
	"garden-operations-chair": {
		"says": "Chairs the meetings of the Garden Operations and Maintenance Committee",
		"outcome": "garden-operations-chairperson",
		"label": "the Chairperson of the Garden Operations and Maintenance Committee",
		"authority": "position:garden-operations-chairperson",
	},
	"garden-operations-minutes": {
		"says": "Keeps the minutes and records of the Garden Operations and Maintenance Committee",
		"outcome": "garden-operations-chairperson",
		"label": "the Chairperson of the Garden Operations and Maintenance Committee",
		"authority": "position:garden-operations-chairperson",
	},
}
