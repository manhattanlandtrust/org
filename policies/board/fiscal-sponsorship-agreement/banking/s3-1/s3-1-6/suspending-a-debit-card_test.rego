# The examples of Suspending a garden’s debit cards, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["suspending-a-debit-card_test"]

import data.handbook.mlt.policies["suspending-a-debit-card"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Cash back on a card purchase
# MLT suspects no misuse and the debit card procedures were not followed.
# The answer should be yes.

# METADATA
# title: "Cash back on a card purchase"
# custom:
#   example:
#     id: "cash-back"
#     title: "Cash back on a card purchase"
#     facts: {"suspected-misuse": false, "procedures-broken": true}
#     expect: {allow: true}
test_cash_back if {
	answer := policy.decision with input as {"facts": {"suspected-misuse": false, "procedures-broken": true}}
	answer.allow == true
}

# Example: Purchases at a shop nobody in the garden knows
# MLT suspects misuse and the debit card procedures were followed.
# The answer should be yes.

# METADATA
# title: "Purchases at a shop nobody in the garden knows"
# custom:
#   example:
#     id: "unknown-shop"
#     title: "Purchases at a shop nobody in the garden knows"
#     facts: {"suspected-misuse": true, "procedures-broken": false}
#     expect: {allow: true}
test_unknown_shop if {
	answer := policy.decision with input as {"facts": {"suspected-misuse": true, "procedures-broken": false}}
	answer.allow == true
}

# Example: Every purchase with its receipt
# MLT suspects no misuse and the debit card procedures were followed.
# The answer should be no.

# METADATA
# title: "Every purchase with its receipt"
# custom:
#   example:
#     id: "receipts-in"
#     title: "Every purchase with its receipt"
#     facts: {"suspected-misuse": false, "procedures-broken": false}
#     expect: {allow: false, because: ["cause"]}
test_receipts_in if {
	answer := policy.decision with input as {"facts": {"suspected-misuse": false, "procedures-broken": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"cause"}
}

# What it refuses in "Every purchase with its receipt",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_receipts_in_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"suspected-misuse": false,
		"procedures-broken": false,
		"clause": "suspending-a-debit-card",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
