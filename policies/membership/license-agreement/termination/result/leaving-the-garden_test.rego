# The examples of Leaving the garden, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["leaving-the-garden_test"]

import data.handbook.mlt.policies["leaving-the-garden"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: Gone, keys handed over
# It has left the Garden and it gave the Executive Director, or an officer,
# the keys to every gate, shed and structure.
# The answer should be yes.

# METADATA
# title: "Gone, keys handed over"
# custom:
#   example:
#     id: "all-well"
#     title: "Gone, keys handed over"
#     facts: {left: true, "keys-returned": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"left": true, "keys-returned": true}}
	answer.allow == true
}

# Example: Still gardening there
# It is still in the Garden and it gave the Executive Director, or an officer,
# the keys to every gate, shed and structure.
# The answer should be no, because of (a).

# METADATA
# title: "Still gardening there"
# custom:
#   example:
#     id: "not-left"
#     title: "Still gardening there"
#     facts: {left: false, "keys-returned": true}
#     expect: {allow: false, because: ["left"]}
test_not_left if {
	answer := policy.decision with input as {"facts": {"left": false, "keys-returned": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"left"}
}

# Example: It kept the shed key
# It has left the Garden and it kept some keys.
# The answer should be no, because of (b).

# METADATA
# title: "It kept the shed key"
# custom:
#   example:
#     id: "not-keys"
#     title: "It kept the shed key"
#     facts: {left: true, "keys-returned": false}
#     expect: {allow: false, because: ["keys"]}
test_not_keys if {
	answer := policy.decision with input as {"facts": {"left": true, "keys-returned": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"keys"}
}

# What it refuses in "Still gardening there", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_left_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"left": false,
		"keys-returned": true,
		"clause": "leaving-the-garden",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "It kept the shed key", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_keys_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"left": true,
		"keys-returned": false,
		"clause": "leaving-the-garden",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
