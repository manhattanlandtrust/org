# The examples of Filling a vacancy on the Board, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["filling-a-board-vacancy_test"]

import data.handbook.mlt.policies["filling-a-board-vacancy"] as policy
import data.org.fairgarden.membership.policies.vacancies as standard
import rego.v1

# Example: Seven of twelve Directors vote for a gardener
# The number of Directors voting for them is 7 (58.3%),
# the number of Directors in office is 12, and they can be expected to represent
# MLT’s interests.
# The answer should be yes.

# METADATA
# title: "Seven of twelve Directors vote for a gardener"
# custom:
#   example:
#     id: "all-well"
#     title: "Seven of twelve Directors vote for a gardener"
#     facts: {"votes-for": 7, "in-office": 12, "can-represent": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"votes-for": 7, "in-office": 12, "can-represent": true}}
	answer.allow == true
}

# Example: Six of twelve
# The number of Directors voting for them is 6 (50%),
# the number of Directors in office is 12, and they can be expected to represent
# MLT’s interests.
# The answer should be no, because of (a).

# METADATA
# title: "Six of twelve"
# custom:
#   example:
#     id: "not-majority"
#     title: "Six of twelve"
#     facts: {"votes-for": 6, "in-office": 12, "can-represent": true}
#     expect: {allow: false, because: ["majority"]}
test_not_majority if {
	answer := policy.decision with input as {"facts": {"votes-for": 6, "in-office": 12, "can-represent": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# Example: A developer with a stake in a garden’s lot
# The number of Directors voting for them is 7 (58.3%),
# the number of Directors in office is 12, and they cannot be expected to
# represent MLT’s interests.
# The answer should be no, because of (b).

# METADATA
# title: "A developer with a stake in a garden’s lot"
# custom:
#   example:
#     id: "not-represents"
#     title: "A developer with a stake in a garden’s lot"
#     facts: {"votes-for": 7, "in-office": 12, "can-represent": false}
#     expect: {allow: false, because: ["represents"]}
test_not_represents if {
	answer := policy.decision with input as {"facts": {"votes-for": 7, "in-office": 12, "can-represent": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"represents"}
}

# What it allows in "Seven of twelve Directors vote for a gardener",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"votes-for": 7,
		"in-office": 12,
		"can-represent": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["filling-a-board-vacancy"].decision`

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
