# The examples of Sharing the cost of mediation, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["sharing-mediation-costs_test"]

import data.handbook.mlt.policies["sharing-mediation-costs"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Half each
# MLT and the garden pay equal shares and they agreed nothing else in writing.
# The answer should be yes.

# METADATA
# title: "Half each"
# custom:
#   example:
#     id: "all-well"
#     title: "Half each"
#     facts: {"equal-shares": true, "agreed-otherwise": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"equal-shares": true, "agreed-otherwise": false}}
	answer.allow == true
}

# Example: MLT asks the garden to pay it all
# The shares are unequal and they agreed nothing else in writing.
# The answer should be no.

# METADATA
# title: "MLT asks the garden to pay it all"
# custom:
#   example:
#     id: "not-equal"
#     title: "MLT asks the garden to pay it all"
#     facts: {"equal-shares": false, "agreed-otherwise": false}
#     expect: {allow: false, because: ["equal"]}
test_not_equal if {
	answer := policy.decision with input as {"facts": {"equal-shares": false, "agreed-otherwise": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"equal"}
}

# What it refuses in "MLT asks the garden to pay it all",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_equal_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"equal-shares": false,
		"agreed-otherwise": false,
		"clause": "sharing-mediation-costs",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
