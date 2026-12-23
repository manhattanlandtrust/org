# The examples of Deciding with a conflict of interest, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["deciding-with-a-conflict-of-interest_test"]

import data.handbook.mlt.policies["deciding-with-a-conflict-of-interest"] as policy
import data.org.fairgarden.procedure.policies["conflicts-of-interest"] as standard
import rego.v1

# Example: Disclosed, left the room, six of nine others approve
# The interested person disclosed the interest and the facts,
# they left for the discussion and the vote, the number of disinterested
# Directors voting for it is 6 (66.7%), and the number of disinterested
# Directors present is 9.
# The answer should be yes.

# METADATA
# title: "Disclosed, left the room, six of nine others approve"
# custom:
#   example:
#     id: "all-well"
#     title: "Disclosed, left the room, six of nine others approve"
#     facts:
#       disclosed: true
#       "left-the-room": true
#       "disinterested-votes-for": 6
#       "disinterested-present": 9
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"disclosed": true,
		"left-the-room": true,
		"disinterested-votes-for": 6,
		"disinterested-present": 9,
	}}
	answer.allow == true
}

# Example: Nobody said a word about it
# The interest was not disclosed, they left for the discussion and the vote,
# the number of disinterested Directors voting for it is 6 (66.7%),
# and the number of disinterested Directors present is 9.
# The answer should be no, because of (a).

# METADATA
# title: "Nobody said a word about it"
# custom:
#   example:
#     id: "not-disclose"
#     title: "Nobody said a word about it"
#     facts:
#       disclosed: false
#       "left-the-room": true
#       "disinterested-votes-for": 6
#       "disinterested-present": 9
#     expect: {allow: false, because: ["disclose"]}
test_not_disclose if {
	answer := policy.decision with input as {"facts": {
		"disclosed": false,
		"left-the-room": true,
		"disinterested-votes-for": 6,
		"disinterested-present": 9,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"disclose"}
}

# Example: They stayed and voted
# The interested person disclosed the interest and the facts,
# they stayed for the discussion or the vote, the number of disinterested
# Directors voting for it is 6 (66.7%), and the number of disinterested
# Directors present is 9.
# The answer should be no, because of (b).

# METADATA
# title: "They stayed and voted"
# custom:
#   example:
#     id: "not-leave"
#     title: "They stayed and voted"
#     facts:
#       disclosed: true
#       "left-the-room": false
#       "disinterested-votes-for": 6
#       "disinterested-present": 9
#     expect: {allow: false, because: ["leave"]}
test_not_leave if {
	answer := policy.decision with input as {"facts": {
		"disclosed": true,
		"left-the-room": false,
		"disinterested-votes-for": 6,
		"disinterested-present": 9,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"leave"}
}

# Example: Four of nine others approve
# The interested person disclosed the interest and the facts,
# they left for the discussion and the vote, the number of disinterested
# Directors voting for it is 4 (44.4%), and the number of disinterested
# Directors present is 9.
# The answer should be no, because of (c).

# METADATA
# title: "Four of nine others approve"
# custom:
#   example:
#     id: "not-majority"
#     title: "Four of nine others approve"
#     facts:
#       disclosed: true
#       "left-the-room": true
#       "disinterested-votes-for": 4
#       "disinterested-present": 9
#     expect: {allow: false, because: ["majority"]}
test_not_majority if {
	answer := policy.decision with input as {"facts": {
		"disclosed": true,
		"left-the-room": true,
		"disinterested-votes-for": 4,
		"disinterested-present": 9,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# What it allows in "Disclosed, left the room, six of nine others approve",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"disclosed": true,
		"left-the-room": true,
		"disinterested-votes-for": 6,
		"disinterested-present": 9,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["deciding-with-a-conflict-of-interest"].decision`

# Whether an answer beneath this one, of an organization these documents follow,
# refuses outright: for what it was told, and not for what it was not.
refused_beneath(answer) if {
	some mine in answer.by
	mine.by == own
	some other in answer.by
	other.layer < mine.layer
	other.decision.allow == false
	not lacking(other)
}

# Whether an answer wants facts it was not told.
lacking(other) if count(other.decision.missing) > 0
