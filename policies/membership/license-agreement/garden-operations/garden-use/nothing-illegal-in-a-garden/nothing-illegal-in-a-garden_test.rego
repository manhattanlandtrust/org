# The examples of Nothing illegal in a garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["nothing-illegal-in-a-garden_test"]

import data.handbook.mlt.policies["nothing-illegal-in-a-garden"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A work day weeding the beds
# It is neither illegal nor a nuisance.
# The answer should be yes.

# METADATA
# title: "A work day weeding the beds"
# custom:
#   example:
#     id: "all-well"
#     title: "A work day weeding the beds"
#     facts: {"illegal-or-nuisance": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"illegal-or-nuisance": false}}
	answer.allow == true
}

# Example: A dice game for money
# It is illegal, or a nuisance: the sale or use of illegal drugs,
# gambling or loud music, for example.
# The answer should be no.

# METADATA
# title: "A dice game for money"
# custom:
#   example:
#     id: "not-illegal-or-nuisance"
#     title: "A dice game for money"
#     facts: {"illegal-or-nuisance": true}
#     expect: {allow: false, because: ["illegal-or-nuisance"]}
test_not_illegal_or_nuisance if {
	answer := policy.decision with input as {"facts": {"illegal-or-nuisance": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"illegal-or-nuisance"}
}

# What it refuses in "A dice game for money", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_illegal_or_nuisance_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"illegal-or-nuisance": true,
		"clause": "nothing-illegal-in-a-garden",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
