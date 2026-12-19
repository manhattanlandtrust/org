# The examples of MLT’s tax-exempt numbers, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["mlts-tax-exempt-numbers_test"]

import data.handbook.mlt.policies["mlts-tax-exempt-numbers"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Paying sales tax at the hardware store
# It uses neither MLT’s EIN nor its New York State sales tax exemption number.
# The answer should be yes.

# METADATA
# title: "Paying sales tax at the hardware store"
# custom:
#   example:
#     id: "all-well"
#     title: "Paying sales tax at the hardware store"
#     facts: {"uses-mlt-numbers": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"uses-mlt-numbers": false}}
	answer.allow == true
}

# Example: Giving MLT’s exemption number at the store
# It uses MLT’s EIN or New York State sales tax exemption number.
# The answer should be no.

# METADATA
# title: "Giving MLT’s exemption number at the store"
# custom:
#   example:
#     id: "not-never"
#     title: "Giving MLT’s exemption number at the store"
#     facts: {"uses-mlt-numbers": true}
#     expect: {allow: false, because: ["never"]}
test_not_never if {
	answer := policy.decision with input as {"facts": {"uses-mlt-numbers": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"never"}
}

# What it refuses in "Giving MLT’s exemption number at the store",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_never_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"uses-mlt-numbers": true,
		"clause": "mlts-tax-exempt-numbers",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
