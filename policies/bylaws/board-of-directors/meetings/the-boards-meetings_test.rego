# The examples of The Board’s meetings, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-boards-meetings_test"]

import data.handbook.mlt.policies["the-boards-meetings"] as policy
import data.org.fairgarden.meetings.policies["board-meetings"] as standard
import rego.v1

# Example: Six regular meetings, the annual one five weeks before the year ends
# The number of regular meetings in the year, evenly spaced is 6,
# the time between its annual meeting and the end of the fiscal year is 35 days,
# and its annual meeting comes after the Annual Membership Meeting.
# The answer should be yes.

# METADATA
# title: "Six regular meetings, the annual one five weeks before the year ends"
# custom:
#   example:
#     id: "all-well"
#     title: "Six regular meetings, the annual one five weeks before the
#       year ends"
#     facts:
#       "regular-meetings": 6
#       "days-before-year-end": 35
#       "after-the-members": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"regular-meetings": 6,
		"days-before-year-end": 35,
		"after-the-members": true,
	}}
	answer.allow == true
}

# Example: Four meetings in the year
# The number of regular meetings in the year, evenly spaced is 4,
# the time between its annual meeting and the end of the fiscal year is 35 days,
# and its annual meeting comes after the Annual Membership Meeting.
# The answer should be no, because of (a).

# METADATA
# title: "Four meetings in the year"
# custom:
#   example:
#     id: "not-six"
#     title: "Four meetings in the year"
#     facts:
#       "regular-meetings": 4
#       "days-before-year-end": 35
#       "after-the-members": true
#     expect: {allow: false, because: ["six"]}
test_not_six if {
	answer := policy.decision with input as {"facts": {
		"regular-meetings": 4,
		"days-before-year-end": 35,
		"after-the-members": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"six"}
}

# Example: The annual meeting ten days before the year ends
# The number of regular meetings in the year, evenly spaced is 6,
# the time between its annual meeting and the end of the fiscal year is 10 days,
# and its annual meeting comes after the Annual Membership Meeting.
# The answer should be no, because of (b).

# METADATA
# title: "The annual meeting ten days before the year ends"
# custom:
#   example:
#     id: "not-window"
#     title: "The annual meeting ten days before the year ends"
#     facts:
#       "regular-meetings": 6
#       "days-before-year-end": 10
#       "after-the-members": true
#     expect: {allow: false, because: ["window"]}
test_not_window if {
	answer := policy.decision with input as {"facts": {
		"regular-meetings": 6,
		"days-before-year-end": 10,
		"after-the-members": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"window"}
}

# Example: The Board meets before the Members
# The number of regular meetings in the year, evenly spaced is 6,
# the time between its annual meeting and the end of the fiscal year is 35 days,
# and its annual meeting comes before the Annual Membership Meeting.
# The answer should be no, because of (c).

# METADATA
# title: "The Board meets before the Members"
# custom:
#   example:
#     id: "not-after"
#     title: "The Board meets before the Members"
#     facts:
#       "regular-meetings": 6
#       "days-before-year-end": 35
#       "after-the-members": false
#     expect: {allow: false, because: ["after"]}
test_not_after if {
	answer := policy.decision with input as {"facts": {
		"regular-meetings": 6,
		"days-before-year-end": 35,
		"after-the-members": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"after"}
}

# What it allows in "Six regular meetings, the annual one five weeks before the
# year ends", nothing these documents follow refuses outright in the standard
# it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"regular-meetings": 6,
		"days-before-year-end": 35,
		"after-the-members": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["the-boards-meetings"].decision`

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
