# METADATA
# title: "Secretary"
# custom:
#   position:
#     id: "secretary"
#     title: "Secretary"
#     duties: "Keeps the records, the lists of Representatives and Alternates,
#       and the minutes of the Board and the Members.
#       Gives MLT’s notices, and receives the annual conflict of
#       interest statements."
#     chosen: "elected"
#     "on": ["officers", "board", "executive"]
#     setIn: "bylaws/officers-employees-and-agents/secretary"
package handbook.mlt.positions.secretary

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
	"keeps-the-records": {
		"says": "Keeps the records",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"the-lists-of-representatives-and-alternates": {
		"says": "The lists of Representatives and Alternates",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"the-minutes-of-the-board-and-the-members": {
		"says": "The minutes of the Board and the Members",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"gives-mlts-notices": {
		"says": "Gives MLT’s notices",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
	"receives-the-annual-conflict-of-interest-statement": {
		"says": "Receives the annual conflict of interest statements",
		"outcome": "secretary",
		"label": "the Secretary",
		"authority": "position:secretary",
	},
}
