# METADATA
# title: "Vice-President"
# custom:
#   position:
#     id: "vice-president"
#     title: "Vice-President"
#     duties: "Does what the Board assigns, and the President’s duties in
#       their absence."
#     chosen: "elected"
#     "on": ["officers", "board", "executive"]
#     setIn: "bylaws/officers-employees-and-agents/vice-president"
package handbook.mlt.positions["vice-president"]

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
	"does-what-the-board-assigns": {
		"says": "Does what the Board assigns",
		"outcome": "vice-president",
		"label": "the Vice-President",
		"authority": "position:vice-president",
	},
	"the-presidents-duties-in-their-absence": {
		"says": "The President’s duties in their absence",
		"outcome": "vice-president",
		"label": "the Vice-President",
		"authority": "position:vice-president",
	},
}
