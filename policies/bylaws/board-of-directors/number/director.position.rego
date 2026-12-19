# METADATA
# title: "Director"
# custom:
#   position:
#     id: "director"
#     title: "Director"
#     duties: "Controls and manages MLT’s affairs
#       and property with the rest of the Board.
#       Makes a meaningful donation to MLT each year,
#       between May 1 and October 31."
#     chosen: "elected"
#     "on": ["board"]
#     setIn: "bylaws/board-of-directors/number"
package handbook.mlt.positions.director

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
	"controls-and-manages-mlts-affairs-and-property-wi": {
		"says": "Controls and manages MLT’s affairs and property with the rest of the Board",
		"outcome": "director",
		"label": "the Director",
		"authority": "position:director",
	},
	"makes-a-meaningful-donation-to-mlt-each-year": {
		"says": "Makes a meaningful donation to MLT each year",
		"outcome": "director",
		"label": "the Director",
		"authority": "position:director",
	},
	"between-may-1-and-october-31": {
		"says": "Between May 1 and October 31",
		"outcome": "director",
		"label": "the Director",
		"authority": "position:director",
	},
}
