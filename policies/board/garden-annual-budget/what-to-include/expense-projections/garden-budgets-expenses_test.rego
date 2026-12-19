# The examples of A budget’s expenses, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["garden-budgets-expenses_test"]

import data.handbook.mlt.policies["garden-budgets-expenses"] as policy
import rego.v1

# Example: By category, with a reserve
# They are broken down by category.
# The answer should be yes.

# METADATA
# title: "By category, with a reserve"
# custom:
#   example:
#     id: "all-well"
#     title: "By category, with a reserve"
#     facts: {categorized: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"categorized": true}}
	answer.allow == true
}

# Example: One line: spending
# They are one lump sum.
# The answer should be no.

# METADATA
# title: "One line: spending"
# custom:
#   example:
#     id: "not-categorized"
#     title: "One line: spending"
#     facts: {categorized: false}
#     expect: {allow: false, because: ["categorized"]}
test_not_categorized if {
	answer := policy.decision with input as {"facts": {"categorized": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"categorized"}
}
