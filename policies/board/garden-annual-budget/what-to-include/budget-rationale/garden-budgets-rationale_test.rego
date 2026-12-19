# The examples of A budget’s rationale, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-budgets-rationale_test"]

import data.handbook.mlt.policies["garden-budgets-rationale"] as policy
import rego.v1

# Example: It explains the new beds
# It explains its major assumptions.
# The answer should be yes.

# METADATA
# title: "It explains the new beds"
# custom:
#   example:
#     id: "all-well"
#     title: "It explains the new beds"
#     facts: {"assumptions-explained": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"assumptions-explained": true}}
	answer.allow == true
}

# Example: A big new cost, unexplained
# It explains nothing.
# The answer should be no.

# METADATA
# title: "A big new cost, unexplained"
# custom:
#   example:
#     id: "not-assumptions-explained"
#     title: "A big new cost, unexplained"
#     facts: {"assumptions-explained": false}
#     expect: {allow: false, because: ["assumptions-explained"]}
test_not_assumptions_explained if {
	answer := policy.decision with input as {"facts": {"assumptions-explained": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"assumptions-explained"}
}
