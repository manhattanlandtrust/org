# METADATA
# title: "Executive Director"
# custom:
#   position:
#     id: "executive-director"
#     title: "Executive Director"
#     duties: "Has the authority and duties the Board gives it (Section 5.3).
#       The License Agreement has it, or the President,
#       approve contractors working in a garden;
#       hear of an injury or a loss when the Garden Operations Committee’s
#       chairperson is unavailable; and take a garden group’s keys
#       when its license ends."
#     chosen: "appointed"
#     "on": []
#     setIn: "pnp/board-resolutions/executive-director"
package handbook.mlt.positions["executive-director"]

import rego.v1

# The position, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.position
}

id := record.id
title := record.title
duties := record.duties
chosen := record.chosen
on := record.on
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"has-the-authority-and-duties-the-board-gives-it-s": {
		"says": "Has the authority and duties the Board gives it (Section 5.3)",
		"outcome": "executive-director",
		"label": "the Executive Director",
		"authority": "position:executive-director",
	},
	"the-license-agreement-has-it": {
		"says": "The License Agreement has it",
		"outcome": "executive-director",
		"label": "the Executive Director",
		"authority": "position:executive-director",
	},
	"or-the-president": {
		"says": "Or the President",
		"outcome": "executive-director",
		"label": "the Executive Director",
		"authority": "position:executive-director",
	},
	"approve-contractors-working-in-a-garden": {
		"says": "Approve contractors working in a garden",
		"outcome": "executive-director",
		"label": "the Executive Director",
		"authority": "position:executive-director",
	},
	"hear-of-an-injury-or-a-loss-when-the-garden-operat": {
		"says": "Hear of an injury or a loss when the Garden Operations Committee’s chairperson is unavailable",
		"outcome": "executive-director",
		"label": "the Executive Director",
		"authority": "position:executive-director",
	},
	"take-a-garden-groups-keys-when-its-license-ends": {
		"says": "Take a garden group’s keys when its license ends",
		"outcome": "executive-director",
		"label": "the Executive Director",
		"authority": "position:executive-director",
	},
}
