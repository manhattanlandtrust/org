# The examples of A garden’s petty cash rules, or MLT’s, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-or-mlt-petty-cash-rules_test"]

import data.handbook.mlt.policies["garden-or-mlt-petty-cash-rules"] as policy
import rego.v1

# Example: They differ on who pays a shortfall
# They differ.
# The answer should be MLT’s procedures.

# METADATA
# title: "They differ on who pays a shortfall"
# custom:
#   example:
#     id: "differ"
#     title: "They differ on who pays a shortfall"
#     facts: {"they-differ": true}
#     expect: {outcome: "mlt"}
test_differ if {
	answer := policy.decision with input as {"facts": {"they-differ": true}}
	answer.outcome == "mlt"
}

# Example: The garden only adds detail
# They do not differ.
# The answer should be the garden’s own rules.

# METADATA
# title: "The garden only adds detail"
# custom:
#   example:
#     id: "same"
#     title: "The garden only adds detail"
#     facts: {"they-differ": false}
#     expect: {outcome: "garden"}
test_same if {
	answer := policy.decision with input as {"facts": {"they-differ": false}}
	answer.outcome == "garden"
}
