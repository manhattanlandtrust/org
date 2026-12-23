# The examples of After replacing a garden group, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["after-replacing-a-garden-group_test"]

import data.handbook.mlt.policies["after-replacing-a-garden-group"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: After the Board’s vote in June
# It voted in favor of replacing the group.
# The answer should be yes.

# METADATA
# title: "After the Board’s vote in June"
# custom:
#   example:
#     id: "all-well"
#     title: "After the Board’s vote in June"
#     facts: {"board-voted": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"board-voted": true}}
	answer.allow == true
}

# Example: Locks changed the week before the vote
# It has not voted to replace the group.
# The answer should be no.

# METADATA
# title: "Locks changed the week before the vote"
# custom:
#   example:
#     id: "not-board-voted"
#     title: "Locks changed the week before the vote"
#     facts: {"board-voted": false}
#     expect: {allow: false, because: ["board-voted"]}
test_not_board_voted if {
	answer := policy.decision with input as {"facts": {"board-voted": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"board-voted"}
}

# What it refuses in "Locks changed the week before the vote",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_board_voted_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"board-voted": false,
		"clause": "after-replacing-a-garden-group",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
