# The examples of Which rule controls reporting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-which-rule-controls-reporting_test"]

import data.handbook.mlt.policies["garden-which-rule-controls-reporting"] as policy
import rego.v1

# Example: A different deadline
# This policy and the FSA say different things.
# The answer should be the Fiscal Sponsorship Agreement.

# METADATA
# title: "A different deadline"
# custom:
#   example:
#     id: "differ"
#     title: "A different deadline"
#     facts: {"they-differ": true}
#     expect: {outcome: "fsa"}
test_differ if {
	answer := policy.decision with input as {"facts": {"they-differ": true}}
	answer.outcome == "fsa"
}

# Example: Nothing in conflict
# They say the same.
# The answer should be this policy.

# METADATA
# title: "Nothing in conflict"
# custom:
#   example:
#     id: "same"
#     title: "Nothing in conflict"
#     facts: {"they-differ": false}
#     expect: {outcome: "policy"}
test_same if {
	answer := policy.decision with input as {"facts": {"they-differ": false}}
	answer.outcome == "policy"
}
