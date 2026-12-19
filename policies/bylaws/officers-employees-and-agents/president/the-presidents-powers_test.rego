# The examples of The President’s powers, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-presidents-powers_test"]

import data.handbook.mlt.policies["the-presidents-powers"] as policy
import rego.v1

# Example: Signing a lease the Board approved, and reporting it
# The Board authorized it, generally or for this,
# or it is a duty of the office and the President keeps the Board fully informed
# of it.
# The answer should be yes.

# METADATA
# title: "Signing a lease the Board approved, and reporting it"
# custom:
#   example:
#     id: "all-well"
#     title: "Signing a lease the Board approved, and reporting it"
#     facts: {"board-authorized-it": true, "board-kept-informed": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"board-authorized-it": true, "board-kept-informed": true}}
	answer.allow == true
}

# Example: Buying a truck the Board never discussed
# The Board did not authorize it and the President keeps the Board fully
# informed of it.
# The answer should be no, because of (a).

# METADATA
# title: "Buying a truck the Board never discussed"
# custom:
#   example:
#     id: "not-authorized"
#     title: "Buying a truck the Board never discussed"
#     facts: {"board-authorized-it": false, "board-kept-informed": true}
#     expect: {allow: false, because: ["authorized"]}
test_not_authorized if {
	answer := policy.decision with input as {"facts": {"board-authorized-it": false, "board-kept-informed": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"authorized"}
}

# Example: Settling a dispute without telling the Board
# The Board authorized it, generally or for this,
# or it is a duty of the office and the Board does not know of it.
# The answer should be no, because of (b).

# METADATA
# title: "Settling a dispute without telling the Board"
# custom:
#   example:
#     id: "not-informed"
#     title: "Settling a dispute without telling the Board"
#     facts: {"board-authorized-it": true, "board-kept-informed": false}
#     expect: {allow: false, because: ["informed"]}
test_not_informed if {
	answer := policy.decision with input as {"facts": {"board-authorized-it": true, "board-kept-informed": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"informed"}
}
