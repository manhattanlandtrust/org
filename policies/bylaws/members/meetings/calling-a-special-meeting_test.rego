# The examples of Calling a special meeting of the Members, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["calling-a-special-meeting_test"]

import data.handbook.mlt.policies["calling-a-special-meeting"] as policy
import data.org.fairgarden.meetings.policies["special-meetings"] as standard
import rego.v1

# Example: Two Directors call it
# The number of Directors calling it is 2, no officer calls it,
# the number of Member Gardens that signed a written demand to the Secretary is
# 0 (0%), and the number of Member Gardens that may vote is 30.
# The answer should be yes.

# METADATA
# title: "Two Directors call it"
# custom:
#   example:
#     id: "two-directors"
#     title: "Two Directors call it"
#     facts:
#       "directors-calling": 2
#       "officer-calling": false
#       "members-demanding": 0
#       "voting-members": 30
#     expect: {allow: true}
test_two_directors if {
	answer := policy.decision with input as {"facts": {
		"directors-calling": 2,
		"officer-calling": false,
		"members-demanding": 0,
		"voting-members": 30,
	}}
	answer.allow == true
}

# Example: Three of thirty gardens demand it in writing
# The number of Directors calling it is 0, no officer calls it,
# the number of Member Gardens that signed a written demand to the Secretary is
# 3 (10%), and the number of Member Gardens that may vote is 30.
# The answer should be yes.

# METADATA
# title: "Three of thirty gardens demand it in writing"
# custom:
#   example:
#     id: "gardens"
#     title: "Three of thirty gardens demand it in writing"
#     facts:
#       "directors-calling": 0
#       "officer-calling": false
#       "members-demanding": 3
#       "voting-members": 30
#     expect: {allow: true}
test_gardens if {
	answer := policy.decision with input as {"facts": {
		"directors-calling": 0,
		"officer-calling": false,
		"members-demanding": 3,
		"voting-members": 30,
	}}
	answer.allow == true
}

# Example: One Director wants it
# The number of Directors calling it is 1, no officer calls it,
# the number of Member Gardens that signed a written demand to the Secretary is
# 2 (6.7%), and the number of Member Gardens that may vote is 30.
# The answer should be no.

# METADATA
# title: "One Director wants it"
# custom:
#   example:
#     id: "one-director"
#     title: "One Director wants it"
#     facts:
#       "directors-calling": 1
#       "officer-calling": false
#       "members-demanding": 2
#       "voting-members": 30
#     expect: {allow: false, because: ["called"]}
test_one_director if {
	answer := policy.decision with input as {"facts": {
		"directors-calling": 1,
		"officer-calling": false,
		"members-demanding": 2,
		"voting-members": 30,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"called"}
}

# What it allows in "Two Directors call it", nothing these documents follow
# refuses outright in the standard it answers.
test_two_directors_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"directors-calling": 2,
		"officer-calling": false,
		"members-demanding": 0,
		"voting-members": 30,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Three of thirty gardens demand it in writing",
# nothing these documents follow refuses outright in the standard it answers.
test_gardens_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"directors-calling": 0,
		"officer-calling": false,
		"members-demanding": 3,
		"voting-members": 30,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["calling-a-special-meeting"].decision`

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
