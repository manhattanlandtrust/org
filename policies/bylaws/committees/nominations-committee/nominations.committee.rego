# METADATA
# title: "Nominations Committee"
# custom:
#   committee:
#     id: "nominations"
#     name: "Nominations Committee"
#     purpose: "Three to seven people, most of them gardeners,
#       elected by the Members each year, who prepare the slates for the Board."
#     handles:
#       - "Asks the Member Gardens for nominations to the Board"
#       - "Interviews and recruits candidates"
#       - "Prepares a slate for each kind of Director"
#     head: "nominations-chairperson"
#     setIn: "bylaws/committees/nominations-committee"
package handbook.mlt.committees.nominations

import rego.v1

# The committee, as the METADATA above says it.
record := found if {
	some entry in rego.metadata.chain()
	found := entry.annotations.custom.committee
}

id := record.id
name := record.name
purpose := record.purpose
handles := record.handles
head := record.head
set_in := record.setIn

# Worked out from it: never read back.

responsibilities := {
	"asks-the-member-gardens-for-nominations-to-the-boa": {
		"says": "Asks the Member Gardens for nominations to the Board",
		"outcome": "nominations",
		"label": "the Nominations Committee",
		"authority": "committee:nominations",
	},
	"interviews-and-recruits-candidates": {
		"says": "Interviews and recruits candidates",
		"outcome": "nominations",
		"label": "the Nominations Committee",
		"authority": "committee:nominations",
	},
	"prepares-a-slate-for-each-kind-of-director": {
		"says": "Prepares a slate for each kind of Director",
		"outcome": "nominations",
		"label": "the Nominations Committee",
		"authority": "committee:nominations",
	},
	"nominations-chair": {
		"says": "Chairs the meetings of the Nominations Committee",
		"outcome": "nominations-chairperson",
		"label": "the Chairperson of the Nominations Committee",
		"authority": "position:nominations-chairperson",
	},
	"nominations-minutes": {
		"says": "Keeps the minutes and records of the Nominations Committee",
		"outcome": "nominations-chairperson",
		"label": "the Chairperson of the Nominations Committee",
		"authority": "position:nominations-chairperson",
	},
}
