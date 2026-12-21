# The examples of Using a debit card, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["using-a-debit-card_test"]

import data.handbook.mlt.policies["using-a-debit-card"] as policy
import data.org.fairgarden.finances.policies["debit-cards"] as standard
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: The Treasurer buys seeds with the garden’s card
# MLT approved debit cards for the garden, two at most,
# the card is held by one of the account’s co-signers, it takes out no cash,
# and MLT has not suspended the card.
# The answer should be yes.

# METADATA
# title: "The Treasurer buys seeds with the garden’s card"
# custom:
#   example:
#     id: "seeds"
#     title: "The Treasurer buys seeds with the garden’s card"
#     facts:
#       "cards-approved": true
#       "held-by-cosigner": true
#       cash: false
#       suspended: false
#     expect: {allow: true}
test_seeds if {
	answer := policy.decision with input as {"facts": {
		"cards-approved": true,
		"held-by-cosigner": true,
		"cash": false,
		"suspended": false,
	}}
	answer.allow == true
}

# Example: Cash back at the hardware store
# MLT approved debit cards for the garden, two at most,
# the card is held by one of the account’s co-signers, it takes out cash,
# at an ATM or as cash back, and MLT has not suspended the card.
# The answer should be no, because of (c).

# METADATA
# title: "Cash back at the hardware store"
# custom:
#   example:
#     id: "cash-back"
#     title: "Cash back at the hardware store"
#     facts:
#       "cards-approved": true
#       "held-by-cosigner": true
#       cash: true
#       suspended: false
#     expect: {allow: false, because: ["no-cash"]}
test_cash_back if {
	answer := policy.decision with input as {"facts": {
		"cards-approved": true,
		"held-by-cosigner": true,
		"cash": true,
		"suspended": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-cash"}
}

# Example: A gardener who is not a co-signer borrows the card
# MLT approved debit cards for the garden, two at most,
# the card is not held by a co-signer, it takes out no cash,
# and MLT has not suspended the card.
# The answer should be no, because of (b).

# METADATA
# title: "A gardener who is not a co-signer borrows the card"
# custom:
#   example:
#     id: "lent"
#     title: "A gardener who is not a co-signer borrows the card"
#     facts:
#       "cards-approved": true
#       "held-by-cosigner": false
#       cash: false
#       suspended: false
#     expect: {allow: false, because: ["cosigner"]}
test_lent if {
	answer := policy.decision with input as {"facts": {
		"cards-approved": true,
		"held-by-cosigner": false,
		"cash": false,
		"suspended": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"cosigner"}
}

# What it allows in "The Treasurer buys seeds with the garden’s card",
# nothing these documents follow refuses outright in the standard it answers.
test_seeds_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"cards-approved": true,
		"held-by-cosigner": true,
		"cash": false,
		"suspended": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Cash back at the hardware store",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_cash_back_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"cards-approved": true,
		"held-by-cosigner": true,
		"cash": true,
		"suspended": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A gardener who is not a co-signer borrows the card",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_lent_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"cards-approved": true,
		"held-by-cosigner": false,
		"cash": false,
		"suspended": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Cash back at the hardware store",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_cash_back_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"cards-approved": true,
		"held-by-cosigner": true,
		"cash": true,
		"suspended": false,
		"clause": "finances.fairgarden.org/policies/debit-cards",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A gardener who is not a co-signer borrows the card",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_lent_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"cards-approved": true,
		"held-by-cosigner": false,
		"cash": false,
		"suspended": false,
		"clause": "finances.fairgarden.org/policies/debit-cards",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["using-a-debit-card"].decision`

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
