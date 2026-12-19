# The examples of A report’s petty cash, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-reports-petty-cash_test"]

import data.handbook.mlt.policies["garden-reports-petty-cash"] as policy
import rego.v1

# Example: Balances and every expenditure
# The garden keeps petty cash and it gives the opening balance,
# each expenditure with receipts, replenishments, and the ending balance.
# The answer should be yes.

# METADATA
# title: "Balances and every expenditure"
# custom:
#   example:
#     id: "all-well"
#     title: "Balances and every expenditure"
#     facts: {"keeps-petty-cash": true, "petty-cash-reported": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"keeps-petty-cash": true, "petty-cash-reported": true}}
	answer.allow == true
}

# Example: Petty cash spent, not reported
# The garden keeps petty cash and its petty cash is left out.
# The answer should be no.

# METADATA
# title: "Petty cash spent, not reported"
# custom:
#   example:
#     id: "not-reported"
#     title: "Petty cash spent, not reported"
#     facts: {"keeps-petty-cash": true, "petty-cash-reported": false}
#     expect: {allow: false, because: ["reported"]}
test_not_reported if {
	answer := policy.decision with input as {"facts": {"keeps-petty-cash": true, "petty-cash-reported": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"reported"}
}
