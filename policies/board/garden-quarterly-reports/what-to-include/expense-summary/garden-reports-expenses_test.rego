# The examples of A report’s expenses, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["garden-reports-expenses_test"]

import data.handbook.mlt.policies["garden-reports-expenses"] as policy
import rego.v1

# Example: Itemized, every receipt attached
# Each expense is itemized with its date, amount,
# category and purpose and every receipt is attached.
# The answer should be yes.

# METADATA
# title: "Itemized, every receipt attached"
# custom:
#   example:
#     id: "all-well"
#     title: "Itemized, every receipt attached"
#     facts: {itemized: true, receipts: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"itemized": true, "receipts": true}}
	answer.allow == true
}

# Example: One total
# Expenses are lumped together and every receipt is attached.
# The answer should be no, because of (a).

# METADATA
# title: "One total"
# custom:
#   example:
#     id: "not-itemized"
#     title: "One total"
#     facts: {itemized: false, receipts: true}
#     expect: {allow: false, because: ["itemized"]}
test_not_itemized if {
	answer := policy.decision with input as {"facts": {"itemized": false, "receipts": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"itemized"}
}

# Example: Two receipts missing
# Each expense is itemized with its date, amount,
# category and purpose and receipts are missing.
# The answer should be no, because of (b).

# METADATA
# title: "Two receipts missing"
# custom:
#   example:
#     id: "not-receipts"
#     title: "Two receipts missing"
#     facts: {itemized: true, receipts: false}
#     expect: {allow: false, because: ["receipts"]}
test_not_receipts if {
	answer := policy.decision with input as {"facts": {"itemized": true, "receipts": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"receipts"}
}
