# The examples of Paying a Director, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["paying-a-director_test"]

import data.handbook.mlt.policies["paying-a-director"] as policy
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
