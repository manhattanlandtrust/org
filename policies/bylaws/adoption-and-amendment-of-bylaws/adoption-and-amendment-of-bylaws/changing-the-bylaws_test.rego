# The examples of Changing the bylaws, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["changing-the-bylaws_test"]

import data.handbook.mlt.policies["changing-the-bylaws"] as policy
import data.org.fairgarden.procedure.policies["amending-the-bylaws"] as standard
import rego.v1

# Example: Sent out in good time, and everyone agrees
# The time every member had the change, word for word,
# before the meeting is 17 days, the number of votes for the motion is 12
# (100%), the number of votes cast is 12, a quorum of the Member Gardens is
# present, and the number of Member Gardens that make a quorum is 1.
# The answer should be yes.

# METADATA
# title: "Sent out in good time, and everyone agrees"
# custom:
#   example:
#     id: "everyone-agrees"
#     title: "Sent out in good time, and everyone agrees"
#     facts:
#       "change-notice": 17
#       "votes-for": 12
#       "votes-cast": 12
#       "quorum-present": true
#       "quorum-votes": 1
#     expect: {allow: true}
test_everyone_agrees if {
	answer := policy.decision with input as {"facts": {
		"change-notice": 17,
		"votes-for": 12,
		"votes-cast": 12,
		"quorum-present": true,
		"quorum-votes": 1,
	}}
	answer.allow == true
}

# Example: Sent out exactly 10 days ahead
# The time every member had the change, word for word,
# before the meeting is 10 days, the number of votes for the motion is 12
# (100%), the number of votes cast is 12, a quorum of the Member Gardens is
# present, and the number of Member Gardens that make a quorum is 1.
# The answer should be yes.

# METADATA
# title: "Sent out exactly 10 days ahead"
# custom:
#   example:
#     id: "on-the-day"
#     title: "Sent out exactly 10 days ahead"
#     facts:
#       "change-notice": 10
#       "votes-for": 12
#       "votes-cast": 12
#       "quorum-present": true
#       "quorum-votes": 1
#     expect: {allow: true}
test_on_the_day if {
	answer := policy.decision with input as {"facts": {
		"change-notice": 10,
		"votes-for": 12,
		"votes-cast": 12,
		"quorum-present": true,
		"quorum-votes": 1,
	}}
	answer.allow == true
}

# Example: Sent out a day too late
# The time every member had the change, word for word,
# before the meeting is 9 days, the number of votes for the motion is 12 (100%),
# the number of votes cast is 12, a quorum of the Member Gardens is present,
# and the number of Member Gardens that make a quorum is 1.
# The answer should be no, because of (a).

