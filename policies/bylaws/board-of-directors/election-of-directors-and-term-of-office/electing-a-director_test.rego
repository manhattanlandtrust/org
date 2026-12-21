# The examples of Electing a Director, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["electing-a-director_test"]

import data.handbook.mlt.policies["electing-a-director"] as policy
import data.org.fairgarden.meetings.policies.elections as standard
import rego.v1

# Example: Nominated, and elected with 7 of 11 votes by secret ballot
# The candidate may be a Director, the Nominations Committee nominated the
# candidate, a quorum of the Member Gardens is present,
# the vote was by secret written ballot, the number of votes for the candidate
# is 7 (63.6%), and the number of votes cast is 11.
# The answer should be yes.

# METADATA
# title: "Nominated, and elected with 7 of 11 votes by secret ballot"
# custom:
#   example:
#     id: "elected"
#     title: "Nominated, and elected with 7 of 11 votes by secret ballot"
#     facts:
#       "candidate-may-serve": true
#       nominated: true
#       "quorum-present": true
#       "secret-ballot": true
#       "candidate-votes": 7
#       "votes-cast": 11
#     expect: {allow: true}
test_elected if {
	answer := policy.decision with input as {"facts": {
		"candidate-may-serve": true,
		"nominated": true,
		"quorum-present": true,
		"secret-ballot": true,
		"candidate-votes": 7,
		"votes-cast": 11,
	}}
	answer.allow == true
}

# Example: Elected by a show of hands
# The candidate may be a Director, the Nominations Committee nominated the
# candidate, a quorum of the Member Gardens is present,
# the vote was not by secret written ballot, the number of votes for the
# candidate is 7 (63.6%), and the number of votes cast is 11.
# The answer should be no, because of (d).

# METADATA
# title: "Elected by a show of hands"
# custom:
#   example:
#     id: "show-of-hands"
#     title: "Elected by a show of hands"
#     facts:
#       "candidate-may-serve": true
#       nominated: true
#       "quorum-present": true
#       "secret-ballot": false
#       "candidate-votes": 7
#       "votes-cast": 11
#     expect: {allow: false, because: ["secret"]}
test_show_of_hands if {
	answer := policy.decision with input as {"facts": {
		"candidate-may-serve": true,
		"nominated": true,
		"quorum-present": true,
		"secret-ballot": false,
		"candidate-votes": 7,
		"votes-cast": 11,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"secret"}
}

# Example: Five of ten votes
# The candidate may be a Director, the Nominations Committee nominated the
# candidate, a quorum of the Member Gardens is present,
# the vote was by secret written ballot, the number of votes for the candidate
# is 5 (50%), and the number of votes cast is 10.
# The answer should be no, because of (e).

# METADATA
# title: "Five of ten votes"
# custom:
#   example:
#     id: "half"
#     title: "Five of ten votes"
#     facts:
#       "candidate-may-serve": true
#       nominated: true
#       "quorum-present": true
#       "secret-ballot": true
#       "candidate-votes": 5
#       "votes-cast": 10
#     expect: {allow: false, because: ["majority"]}
test_half if {
	answer := policy.decision with input as {"facts": {
		"candidate-may-serve": true,
		"nominated": true,
		"quorum-present": true,
		"secret-ballot": true,
		"candidate-votes": 5,
		"votes-cast": 10,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# Example: Nominated from the floor, not by the committee
# The candidate may be a Director, the Nominations Committee did not nominate
# the candidate, a quorum of the Member Gardens is present,
# the vote was by secret written ballot, the number of votes for the candidate
# is 9 (81.8%), and the number of votes cast is 11.
# The answer should be no, because of (b).

# METADATA
# title: "Nominated from the floor, not by the committee"
# custom:
#   example:
#     id: "from-the-floor"
#     title: "Nominated from the floor, not by the committee"
#     facts:
#       "candidate-may-serve": true
#       nominated: false
#       "quorum-present": true
#       "secret-ballot": true
#       "candidate-votes": 9
#       "votes-cast": 11
#     expect: {allow: false, because: ["nominated"]}
test_from_the_floor if {
	answer := policy.decision with input as {"facts": {
		"candidate-may-serve": true,
		"nominated": false,
		"quorum-present": true,
		"secret-ballot": true,
		"candidate-votes": 9,
		"votes-cast": 11,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"nominated"}
}

# What it allows in "Nominated, and elected with 7 of 11 votes by secret
# ballot", nothing these documents follow refuses outright in the standard
# it answers.
test_elected_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"candidate-may-serve": true,
		"nominated": true,
		"quorum-present": true,
		"secret-ballot": true,
		"candidate-votes": 7,
		"votes-cast": 11,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["electing-a-director"].decision`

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
