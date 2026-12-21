# The examples of The Annual Membership Meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-annual-membership-meeting_test"]

import data.handbook.mlt.policies["the-annual-membership-meeting"] as policy
import data.org.fairgarden.meetings.policies["annual-meeting"] as standard
import rego.v1

# Example: Held six weeks before the year ends, before the Board’s
# The time between the meeting and the end of the fiscal year is 40 days
# and it comes before the Board’s annual meeting.
# The answer should be yes.

# METADATA
# title: "Held six weeks before the year ends, before the Board’s"
# custom:
#   example:
#     id: "all-well"
#     title: "Held six weeks before the year ends, before the Board’s"
#     facts: {"days-before-year-end": 40, "before-the-board": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"days-before-year-end": 40, "before-the-board": true}}
	answer.allow == true
}

# Example: Held three months before the year ends
# The time between the meeting and the end of the fiscal year is 90 days
# and it comes before the Board’s annual meeting.
# The answer should be no, because of (a).

# METADATA
# title: "Held three months before the year ends"
# custom:
#   example:
#     id: "not-not-too-early"
#     title: "Held three months before the year ends"
#     facts: {"days-before-year-end": 90, "before-the-board": true}
#     expect: {allow: false, because: ["not-too-early"]}
test_not_not_too_early if {
	answer := policy.decision with input as {"facts": {"days-before-year-end": 90, "before-the-board": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-too-early"}
}

# Example: Held ten days before the year ends
# The time between the meeting and the end of the fiscal year is 10 days
# and it comes before the Board’s annual meeting.
# The answer should be no, because of (b).

# METADATA
# title: "Held ten days before the year ends"
# custom:
#   example:
#     id: "not-not-too-late"
#     title: "Held ten days before the year ends"
#     facts: {"days-before-year-end": 10, "before-the-board": true}
#     expect: {allow: false, because: ["not-too-late"]}
test_not_not_too_late if {
	answer := policy.decision with input as {"facts": {"days-before-year-end": 10, "before-the-board": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-too-late"}
}

# Example: Held after the Board’s annual meeting
# The time between the meeting and the end of the fiscal year is 40 days
# and it comes after the Board’s annual meeting.
# The answer should be no, because of (c).

# METADATA
# title: "Held after the Board’s annual meeting"
# custom:
#   example:
#     id: "not-first"
#     title: "Held after the Board’s annual meeting"
#     facts: {"days-before-year-end": 40, "before-the-board": false}
#     expect: {allow: false, because: ["first"]}
test_not_first if {
	answer := policy.decision with input as {"facts": {"days-before-year-end": 40, "before-the-board": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"first"}
}

# What it allows in "Held six weeks before the year ends, before the Board’s",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"days-before-year-end": 40,
		"before-the-board": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["the-annual-membership-meeting"].decision`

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
