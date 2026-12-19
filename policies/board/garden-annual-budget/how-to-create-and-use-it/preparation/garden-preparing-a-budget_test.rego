# The examples of Preparing a budget, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["garden-preparing-a-budget_test"]

import data.handbook.mlt.policies["garden-preparing-a-budget"] as policy
import rego.v1

# Example: A labeled spreadsheet
# It is organized in a spreadsheet or budgeting software, each category labeled.
# The answer should be yes.

# METADATA
# title: "A labeled spreadsheet"
# custom:
#   example:
#     id: "all-well"
#     title: "A labeled spreadsheet"
#     facts: {organized: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"organized": true}}
	answer.allow == true
}

# Example: Figures on a napkin
# It is loose notes.
# The answer should be no.

# METADATA
# title: "Figures on a napkin"
# custom:
#   example:
#     id: "not-organized"
#     title: "Figures on a napkin"
#     facts: {organized: false}
#     expect: {allow: false, because: ["organized"]}
test_not_organized if {
	answer := policy.decision with input as {"facts": {"organized": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"organized"}
}
