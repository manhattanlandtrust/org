# The examples of When the Executive Committee acts, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-executive-committee-acts_test"]

import data.handbook.mlt.policies["the-executive-committee-acts"] as policy
import rego.v1

# Example: Four members, three of them officers, meet
# when the Board has no quorum, and three vote for it
# The Board could not meet for lack of a quorum, the number of Executive
# Committee members present is 4, the number of officers present is 3,
# the number of Executive Committee members voting for it is 3 (75%),
# and it is none of the matters kept for the Board.
# The answer should be yes.

# METADATA
# title: "Four members, three of them officers, meet when the Board has no quorum, and three vote for it"
# custom:
#   example:
#     id: "stands-in"
#     title: "Four members, three of them officers,
#       meet when the Board has no quorum, and three vote for it"
#     facts:
#       "board-without-quorum": true
#       "members-present": 4
#       "officers-present": 3
#       "votes-for": 3
#       reserved: false
#     expect: {allow: true}
test_stands_in if {
	answer := policy.decision with input as {"facts": {
		"board-without-quorum": true,
		"members-present": 4,
		"officers-present": 3,
		"votes-for": 3,
		"reserved": false,
	}}
	answer.allow == true
}

# Example: The Board had a quorum that night
# The Board has a quorum, the number of Executive Committee members present is
# 4, the number of officers present is 3, the number of Executive Committee
# members voting for it is 3 (75%), and it is none of the matters kept for
# the Board.
# The answer should be no, because of (a).

# METADATA
# title: "The Board had a quorum that night"
# custom:
#   example:
#     id: "board-could-meet"
#     title: "The Board had a quorum that night"
#     facts:
#       "board-without-quorum": false
#       "members-present": 4
#       "officers-present": 3
#       "votes-for": 3
#       reserved: false
#     expect: {allow: false, because: ["no-board"]}
test_board_could_meet if {
	answer := policy.decision with input as {"facts": {
		"board-without-quorum": false,
		"members-present": 4,
		"officers-present": 3,
		"votes-for": 3,
		"reserved": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-board"}
}

# Example: Three members, one an officer
# The Board could not meet for lack of a quorum, the number of Executive
# Committee members present is 3, the number of officers present is 1,
# the number of Executive Committee members voting for it is 3 (100%),
# and it is none of the matters kept for the Board.
# The answer should be no, because of (b).

# METADATA
# title: "Three members, one an officer"
# custom:
#   example:
#     id: "one-officer"
#     title: "Three members, one an officer"
#     facts:
#       "board-without-quorum": true
#       "members-present": 3
#       "officers-present": 1
#       "votes-for": 3
#       reserved: false
#     expect: {allow: false, because: ["quorum"]}
test_one_officer if {
	answer := policy.decision with input as {"facts": {
		"board-without-quorum": true,
		"members-present": 3,
		"officers-present": 1,
		"votes-for": 3,
		"reserved": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"quorum"}
}

# Example: Filling a vacancy on the Board
# The Board could not meet for lack of a quorum, the number of Executive
# Committee members present is 5, the number of officers present is 3,
# the number of Executive Committee members voting for it is 5 (100%),
# and it fills a vacancy, fixes Directors’ pay, amends a resolution of the Board
# that says it cannot be, or sends the Members something the Board has to act
# on first.
# The answer should be no, because of (d).

# METADATA
# title: "Filling a vacancy on the Board"
# custom:
#   example:
#     id: "filling-a-seat"
#     title: "Filling a vacancy on the Board"
#     facts:
#       "board-without-quorum": true
#       "members-present": 5
#       "officers-present": 3
#       "votes-for": 5
#       reserved: true
#     expect: {allow: false, because: ["not-reserved"]}
test_filling_a_seat if {
	answer := policy.decision with input as {"facts": {
		"board-without-quorum": true,
		"members-present": 5,
		"officers-present": 3,
		"votes-for": 5,
		"reserved": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-reserved"}
}
