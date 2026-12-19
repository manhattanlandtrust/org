# The examples of Following MLT’s petty cash policies, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["following-mlts-petty-cash-policies_test"]

import data.handbook.mlt.policies["following-mlts-petty-cash-policies"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: It follows the policy MLT sent
# It complies with each petty cash policy MLT has given it notice of.
# The answer should be yes.

# METADATA
# title: "It follows the policy MLT sent"
# custom:
#   example:
#     id: "all-well"
#     title: "It follows the policy MLT sent"
#     facts: {complies: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"complies": true}}
	answer.allow == true
}

# Example: It ignores a new limit
# It does not comply with one it has had notice of.
# The answer should be no.

# METADATA
# title: "It ignores a new limit"
# custom:
#   example:
#     id: "not-complies"
#     title: "It ignores a new limit"
#     facts: {complies: false}
#     expect: {allow: false, because: ["complies"]}
test_not_complies if {
	answer := policy.decision with input as {"facts": {"complies": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"complies"}
}

# What it refuses in "It ignores a new limit", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_complies_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"complies": false,
		"clause": "following-mlts-petty-cash-policies",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
