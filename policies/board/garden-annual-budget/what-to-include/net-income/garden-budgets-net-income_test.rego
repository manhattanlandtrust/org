# The examples of A budget’s net income, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-budgets-net-income_test"]

import data.handbook.mlt.policies["garden-budgets-net-income"] as policy
import rego.v1

# Example: A surplus of $200, said so
# The difference between revenue and expenses is calculated
# and it says whether it expects a surplus or a deficit.
# The answer should be yes.

# METADATA
# title: "A surplus of $200, said so"
# custom:
#   example:
#     id: "all-well"
#     title: "A surplus of $200, said so"
#     facts: {calculated: true, "surplus-or-deficit": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"calculated": true, "surplus-or-deficit": true}}
	answer.allow == true
}

# Example: No total
# It is not calculated and it says whether it expects a surplus or a deficit.
# The answer should be no, because of (a).

# METADATA
# title: "No total"
# custom:
#   example:
#     id: "not-calculated"
#     title: "No total"
#     facts: {calculated: false, "surplus-or-deficit": true}
#     expect: {allow: false, because: ["calculated"]}
test_not_calculated if {
	answer := policy.decision with input as {"facts": {"calculated": false, "surplus-or-deficit": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"calculated"}
}

# Example: A total with no word on it
# The difference between revenue and expenses is calculated and it does not say.
# The answer should be no, because of (b).

# METADATA
# title: "A total with no word on it"
# custom:
#   example:
#     id: "not-surplus-or-deficit"
#     title: "A total with no word on it"
#     facts: {calculated: true, "surplus-or-deficit": false}
#     expect: {allow: false, because: ["surplus-or-deficit"]}
test_not_surplus_or_deficit if {
	answer := policy.decision with input as {"facts": {"calculated": true, "surplus-or-deficit": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"surplus-or-deficit"}
}
