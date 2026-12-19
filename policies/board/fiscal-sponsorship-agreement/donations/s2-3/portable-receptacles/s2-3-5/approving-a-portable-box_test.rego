# The examples of Approving a portable box, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["approving-a-portable-box_test"]

import data.handbook.mlt.policies["approving-a-portable-box"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: The Treasurer approved it
# The Garden Treasurer, or another designated officer, approved it first.
# The answer should be yes.

# METADATA
# title: "The Treasurer approved it"
# custom:
#   example:
#     id: "all-well"
#     title: "The Treasurer approved it"
#     facts: {"approved-first": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"approved-first": true}}
	answer.allow == true
}

# Example: Brought along without asking
# Nobody approved it.
# The answer should be no.

# METADATA
# title: "Brought along without asking"
# custom:
#   example:
#     id: "not-approved"
#     title: "Brought along without asking"
#     facts: {"approved-first": false}
#     expect: {allow: false, because: ["approved"]}
test_not_approved if {
	answer := policy.decision with input as {"facts": {"approved-first": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# What it refuses in "Brought along without asking",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_approved_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"approved-first": false,
		"clause": "approving-a-portable-box",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
