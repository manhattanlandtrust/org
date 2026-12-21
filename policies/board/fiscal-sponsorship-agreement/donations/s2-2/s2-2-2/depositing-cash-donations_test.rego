# The examples of Depositing cash donations, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["depositing-cash-donations_test"]

import data.handbook.mlt.policies["depositing-cash-donations"] as policy
import data.org.fairgarden.donations.policies["cash-deposits"] as standard
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A month’s donation box takings deposited 20 days after the box
# was emptied
# The time between receiving it and depositing it is 20 days
# and it went into the MLT account designated for the garden.
# The answer should be yes.

# METADATA
# title: "A month’s donation box takings deposited 20 days after the box was emptied"
# custom:
#   example:
#     id: "monthly"
#     title: "A month’s donation box takings deposited 20 days after the box
#       was emptied"
#     facts: {"days-since-received": 20, "designated-account": true}
#     expect: {allow: true}
test_monthly if {
	answer := policy.decision with input as {"facts": {"days-since-received": 20, "designated-account": true}}
	answer.allow == true
}

# Example: Deposited after two months
# The time between receiving it and depositing it is 60 days
# and it went into the MLT account designated for the garden.
# The answer should be no, because of (a).

# METADATA
# title: "Deposited after two months"
# custom:
#   example:
#     id: "late"
#     title: "Deposited after two months"
#     facts: {"days-since-received": 60, "designated-account": true}
#     expect: {allow: false, because: ["forty-five-days"]}
test_late if {
	answer := policy.decision with input as {"facts": {"days-since-received": 60, "designated-account": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"forty-five-days"}
}

# Example: Put in a gardener’s own account
# The time between receiving it and depositing it is 3 days
# and it went somewhere other than the MLT account designated for the garden.
# The answer should be no, because of (b).

# METADATA
# title: "Put in a gardener’s own account"
# custom:
#   example:
#     id: "own-account"
#     title: "Put in a gardener’s own account"
#     facts: {"days-since-received": 3, "designated-account": false}
#     expect: {allow: false, because: ["right-account"]}
test_own_account if {
	answer := policy.decision with input as {"facts": {"days-since-received": 3, "designated-account": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"right-account"}
}

# What it allows in "A month’s donation box takings deposited 20 days after the
# box was emptied", nothing these documents follow refuses outright in the
# standard it answers.
test_monthly_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"days-since-received": 20,
		"designated-account": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Deposited after two months",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_late_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"days-since-received": 60,
		"designated-account": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Put in a gardener’s own account",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_own_account_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"days-since-received": 3,
		"designated-account": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Deposited after two months",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_late_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"days-since-received": 60,
		"designated-account": true,
		"clause": "donations.fairgarden.org/policies/cash-deposits",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Put in a gardener’s own account",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_own_account_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"days-since-received": 3,
		"designated-account": false,
		"clause": "donations.fairgarden.org/policies/cash-deposits",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["depositing-cash-donations"].decision`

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
