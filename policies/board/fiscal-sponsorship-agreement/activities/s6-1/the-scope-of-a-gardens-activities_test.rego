# The examples of The scope of a garden’s activities, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-scope-of-a-gardens-activities_test"]

import data.handbook.mlt.policies["the-scope-of-a-gardens-activities"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A composting workshop
# It furthers community gardening or environmental stewardship.
# The answer should be yes.

# METADATA
# title: "A composting workshop"
# custom:
#   example:
#     id: "all-well"
#     title: "A composting workshop"
#     facts: {"furthers-mission": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"furthers-mission": true}}
	answer.allow == true
}

# Example: A car wash for a member’s business
# It furthers neither.
# The answer should be no.

# METADATA
# title: "A car wash for a member’s business"
# custom:
#   example:
#     id: "not-mission"
#     title: "A car wash for a member’s business"
#     facts: {"furthers-mission": false}
#     expect: {allow: false, because: ["mission"]}
test_not_mission if {
	answer := policy.decision with input as {"facts": {"furthers-mission": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"mission"}
}

# What it refuses in "A car wash for a member’s business",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_mission_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"furthers-mission": false,
		"clause": "the-scope-of-a-gardens-activities",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
