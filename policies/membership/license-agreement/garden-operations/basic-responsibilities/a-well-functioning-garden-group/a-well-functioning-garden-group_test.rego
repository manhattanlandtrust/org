# The examples of A well-functioning garden group, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-well-functioning-garden-group_test"]

import data.handbook.mlt.policies["a-well-functioning-garden-group"] as policy
import data.org.fairgarden.growth.policies["minimum-members"] as standard
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A group of eight active members
# The number of the group’s active members is 8.
# The answer should be yes.

# METADATA
# title: "A group of eight active members"
# custom:
#   example:
#     id: "eight"
#     title: "A group of eight active members"
#     facts: {"active-members": 8}
#     expect: {allow: true}
test_eight if {
	answer := policy.decision with input as {"facts": {"active-members": 8}}
	answer.allow == true
}

# Example: A group of four active members
# The number of the group’s active members is 4.
# The answer should be no.

# METADATA
# title: "A group of four active members"
# custom:
#   example:
#     id: "four"
#     title: "A group of four active members"
#     facts: {"active-members": 4}
#     expect: {allow: false, because: ["five-members"]}
test_four if {
	answer := policy.decision with input as {"facts": {"active-members": 4}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"five-members"}
}

# What it allows in "A group of eight active members",
# nothing these documents follow refuses outright in the standard it answers.
test_eight_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"active-members": 8}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A group of four active members",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_four_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"active-members": 4}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A group of four active members",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_four_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"active-members": 4,
		"clause": "growth.fairgarden.org/policies/minimum-members",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["a-well-functioning-garden-group"].decision`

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
