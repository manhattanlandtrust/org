# The examples of When the License Agreement ends, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["when-the-license-ends_test"]

import data.handbook.mlt.policies["when-the-license-ends"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: The license was terminated
# The garden’s License Agreement is suspended or terminated.
# The answer should be that MLT may suspend or terminate it.

# METADATA
# title: "The license was terminated"
# custom:
#   example:
#     id: "ended"
#     title: "The license was terminated"
#     facts: {"license-suspended-or-ended": true}
#     expect: {outcome: "may-end"}
test_ended if {
	answer := policy.decision with input as {"facts": {"license-suspended-or-ended": true}}
	answer.outcome == "may-end"
}

# Example: The license is in effect
# The garden’s License Agreement is in effect.
# The answer should be that it continues.

# METADATA
# title: "The license is in effect"
# custom:
#   example:
#     id: "in-effect"
#     title: "The license is in effect"
#     facts: {"license-suspended-or-ended": false}
#     expect: {outcome: "continues"}
test_in_effect if {
	answer := policy.decision with input as {"facts": {"license-suspended-or-ended": false}}
	answer.outcome == "continues"
}

# Who it says decides in "The license was terminated" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_ended_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"license-suspended-or-ended": true,
		"clause": "when-the-license-ends",
	}}]
	every answer in answers {
		approves(answer, "may-end")
	}
}

# Who it says decides in "The license is in effect" still decides in the
# agreement it is a clause of, in turn with whoever an organization
# that follows these documents says.
test_in_effect_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"license-suspended-or-ended": false,
		"clause": "when-the-license-ends",
	}}]
	every answer in answers {
		approves(answer, "continues")
	}
}

# Whether an answer has this outcome among those who decide:
# the first, or any after it in turn.
approves(answer, outcome) if answer.outcome == outcome

approves(answer, outcome) if {
	some approval in answer.approvals
	approval.outcome == outcome
}
