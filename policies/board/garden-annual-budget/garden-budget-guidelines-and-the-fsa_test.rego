# The examples of These guidelines and the FSA, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-budget-guidelines-and-the-fsa_test"]

import data.handbook.mlt.policies["garden-budget-guidelines-and-the-fsa"] as policy
import rego.v1

# Example: They differ
# They say different things.
# The answer should be the Fiscal Sponsorship Agreement.

# METADATA
# title: "They differ"
# custom:
#   example:
#     id: "differ"
#     title: "They differ"
#     facts: {"they-differ": true}
#     expect: {outcome: "fsa"}
test_differ if {
	answer := policy.decision with input as {"facts": {"they-differ": true}}
	answer.outcome == "fsa"
}

# Example: They agree
# They say the same.
# The answer should be these guidelines.

# METADATA
# title: "They agree"
# custom:
#   example:
#     id: "same"
#     title: "They agree"
#     facts: {"they-differ": false}
#     expect: {outcome: "policy"}
test_same if {
	answer := policy.decision with input as {"facts": {"they-differ": false}}
	answer.outcome == "policy"
}
