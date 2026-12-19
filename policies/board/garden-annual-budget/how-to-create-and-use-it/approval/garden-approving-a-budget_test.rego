# The examples of Approving a budget, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["garden-approving-a-budget_test"]

import data.handbook.mlt.policies["garden-approving-a-budget"] as policy
import rego.v1

# Example: Voted on at a garden meeting
# It was presented and voted on at a garden meeting,
# or as the garden decides things.
# The answer should be yes.

# METADATA
# title: "Voted on at a garden meeting"
# custom:
#   example:
#     id: "all-well"
#     title: "Voted on at a garden meeting"
#     facts: {"voted-on": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"voted-on": true}}
	answer.allow == true
}

# Example: The Treasurer’s own
# Nobody voted on it.
# The answer should be no.

# METADATA
# title: "The Treasurer’s own"
# custom:
#   example:
#     id: "not-voted-on"
#     title: "The Treasurer’s own"
#     facts: {"voted-on": false}
#     expect: {allow: false, because: ["voted-on"]}
test_not_voted_on if {
	answer := policy.decision with input as {"facts": {"voted-on": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"voted-on"}
}