# METADATA
# title: "Sent out a day too late"
# custom:
#   example:
#     id: "a-day-late"
#     title: "Sent out a day too late"
#     facts:
#       "change-notice": 9
#       "votes-for": 12
#       "votes-cast": 12
#       "quorum-present": true
#       "quorum-votes": 1
#     expect: {allow: false, because: ["notice"]}
test_a_day_late if {
	answer := policy.decision with input as {"facts": {
		"change-notice": 9,
		"votes-for": 12,
		"votes-cast": 12,
		"quorum-present": true,
		"quorum-votes": 1,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notice"}
}

# Example: 8 of 12 vote for it
# The time every member had the change, word for word,
# before the meeting is 17 days, the number of votes for the motion is 8
# (66.7%), the number of votes cast is 12, a quorum of the Member Gardens is
# present, and the number of Member Gardens that make a quorum is 1.
# The answer should be yes.

# METADATA
# title: "8 of 12 vote for it"
# custom:
#   example:
#     id: "just-enough"
#     title: "8 of 12 vote for it"
#     facts:
#       "change-notice": 17
#       "votes-for": 8
#       "votes-cast": 12
#       "quorum-present": true
#       "quorum-votes": 1
#     expect: {allow: true}
test_just_enough if {
	answer := policy.decision with input as {"facts": {
		"change-notice": 17,
		"votes-for": 8,
		"votes-cast": 12,
		"quorum-present": true,
		"quorum-votes": 1,
	}}
	answer.allow == true
}

# Example: 7 of 12 vote for it
# The time every member had the change, word for word,
# before the meeting is 17 days, the number of votes for the motion is 7
# (58.3%), the number of votes cast is 12, a quorum of the Member Gardens is
# present, and the number of Member Gardens that make a quorum is 1.
# The answer should be no, because of (b).

# METADATA
# title: "7 of 12 vote for it"
# custom:
#   example:
#     id: "not-enough"
#     title: "7 of 12 vote for it"
#     facts:
#       "change-notice": 17
#       "votes-for": 7
#       "votes-cast": 12
#       "quorum-present": true
#       "quorum-votes": 1
#     expect: {allow: false, because: ["votes"]}
test_not_enough if {
	answer := policy.decision with input as {"facts": {
		"change-notice": 17,
		"votes-for": 7,
		"votes-cast": 12,
		"quorum-present": true,
		"quorum-votes": 1,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"votes"}
}

# Example: Decided at a meeting without a quorum
# The time every member had the change, word for word,
# before the meeting is 30 days, the number of votes for the motion is 12
# (100%), the number of votes cast is 12, there is no quorum of the Member
# Gardens, and the number of Member Gardens that make a quorum is 7.
# The answer should be no, because of (c).

# METADATA
# title: "Decided at a meeting without a quorum"
# custom:
#   example:
#     id: "without-a-quorum"
#     title: "Decided at a meeting without a quorum"
#     facts:
#       "change-notice": 30
#       "votes-for": 12
#       "votes-cast": 12
#       "quorum-present": false
#       "quorum-votes": 7
#     expect: {allow: false, because: ["at-a-quorate-meeting"]}
test_without_a_quorum if {
	answer := policy.decision with input as {"facts": {
		"change-notice": 30,
		"votes-for": 12,
		"votes-cast": 12,
		"quorum-present": false,
		"quorum-votes": 7,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"at-a-quorate-meeting"}
}

# Example: Six for and none against, where seven make a quorum
# The time every member had the change, word for word,
# before the meeting is 30 days, the number of votes for the motion is 6 (100%),
# the number of votes cast is 6, a quorum of the Member Gardens is present,
# and the number of Member Gardens that make a quorum is 7.
# The answer should be no, because of (d).

# METADATA
# title: "Six for and none against, where seven make a quorum"
# custom:
#   example:
#     id: "fewer-than-a-quorum"
#     title: "Six for and none against, where seven make a quorum"
#     facts:
#       "change-notice": 30
#       "votes-for": 6
#       "votes-cast": 6
#       "quorum-present": true
#       "quorum-votes": 7
#     expect: {allow: false, because: ["votes-make-a-quorum"]}
test_fewer_than_a_quorum if {
	answer := policy.decision with input as {"facts": {
		"change-notice": 30,
		"votes-for": 6,
		"votes-cast": 6,
		"quorum-present": true,
		"quorum-votes": 7,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"votes-make-a-quorum"}
}

# What it allows in "Sent out in good time, and everyone agrees",
# nothing these documents follow refuses outright in the standard it answers.
test_everyone_agrees_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"change-notice": 17,
		"votes-for": 12,
		"votes-cast": 12,
		"quorum-present": true,
		"quorum-votes": 1,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Sent out exactly 10 days ahead",
# nothing these documents follow refuses outright in the standard it answers.
test_on_the_day_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"change-notice": 10,
		"votes-for": 12,
		"votes-cast": 12,
		"quorum-present": true,
		"quorum-votes": 1,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "8 of 12 vote for it", nothing these documents follow
# refuses outright in the standard it answers.
test_just_enough_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"change-notice": 17,
		"votes-for": 8,
		"votes-cast": 12,
		"quorum-present": true,
		"quorum-votes": 1,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["changing-the-bylaws"].decision`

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
