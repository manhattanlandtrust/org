# The examples of Approving a standing committee’s members, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["approving-a-standing-committees-members_test"]

import data.handbook.mlt.policies["approving-a-standing-committees-members"] as policy
import rego.v1

# Example: Appointed in May, and approved at the Board’s next meeting
# The Board approved them.
# The answer should be yes.

# METADATA
# title: "Appointed in May, and approved at the Board’s next meeting"
# custom:
#   example:
#     id: "all-well"
#     title: "Appointed in May, and approved at the Board’s next meeting"
#     facts: {"board-approved": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"board-approved": true}}
	answer.allow == true
}

# Example: Named by the President, and never put to the Board
# The Board has not approved them.
# The answer should be no.

# METADATA
# title: "Named by the President, and never put to the Board"
# custom:
#   example:
#     id: "not-board-approved"
#     title: "Named by the President, and never put to the Board"
#     facts: {"board-approved": false}
#     expect: {allow: false, because: ["board-approved"]}
test_not_board_approved if {
	answer := policy.decision with input as {"facts": {"board-approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"board-approved"}
}
