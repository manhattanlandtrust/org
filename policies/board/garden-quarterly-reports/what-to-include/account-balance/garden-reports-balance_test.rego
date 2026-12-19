# The examples of A report’s balance, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["garden-reports-balance_test"]

import data.handbook.mlt.policies["garden-reports-balance"] as policy
import rego.v1

# Example: The closing balance on the last day
# It reports the closing balance on the MLT-designated account at the
# quarter’s end.
# The answer should be yes.

# METADATA
# title: "The closing balance on the last day"
# custom:
#   example:
#     id: "all-well"
#     title: "The closing balance on the last day"
#     facts: {"closing-balance": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"closing-balance": true}}
	answer.allow == true
}

# Example: No balance
# It gives no balance.
# The answer should be no.

# METADATA
# title: "No balance"
# custom:
#   example:
#     id: "not-closing-balance"
#     title: "No balance"
#     facts: {"closing-balance": false}
#     expect: {allow: false, because: ["closing-balance"]}
test_not_closing_balance if {
	answer := policy.decision with input as {"facts": {"closing-balance": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"closing-balance"}
}
