# METADATA
# title: "Treasurer"
# custom:
#   position:
#     id: "treasurer"
#     title: "Treasurer"
#     duties: "Keeps MLT’s accounts and deposits its money where the Board says.
#       Reports on the accounts at the annual meetings."
#     chosen: "elected"
#     "on": ["officers", "board", "executive"]
#     setIn: "bylaws/officers-employees-and-agents/treasurer"
package handbook.mlt.positions.treasurer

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
	"keeps-mlts-accounts-and-deposits-its-money-where": {
		"says": "Keeps MLT’s accounts and deposits its money where the Board says",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
	"reports-on-the-accounts-at-the-annual-meetings": {
		"says": "Reports on the accounts at the annual meetings",
		"outcome": "treasurer",
		"label": "the Treasurer",
		"authority": "position:treasurer",
	},
}
