# METADATA
# title: "What it takes to change the bylaws"
# custom:
#   changes:
#     noticeDays: 10
#     votes: {numerator: 2, denominator: 3, atLeast: true}
#     setIn: "bylaws/adoption-and-amendment-of-bylaws/adoption-and-amendment-of-bylaws"
package handbook.mlt.bylaws.changes

import rego.v1

# The changes, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.changes
}

notice_days := record.noticeDays
votes := record.votes
set_in := record.setIn
