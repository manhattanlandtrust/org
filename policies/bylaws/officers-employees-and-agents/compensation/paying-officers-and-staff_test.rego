# The examples of Paying officers and staff, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["paying-officers-and-staff_test"]

import data.handbook.mlt.policies["paying-officers-and-staff"] as policy
import rego.v1

# Example: A salary for the Executive Director, authorized by the Board
# It goes to an employee or agent and a majority of the Board authorized it.
# The answer should be yes.

# METADATA
# title: "A salary for the Executive Director, authorized by the Board"
# custom:
#   example:
#     id: "all-well"
#     title: "A salary for the Executive Director, authorized by the Board"
#     facts: {"to-an-officer": false, "majority-authorized": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"to-an-officer": false, "majority-authorized": true}}
	answer.allow == true
}

# Example: A stipend for the Treasurer
# It goes to an officer and a majority of the Board authorized it.
# The answer should be no, because of (a).

# METADATA
# title: "A stipend for the Treasurer"
# custom:
#   example:
#     id: "not-not-officers"
#     title: "A stipend for the Treasurer"
#     facts: {"to-an-officer": true, "majority-authorized": true}
#     expect: {allow: false, because: ["not-officers"]}
test_not_not_officers if {
	answer := policy.decision with input as {"facts": {"to-an-officer": true, "majority-authorized": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-officers"}
}

# Example: A raise nobody voted on
# It goes to an employee or agent and a majority of the Board has not
# authorized it.
# The answer should be no, because of (b).

# METADATA
# title: "A raise nobody voted on"
# custom:
#   example:
#     id: "not-authorized"
#     title: "A raise nobody voted on"
#     facts: {"to-an-officer": false, "majority-authorized": false}
#     expect: {allow: false, because: ["authorized"]}
test_not_authorized if {
	answer := policy.decision with input as {"facts": {"to-an-officer": false, "majority-authorized": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"authorized"}
}
