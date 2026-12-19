# The examples of A Member Garden’s vote, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-member-garden-votes_test"]

import data.handbook.mlt.policies["a-member-garden-votes"] as policy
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
