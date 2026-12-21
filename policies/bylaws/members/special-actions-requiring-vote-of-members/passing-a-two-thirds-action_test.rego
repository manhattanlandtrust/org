# The examples of Passing an action that takes two-thirds, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["passing-a-two-thirds-action_test"]

import data.handbook.mlt.policies["passing-a-two-thirds-action"] as policy
import data.org.fairgarden.meetings.policies.supermajority as standard
import rego.v1

# Example: Eight of eleven votes cast, where seven make a quorum
# A quorum of the Member Gardens is present, the number of votes for it is 8
# (72.7%), the number of votes cast, blank votes and abstentions left out is 11,
# and the number of Member Gardens that make a quorum is 7.
# The answer should be yes.

# METADATA
# title: "Eight of eleven votes cast, where seven make a quorum"
# custom:
#   example:
#     id: "eight-of-eleven"
#     title: "Eight of eleven votes cast, where seven make a quorum"
#     facts:
#       "quorum-present": true
#       "votes-for": 8
#       "votes-cast": 11
#       "quorum-votes": 7
#     expect: {allow: true}
test_eight_of_eleven if {
	answer := policy.decision with input as {"facts": {
		"quorum-present": true,
		"votes-for": 8,
		"votes-cast": 11,
		"quorum-votes": 7,
	}}
	answer.allow == true
}

# Example: Seven of eleven votes cast
# A quorum of the Member Gardens is present, the number of votes for it is 7
# (63.6%), the number of votes cast, blank votes and abstentions left out is 11,
# and the number of Member Gardens that make a quorum is 7.
# The answer should be no, because of (b).

# METADATA
# title: "Seven of eleven votes cast"
# custom:
#   example:
#     id: "just-short"
#     title: "Seven of eleven votes cast"
#     facts:
#       "quorum-present": true
#       "votes-for": 7
#       "votes-cast": 11
#       "quorum-votes": 7
#     expect: {allow: false, because: ["two-thirds"]}
test_just_short if {
	answer := policy.decision with input as {"facts": {
		"quorum-present": true,
		"votes-for": 7,
		"votes-cast": 11,
		"quorum-votes": 7,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-thirds"}
}

# Example: Six of seven votes cast, where seven make a quorum
# A quorum of the Member Gardens is present, the number of votes for it is 6
# (85.7%), the number of votes cast, blank votes and abstentions left out is 7,
# and the number of Member Gardens that make a quorum is 7.
# The answer should be no, because of (c).

# METADATA
# title: "Six of seven votes cast, where seven make a quorum"
# custom:
#   example:
#     id: "too-few-for-a-quorum"
#     title: "Six of seven votes cast, where seven make a quorum"
#     facts:
#       "quorum-present": true
#       "votes-for": 6
#       "votes-cast": 7
#       "quorum-votes": 7
#     expect: {allow: false, because: ["enough-votes"]}
test_too_few_for_a_quorum if {
	answer := policy.decision with input as {"facts": {
		"quorum-present": true,
		"votes-for": 6,
		"votes-cast": 7,
		"quorum-votes": 7,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"enough-votes"}
}

# Example: Decided at a meeting without a quorum
# There is no quorum of the Member Gardens, the number of votes for it is 9
# (100%), the number of votes cast, blank votes and abstentions left out is 9,
# and the number of Member Gardens that make a quorum is 7.
# The answer should be no, because of (a).

# METADATA
# title: "Decided at a meeting without a quorum"
# custom:
#   example:
#     id: "no-quorum"
#     title: "Decided at a meeting without a quorum"
#     facts:
#       "quorum-present": false
#       "votes-for": 9
#       "votes-cast": 9
#       "quorum-votes": 7
#     expect: {allow: false, because: ["quorum"]}
test_no_quorum if {
	answer := policy.decision with input as {"facts": {
		"quorum-present": false,
		"votes-for": 9,
		"votes-cast": 9,
		"quorum-votes": 7,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"quorum"}
}

# What it allows in "Eight of eleven votes cast, where seven make a quorum",
# nothing these documents follow refuses outright in the standard it answers.
test_eight_of_eleven_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"quorum-present": true,
		"votes-for": 8,
		"votes-cast": 11,
		"quorum-votes": 7,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["passing-a-two-thirds-action"].decision`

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
