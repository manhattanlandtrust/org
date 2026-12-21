# The examples of Buying without sales tax, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["buying-without-sales-tax_test"]

import data.handbook.mlt.policies["buying-without-sales-tax"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import data.org.fairgarden.finances.policies["tax-exempt-purchases"] as standard
import rego.v1

# Example: Lumber for new beds, which MLT orders, asked for two months ahead
# MLT places the order itself and the time between the request and
# when it is needed is 60 days.
# The answer should be yes.

# METADATA
# title: "Lumber for new beds, which MLT orders, asked for two months ahead"
# custom:
#   example:
#     id: "lumber"
#     title: "Lumber for new beds, which MLT orders, asked for two months ahead"
#     facts: {"sponsor-orders": true, "days-ahead": 60}
#     expect: {allow: true}
test_lumber if {
	answer := policy.decision with input as {"facts": {"sponsor-orders": true, "days-ahead": 60}}
	answer.allow == true
}

# Example: The garden orders it, giving MLT’s exemption number
# The garden places the order and the time between the request and
# when it is needed is 60 days.
# The answer should be no, because of (a).

# METADATA
# title: "The garden orders it, giving MLT’s exemption number"
# custom:
#   example:
#     id: "own-order"
#     title: "The garden orders it, giving MLT’s exemption number"
#     facts: {"sponsor-orders": false, "days-ahead": 60}
#     expect: {allow: false, because: ["mlt-orders"]}
test_own_order if {
	answer := policy.decision with input as {"facts": {"sponsor-orders": false, "days-ahead": 60}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"mlt-orders"}
}

# Example: Asked for a week ahead
# MLT places the order itself and the time between the request and
# when it is needed is 7 days.
# The answer should be no, because of (b).

# METADATA
# title: "Asked for a week ahead"
# custom:
#   example:
#     id: "rushed"
#     title: "Asked for a week ahead"
#     facts: {"sponsor-orders": true, "days-ahead": 7}
#     expect: {allow: false, because: ["in-time"]}
test_rushed if {
	answer := policy.decision with input as {"facts": {"sponsor-orders": true, "days-ahead": 7}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-time"}
}

# What it allows in "Lumber for new beds, which MLT orders,
# asked for two months ahead", nothing these documents follow refuses outright
# in the standard it answers.
test_lumber_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"sponsor-orders": true,
		"days-ahead": 60,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "The garden orders it, giving MLT’s exemption number",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_own_order_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"sponsor-orders": false,
		"days-ahead": 60,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Asked for a week ahead", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_rushed_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"sponsor-orders": true, "days-ahead": 7}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "The garden orders it, giving MLT’s exemption number",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_own_order_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"sponsor-orders": false,
		"days-ahead": 60,
		"clause": "finances.fairgarden.org/policies/tax-exempt-purchases",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Asked for a week ahead", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_rushed_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"sponsor-orders": true,
		"days-ahead": 7,
		"clause": "finances.fairgarden.org/policies/tax-exempt-purchases",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["buying-without-sales-tax"].decision`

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
