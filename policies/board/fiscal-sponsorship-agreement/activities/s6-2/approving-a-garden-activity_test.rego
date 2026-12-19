# The examples of Approving a garden activity that raises money, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["approving-a-garden-activity_test"]

import data.handbook.mlt.policies["approving-a-garden-activity"] as policy
import data.org.fairgarden.events.policies["activity-approval"] as standard
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A silent auction
# It is a formal fundraiser, such as an event with tickets or an auction
# and it charges an entry fee, sells goods or services,
# or otherwise asks for payments that are not voluntary.
# The answer should be MLT’s approval in writing.

# METADATA
# title: "A silent auction"
# custom:
#   example:
#     id: "auction"
#     title: "A silent auction"
#     facts: {"formal-fundraiser": true, "charges-or-sells": true}
#     expect: {outcome: "written"}
test_auction if {
	answer := policy.decision with input as {"facts": {"formal-fundraiser": true, "charges-or-sells": true}}
	answer.outcome == "written"
}

# Example: A plant sale
# It is not a formal fundraiser and it charges an entry fee,
# sells goods or services, or otherwise asks for payments
# that are not voluntary.
# The answer should be MLT’s approval before it happens.

# METADATA
# title: "A plant sale"
# custom:
#   example:
#     id: "plant-sale"
#     title: "A plant sale"
#     facts: {"formal-fundraiser": false, "charges-or-sells": true}
#     expect: {outcome: "prior"}
test_plant_sale if {
	answer := policy.decision with input as {"facts": {"formal-fundraiser": false, "charges-or-sells": true}}
	answer.outcome == "prior"
}

# Example: An open day with a donation jar
# It is not a formal fundraiser and it only accepts optional donations,
# if anything.
# The answer should be no approval from MLT.

# METADATA
# title: "An open day with a donation jar"
# custom:
#   example:
#     id: "open-day"
#     title: "An open day with a donation jar"
#     facts: {"formal-fundraiser": false, "charges-or-sells": false}
#     expect: {outcome: "none"}
test_open_day if {
	answer := policy.decision with input as {"facts": {"formal-fundraiser": false, "charges-or-sells": false}}
	answer.outcome == "none"
}

# Who it says decides in "A silent auction" still decides in the standard it
# answers, in turn with whoever an organization that follows these
# documents says.
test_auction_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"formal-fundraiser": true,
		"charges-or-sells": true,
	}}]
	every answer in answers {
		approves(answer, "written")
	}
}

# Who it says decides in "A plant sale" still decides in the standard it
# answers, in turn with whoever an organization that follows these
# documents says.
test_plant_sale_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"formal-fundraiser": false,
		"charges-or-sells": true,
	}}]
	every answer in answers {
		approves(answer, "prior")
	}
}

# Who it says decides in "An open day with a donation jar" still decides in the
# standard it answers, in turn with whoever an organization
# that follows these documents says.
test_open_day_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"formal-fundraiser": false,
		"charges-or-sells": false,
	}}]
	every answer in answers {
		approves(answer, "none")
	}
}

# Who it says decides in "A silent auction" still decides in the agreement it is
# a clause of, in turn with whoever an organization
# that follows these documents says.
test_auction_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"formal-fundraiser": true,
		"charges-or-sells": true,
		"clause": "events.fairgarden.org/policies/activity-approval",
	}}]
	every answer in answers {
		approves(answer, "written")
	}
}

# Who it says decides in "A plant sale" still decides in the agreement it is a
# clause of, in turn with whoever an organization
# that follows these documents says.
test_plant_sale_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"formal-fundraiser": false,
		"charges-or-sells": true,
		"clause": "events.fairgarden.org/policies/activity-approval",
	}}]
	every answer in answers {
		approves(answer, "prior")
	}
}

# Who it says decides in "An open day with a donation jar" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_open_day_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"formal-fundraiser": false,
		"charges-or-sells": false,
		"clause": "events.fairgarden.org/policies/activity-approval",
	}}]
	every answer in answers {
		approves(answer, "none")
	}
}

# Whether an answer has this outcome among those who decide:
# the first, or any after it in turn.
approves(answer, outcome) if answer.outcome == outcome

approves(answer, outcome) if {
	some approval in answer.approvals
	approval.outcome == outcome
}
