# The examples of No alcohol in a garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["no-alcohol-in-a-garden_test"]

import data.handbook.mlt.policies["no-alcohol-in-a-garden"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A work day weeding the beds
# No alcohol is drunk, made or sold.
# The answer should be yes.

# METADATA
# title: "A work day weeding the beds"
# custom:
#   example:
#     id: "all-well"
#     title: "A work day weeding the beds"
#     facts: {alcohol: false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"alcohol": false}}
	answer.allow == true
}

# Example: A harvest party with beer
# Alcohol is drunk, made or sold.
# The answer should be no.

# METADATA
# title: "A harvest party with beer"
# custom:
#   example:
#     id: "not-alcohol"
#     title: "A harvest party with beer"
#     facts: {alcohol: true}
#     expect: {allow: false, because: ["alcohol"]}
test_not_alcohol if {
	answer := policy.decision with input as {"facts": {"alcohol": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"alcohol"}
}

# What it refuses in "A harvest party with beer",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_alcohol_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"alcohol": true,
		"clause": "no-alcohol-in-a-garden",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
