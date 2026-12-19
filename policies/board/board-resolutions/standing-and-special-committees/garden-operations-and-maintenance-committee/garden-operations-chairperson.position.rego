# METADATA
# title: "Chairperson of the Garden Operations and Maintenance Committee"
# custom:
#   position:
#     id: "garden-operations-chairperson"
#     title: "Chairperson of the Garden Operations and Maintenance Committee"
#     "on": ["committee:garden-operations"]
#     setIn: "pnp/board-resolutions/standing-and-special-committees/garden-operations-and-maintenance-committee"
package handbook.mlt.positions["garden-operations-chairperson"]

import rego.v1

# The position, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.position
}

id := record.id
title := record.title
on := record.on
set_in := record.setIn
