# The examples of A Member Garden’s vote, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-member-garden-votes_test"]

import data.handbook.mlt.policies["a-member-garden-votes"] as policy
import data.org.fairgarden.membership.policies.voting as standard
import rego.v1

# Example: The garden’s Representative votes for it at the Annual Meeting
# The Member Garden is in good standing, the garden is present at the meeting in
# person, and whoever votes for it is its elected Representative or Alternate.
# The answer should be yes.

# METADATA
# title: "The garden’s Representative votes for it at the Annual Meeting"
# custom:
#   example:
#     id: "representative-votes"
#     title: "The garden’s Representative votes for it at the Annual Meeting"
#     facts:
#       "in-good-standing": true
#       present: true
#       "through-representative": true
#     expect: {allow: true}
test_representative_votes if {
	answer := policy.decision with input as {"facts": {
		"in-good-standing": true,
		"present": true,
		"through-representative": true,
	}}
	answer.allow == true
}

# Example: A garden on probation, behind on its dues
# The Member Garden is not in good standing, the garden is present at the
# meeting in person, and whoever votes for it is its elected Representative
# or Alternate.
# The answer should be no, because of (a).

# METADATA
# title: "A garden on probation, behind on its dues"
# custom:
#   example:
#     id: "not-in-good-standing"
#     title: "A garden on probation, behind on its dues"
#     facts:
#       "in-good-standing": false
#       present: true
#       "through-representative": true
#     expect: {allow: false, because: ["good-standing"]}
test_not_in_good_standing if {
	answer := policy.decision with input as {"facts": {
		"in-good-standing": false,
		"present": true,
		"through-representative": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"good-standing"}
}

# Example: A gardener who was not elected tries to vote for the garden
# The Member Garden is in good standing, the garden is present at the meeting in
# person, and whoever would vote for it is not its elected Representative
# or Alternate.
# The answer should be no, because of (c).

# METADATA
# title: "A gardener who was not elected tries to vote for the garden"
# custom:
#   example:
#     id: "any-gardener"
#     title: "A gardener who was not elected tries to vote for the garden"
#     facts:
#       "in-good-standing": true
#       present: true
#       "through-representative": false
#     expect: {allow: false, because: ["representative"]}
test_any_gardener if {
	answer := policy.decision with input as {"facts": {
		"in-good-standing": true,
		"present": true,
		"through-representative": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"representative"}
}

# What it allows in "The garden’s Representative votes for it at the Annual
# Meeting", nothing these documents follow refuses outright in the standard
# it answers.
test_representative_votes_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-good-standing": true,
		"present": true,
		"through-representative": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["a-member-garden-votes"].decision`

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
