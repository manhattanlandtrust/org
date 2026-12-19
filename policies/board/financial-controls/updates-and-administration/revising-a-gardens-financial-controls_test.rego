# The examples of Revising a garden’s financial controls, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["revising-a-gardens-financial-controls_test"]

import data.handbook.mlt.policies["revising-a-gardens-financial-controls"] as policy
import data.org.fairgarden.finances.policies["controls-revisions"] as standard
import rego.v1

# Example: A newly sponsored garden’s first form
# It is the garden’s first form, the garden does not object,
# the Executive Committee does not think it significant,
# and the change was not referred to the Board.
# The answer should be the full Board of Directors.

# METADATA
# title: "A newly sponsored garden’s first form"
# custom:
#   example:
#     id: "new-garden"
#     title: "A newly sponsored garden’s first form"
#     facts:
#       "first-form": true
#       "member-objects": false
#       significant: false
#       referred: false
#     expect: {outcome: "board"}
test_new_garden if {
	answer := policy.decision with input as {"facts": {
		"first-form": true,
		"member-objects": false,
		"significant": false,
		"referred": false,
	}}
	answer.outcome == "board"
}

# Example: A new garden Treasurer as a signer
# It revises a form the garden has, the garden does not object,
# the Executive Committee does not think it significant,
# and the change was not referred to the Board.
# The answer should be MLT’s Executive Committee.

# METADATA
# title: "A new garden Treasurer as a signer"
# custom:
#   example:
#     id: "new-signer"
#     title: "A new garden Treasurer as a signer"
#     facts:
#       "first-form": false
#       "member-objects": false
#       significant: false
#       referred: false
#     expect: {outcome: "executive-committee"}
test_new_signer if {
	answer := policy.decision with input as {"facts": {
		"first-form": false,
		"member-objects": false,
		"significant": false,
		"referred": false,
	}}
	answer.outcome == "executive-committee"
}

# Example: A lower threshold the garden objects to
# It revises a form the garden has, the garden objects to the revision,
# the Executive Committee does not think it significant,
# and the change was referred to the full Board.
# The answer should be the full Board of Directors.

# METADATA
# title: "A lower threshold the garden objects to"
# custom:
#   example:
#     id: "appeal"
#     title: "A lower threshold the garden objects to"
#     facts:
#       "first-form": false
#       "member-objects": true
#       significant: false
#       referred: true
#     expect: {outcome: "board"}
test_appeal if {
	answer := policy.decision with input as {"facts": {
		"first-form": false,
		"member-objects": true,
		"significant": false,
		"referred": true,
	}}
	answer.outcome == "board"
}

# Example: An objection the Executive Committee settles with the garden
# It revises a form the garden has, the garden objects to the revision,
# the Executive Committee does not think it significant,
# and the change was not referred to the Board.
# The answer should be MLT’s Executive Committee.

# METADATA
# title: "An objection the Executive Committee settles with the garden"
# custom:
#   example:
#     id: "settled"
#     title: "An objection the Executive Committee settles with the garden"
#     facts:
#       "first-form": false
#       "member-objects": true
#       significant: false
#       referred: false
#     expect: {outcome: "executive-committee"}
test_settled if {
	answer := policy.decision with input as {"facts": {
		"first-form": false,
		"member-objects": true,
		"significant": false,
		"referred": false,
	}}
	answer.outcome == "executive-committee"
}

# Example: Taking away a garden’s debit cards, referred to the Board
# It revises a form the garden has, the garden does not object,
# the Executive Committee thinks it significant, and the change was referred to
# the full Board.
# The answer should be the full Board of Directors.

# METADATA
# title: "Taking away a garden’s debit cards, referred to the Board"
# custom:
#   example:
#     id: "significant"
#     title: "Taking away a garden’s debit cards, referred to the Board"
#     facts:
#       "first-form": false
#       "member-objects": false
#       significant: true
#       referred: true
#     expect: {outcome: "board"}
test_significant if {
	answer := policy.decision with input as {"facts": {
		"first-form": false,
		"member-objects": false,
		"significant": true,
		"referred": true,
	}}
	answer.outcome == "board"
}

# Who it says decides in "A newly sponsored garden’s first form" still decides
# in the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_new_garden_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"first-form": true,
		"member-objects": false,
		"significant": false,
		"referred": false,
	}}]
	every answer in answers {
		approves(answer, "board")
	}
}

# Who it says decides in "A new garden Treasurer as a signer" still decides in
# the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_new_signer_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"first-form": false,
		"member-objects": false,
		"significant": false,
		"referred": false,
	}}]
	every answer in answers {
		approves(answer, "executive-committee")
	}
}

# Who it says decides in "A lower threshold the garden objects to" still decides
# in the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_appeal_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"first-form": false,
		"member-objects": true,
		"significant": false,
		"referred": true,
	}}]
	every answer in answers {
		approves(answer, "board")
	}
}

# Who it says decides in "An objection the Executive Committee settles with the
# garden" still decides in the standard it answers,
# in turn with whoever an organization that follows these documents says.
test_settled_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"first-form": false,
		"member-objects": true,
		"significant": false,
		"referred": false,
	}}]
	every answer in answers {
		approves(answer, "executive-committee")
	}
}

# Who it says decides in "Taking away a garden’s debit cards,
# referred to the Board" still decides in the standard it answers,
# in turn with whoever an organization that follows these documents says.
test_significant_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"first-form": false,
		"member-objects": false,
		"significant": true,
		"referred": true,
	}}]
	every answer in answers {
		approves(answer, "board")
	}
}

# Whether an answer has this outcome among those who decide:
# the first, or any after it in turn.
approves(answer, outcome) if answer.outcome == outcome

approves(answer, outcome) if {
	some approval in answer.approvals
	approval.outcome == outcome
}
