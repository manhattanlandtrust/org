# The examples of The annual budget, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["garden-annual-budget_test"]

import data.handbook.mlt.policies["garden-annual-budget"] as policy
import data.org.fairgarden.finances.policies.budget as standard
import rego.v1

# Example: Approved at the March meeting and sent before the date MLT set
# It covers MLT’s whole fiscal year, from May 1 to April 30,
# it has projected income, expenses by category, the surplus or deficit,
# and the reasons behind it, the garden approved it,
# by a vote at a meeting or its own way of deciding,
# and it went to MLT by the date in the garden’s financial controls.
# The answer should be yes.

# METADATA
# title: "Approved at the March meeting and sent before the date MLT set"
# custom:
#   example:
#     id: "in-march"
#     title: "Approved at the March meeting and sent before the date MLT set"
#     facts:
#       "covers-the-fiscal-year": true
#       "has-every-part": true
#       approved: true
#       "sent-by-due-date": true
#     expect: {allow: true}
test_in_march if {
	answer := policy.decision with input as {"facts": {
		"covers-the-fiscal-year": true,
		"has-every-part": true,
		"approved": true,
		"sent-by-due-date": true,
	}}
	answer.allow == true
}

# Example: Drawn up by the Treasurer, and never voted on
# It covers MLT’s whole fiscal year, from May 1 to April 30,
# it has projected income, expenses by category, the surplus or deficit,
# and the reasons behind it, the garden has not approved it,
# and it went to MLT by the date in the garden’s financial controls.
# The answer should be no, because of (c).

# METADATA
# title: "Drawn up by the Treasurer, and never voted on"
# custom:
#   example:
#     id: "not-voted"
#     title: "Drawn up by the Treasurer, and never voted on"
#     facts:
#       "covers-the-fiscal-year": true
#       "has-every-part": true
#       approved: false
#       "sent-by-due-date": true
#     expect: {allow: false, because: ["approved"]}
test_not_voted if {
	answer := policy.decision with input as {"facts": {
		"covers-the-fiscal-year": true,
		"has-every-part": true,
		"approved": false,
		"sent-by-due-date": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}

# Example: Sent in June
# It covers MLT’s whole fiscal year, from May 1 to April 30,
# it has projected income, expenses by category, the surplus or deficit,
# and the reasons behind it, the garden approved it,
# by a vote at a meeting or its own way of deciding,
# and it did not go to MLT by the date in the garden’s financial controls.
# The answer should be no, because of (d).

# METADATA
# title: "Sent in June"
# custom:
#   example:
#     id: "in-june"
#     title: "Sent in June"
#     facts:
#       "covers-the-fiscal-year": true
#       "has-every-part": true
#       approved: true
#       "sent-by-due-date": false
#     expect: {allow: false, because: ["on-time"]}
test_in_june if {
	answer := policy.decision with input as {"facts": {
		"covers-the-fiscal-year": true,
		"has-every-part": true,
		"approved": true,
		"sent-by-due-date": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"on-time"}
}

# What it allows in "Approved at the March meeting
# and sent before the date MLT set", nothing these documents follow refuses
# outright in the standard it answers.
test_in_march_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"covers-the-fiscal-year": true,
		"has-every-part": true,
		"approved": true,
		"sent-by-due-date": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Drawn up by the Treasurer, and never voted on",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_not_voted_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"covers-the-fiscal-year": true,
		"has-every-part": true,
		"approved": false,
		"sent-by-due-date": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Sent in June", the standard it answers still refuses,
# whatever an organization that follows these documents adds.
test_in_june_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"covers-the-fiscal-year": true,
		"has-every-part": true,
		"approved": true,
		"sent-by-due-date": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["garden-annual-budget"].decision`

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
