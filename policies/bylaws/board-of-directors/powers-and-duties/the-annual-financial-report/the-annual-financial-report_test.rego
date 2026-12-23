# The examples of The annual financial report, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-annual-financial-report_test"]

import data.handbook.mlt.policies["the-annual-financial-report"] as policy
import data.org.fairgarden.finances.policies["annual-report"] as standard
import rego.v1

# Example: Certified by an accountant, covering a year
# that ended two months before
# The President and Treasurer, or a majority of the Directors, verified it,
# or an accountant certified it, it was presented at the Board’s annual meeting
# and the Annual Membership Meeting, it shows the assets and liabilities,
# how they changed, the revenues, and the expenses, both general and restricted,
# and the time between the end of the twelve months it covers
# and the meeting is 2 months.
# The answer should be yes.

# METADATA
# title: "Certified by an accountant, covering a year that ended two months before"
# custom:
#   example:
#     id: "all-well"
#     title: "Certified by an accountant, covering a year
#       that ended two months before"
#     facts:
#       "verified-or-certified": true
#       "presented-at-annual-meetings": true
#       complete: true
#       "months-since-period-end": 2
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"verified-or-certified": true,
		"presented-at-annual-meetings": true,
		"complete": true,
		"months-since-period-end": 2,
	}}
	answer.allow == true
}

# Example: Covering a year that ended six months before
# The President and Treasurer, or a majority of the Directors, verified it,
# or an accountant certified it, it was presented at the Board’s annual meeting
# and the Annual Membership Meeting, it shows the assets and liabilities,
# how they changed, the revenues, and the expenses, both general and restricted,
# and the time between the end of the twelve months it covers
# and the meeting is 6 months.
# The answer should be yes.

# METADATA
# title: "Covering a year that ended six months before"
# custom:
#   example:
#     id: "six-months"
#     title: "Covering a year that ended six months before"
#     facts:
#       "verified-or-certified": true
#       "presented-at-annual-meetings": true
#       complete: true
#       "months-since-period-end": 6
#     expect: {allow: true}
test_six_months if {
	answer := policy.decision with input as {"facts": {
		"verified-or-certified": true,
		"presented-at-annual-meetings": true,
		"complete": true,
		"months-since-period-end": 6,
	}}
	answer.allow == true
}

# Example: Nobody signed off on it
# Nobody verified or certified it, it was presented at the Board’s annual
# meeting and the Annual Membership Meeting, it shows the assets
# and liabilities, how they changed, the revenues, and the expenses,
# both general and restricted, and the time between the end of the twelve months
# it covers and the meeting is 2 months.
# The answer should be no, because of (a).

# METADATA
# title: "Nobody signed off on it"
# custom:
#   example:
#     id: "not-verified"
#     title: "Nobody signed off on it"
#     facts:
#       "verified-or-certified": false
#       "presented-at-annual-meetings": true
#       complete: true
#       "months-since-period-end": 2
#     expect: {allow: false, because: ["verified"]}
test_not_verified if {
	answer := policy.decision with input as {"facts": {
		"verified-or-certified": false,
		"presented-at-annual-meetings": true,
		"complete": true,
		"months-since-period-end": 2,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"verified"}
}

# Example: Only shown to the Board
# The President and Treasurer, or a majority of the Directors, verified it,
# or an accountant certified it, it was not presented at both annual meetings,
# it shows the assets and liabilities, how they changed, the revenues,
# and the expenses, both general and restricted, and the time between the end of
# the twelve months it covers and the meeting is 2 months.
# The answer should be no, because of (b).

# METADATA
# title: "Only shown to the Board"
# custom:
#   example:
#     id: "not-presented"
#     title: "Only shown to the Board"
#     facts:
#       "verified-or-certified": true
#       "presented-at-annual-meetings": false
#       complete: true
#       "months-since-period-end": 2
#     expect: {allow: false, because: ["presented"]}
test_not_presented if {
	answer := policy.decision with input as {"facts": {
		"verified-or-certified": true,
		"presented-at-annual-meetings": false,
		"complete": true,
		"months-since-period-end": 2,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"presented"}
}

# Example: It leaves out the restricted funds
# The President and Treasurer, or a majority of the Directors, verified it,
# or an accountant certified it, it was presented at the Board’s annual meeting
# and the Annual Membership Meeting, something it has to show is missing,
# and the time between the end of the twelve months it covers
# and the meeting is 2 months.
# The answer should be no, because of (c).

# METADATA
# title: "It leaves out the restricted funds"
# custom:
#   example:
#     id: "not-complete"
#     title: "It leaves out the restricted funds"
#     facts:
#       "verified-or-certified": true
#       "presented-at-annual-meetings": true
#       complete: false
#       "months-since-period-end": 2
#     expect: {allow: false, because: ["complete"]}
test_not_complete if {
	answer := policy.decision with input as {"facts": {
		"verified-or-certified": true,
		"presented-at-annual-meetings": true,
		"complete": false,
		"months-since-period-end": 2,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"complete"}
}

# Example: It covers a year that ended nine months before
# The President and Treasurer, or a majority of the Directors, verified it,
# or an accountant certified it, it was presented at the Board’s annual meeting
# and the Annual Membership Meeting, it shows the assets and liabilities,
# how they changed, the revenues, and the expenses, both general and restricted,
# and the time between the end of the twelve months it covers
# and the meeting is 9 months.
# The answer should be no, because of (d).

# METADATA
# title: "It covers a year that ended nine months before"
# custom:
#   example:
#     id: "not-recent"
#     title: "It covers a year that ended nine months before"
#     facts:
#       "verified-or-certified": true
#       "presented-at-annual-meetings": true
#       complete: true
#       "months-since-period-end": 9
#     expect: {allow: false, because: ["recent"]}
test_not_recent if {
	answer := policy.decision with input as {"facts": {
		"verified-or-certified": true,
		"presented-at-annual-meetings": true,
		"complete": true,
		"months-since-period-end": 9,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"recent"}
}

# What it allows in "Certified by an accountant, covering a year
# that ended two months before", nothing these documents follow refuses outright
# in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"verified-or-certified": true,
		"presented-at-annual-meetings": true,
		"complete": true,
		"months-since-period-end": 2,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Covering a year that ended six months before",
# nothing these documents follow refuses outright in the standard it answers.
test_six_months_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"verified-or-certified": true,
		"presented-at-annual-meetings": true,
		"complete": true,
		"months-since-period-end": 6,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["the-annual-financial-report"].decision`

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
