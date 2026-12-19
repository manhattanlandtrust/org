# The examples of Helping with the insurance, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["helping-with-the-insurance_test"]

import data.handbook.mlt.policies["helping-with-the-insurance"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.operations.policies.insurance as standard
import rego.v1

# Example: It filled in the insurer’s questions
# It helped MLT with the forms for its general liability insurance.
# The answer should be yes.

# METADATA
# title: "It filled in the insurer’s questions"
# custom:
#   example:
#     id: "all-well"
#     title: "It filled in the insurer’s questions"
#     facts: {"forms-assisted": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"forms-assisted": true}}
	answer.allow == true
}

# Example: It ignored the insurer’s questions
# It did not help with the insurance forms.
# The answer should be no.

# METADATA
# title: "It ignored the insurer’s questions"
# custom:
#   example:
#     id: "not-helped"
#     title: "It ignored the insurer’s questions"
#     facts: {"forms-assisted": false}
#     expect: {allow: false, because: ["helped"]}
test_not_helped if {
	answer := policy.decision with input as {"facts": {"forms-assisted": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"helped"}
}

# What it refuses in "It ignored the insurer’s questions",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_not_helped_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"forms-assisted": false}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "It ignored the insurer’s questions",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_helped_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"forms-assisted": false,
		"clause": "operations.fairgarden.org/policies/insurance",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
