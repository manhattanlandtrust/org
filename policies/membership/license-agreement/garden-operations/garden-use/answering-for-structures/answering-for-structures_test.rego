# The examples of Answering for structures, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["answering-for-structures_test"]

import data.handbook.mlt.policies["answering-for-structures"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A gazebo the group looked over before signing
# It is safe, and a danger to nobody in the garden.
# The answer should be yes.

# METADATA
# title: "A gazebo the group looked over before signing"
# custom:
#   example:
#     id: "all-well"
#     title: "A gazebo the group looked over before signing"
#     facts: {safe: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"safe": true}}
	answer.allow == true
}

# Example: A shed roof about to fall
# It is unsafe in any way.
# The answer should be no.

# METADATA
# title: "A shed roof about to fall"
# custom:
#   example:
#     id: "not-safe"
#     title: "A shed roof about to fall"
#     facts: {safe: false}
#     expect: {allow: false, because: ["safe"]}
test_not_safe if {
	answer := policy.decision with input as {"facts": {"safe": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"safe"}
}

# What it refuses in "A shed roof about to fall",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_safe_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"safe": false,
		"clause": "answering-for-structures",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
