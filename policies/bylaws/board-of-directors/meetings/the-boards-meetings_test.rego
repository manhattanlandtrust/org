# The examples of The Board’s meetings, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-boards-meetings_test"]

import data.handbook.mlt.policies["the-boards-meetings"] as policy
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
