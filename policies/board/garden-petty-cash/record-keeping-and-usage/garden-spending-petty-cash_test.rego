# The examples of Spending petty cash, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["garden-spending-petty-cash_test"]

import data.handbook.mlt.policies["garden-spending-petty-cash"] as policy
import data.org.fairgarden.finances.policies["petty-cash-spending"] as standard
import rego.v1

# Example: A $12 hose fitting, logged with its receipt
# It is a small, immediate need of the garden’s, such as emergency supplies,
# a little hardware or postage, what it costs is $12,
# the most the garden allows from petty cash at once is $30,
# and it goes in the ledger, with its date, amount and purpose.
# The answer should be yes.

# METADATA
# title: "A $12 hose fitting, logged with its receipt"
# custom:
#   example:
#     id: "hose-fitting"
#     title: "A $12 hose fitting, logged with its receipt"
#     facts:
#       "small-and-immediate": true
#       "petty-cost": 12
#       "petty-limit": 30
#       logged: true
#     expect: {allow: true}
test_hose_fitting if {
	answer := policy.decision with input as {"facts": {
		"small-and-immediate": true,
		"petty-cost": 12,
		"petty-limit": 30,
		"logged": true,
	}}
	answer.allow == true
}

# Example: A $90 wheelbarrow
# It is a small, immediate need of the garden’s, such as emergency supplies,
# a little hardware or postage, what it costs is $90,
# the most the garden allows from petty cash at once is $30,
# and it goes in the ledger, with its date, amount and purpose.
# The answer should be no, because of (b).

# METADATA
# title: "A $90 wheelbarrow"
# custom:
#   example:
#     id: "too-big"
#     title: "A $90 wheelbarrow"
#     facts:
#       "small-and-immediate": true
#       "petty-cost": 90
#       "petty-limit": 30
#       logged: true
#     expect: {allow: false, because: ["within-limit"]}
test_too_big if {
	answer := policy.decision with input as {"facts": {
		"small-and-immediate": true,
		"petty-cost": 90,
		"petty-limit": 30,
		"logged": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"within-limit"}
}

# Example: Lunch for the custodian
# It is not a small, immediate need of the garden’s, what it costs is $15,
# the most the garden allows from petty cash at once is $30,
# and it goes in the ledger, with its date, amount and purpose.
# The answer should be no, because of (a).

# METADATA
# title: "Lunch for the custodian"
# custom:
#   example:
#     id: "lunch"
#     title: "Lunch for the custodian"
#     facts:
#       "small-and-immediate": false
#       "petty-cost": 15
#       "petty-limit": 30
#       logged: true
#     expect: {allow: false, because: ["small-need"]}
test_lunch if {
	answer := policy.decision with input as {"facts": {
		"small-and-immediate": false,
		"petty-cost": 15,
		"petty-limit": 30,
		"logged": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"small-need"}
}

# What it allows in "A $12 hose fitting, logged with its receipt",
# nothing these documents follow refuses outright in the standard it answers.
test_hose_fitting_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"small-and-immediate": true,
		"petty-cost": 12,
		"petty-limit": 30,
		"logged": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A $90 wheelbarrow", the standard it answers still refuses,
# whatever an organization that follows these documents adds.
test_too_big_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"small-and-immediate": true,
		"petty-cost": 90,
		"petty-limit": 30,
		"logged": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Lunch for the custodian", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_lunch_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"small-and-immediate": false,
		"petty-cost": 15,
		"petty-limit": 30,
		"logged": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["garden-spending-petty-cash"].decision`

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
