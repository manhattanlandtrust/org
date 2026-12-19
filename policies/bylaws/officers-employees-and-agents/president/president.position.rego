# METADATA
# title: "President"
# custom:
#   position:
#     id: "president"
#     title: "President"
#     duties: "Presides at meetings of the Members,
#       the Board and the Executive Committee. Supervises MLT’s affairs
#       and keeps the Board informed. Signs contracts the Board authorizes."
#     chosen: "elected"
#     "on": ["officers", "board", "executive"]
#     setIn: "bylaws/officers-employees-and-agents/president"
package handbook.mlt.positions.president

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
	"presides-at-meetings-of-the-members": {
		"says": "Presides at meetings of the Members",
		"outcome": "president",
		"label": "the President",
		"authority": "position:president",
	},
	"the-board-and-the-executive-committee": {
		"says": "The Board and the Executive Committee",
		"outcome": "president",
		"label": "the President",
		"authority": "position:president",
	},
	"supervises-mlts-affairs-and-keeps-the-board-infor": {
		"says": "Supervises MLT’s affairs and keeps the Board informed",
		"outcome": "president",
		"label": "the President",
		"authority": "position:president",
	},
	"signs-contracts-the-board-authorizes": {
		"says": "Signs contracts the Board authorizes",
		"outcome": "president",
		"label": "the President",
		"authority": "position:president",
	},
}
