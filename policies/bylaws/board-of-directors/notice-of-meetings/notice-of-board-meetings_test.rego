# The examples of Notice of a Board meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["notice-of-board-meetings_test"]

import data.handbook.mlt.policies["notice-of-board-meetings"] as policy
import data.org.fairgarden.meetings.policies["board-notice"] as standard
import rego.v1

# Example: A special meeting with three days’ notice and an agenda
# It is not a regular meeting the Board fixed, it is the annual meeting
# or a special meeting, it is not a special meeting
# that must be held within 48 hours, the time between notice
# and the meeting is 72 hours, an agenda of what is to be decided went with the
# notice, and not every Director waived notice.
# The answer should be yes.

# METADATA
# title: "A special meeting with three days’ notice and an agenda"
# custom:
#   example:
#     id: "all-well"
#     title: "A special meeting with three days’ notice and an agenda"
#     facts:
#       "fixed-by-the-board": false
#       "notice-hours": 72
#       "agenda-sent": true
#       waived: false
#       "regular-meeting": false
#       "must-be-held-sooner": false
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"fixed-by-the-board": false,
		"regular-meeting": false,
		"must-be-held-sooner": false,
		"notice-hours": 72,
		"agenda-sent": true,
		"waived": false,
	}}
	answer.allow == true
}

# Example: Called the same morning
# It is not a regular meeting the Board fixed, it is the annual meeting
# or a special meeting, it is not a special meeting
# that must be held within 48 hours, the time between notice
# and the meeting is 12 hours, an agenda of what is to be decided went with the
# notice, and not every Director waived notice.
# The answer should be no, because of (a).

# METADATA
# title: "Called the same morning"
# custom:
#   example:
#     id: "not-notice"
#     title: "Called the same morning"
#     facts:
#       "fixed-by-the-board": false
#       "notice-hours": 12
#       "agenda-sent": true
#       waived: false
#       "regular-meeting": false
#       "must-be-held-sooner": false
#     expect: {allow: false, because: ["notice"]}
test_not_notice if {
	answer := policy.decision with input as {"facts": {
		"fixed-by-the-board": false,
		"regular-meeting": false,
		"must-be-held-sooner": false,
		"notice-hours": 12,
		"agenda-sent": true,
		"waived": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notice"}
}

# Example: Notice with no agenda
# It is not a regular meeting the Board fixed, it is the annual meeting
# or a special meeting, it is not a special meeting
# that must be held within 48 hours, the time between notice
# and the meeting is 72 hours, no agenda went with the notice,
# and not every Director waived notice.
# The answer should be no, because of (b).

# METADATA
# title: "Notice with no agenda"
# custom:
#   example:
#     id: "not-agenda"
#     title: "Notice with no agenda"
#     facts:
#       "fixed-by-the-board": false
#       "notice-hours": 72
#       "agenda-sent": false
#       waived: false
#       "regular-meeting": false
#       "must-be-held-sooner": false
#     expect: {allow: false, because: ["agenda"]}
test_not_agenda if {
	answer := policy.decision with input as {"facts": {
		"fixed-by-the-board": false,
		"regular-meeting": false,
		"must-be-held-sooner": false,
		"notice-hours": 72,
		"agenda-sent": false,
		"waived": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"agenda"}
}

# Example: A special meeting that must be held tonight,
# called by phone with an agenda
# It is not a regular meeting the Board fixed, it is the annual meeting
# or a special meeting, it is a special meeting on matters needing prompt
# action, which must be held within 48 hours, the time between notice
# and the meeting is 6 hours, an agenda of what is to be decided went with the
# notice, and not every Director waived notice.
# The answer should be yes.

# METADATA
# title: "A special meeting that must be held tonight, called by phone with an agenda"
# custom:
#   example:
#     id: "emergency"
#     title: "A special meeting that must be held tonight,
#       called by phone with an agenda"
#     facts:
#       "fixed-by-the-board": false
#       "regular-meeting": false
#       "must-be-held-sooner": true
#       "notice-hours": 6
#       "agenda-sent": true
#       waived: false
#     expect: {allow: true}
test_emergency if {
	answer := policy.decision with input as {"facts": {
		"fixed-by-the-board": false,
		"regular-meeting": false,
		"must-be-held-sooner": true,
		"notice-hours": 6,
		"agenda-sent": true,
		"waived": false,
	}}
	answer.allow == true
}

# Example: A regular meeting the Board did not fix, with notice and no agenda
# It is not a regular meeting the Board fixed, it is a regular meeting,
# it is not a special meeting that must be held within 48 hours,
# the time between notice and the meeting is 72 hours,
# no agenda went with the notice, and not every Director waived notice.
# The answer should be yes.

# METADATA
# title: "A regular meeting the Board did not fix, with notice and no agenda"
# custom:
#   example:
#     id: "regular"
#     title: "A regular meeting the Board did not fix,
#       with notice and no agenda"
#     facts:
#       "fixed-by-the-board": false
#       "regular-meeting": true
#       "must-be-held-sooner": false
#       "notice-hours": 72
#       "agenda-sent": false
#       waived: false
#     expect: {allow: true}
test_regular if {
	answer := policy.decision with input as {"facts": {
		"fixed-by-the-board": false,
		"regular-meeting": true,
		"must-be-held-sooner": false,
		"notice-hours": 72,
		"agenda-sent": false,
		"waived": false,
	}}
	answer.allow == true
}

# What it allows in "A special meeting with three days’ notice and an agenda",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"fixed-by-the-board": false,
		"regular-meeting": false,
		"must-be-held-sooner": false,
		"notice-hours": 72,
		"agenda-sent": true,
		"waived": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A special meeting that must be held tonight,
# called by phone with an agenda", nothing these documents follow refuses
# outright in the standard it answers.
test_emergency_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"fixed-by-the-board": false,
		"regular-meeting": false,
		"must-be-held-sooner": true,
		"notice-hours": 6,
		"agenda-sent": true,
		"waived": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A regular meeting the Board did not fix,
# with notice and no agenda", nothing these documents follow refuses outright in
# the standard it answers.
test_regular_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"fixed-by-the-board": false,
		"regular-meeting": true,
		"must-be-held-sooner": false,
		"notice-hours": 72,
		"agenda-sent": false,
		"waived": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["notice-of-board-meetings"].decision`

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
