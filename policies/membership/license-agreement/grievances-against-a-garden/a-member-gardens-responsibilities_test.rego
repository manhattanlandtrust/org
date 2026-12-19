# The examples of A Member Garden’s responsibilities, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-member-gardens-responsibilities_test"]

import data.handbook.mlt.policies["a-member-gardens-responsibilities"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: At every meeting, and keeping the Agreement
# It attends and takes part in Membership Body, Committee and other MLT meetings
# and it complies fully with this Agreement and MLT’s Bylaws.
# The answer should be yes.

# METADATA
# title: "At every meeting, and keeping the Agreement"
# custom:
#   example:
#     id: "all-well"
#     title: "At every meeting, and keeping the Agreement"
#     facts: {"takes-part": true, complies: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"takes-part": true, "complies": true}}
	answer.allow == true
}

# Example: Absent from every meeting this year
# It does not take part in MLT’s meetings and it complies fully with this
# Agreement and MLT’s Bylaws.
# The answer should be no, because of (a).

# METADATA
# title: "Absent from every meeting this year"
# custom:
#   example:
#     id: "not-takes-part"
#     title: "Absent from every meeting this year"
#     facts: {"takes-part": false, complies: true}
#     expect: {allow: false, because: ["takes-part"]}
test_not_takes_part if {
	answer := policy.decision with input as {"facts": {"takes-part": false, "complies": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"takes-part"}
}

# Example: It locks the public out
# It attends and takes part in Membership Body, Committee and other MLT meetings
# and it does not comply with this Agreement or the Bylaws.
# The answer should be no, because of (b).

# METADATA
# title: "It locks the public out"
# custom:
#   example:
#     id: "not-complies"
#     title: "It locks the public out"
#     facts: {"takes-part": true, complies: false}
#     expect: {allow: false, because: ["complies"]}
test_not_complies if {
	answer := policy.decision with input as {"facts": {"takes-part": true, "complies": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"complies"}
}

# What it refuses in "Absent from every meeting this year",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_takes_part_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"takes-part": false,
		"complies": true,
		"clause": "a-member-gardens-responsibilities",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "It locks the public out", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_complies_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"takes-part": true,
		"complies": false,
		"clause": "a-member-gardens-responsibilities",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
