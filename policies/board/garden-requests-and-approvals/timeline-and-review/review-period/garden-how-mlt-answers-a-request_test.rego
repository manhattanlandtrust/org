# The examples of How MLT answers a request, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-how-mlt-answers-a-request_test"]

import data.handbook.mlt.policies["garden-how-mlt-answers-a-request"] as policy
import data.org.fairgarden.finances.policies["approval-responses"] as standard
import rego.v1

# Example: Answered in 5 business days
# The time between a complete request and MLT’s answer is 5 business days.
# The answer should be yes.

# METADATA
# title: "Answered in 5 business days"
# custom:
#   example:
#     id: "a-week"
#     title: "Answered in 5 business days"
#     facts: {"business-days": 5}
#     expect: {allow: true}
test_a_week if {
	answer := policy.decision with input as {"facts": {"business-days": 5}}
	answer.allow == true
}

# Example: Answered in 15 business days
# The time between a complete request and MLT’s answer is 15 business days.
# The answer should be no.

# METADATA
# title: "Answered in 15 business days"
# custom:
#   example:
#     id: "three-weeks"
#     title: "Answered in 15 business days"
#     facts: {"business-days": 15}
#     expect: {allow: false, because: ["ten-days"]}
test_three_weeks if {
	answer := policy.decision with input as {"facts": {"business-days": 15}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"ten-days"}
}

# What it allows in "Answered in 5 business days",
# nothing these documents follow refuses outright in the standard it answers.
test_a_week_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"business-days": 5}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Answered in 15 business days",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_three_weeks_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"business-days": 15}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["garden-how-mlt-answers-a-request"].decision`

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
