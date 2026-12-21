# The examples of The minimum balance, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["the-minimum-balance_test"]

import data.handbook.mlt.policies["the-minimum-balance"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import data.org.fairgarden.finances.policies["minimum-balance"] as standard
import rego.v1

# Example: Spending $200 of $2,000, with a $1,500 minimum
# The balance after spending it is $1,800, the bank’s minimum balance is $1,500,
# and it is the garden’s own money.
# The answer should be yes.

# METADATA
# title: "Spending $200 of $2,000, with a $1,500 minimum"
# custom:
#   example:
#     id: "plenty"
#     title: "Spending $200 of $2,000, with a $1,500 minimum"
#     facts:
#       "balance-after": 1800
#       "minimum-balance": 1500
#       "restoring-funds": false
#     expect: {allow: true}
test_plenty if {
	answer := policy.decision with input as {"facts": {
		"balance-after": 1800,
		"minimum-balance": 1500,
		"restoring-funds": false,
	}}
	answer.allow == true
}

# Example: Spending $600 of $2,000, with a $1,500 minimum
# The balance after spending it is $1,400, the bank’s minimum balance is $1,500,
# and it is the garden’s own money.
# The answer should be no, because of (a).

# METADATA
# title: "Spending $600 of $2,000, with a $1,500 minimum"
# custom:
#   example:
#     id: "below"
#     title: "Spending $600 of $2,000, with a $1,500 minimum"
#     facts:
#       "balance-after": 1400
#       "minimum-balance": 1500
#       "restoring-funds": false
#     expect: {allow: false, because: ["keeps-minimum"]}
test_below if {
	answer := policy.decision with input as {"facts": {
		"balance-after": 1400,
		"minimum-balance": 1500,
		"restoring-funds": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"keeps-minimum"}
}

# Example: Spending what MLT put in to restore the minimum
# The balance after spending it is $1,500, the bank’s minimum balance is $1,500,
# and it is money MLT put in to restore the minimum.
# The answer should be no, because of (b).

# METADATA
# title: "Spending what MLT put in to restore the minimum"
# custom:
#   example:
#     id: "mlts-money"
#     title: "Spending what MLT put in to restore the minimum"
#     facts:
#       "balance-after": 1500
#       "minimum-balance": 1500
#       "restoring-funds": true
#     expect: {allow: false, because: ["not-restoring-funds"]}
test_mlts_money if {
	answer := policy.decision with input as {"facts": {
		"balance-after": 1500,
		"minimum-balance": 1500,
		"restoring-funds": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-restoring-funds"}
}

# What it allows in "Spending $200 of $2,000, with a $1,500 minimum",
# nothing these documents follow refuses outright in the standard it answers.
test_plenty_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"balance-after": 1800,
		"minimum-balance": 1500,
		"restoring-funds": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Spending $600 of $2,000, with a $1,500 minimum",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_below_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"balance-after": 1400,
		"minimum-balance": 1500,
		"restoring-funds": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Spending what MLT put in to restore the minimum",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_mlts_money_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"balance-after": 1500,
		"minimum-balance": 1500,
		"restoring-funds": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Spending $600 of $2,000, with a $1,500 minimum",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_below_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"balance-after": 1400,
		"minimum-balance": 1500,
		"restoring-funds": false,
		"clause": "finances.fairgarden.org/policies/minimum-balance",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Spending what MLT put in to restore the minimum",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_mlts_money_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"balance-after": 1500,
		"minimum-balance": 1500,
		"restoring-funds": true,
		"clause": "finances.fairgarden.org/policies/minimum-balance",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["the-minimum-balance"].decision`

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
