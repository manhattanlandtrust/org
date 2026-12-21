# The examples of Removing an officer, as tests: opa test shows whether the
# rules give the answers the organization says they should.
package handbook.mlt.tests["removing-an-officer_test"]

import data.handbook.mlt.policies["removing-an-officer"] as policy
import data.org.fairgarden.membership.policies["officer-removal"] as standard
import rego.v1

# Example: Ten of fifteen Directors vote to remove
# The number of Directors voting to remove is 10 (66.7%)
# and the number of Directors on the entire Board is 15.
# The answer should be yes.

# METADATA
# title: "Ten of fifteen Directors vote to remove"
# custom:
#   example:
#     id: "all-well"
#     title: "Ten of fifteen Directors vote to remove"
#     facts: {"votes-for": 10, "entire-body": 15}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"votes-for": 10, "entire-body": 15}}
	answer.allow == true
}

# Example: Nine of fifteen
# The number of Directors voting to remove is 9 (60%)
# and the number of Directors on the entire Board is 15.
# The answer should be no.

# METADATA
# title: "Nine of fifteen"
# custom:
#   example:
#     id: "not-two-thirds"
#     title: "Nine of fifteen"
#     facts: {"votes-for": 9, "entire-body": 15}
#     expect: {allow: false, because: ["two-thirds"]}
test_not_two_thirds if {
	answer := policy.decision with input as {"facts": {"votes-for": 9, "entire-body": 15}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-thirds"}
}

# What it allows in "Ten of fifteen Directors vote to remove",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"votes-for": 10, "entire-body": 15}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["removing-an-officer"].decision`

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
