# The examples of Which agreement controls, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["which-agreement-controls_test"]

import data.handbook.mlt.policies["which-agreement-controls"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Who may join the garden group
# It is about land use or membership.
# The answer should be the License Agreement.

# METADATA
# title: "Who may join the garden group"
# custom:
#   example:
#     id: "land"
#     title: "Who may join the garden group"
#     facts: {"about-land-or-membership": true}
#     expect: {outcome: "license"}
test_land if {
	answer := policy.decision with input as {"facts": {"about-land-or-membership": true}}
	answer.outcome == "license"
}

# Example: How a donation is deposited
# It is about something else.
# The answer should be this Agreement.

# METADATA
# title: "How a donation is deposited"
# custom:
#   example:
#     id: "money"
#     title: "How a donation is deposited"
#     facts: {"about-land-or-membership": false}
#     expect: {outcome: "sponsorship"}
test_money if {
	answer := policy.decision with input as {"facts": {"about-land-or-membership": false}}
	answer.outcome == "sponsorship"
}

# Who it says decides in "Who may join the garden group" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_land_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"about-land-or-membership": true,
		"clause": "which-agreement-controls",
	}}]
	every answer in answers {
		approves(answer, "license")
	}
}

# Who it says decides in "How a donation is deposited" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_money_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"about-land-or-membership": false,
		"clause": "which-agreement-controls",
	}}]
	every answer in answers {
		approves(answer, "sponsorship")
	}
}

# Whether an answer has this outcome among those who decide:
# the first, or any after it in turn.
approves(answer, outcome) if answer.outcome == outcome

approves(answer, outcome) if {
	some approval in answer.approvals
	approval.outcome == outcome
}
