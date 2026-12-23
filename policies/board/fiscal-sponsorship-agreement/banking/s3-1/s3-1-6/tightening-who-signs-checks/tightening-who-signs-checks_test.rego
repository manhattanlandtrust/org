# The examples of Tightening who signs a garden’s checks, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["tightening-who-signs-checks_test"]

import data.handbook.mlt.policies["tightening-who-signs-checks"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Checks signed by one person alone
# The garden has violated MLT’s policies.
# The answer should be yes.

# METADATA
# title: "Checks signed by one person alone"
# custom:
#   example:
#     id: "one-signature"
#     title: "Checks signed by one person alone"
#     facts: {"policies-violated": true}
#     expect: {allow: true}
test_one_signature if {
	answer := policy.decision with input as {"facts": {"policies-violated": true}}
	answer.allow == true
}

# Example: A garden that keeps to every policy
# The garden has kept to MLT’s policies.
# The answer should be no.

# METADATA
# title: "A garden that keeps to every policy"
# custom:
#   example:
#     id: "kept-to"
#     title: "A garden that keeps to every policy"
#     facts: {"policies-violated": false}
#     expect: {allow: false, because: ["violated"]}
test_kept_to if {
	answer := policy.decision with input as {"facts": {"policies-violated": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"violated"}
}

# What it refuses in "A garden that keeps to every policy",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_kept_to_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"policies-violated": false,
		"clause": "tightening-who-signs-checks",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
