# The examples of Paying a fine, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.mlt.tests["paying-a-fine_test"]

import data.handbook.mlt.policies["paying-a-fine"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A fine for a sidewalk left unshoveled
# It was incurred by the group’s violation of a law or ordinance.
# The answer should be yes.

# METADATA
# title: "A fine for a sidewalk left unshoveled"
# custom:
#   example:
#     id: "all-well"
#     title: "A fine for a sidewalk left unshoveled"
#     facts: {"violation-by-the-group": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"violation-by-the-group": true}}
	answer.allow == true
}

# Example: A fine for the neighbor’s scaffolding
# The group did not cause it.
# The answer should be no.

# METADATA
# title: "A fine for the neighbor’s scaffolding"
# custom:
#   example:
#     id: "not-caused"
#     title: "A fine for the neighbor’s scaffolding"
#     facts: {"violation-by-the-group": false}
#     expect: {allow: false, because: ["caused"]}
test_not_caused if {
	answer := policy.decision with input as {"facts": {"violation-by-the-group": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"caused"}
}

# What it refuses in "A fine for the neighbor’s scaffolding",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_caused_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"violation-by-the-group": false,
		"clause": "paying-a-fine",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
