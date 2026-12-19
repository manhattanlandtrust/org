# The examples of Who prepares the budget, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-who-prepares-the-budget_test"]

import data.handbook.mlt.policies["garden-who-prepares-the-budget"] as policy
import rego.v1

# Example: The Treasurer
# They are the Treasurer, the Finance Committee, or someone designated.
# The answer should be yes.

# METADATA
# title: "The Treasurer"
# custom:
#   example:
#     id: "all-well"
#     title: "The Treasurer"
#     facts: {"responsible-for-it": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"responsible-for-it": true}}
	answer.allow == true
}

# Example: A member who volunteers on their own
# They are not the Treasurer, the Finance Committee, or someone designated.
# The answer should be no.

# METADATA
# title: "A member who volunteers on their own"
# custom:
#   example:
#     id: "not-responsible-for-it"
#     title: "A member who volunteers on their own"
#     facts: {"responsible-for-it": false}
#     expect: {allow: false, because: ["responsible-for-it"]}
test_not_responsible_for_it if {
	answer := policy.decision with input as {"facts": {"responsible-for-it": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"responsible-for-it"}
}
