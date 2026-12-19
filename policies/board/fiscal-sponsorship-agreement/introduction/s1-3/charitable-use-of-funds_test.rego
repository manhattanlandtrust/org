# The examples of Using donations for charitable purposes, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["charitable-use-of-funds_test"]

import data.handbook.mlt.policies["charitable-use-of-funds"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Compost bins for the garden
# It is for a charitable purpose and it is in line with MLT’s mission.
# The answer should be yes.

# METADATA
# title: "Compost bins for the garden"
# custom:
#   example:
#     id: "all-well"
#     title: "Compost bins for the garden"
#     facts: {"charitable-purpose": true, "within-mission": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"charitable-purpose": true, "within-mission": true}}
	answer.allow == true
}

# Example: A party for the board
# It is not for a charitable purpose and it is in line with MLT’s mission.
# The answer should be no, because of (a).

# METADATA
# title: "A party for the board"
# custom:
#   example:
#     id: "not-charitable"
#     title: "A party for the board"
#     facts: {"charitable-purpose": false, "within-mission": true}
#     expect: {allow: false, because: ["charitable"]}
test_not_charitable if {
	answer := policy.decision with input as {"facts": {"charitable-purpose": false, "within-mission": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"charitable"}
}

# Example: A donation to a political cause
# It is for a charitable purpose and it is outside MLT’s mission.
# The answer should be no, because of (b).

# METADATA
# title: "A donation to a political cause"
# custom:
#   example:
#     id: "not-mission"
#     title: "A donation to a political cause"
#     facts: {"charitable-purpose": true, "within-mission": false}
#     expect: {allow: false, because: ["mission"]}
test_not_mission if {
	answer := policy.decision with input as {"facts": {"charitable-purpose": true, "within-mission": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"mission"}
}

# What it refuses in "A party for the board", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_charitable_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"charitable-purpose": false,
		"within-mission": true,
		"clause": "charitable-use-of-funds",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A donation to a political cause",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_mission_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"charitable-purpose": true,
		"within-mission": false,
		"clause": "charitable-use-of-funds",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
