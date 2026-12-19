# The examples of Settling a dispute, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["settling-a-dispute_test"]

import data.handbook.mlt.policies["settling-a-dispute"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import data.org.fairgarden.procedure.policies.disputes as standard
import rego.v1

# Example: A new disagreement
# They have not talked it through yet and they have not tried mediation.
# The answer should be a direct, respectful conversation in good faith.

# METADATA
# title: "A new disagreement"
# custom:
#   example:
#     id: "new"
#     title: "A new disagreement"
#     facts: {"talked-in-good-faith": false, mediated: false}
#     expect: {outcome: "talk"}
test_new if {
	answer := policy.decision with input as {"facts": {"talked-in-good-faith": false, "mediated": false}}
	answer.outcome == "talk"
}

# Example: Talking did not settle it
# They have talked it through in good faith and they have not tried mediation.
# The answer should be mediation.

# METADATA
# title: "Talking did not settle it"
# custom:
#   example:
#     id: "stuck"
#     title: "Talking did not settle it"
#     facts: {"talked-in-good-faith": true, mediated: false}
#     expect: {outcome: "mediate"}
test_stuck if {
	answer := policy.decision with input as {"facts": {"talked-in-good-faith": true, "mediated": false}}
	answer.outcome == "mediate"
}

# Example: Mediation did not settle it either
# They have talked it through in good faith and they have tried mediation.
# The answer should be whatever else the law allows:
# for a claim under the License Agreement, the courts of New York City,
# or arbitration if both agree.

# METADATA
# title: "Mediation did not settle it either"
# custom:
#   example:
#     id: "last"
#     title: "Mediation did not settle it either"
#     facts: {"talked-in-good-faith": true, mediated: true}
#     expect: {outcome: "court"}
test_last if {
	answer := policy.decision with input as {"facts": {"talked-in-good-faith": true, "mediated": true}}
	answer.outcome == "court"
}

# Who it says decides in "A new disagreement" still decides in the standard it
# answers, in turn with whoever an organization that follows these
# documents says.
test_new_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"talked-in-good-faith": false,
		"mediated": false,
	}}]
	every answer in answers {
		approves(answer, "talk")
	}
}

# Who it says decides in "Talking did not settle it" still decides in the
# standard it answers, in turn with whoever an organization
# that follows these documents says.
test_stuck_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"talked-in-good-faith": true,
		"mediated": false,
	}}]
	every answer in answers {
		approves(answer, "mediate")
	}
}

# Who it says decides in "Mediation did not settle it either" still decides in
# the standard it answers, in turn with whoever an organization
# that follows these documents says.
test_last_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"talked-in-good-faith": true,
		"mediated": true,
	}}]
	every answer in answers {
		approves(answer, "court")
	}
}

# Who it says decides in "A new disagreement" still decides in the agreement it
# is a clause of, in turn with whoever an organization
# that follows these documents says.
test_new_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"talked-in-good-faith": false,
		"mediated": false,
		"clause": "procedure.fairgarden.org/policies/disputes",
	}}]
	every answer in answers {
		approves(answer, "talk")
	}
}

# Who it says decides in "Talking did not settle it" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_stuck_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"talked-in-good-faith": true,
		"mediated": false,
		"clause": "procedure.fairgarden.org/policies/disputes",
	}}]
	every answer in answers {
		approves(answer, "mediate")
	}
}

# Who it says decides in "Mediation did not settle it either" still decides in
# the agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_last_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"talked-in-good-faith": true,
		"mediated": true,
		"clause": "procedure.fairgarden.org/policies/disputes",
	}}]
	every answer in answers {
		approves(answer, "court")
	}
}

# Whether an answer has this outcome among those who decide:
# the first, or any after it in turn.
approves(answer, outcome) if answer.outcome == outcome

approves(answer, outcome) if {
	some approval in answer.approvals
	approval.outcome == outcome
}
