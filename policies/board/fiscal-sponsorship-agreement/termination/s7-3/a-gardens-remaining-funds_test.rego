# The examples of A garden’s remaining funds, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-gardens-remaining-funds_test"]

import data.handbook.mlt.policies["a-gardens-remaining-funds"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import data.org.fairgarden.finances.policies["remaining-funds"] as standard
import rego.v1

# Example: The garden incorporated and has its exemption
# The garden has 501(c)(3) status of its own, or another qualified fiscal
# sponsor and transferring it fits MLT’s mission and the law.
# The answer should be may go to the garden’s own 501(c)(3),
# or its new fiscal sponsor.

# METADATA
# title: "The garden incorporated and has its exemption"
# custom:
#   example:
#     id: "own-charity"
#     title: "The garden incorporated and has its exemption"
#     facts: {"new-sponsor-or-charity": true, "fits-the-mission": true}
#     expect: {outcome: "transferred"}
test_own_charity if {
	answer := policy.decision with input as {"facts": {"new-sponsor-or-charity": true, "fits-the-mission": true}}
	answer.outcome == "transferred"
}

# Example: The garden group disbanded
# The garden has no charity or sponsor of its own
# and transferring it fits MLT’s mission and the law.
# The answer should be stays with MLT, for charitable purposes
# that benefit community gardening.

# METADATA
# title: "The garden group disbanded"
# custom:
#   example:
#     id: "disbanded"
#     title: "The garden group disbanded"
#     facts: {"new-sponsor-or-charity": false, "fits-the-mission": true}
#     expect: {outcome: "kept"}
test_disbanded if {
	answer := policy.decision with input as {"facts": {"new-sponsor-or-charity": false, "fits-the-mission": true}}
	answer.outcome == "kept"
}

# Who it says decides in "The garden incorporated
# and has its exemption" still decides in the standard it answers,
# in turn with whoever an organization that follows these documents says.
test_own_charity_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"new-sponsor-or-charity": true,
		"fits-the-mission": true,
	}}]
	every answer in answers {
		approves(answer, "transferred")
	}
}

# Who it says decides in "The garden group disbanded" still decides in the
# standard it answers, in turn with whoever an organization
# that follows these documents says.
test_disbanded_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"new-sponsor-or-charity": false,
		"fits-the-mission": true,
	}}]
	every answer in answers {
		approves(answer, "kept")
	}
}

# Who it says decides in "The garden incorporated
# and has its exemption" still decides in the agreement it is a clause of,
# in turn with whoever an organization that follows these documents says.
test_own_charity_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"new-sponsor-or-charity": true,
		"fits-the-mission": true,
		"clause": "finances.fairgarden.org/policies/remaining-funds",
	}}]
	every answer in answers {
		approves(answer, "transferred")
	}
}

# Who it says decides in "The garden group disbanded" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_disbanded_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"new-sponsor-or-charity": false,
		"fits-the-mission": true,
		"clause": "finances.fairgarden.org/policies/remaining-funds",
	}}]
	every answer in answers {
		approves(answer, "kept")
	}
}

# Whether an answer has this outcome among those who decide:
# the first, or any after it in turn.
approves(answer, outcome) if answer.outcome == outcome

approves(answer, outcome) if {
	some approval in answer.approvals
	approval.outcome == outcome
}
