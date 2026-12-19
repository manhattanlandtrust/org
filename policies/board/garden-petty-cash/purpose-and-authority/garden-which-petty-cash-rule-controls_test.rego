# The examples of Which petty cash rule controls, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-which-petty-cash-rule-controls_test"]

import data.handbook.mlt.policies["garden-which-petty-cash-rule-controls"] as policy
import rego.v1

# Example: The FSA says otherwise
# These procedures and the FSA differ.
# The answer should be the Fiscal Sponsorship Agreement.

# METADATA
# title: "The FSA says otherwise"
# custom:
#   example:
#     id: "fsa"
#     title: "The FSA says otherwise"
#     facts: {"against-the-fsa": true}
#     expect: {outcome: "fsa"}
test_fsa if {
	answer := policy.decision with input as {"facts": {"against-the-fsa": true}}
	answer.outcome == "fsa"
}

# Example: A garden’s own rule says otherwise
# A garden’s own rules and these procedures differ.
# The answer should be these procedures.

# METADATA
# title: "A garden’s own rule says otherwise"
# custom:
#   example:
#     id: "garden"
#     title: "A garden’s own rule says otherwise"
#     facts: {"against-the-fsa": false}
#     expect: {outcome: "procedures"}
test_garden if {
	answer := policy.decision with input as {"facts": {"against-the-fsa": false}}
	answer.outcome == "procedures"
}
