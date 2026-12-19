# The examples of Reporting with receipts, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-reports-with-receipts_test"]

import data.handbook.mlt.policies["garden-reports-with-receipts"] as policy
import rego.v1

# Example: Income, expenses and every receipt
# It reports income and expenses and it includes all receipts.
# The answer should be yes.

# METADATA
# title: "Income, expenses and every receipt"
# custom:
#   example:
#     id: "all-well"
#     title: "Income, expenses and every receipt"
#     facts: {"income-and-expenses": true, receipts: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"income-and-expenses": true, "receipts": true}}
	answer.allow == true
}

# Example: Expenses only
# It leaves some out and it includes all receipts.
# The answer should be no, because of (a).

# METADATA
# title: "Expenses only"
# custom:
#   example:
#     id: "not-income-and-expenses"
#     title: "Expenses only"
#     facts: {"income-and-expenses": false, receipts: true}
#     expect: {allow: false, because: ["income-and-expenses"]}
test_not_income_and_expenses if {
	answer := policy.decision with input as {"facts": {"income-and-expenses": false, "receipts": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"income-and-expenses"}
}

# Example: No receipts
# It reports income and expenses and receipts are missing.
# The answer should be no, because of (b).

# METADATA
# title: "No receipts"
# custom:
#   example:
#     id: "not-receipts"
#     title: "No receipts"
#     facts: {"income-and-expenses": true, receipts: false}
#     expect: {allow: false, because: ["receipts"]}
test_not_receipts if {
	answer := policy.decision with input as {"facts": {"income-and-expenses": true, "receipts": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"receipts"}
}
