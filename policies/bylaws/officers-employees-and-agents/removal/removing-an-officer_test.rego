# The examples of Removing an officer, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["removing-an-officer_test"]

import data.handbook.mlt.policies["removing-an-officer"] as policy
import rego.v1

# Example: Ten of fifteen Directors vote to remove
# The number of Directors voting to remove is 10 (66.7%)
# and the number of Directors on the entire Board is 15.
# The answer should be yes.

# METADATA
# title: "Ten of fifteen Directors vote to remove"
# custom:
#   example:
#     id: "all-well"
#     title: "Ten of fifteen Directors vote to remove"
#     facts: {"votes-for": 10, "entire-body": 15}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"votes-for": 10, "entire-body": 15}}
	answer.allow == true
}

# Example: Nine of fifteen
# The number of Directors voting to remove is 9 (60%)
# and the number of Directors on the entire Board is 15.
# The answer should be no.

# METADATA
# title: "Nine of fifteen"
# custom:
#   example:
#     id: "not-two-thirds"
#     title: "Nine of fifteen"
#     facts: {"votes-for": 9, "entire-body": 15}
#     expect: {allow: false, because: ["two-thirds"]}
test_not_two_thirds if {
	answer := policy.decision with input as {"facts": {"votes-for": 9, "entire-body": 15}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-thirds"}
}
