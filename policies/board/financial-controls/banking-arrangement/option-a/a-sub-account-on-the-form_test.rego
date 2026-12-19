# The examples of A sub-account on the form, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-sub-account-on-the-form_test"]

import data.handbook.mlt.policies["a-sub-account-on-the-form"] as policy
import rego.v1

# Example: Four signers, cards and the minimum balance named
# It names four signers, two from MLT and two from the garden,
# it says whether debit cards are authorized, and who holds them,
# and it gives the minimum balance, and who provides it.
# The answer should be yes.

# METADATA
# title: "Four signers, cards and the minimum balance named"
# custom:
#   example:
#     id: "all-well"
#     title: "Four signers, cards and the minimum balance named"
#     facts: {"four-signers": true, "cards-said": true, "minimum-said": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"four-signers": true, "cards-said": true, "minimum-said": true}}
	answer.allow == true
}

# Example: Three signers
# It names fewer, it says whether debit cards are authorized,
# and who holds them, and it gives the minimum balance, and who provides it.
# The answer should be no, because of (a).

# METADATA
# title: "Three signers"
# custom:
#   example:
#     id: "not-four-signers"
#     title: "Three signers"
#     facts: {"four-signers": false, "cards-said": true, "minimum-said": true}
#     expect: {allow: false, because: ["four-signers"]}
test_not_four_signers if {
	answer := policy.decision with input as {"facts": {"four-signers": false, "cards-said": true, "minimum-said": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"four-signers"}
}

# Example: Cards left blank
# It names four signers, two from MLT and two from the garden,
# it says nothing of debit cards, and it gives the minimum balance,
# and who provides it.
# The answer should be no, because of (b).

# METADATA
# title: "Cards left blank"
# custom:
#   example:
#     id: "not-cards-said"
#     title: "Cards left blank"
#     facts: {"four-signers": true, "cards-said": false, "minimum-said": true}
#     expect: {allow: false, because: ["cards-said"]}
test_not_cards_said if {
	answer := policy.decision with input as {"facts": {"four-signers": true, "cards-said": false, "minimum-said": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"cards-said"}
}

# Example: No minimum given
# It names four signers, two from MLT and two from the garden,
# it says whether debit cards are authorized, and who holds them,
# and the minimum balance is left blank.
# The answer should be no, because of (c).

# METADATA
# title: "No minimum given"
# custom:
#   example:
#     id: "not-minimum-said"
#     title: "No minimum given"
#     facts: {"four-signers": true, "cards-said": true, "minimum-said": false}
#     expect: {allow: false, because: ["minimum-said"]}
test_not_minimum_said if {
	answer := policy.decision with input as {"facts": {"four-signers": true, "cards-said": true, "minimum-said": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"minimum-said"}
}
