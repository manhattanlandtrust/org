# The examples of When the conflict of interest policy applies, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["when-the-conflict-policy-applies_test"]

import data.handbook.mlt.policies["when-the-conflict-policy-applies"] as policy
import rego.v1

# Example: An arrangement no Director gains from
# It involves an officer or Director and it would benefit no one’s
# private interest.
# The answer should be yes.

# METADATA
# title: "An arrangement no Director gains from"
# custom:
#   example:
#     id: "all-well"
#     title: "An arrangement no Director gains from"
#     facts:
#       "involves-an-officer-or-director": true
#       "might-benefit-them": false
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"involves-an-officer-or-director": true,
		"might-benefit-them": false,
	}}
	answer.allow == true
}

# Example: A lease from a Director’s company
# It involves an officer or Director and it might benefit their
# private interest.
# The answer should be no.

# METADATA
# title: "A lease from a Director’s company"
# custom:
#   example:
#     id: "not-no-benefit"
#     title: "A lease from a Director’s company"
#     facts:
#       "involves-an-officer-or-director": true
#       "might-benefit-them": true
#     expect: {allow: false, because: ["no-benefit"]}
test_not_no_benefit if {
	answer := policy.decision with input as {"facts": {
		"involves-an-officer-or-director": true,
		"might-benefit-them": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-benefit"}
}
