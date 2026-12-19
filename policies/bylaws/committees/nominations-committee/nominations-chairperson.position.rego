# METADATA
# title: "Chairperson of the Nominations Committee"
# custom:
#   position:
#     id: "nominations-chairperson"
#     title: "Chairperson of the Nominations Committee"
#     chosen: "elected"
#     "on": ["committee:nominations"]
#     setIn: "bylaws/committees/nominations-committee"
package handbook.mlt.positions["nominations-chairperson"]

import rego.v1

# The position, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.position
}

id := record.id
title := record.title
chosen := record.chosen
on := record.on
set_in := record.setIn
