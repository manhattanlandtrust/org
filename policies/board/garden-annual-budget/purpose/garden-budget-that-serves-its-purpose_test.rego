# The examples of A budget that serves its purpose, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-budget-that-serves-its-purpose_test"]

import data.handbook.mlt.policies["garden-budget-that-serves-its-purpose"] as policy
import rego.v1

# Example: A budget for the garden’s work
# It uses funds responsibly and it is in line with the garden’s mission
# and the FSA.
# The answer should be yes.

# METADATA
# title: "A budget for the garden’s work"
# custom:
#   example:
#     id: "all-well"
#     title: "A budget for the garden’s work"
#     facts: {responsible: true, "in-line": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"responsible": true, "in-line": true}}
	answer.allow == true
}

# Example: A budget for a party
# It spends without care and it is in line with the garden’s mission
# and the FSA.
# The answer should be no, because of (a).

# METADATA
# title: "A budget for a party"
# custom:
#   example:
#     id: "not-responsible"
#     title: "A budget for a party"
#     facts: {responsible: false, "in-line": true}
#     expect: {allow: false, because: ["responsible"]}
test_not_responsible if {
	answer := policy.decision with input as {"facts": {"responsible": false, "in-line": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"responsible"}
}

# Example: A budget for a business
# It uses funds responsibly and it is outside them.
# The answer should be no, because of (b).

# METADATA
# title: "A budget for a business"
# custom:
#   example:
#     id: "not-in-line"
#     title: "A budget for a business"
#     facts: {responsible: true, "in-line": false}
#     expect: {allow: false, because: ["in-line"]}
test_not_in_line if {
	answer := policy.decision with input as {"facts": {"responsible": true, "in-line": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-line"}
}
