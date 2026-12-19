# The examples of Who approves a garden’s expense, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["who-approves-a-garden-expense_test"]

import data.handbook.mlt.policies["who-approves-a-garden-expense"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import data.org.fairgarden.finances.policies["sponsored-expenses"] as standard
import rego.v1

# Example: Any purchase, where MLT’s main account holds the money
# The account the garden’s money is held in is MLT’s main account (Option B),
# MLT does not require prior approval of all the garden’s expenses,
# MLT has set the garden no spending threshold, the cost of the expense is $25,
# and the most the garden may spend without asking MLT is $0.
# The answer should be MLT, in writing, before it is made.

# METADATA
# title: "Any purchase, where MLT’s main account holds the money"
# custom:
#   example:
#     id: "mlt-holds-it"
#     title: "Any purchase, where MLT’s main account holds the money"
#     facts:
#       banking: "main-account"
#       "approve-everything": false
#       "has-threshold": false
#       "expense-cost": 25
#       threshold: 0
#     expect: {outcome: "mlt"}
test_mlt_holds_it if {
	answer := policy.decision with input as {"facts": {
		"banking": "main-account",
		"approve-everything": false,
		"has-threshold": false,
		"expense-cost": 25,
		"threshold": 0,
	}}
	answer.outcome == "mlt"
}

# Example: A $300 purchase, under an $800 threshold
# The account the garden’s money is held in is its own sub-account (Option A),
# MLT does not require prior approval of all the garden’s expenses,
# MLT has set the garden a spending threshold, the cost of the expense is $300,
# and the most the garden may spend without asking MLT is $800.
# The answer should be the garden, as its own policies say.

# METADATA
# title: "A $300 purchase, under an $800 threshold"
# custom:
#   example:
#     id: "under"
#     title: "A $300 purchase, under an $800 threshold"
#     facts:
#       banking: "sub-account"
#       "approve-everything": false
#       "has-threshold": true
#       "expense-cost": 300
#       threshold: 800
#     expect: {outcome: "garden"}
test_under if {
	answer := policy.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": true,
		"expense-cost": 300,
		"threshold": 800,
	}}
	answer.outcome == "garden"
}

# Example: An $800 purchase, at an $800 threshold
# The account the garden’s money is held in is its own sub-account (Option A),
# MLT does not require prior approval of all the garden’s expenses,
# MLT has set the garden a spending threshold, the cost of the expense is $800,
# and the most the garden may spend without asking MLT is $800.
# The answer should be the garden, as its own policies say.

# METADATA
# title: "An $800 purchase, at an $800 threshold"
# custom:
#   example:
#     id: "at"
#     title: "An $800 purchase, at an $800 threshold"
#     facts:
#       banking: "sub-account"
#       "approve-everything": false
#       "has-threshold": true
#       "expense-cost": 800
#       threshold: 800
#     expect: {outcome: "garden"}
test_at if {
	answer := policy.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": true,
		"expense-cost": 800,
		"threshold": 800,
	}}
	answer.outcome == "garden"
}

# Example: A $1,200 purchase, over an $800 threshold
# The account the garden’s money is held in is its own sub-account (Option A),
# MLT does not require prior approval of all the garden’s expenses,
# MLT has set the garden a spending threshold, the cost of the expense is
# $1,200, and the most the garden may spend without asking MLT is $800.
# The answer should be MLT, in writing, before it is made.

# METADATA
# title: "A $1,200 purchase, over an $800 threshold"
# custom:
#   example:
#     id: "over"
#     title: "A $1,200 purchase, over an $800 threshold"
#     facts:
#       banking: "sub-account"
#       "approve-everything": false
#       "has-threshold": true
#       "expense-cost": 1200
#       threshold: 800
#     expect: {outcome: "mlt"}
test_over if {
	answer := policy.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": true,
		"expense-cost": 1200,
		"threshold": 800,
	}}
	answer.outcome == "mlt"
}

# Example: A $1,200 purchase, where MLT set no threshold
# The account the garden’s money is held in is its own sub-account (Option A),
# MLT does not require prior approval of all the garden’s expenses,
# MLT has set the garden no spending threshold, the cost of the expense is
# $1,200, and the most the garden may spend without asking MLT is $0.
# The answer should be the garden, as its own policies say.

# METADATA
# title: "A $1,200 purchase, where MLT set no threshold"
# custom:
#   example:
#     id: "no-threshold"
#     title: "A $1,200 purchase, where MLT set no threshold"
#     facts:
#       banking: "sub-account"
#       "approve-everything": false
#       "has-threshold": false
#       "expense-cost": 1200
#       threshold: 0
#     expect: {outcome: "garden"}
test_no_threshold if {
	answer := policy.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": false,
		"expense-cost": 1200,
		"threshold": 0,
	}}
	answer.outcome == "garden"
}

# Example: A $20 purchase, where MLT approves everything
# The account the garden’s money is held in is its own sub-account (Option A),
# MLT requires prior approval of all the garden’s expenses,
# MLT has set the garden a spending threshold, the cost of the expense is $20,
# and the most the garden may spend without asking MLT is $800.
# The answer should be MLT, in writing, before it is made.

