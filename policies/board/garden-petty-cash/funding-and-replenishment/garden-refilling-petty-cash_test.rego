# The examples of Refilling petty cash, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-refilling-petty-cash_test"]

import data.handbook.mlt.policies["garden-refilling-petty-cash"] as policy
import data.org.fairgarden.finances.policies["petty-cash-refills"] as standard
import rego.v1

# Example: Refilled by a co-signed check after the Treasurer checked
# the receipts
# Someone the garden named, such as the Treasurer or finance committee,
# checked the ledger and receipts and it is refilled by a check co-signed as the
# agreement asks, or through a check request to MLT.
# The answer should be yes.

# METADATA
# title: "Refilled by a co-signed check after the Treasurer checked the receipts"
# custom:
#   example:
#     id: "by-check"
#     title: "Refilled by a co-signed check after the Treasurer checked
#       the receipts"
#     facts: {"log-reviewed": true, "by-check": true}
#     expect: {allow: true}
test_by_check if {
	answer := policy.decision with input as {"facts": {"log-reviewed": true, "by-check": true}}
	answer.allow == true
}

# Example: Refilled with cash back at the hardware store
# Someone the garden named, such as the Treasurer or finance committee,
# checked the ledger and receipts and it is not refilled by a check.
# The answer should be no, because of (b).

# METADATA
# title: "Refilled with cash back at the hardware store"
# custom:
#   example:
#     id: "cash-back"
#     title: "Refilled with cash back at the hardware store"
#     facts: {"log-reviewed": true, "by-check": false}
#     expect: {allow: false, because: ["check"]}
test_cash_back if {
	answer := policy.decision with input as {"facts": {"log-reviewed": true, "by-check": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"check"}
}

# What it allows in "Refilled by a co-signed check after the Treasurer checked
# the receipts", nothing these documents follow refuses outright in the standard
# it answers.
test_by_check_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"log-reviewed": true, "by-check": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Refilled with cash back at the hardware store",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_cash_back_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"log-reviewed": true, "by-check": false}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["garden-refilling-petty-cash"].decision`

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
