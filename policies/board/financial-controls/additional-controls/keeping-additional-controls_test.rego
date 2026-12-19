# The examples of Keeping additional controls, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["keeping-additional-controls_test"]

import data.handbook.mlt.policies["keeping-additional-controls"] as policy
import rego.v1

# Example: Monthly statements, as asked
# It keeps every extra measure the form lists.
# The answer should be yes.

# METADATA
# title: "Monthly statements, as asked"
# custom:
#   example:
#     id: "all-well"
#     title: "Monthly statements, as asked"
#     facts: {"keeps-them": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"keeps-them": true}}
	answer.allow == true
}

# Example: Monthly statements never sent
# It ignores one.
# The answer should be no.

# METADATA
# title: "Monthly statements never sent"
# custom:
#   example:
#     id: "not-keeps-them"
#     title: "Monthly statements never sent"
#     facts: {"keeps-them": false}
#     expect: {allow: false, because: ["keeps-them"]}
test_not_keeps_them if {
	answer := policy.decision with input as {"facts": {"keeps-them": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"keeps-them"}
}
