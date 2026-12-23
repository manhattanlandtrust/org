# The examples of No private use, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["no-private-use_test"]

import data.handbook.mlt.policies["no-private-use"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A work day weeding the beds
# It is for no one’s own gain or convenience.
# The answer should be yes.

# METADATA
# title: "A work day weeding the beds"
# custom:
#   example:
#     id: "all-well"
#     title: "A work day weeding the beds"
#     facts: {"for-private-gain": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"for-private-gain": false}}
	answer.allow == true
}

# Example: A neighbor parks a scooter there
# It is for someone’s own gain or convenience: parking a vehicle,
# storing furniture or goods, selling for their own profit,
# keeping animals that live there, or living there.
# The answer should be no.

# METADATA
# title: "A neighbor parks a scooter there"
# custom:
#   example:
#     id: "not-for-private-gain"
#     title: "A neighbor parks a scooter there"
#     facts: {"for-private-gain": true}
#     expect: {allow: false, because: ["for-private-gain"]}
test_not_for_private_gain if {
	answer := policy.decision with input as {"facts": {"for-private-gain": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"for-private-gain"}
}

# What it refuses in "A neighbor parks a scooter there",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_for_private_gain_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"for-private-gain": true,
		"clause": "no-private-use",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
