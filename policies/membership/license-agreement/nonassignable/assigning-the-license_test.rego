# The examples of Assigning the license, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["assigning-the-license_test"]

import data.handbook.mlt.policies["assigning-the-license"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: Renewing it
# It does not assign, transfer, mortgage or encumber the Agreement.
# The answer should be yes.

# METADATA
# title: "Renewing it"
# custom:
#   example:
#     id: "all-well"
#     title: "Renewing it"
#     facts: {"transfers-it": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"transfers-it": false}}
	answer.allow == true
}

# Example: Handing it to another group
# It assigns, transfers, mortgages or encumbers the Agreement.
# The answer should be no.

# METADATA
# title: "Handing it to another group"
# custom:
#   example:
#     id: "not-never"
#     title: "Handing it to another group"
#     facts: {"transfers-it": true}
#     expect: {allow: false, because: ["never"]}
test_not_never if {
	answer := policy.decision with input as {"facts": {"transfers-it": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"never"}
}

# What it refuses in "Handing it to another group",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_never_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"transfers-it": true,
		"clause": "assigning-the-license",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
