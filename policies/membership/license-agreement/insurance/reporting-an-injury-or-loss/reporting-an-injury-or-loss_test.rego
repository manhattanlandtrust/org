# The examples of Reporting an injury or loss, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["reporting-an-injury-or-loss_test"]

import data.handbook.mlt.policies["reporting-an-injury-or-loss"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.operations.policies["incident-reports"] as standard
import rego.v1

# Example: A visitor trips on a path, reported the next day
# The time between the injury, loss or damage and the report is 1 day
# and it went to the chair of MLT’s Garden Operations Committee, or,
# if they could not be reached, MLT’s Executive Director
# or an officer of its Board.
# The answer should be yes.

# METADATA
# title: "A visitor trips on a path, reported the next day"
# custom:
#   example:
#     id: "next-day"
#     title: "A visitor trips on a path, reported the next day"
#     facts: {"days-since": 1, "to-the-right-person": true}
#     expect: {allow: true}
test_next_day if {
	answer := policy.decision with input as {"facts": {"days-since": 1, "to-the-right-person": true}}
	answer.allow == true
}

# Example: A broken fence reported a week later
# The time between the injury, loss or damage and the report is 7 days
# and it went to the chair of MLT’s Garden Operations Committee, or,
# if they could not be reached, MLT’s Executive Director
# or an officer of its Board.
# The answer should be no, because of (a).

# METADATA
# title: "A broken fence reported a week later"
# custom:
#   example:
#     id: "a-week"
#     title: "A broken fence reported a week later"
#     facts: {"days-since": 7, "to-the-right-person": true}
#     expect: {allow: false, because: ["three-days"]}
test_a_week if {
	answer := policy.decision with input as {"facts": {"days-since": 7, "to-the-right-person": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"three-days"}
}

# What it allows in "A visitor trips on a path, reported the next day",
# nothing these documents follow refuses outright in the standard it answers.
test_next_day_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"days-since": 1,
		"to-the-right-person": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A broken fence reported a week later",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_a_week_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"days-since": 7,
		"to-the-right-person": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A broken fence reported a week later",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_a_week_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"days-since": 7,
		"to-the-right-person": true,
		"clause": "operations.fairgarden.org/policies/incident-reports",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["reporting-an-injury-or-loss"].decision`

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
