# The examples of Investing MLT’s funds, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["investing-mlts-funds_test"]

import data.handbook.mlt.policies["investing-mlts-funds"] as policy
import data.org.fairgarden.finances.policies.investments as standard
import rego.v1

# Example: A bond fund the Board chose
# The Board decided it was desirable.
# The answer should be yes.

# METADATA
# title: "A bond fund the Board chose"
# custom:
#   example:
#     id: "all-well"
#     title: "A bond fund the Board chose"
#     facts: {"board-approved": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"board-approved": true}}
	answer.allow == true
}

# Example: The Treasurer buys stock on a tip
# The Board has not decided on it.
# The answer should be no.

# METADATA
# title: "The Treasurer buys stock on a tip"
# custom:
#   example:
#     id: "not-board"
#     title: "The Treasurer buys stock on a tip"
#     facts: {"board-approved": false}
#     expect: {allow: false, because: ["board"]}
test_not_board if {
	answer := policy.decision with input as {"facts": {"board-approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"board"}
}

# What it allows in "A bond fund the Board chose",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"board-approved": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["investing-mlts-funds"].decision`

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
