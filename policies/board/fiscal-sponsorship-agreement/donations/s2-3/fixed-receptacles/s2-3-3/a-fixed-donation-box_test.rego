# The examples of A fixed donation box, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-fixed-donation-box_test"]

import data.handbook.mlt.policies["a-fixed-donation-box"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Checked every open day
# It is monitored regularly.
# The answer should be yes.

# METADATA
# title: "Checked every open day"
# custom:
#   example:
#     id: "all-well"
#     title: "Checked every open day"
#     facts: {monitored: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"monitored": true}}
	answer.allow == true
}

# Example: Left alone all season
# Nobody checks on it.
# The answer should be no.

# METADATA
# title: "Left alone all season"
# custom:
#   example:
#     id: "not-monitored"
#     title: "Left alone all season"
#     facts: {monitored: false}
#     expect: {allow: false, because: ["monitored"]}
test_not_monitored if {
	answer := policy.decision with input as {"facts": {"monitored": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"monitored"}
}

# What it refuses in "Left alone all season", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_monitored_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"monitored": false,
		"clause": "a-fixed-donation-box",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
