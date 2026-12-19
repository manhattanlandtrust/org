# The examples of A garden group’s contacts, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-garden-groups-contacts_test"]

import data.handbook.mlt.policies["a-garden-groups-contacts"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: The chair and one more
# The number of contact persons it gave is 2.
# The answer should be yes.

# METADATA
# title: "The chair and one more"
# custom:
#   example:
#     id: "all-well"
#     title: "The chair and one more"
#     facts: {contacts: 2}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"contacts": 2}}
	answer.allow == true
}

# Example: Only the chair
# The number of contact persons it gave is 1.
# The answer should be no.

# METADATA
# title: "Only the chair"
# custom:
#   example:
#     id: "not-two"
#     title: "Only the chair"
#     facts: {contacts: 1}
#     expect: {allow: false, because: ["two"]}
test_not_two if {
	answer := policy.decision with input as {"facts": {"contacts": 1}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two"}
}

# What it refuses in "Only the chair", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_two_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"contacts": 1,
		"clause": "a-garden-groups-contacts",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
