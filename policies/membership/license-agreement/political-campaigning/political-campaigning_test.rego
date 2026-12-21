# The examples of Political campaigning, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["political-campaigning_test"]

import data.handbook.mlt.policies["political-campaigning"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.www.policies["political-activity"] as standard
import rego.v1

# Example: A gardener canvasses for a candidate on their own time, as themselves
# It supports or opposes a candidate for public office,
# or their party and a gardener does it in their own name only,
# with nothing said or implied about MLT or the garden.
# The answer should be yes.

# METADATA
# title: "A gardener canvasses for a candidate on their own time, as themselves"
# custom:
#   example:
#     id: "own-time"
#     title: "A gardener canvasses for a candidate on their own time,
#       as themselves"
#     facts: {"for-or-against-a-candidate": true, "in-own-name": true}
#     expect: {allow: true}
test_own_time if {
	answer := policy.decision with input as {"facts": {"for-or-against-a-candidate": true, "in-own-name": true}}
	answer.allow == true
}

# Example: A candidate’s sign on the garden fence
# It supports or opposes a candidate for public office,
# or their party and it is done as, or seen as, the garden or MLT.
# The answer should be no.

# METADATA
# title: "A candidate’s sign on the garden fence"
# custom:
#   example:
#     id: "fence-sign"
#     title: "A candidate’s sign on the garden fence"
#     facts: {"for-or-against-a-candidate": true, "in-own-name": false}
#     expect: {allow: false, because: ["no-candidates"]}
test_fence_sign if {
	answer := policy.decision with input as {"facts": {"for-or-against-a-candidate": true, "in-own-name": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-candidates"}
}

# Example: A nonpartisan reminder to vote, posted by the group
# It does not support or oppose a candidate and it is done as, or seen as,
# the garden or MLT.
# The answer should be yes.

# METADATA
# title: "A nonpartisan reminder to vote, posted by the group"
# custom:
#   example:
#     id: "voter-drive"
#     title: "A nonpartisan reminder to vote, posted by the group"
#     facts: {"for-or-against-a-candidate": false, "in-own-name": false}
#     expect: {allow: true}
test_voter_drive if {
	answer := policy.decision with input as {"facts": {"for-or-against-a-candidate": false, "in-own-name": false}}
	answer.allow == true
}

# What it allows in "A gardener canvasses for a candidate on their own time,
# as themselves", nothing these documents follow refuses outright in the
# standard it answers.
test_own_time_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"for-or-against-a-candidate": true,
		"in-own-name": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "A nonpartisan reminder to vote, posted by the group",
# nothing these documents follow refuses outright in the standard it answers.
test_voter_drive_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"for-or-against-a-candidate": false,
		"in-own-name": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A candidate’s sign on the garden fence",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_fence_sign_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"for-or-against-a-candidate": true,
		"in-own-name": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A candidate’s sign on the garden fence",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_fence_sign_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"for-or-against-a-candidate": true,
		"in-own-name": false,
		"clause": "www.fairgarden.org/policies/political-activity",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["political-campaigning"].decision`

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
