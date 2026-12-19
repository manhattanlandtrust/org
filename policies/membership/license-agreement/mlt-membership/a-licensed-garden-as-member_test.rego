# The examples of A licensed garden as a Member Garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-licensed-garden-as-member_test"]

import data.handbook.mlt.policies["a-licensed-garden-as-member"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A licensed garden
# Its License Agreement is in effect.
# The answer should be yes.

# METADATA
# title: "A licensed garden"
# custom:
#   example:
#     id: "all-well"
#     title: "A licensed garden"
#     facts: {"license-in-effect": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"license-in-effect": true}}
	answer.allow == true
}

# Example: A garden whose license lapsed
# It has no License Agreement in effect.
# The answer should be no.

# METADATA
# title: "A garden whose license lapsed"
# custom:
#   example:
#     id: "not-licensed"
#     title: "A garden whose license lapsed"
#     facts: {"license-in-effect": false}
#     expect: {allow: false, because: ["licensed"]}
test_not_licensed if {
	answer := policy.decision with input as {"facts": {"license-in-effect": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"licensed"}
}

# What it refuses in "A garden whose license lapsed",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_licensed_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"license-in-effect": false,
		"clause": "a-licensed-garden-as-member",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