# METADATA
# title: "A $20 purchase, where MLT approves everything"
# custom:
#   example:
#     id: "tightened"
#     title: "A $20 purchase, where MLT approves everything"
#     facts:
#       banking: "sub-account"
#       "approve-everything": true
#       "has-threshold": true
#       "expense-cost": 20
#       threshold: 800
#     expect: {outcome: "mlt"}
test_tightened if {
	answer := policy.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": true,
		"has-threshold": true,
		"expense-cost": 20,
		"threshold": 800,
	}}
	answer.outcome == "mlt"
}

# Who it says decides in "Any purchase, where MLT’s main account holds the
# money" still decides in the standard it answers,
# in turn with whoever an organization that follows these documents says.
test_mlt_holds_it_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"banking": "main-account",
		"approve-everything": false,
		"has-threshold": false,
		"expense-cost": 25,
		"threshold": 0,
	}}]
	every answer in answers {
		approves(answer, "mlt")
	}
}

# Who it says decides in "A $300 purchase, under an $800 threshold" still
# decides in the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_under_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": true,
		"expense-cost": 300,
		"threshold": 800,
	}}]
	every answer in answers {
		approves(answer, "garden")
	}
}

# Who it says decides in "An $800 purchase, at an $800 threshold" still decides
# in the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_at_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": true,
		"expense-cost": 800,
		"threshold": 800,
	}}]
	every answer in answers {
		approves(answer, "garden")
	}
}

# Who it says decides in "A $1,200 purchase, over an $800 threshold" still
# decides in the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_over_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": true,
		"expense-cost": 1200,
		"threshold": 800,
	}}]
	every answer in answers {
		approves(answer, "mlt")
	}
}

# Who it says decides in "A $1,200 purchase, where MLT set no threshold" still
# decides in the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_no_threshold_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": false,
		"expense-cost": 1200,
		"threshold": 0,
	}}]
	every answer in answers {
		approves(answer, "garden")
	}
}

# Who it says decides in "A $20 purchase, where MLT approves everything" still
# decides in the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_tightened_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": true,
		"has-threshold": true,
		"expense-cost": 20,
		"threshold": 800,
	}}]
	every answer in answers {
		approves(answer, "mlt")
	}
}

# Who it says decides in "Any purchase, where MLT’s main account holds the
# money" still decides in the agreement it is a clause of,
# in turn with whoever an organization that follows these documents says.
test_mlt_holds_it_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"banking": "main-account",
		"approve-everything": false,
		"has-threshold": false,
		"expense-cost": 25,
		"threshold": 0,
		"clause": "finances.fairgarden.org/policies/sponsored-expenses",
	}}]
	every answer in answers {
		approves(answer, "mlt")
	}
}

# Who it says decides in "A $300 purchase, under an $800 threshold" still
# decides in the agreement it is a clause of, in turn with whoever an
# organization that follows these documents says.
test_under_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": true,
		"expense-cost": 300,
		"threshold": 800,
		"clause": "finances.fairgarden.org/policies/sponsored-expenses",
	}}]
	every answer in answers {
		approves(answer, "garden")
	}
}

# Who it says decides in "An $800 purchase, at an $800 threshold" still decides
# in the agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_at_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": true,
		"expense-cost": 800,
		"threshold": 800,
		"clause": "finances.fairgarden.org/policies/sponsored-expenses",
	}}]
	every answer in answers {
		approves(answer, "garden")
	}
}

# Who it says decides in "A $1,200 purchase, over an $800 threshold" still
# decides in the agreement it is a clause of, in turn with whoever an
# organization that follows these documents says.
test_over_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": true,
		"expense-cost": 1200,
		"threshold": 800,
		"clause": "finances.fairgarden.org/policies/sponsored-expenses",
	}}]
	every answer in answers {
		approves(answer, "mlt")
	}
}

# Who it says decides in "A $1,200 purchase, where MLT set no threshold" still
# decides in the agreement it is a clause of, in turn with whoever an
# organization that follows these documents says.
test_no_threshold_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": false,
		"has-threshold": false,
		"expense-cost": 1200,
		"threshold": 0,
		"clause": "finances.fairgarden.org/policies/sponsored-expenses",
	}}]
	every answer in answers {
		approves(answer, "garden")
	}
}

# Who it says decides in "A $20 purchase, where MLT approves everything" still
# decides in the agreement it is a clause of, in turn with whoever an
# organization that follows these documents says.
test_tightened_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"banking": "sub-account",
		"approve-everything": true,
		"has-threshold": true,
		"expense-cost": 20,
		"threshold": 800,
		"clause": "finances.fairgarden.org/policies/sponsored-expenses",
	}}]
	every answer in answers {
		approves(answer, "mlt")
	}
}

# Whether an answer has this outcome among those who decide:
# the first, or any after it in turn.
approves(answer, outcome) if answer.outcome == outcome

approves(answer, outcome) if {
	some approval in answer.approvals
	approval.outcome == outcome
}
