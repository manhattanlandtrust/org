# The examples of Notice of a meeting of the Members, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["notice-of-members-meetings_test"]

import data.handbook.mlt.policies["notice-of-members-meetings"] as policy
import data.org.fairgarden.meetings.policies.notice as standard
import rego.v1

# Example: The Annual Meeting, with notice and the nominees sent 30 days ahead
# The time between the written notice and the meeting is 30 days,
# it is the Annual Meeting, the notice lists those nominated for the Board of
# Directors, it is not a special meeting, and the notice does not say why the
# meeting was called or who called it.
# The answer should be yes.

# METADATA
# title: "The Annual Meeting, with notice and the nominees sent 30 days ahead"
# custom:
#   example:
#     id: "annual-on-time"
#     title: "The Annual Meeting, with notice and the nominees sent 30
#       days ahead"
#     facts:
#       "notice-days": 30
#       "annual-meeting": true
#       "nominees-listed": true
#       "special-meeting": false
#       "purpose-stated": false
#     expect: {allow: true}
test_annual_on_time if {
	answer := policy.decision with input as {"facts": {
		"notice-days": 30,
		"annual-meeting": true,
		"nominees-listed": true,
		"special-meeting": false,
		"purpose-stated": false,
	}}
	answer.allow == true
}

# Example: A special meeting called by two Directors,
# with 10 days’ notice saying why
# The time between the written notice and the meeting is 10 days,
# it is not the Annual Meeting, the notice does not list those nominated for the
# Board of Directors, it is a special meeting, and the notice says why the
# meeting was called and who called it.
# The answer should be yes.

# METADATA
# title: "A special meeting called by two Directors, with 10 days’ notice saying why"
# custom:
#   example:
#     id: "special-with-purpose"
#     title: "A special meeting called by two Directors,
#       with 10 days’ notice saying why"
#     facts:
#       "notice-days": 10
#       "annual-meeting": false
#       "nominees-listed": false
#       "special-meeting": true
#       "purpose-stated": true
#     expect: {allow: true}
test_special_with_purpose if {
	answer := policy.decision with input as {"facts": {
		"notice-days": 10,
		"annual-meeting": false,
		"nominees-listed": false,
		"special-meeting": true,
		"purpose-stated": true,
	}}
	answer.allow == true
}

# Example: A regular meeting with a week’s notice
# The time between the written notice and the meeting is 7 days,
# it is not the Annual Meeting, the notice does not list those nominated for the
# Board of Directors, it is not a special meeting,
# and the notice does not say why the meeting was called or who called it.
# The answer should be no, because of (a).

# METADATA
# title: "A regular meeting with a week’s notice"
# custom:
#   example:
#     id: "a-week-ahead"
#     title: "A regular meeting with a week’s notice"
#     facts:
#       "notice-days": 7
#       "annual-meeting": false
#       "nominees-listed": false
#       "special-meeting": false
#       "purpose-stated": false
#     expect: {allow: false, because: ["early-enough"]}
test_a_week_ahead if {
	answer := policy.decision with input as {"facts": {
		"notice-days": 7,
		"annual-meeting": false,
		"nominees-listed": false,
		"special-meeting": false,
		"purpose-stated": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"early-enough"}
}

# Example: Notice sent 60 days ahead
# The time between the written notice and the meeting is 60 days,
# it is not the Annual Meeting, the notice does not list those nominated for the
# Board of Directors, it is not a special meeting,
# and the notice does not say why the meeting was called or who called it.
# The answer should be no, because of (b).

# METADATA
# title: "Notice sent 60 days ahead"
# custom:
#   example:
#     id: "two-months-ahead"
#     title: "Notice sent 60 days ahead"
#     facts:
#       "notice-days": 60
#       "annual-meeting": false
#       "nominees-listed": false
#       "special-meeting": false
#       "purpose-stated": false
#     expect: {allow: false, because: ["not-too-early"]}
test_two_months_ahead if {
	answer := policy.decision with input as {"facts": {
		"notice-days": 60,
		"annual-meeting": false,
		"nominees-listed": false,
		"special-meeting": false,
		"purpose-stated": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-too-early"}
}

# Example: The Annual Meeting, with no list of nominees in the notice
# The time between the written notice and the meeting is 20 days,
# it is the Annual Meeting, the notice does not list those nominated for the
# Board of Directors, it is not a special meeting,
# and the notice does not say why the meeting was called or who called it.
# The answer should be no, because of (c).

# METADATA
# title: "The Annual Meeting, with no list of nominees in the notice"
# custom:
#   example:
#     id: "no-nominees"
#     title: "The Annual Meeting, with no list of nominees in the notice"
#     facts:
#       "notice-days": 20
#       "annual-meeting": true
#       "nominees-listed": false
#       "special-meeting": false
#       "purpose-stated": false
#     expect: {allow: false, because: ["nominees"]}
test_no_nominees if {
	answer := policy.decision with input as {"facts": {
		"notice-days": 20,
		"annual-meeting": true,
		"nominees-listed": false,
		"special-meeting": false,
		"purpose-stated": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"nominees"}
}

# Example: A special meeting whose notice does not say why
# The time between the written notice and the meeting is 20 days,
# it is not the Annual Meeting, the notice does not list those nominated for the
# Board of Directors, it is a special meeting, and the notice does not say why
# the meeting was called or who called it.
# The answer should be no, because of (d).

# METADATA
# title: "A special meeting whose notice does not say why"
# custom:
#   example:
#     id: "special-without-purpose"
#     title: "A special meeting whose notice does not say why"
#     facts:
#       "notice-days": 20
#       "annual-meeting": false
#       "nominees-listed": false
#       "special-meeting": true
#       "purpose-stated": false
#     expect: {allow: false, because: ["why"]}
test_special_without_purpose if {
	answer := policy.decision with input as {"facts": {
		"notice-days": 20,
		"annual-meeting": false,
		"nominees-listed": false,
		"special-meeting": true,
		"purpose-stated": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"why"}
}

# What it allows in "The Annual Meeting, with notice
# and the nominees sent 30 days ahead", nothing these documents follow refuses
# outright in the standard it answers.
test_annual_on_time_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"notice-days": 30,
		"annual-meeting": true,
		"nominees-listed": true,
		"special-meeting": false,
		"purpose-stated": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A special meeting called by two Directors,
# with 10 days’ notice saying why", nothing these documents follow refuses
# outright in the standard it answers.
test_special_with_purpose_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"notice-days": 10,
		"annual-meeting": false,
		"nominees-listed": false,
		"special-meeting": true,
		"purpose-stated": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["notice-of-members-meetings"].decision`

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
