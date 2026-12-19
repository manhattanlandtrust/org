# The examples of Securing a donation receptacle, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["securing-a-donation-receptacle_test"]

import data.handbook.mlt.policies["securing-a-donation-receptacle"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A locked box, the Treasurer with the key
# It locks and only authorized people hold its keys.
# The answer should be yes.

# METADATA
# title: "A locked box, the Treasurer with the key"
# custom:
#   example:
#     id: "all-well"
#     title: "A locked box, the Treasurer with the key"
#     facts: {lockable: true, "keys-with-authorized": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"lockable": true, "keys-with-authorized": true}}
	answer.allow == true
}

# Example: An open basket
# It does not lock and only authorized people hold its keys.
# The answer should be no, because of (a).

# METADATA
# title: "An open basket"
# custom:
#   example:
#     id: "not-lockable"
#     title: "An open basket"
#     facts: {lockable: false, "keys-with-authorized": true}
#     expect: {allow: false, because: ["lockable"]}
test_not_lockable if {
	answer := policy.decision with input as {"facts": {"lockable": false, "keys-with-authorized": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"lockable"}
}

# Example: The key hangs on a nail
# It locks and others hold its keys.
# The answer should be no, because of (b).

# METADATA
# title: "The key hangs on a nail"
# custom:
#   example:
#     id: "not-keys"
#     title: "The key hangs on a nail"
#     facts: {lockable: true, "keys-with-authorized": false}
#     expect: {allow: false, because: ["keys"]}
test_not_keys if {
	answer := policy.decision with input as {"facts": {"lockable": true, "keys-with-authorized": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"keys"}
}

# What it refuses in "An open basket", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_lockable_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"lockable": false,
		"keys-with-authorized": true,
		"clause": "securing-a-donation-receptacle",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "The key hangs on a nail", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_keys_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"lockable": true,
		"keys-with-authorized": false,
		"clause": "securing-a-donation-receptacle",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
