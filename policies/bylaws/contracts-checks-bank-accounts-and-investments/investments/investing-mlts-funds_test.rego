# The examples of Investing MLT’s funds, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["investing-mlts-funds_test"]

import data.handbook.mlt.policies["investing-mlts-funds"] as policy
import rego.v1

# Example: A bond fund the Board chose
# The Board decided it was desirable.
# The answer should be yes.

# METADATA
# title: "A bond fund the Board chose"
# custom:
#   example:
#     id: "all-well"
#     title: "A bond fund the Board chose"
#     facts: {"board-approved": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"board-approved": true}}
	answer.allow == true
}

# Example: The Treasurer buys stock on a tip
# The Board has not decided on it.
# The answer should be no.

# METADATA
# title: "The Treasurer buys stock on a tip"
# custom:
#   example:
#     id: "not-board"
#     title: "The Treasurer buys stock on a tip"
#     facts: {"board-approved": false}
#     expect: {allow: false, because: ["board"]}
test_not_board if {
	answer := policy.decision with input as {"facts": {"board-approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"board"}
}
