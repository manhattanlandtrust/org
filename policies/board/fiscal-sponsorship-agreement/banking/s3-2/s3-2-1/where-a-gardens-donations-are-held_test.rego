# The examples of Where a garden’s donations are held, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["where-a-gardens-donations-are-held_test"]

import data.handbook.mlt.policies["where-a-gardens-donations-are-held"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A garden ready to manage its own
# The garden and MLT find a sub-account suitable.
# The answer should be in its sub-account (Option A).

# METADATA
# title: "A garden ready to manage its own"
# custom:
#   example:
#     id: "ready"
#     title: "A garden ready to manage its own"
#     facts: {"sub-account-suitable": true}
#     expect: {outcome: "sub-account"}
test_ready if {
	answer := policy.decision with input as {"facts": {"sub-account-suitable": true}}
	answer.outcome == "sub-account"
}

# Example: A small garden that would rather not
# The garden or MLT finds a sub-account not suitable.
# The answer should be in MLT’s main account (Option B).

# METADATA
# title: "A small garden that would rather not"
# custom:
#   example:
#     id: "not-suitable"
#     title: "A small garden that would rather not"
#     facts: {"sub-account-suitable": false}
#     expect: {outcome: "main-account"}
test_not_suitable if {
	answer := policy.decision with input as {"facts": {"sub-account-suitable": false}}
	answer.outcome == "main-account"
}

# Who it says decides in "A garden ready to manage its own" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_ready_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"sub-account-suitable": true,
		"clause": "where-a-gardens-donations-are-held",
	}}]
	every answer in answers {
		approves(answer, "sub-account")
	}
}

# Who it says decides in "A small garden that would rather not" still decides in
# the agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_not_suitable_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"sub-account-suitable": false,
		"clause": "where-a-gardens-donations-are-held",
	}}]
	every answer in answers {
		approves(answer, "main-account")
	}
}

# Whether an answer has this outcome among those who decide:
# the first, or any after it in turn.
approves(answer, outcome) if answer.outcome == outcome

approves(answer, outcome) if {
	some approval in answer.approvals
	approval.outcome == outcome
}
