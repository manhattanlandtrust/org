# The examples of Paying a Director, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["paying-a-director_test"]

import data.handbook.mlt.policies["paying-a-director"] as policy
import data.org.fairgarden.finances.policies.compensation as standard
import rego.v1

# Example: Paying back a Director’s train fare to a hearing
# It is a reasonable expense they had serving MLT
# and the Board decided it was reasonable.
# The answer should be yes.

# METADATA
# title: "Paying back a Director’s train fare to a hearing"
# custom:
#   example:
#     id: "all-well"
#     title: "Paying back a Director’s train fare to a hearing"
#     facts: {"reasonable-expense": true, "board-approved": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"reasonable-expense": true, "board-approved": true}}
	answer.allow == true
}

# Example: A fee for chairing meetings
# It is pay for their time and the Board decided it was reasonable.
# The answer should be no, because of (a).

# METADATA
# title: "A fee for chairing meetings"
# custom:
#   example:
#     id: "not-expenses"
#     title: "A fee for chairing meetings"
#     facts: {"reasonable-expense": false, "board-approved": true}
#     expect: {allow: false, because: ["expenses"]}
test_not_expenses if {
	answer := policy.decision with input as {"facts": {"reasonable-expense": false, "board-approved": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"expenses"}
}

# Example: An expense nobody approved
# It is a reasonable expense they had serving MLT
# and the Board has not decided it was reasonable.
# The answer should be no, because of (b).

# METADATA
# title: "An expense nobody approved"
# custom:
#   example:
#     id: "not-board"
#     title: "An expense nobody approved"
#     facts: {"reasonable-expense": true, "board-approved": false}
#     expect: {allow: false, because: ["board"]}
test_not_board if {
	answer := policy.decision with input as {"facts": {"reasonable-expense": true, "board-approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"board"}
}

# What it allows in "Paying back a Director’s train fare to a hearing",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"reasonable-expense": true,
		"board-approved": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["paying-a-director"].decision`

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
