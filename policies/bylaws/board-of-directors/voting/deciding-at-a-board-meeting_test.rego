# The examples of Deciding at a meeting of the Board, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["deciding-at-a-board-meeting_test"]

import data.handbook.mlt.policies["deciding-at-a-board-meeting"] as policy
import data.org.fairgarden.meetings.policies["board-decisions"] as standard
import rego.v1

# Example: Six of nine present vote for an ordinary decision,
# of a Board of fifteen
# The number of Directors present is 9 (60%), the number of Directors on the
# entire Board is 15, the number of Directors voting for it is 6 (40%),
# and it does not concern all or nearly all of MLT’s property or assets.
# The answer should be yes.

# METADATA
# title: "Six of nine present vote for an ordinary decision, of a Board of fifteen"
# custom:
#   example:
#     id: "ordinary"
#     title: "Six of nine present vote for an ordinary decision,
#       of a Board of fifteen"
#     facts:
#       present: 9
#       "entire-body": 15
#       "votes-for": 6
#       "all-assets": false
#     expect: {allow: true}
test_ordinary if {
	answer := policy.decision with input as {"facts": {
		"present": 9,
		"entire-body": 15,
		"votes-for": 6,
		"all-assets": false,
	}}
	answer.allow == true
}

# Example: Seven of fifteen there
# The number of Directors present is 7 (46.7%), the number of Directors on the
# entire Board is 15, the number of Directors voting for it is 7 (46.7%),
# and it does not concern all or nearly all of MLT’s property or assets.
# The answer should be no, because of (a).

# METADATA
# title: "Seven of fifteen there"
# custom:
#   example:
#     id: "no-quorum"
#     title: "Seven of fifteen there"
#     facts:
#       present: 7
#       "entire-body": 15
#       "votes-for": 7
#       "all-assets": false
#     expect: {allow: false, because: ["quorum"]}
test_no_quorum if {
	answer := policy.decision with input as {"facts": {
		"present": 7,
		"entire-body": 15,
		"votes-for": 7,
		"all-assets": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"quorum"}
}

# Example: Five of ten present vote for it
# The number of Directors present is 10 (66.7%), the number of Directors on the
# entire Board is 15, the number of Directors voting for it is 5 (33.3%),
# and it does not concern all or nearly all of MLT’s property or assets.
# The answer should be no, because of (b).

# METADATA
# title: "Five of ten present vote for it"
# custom:
#   example:
#     id: "tied"
#     title: "Five of ten present vote for it"
#     facts:
#       present: 10
#       "entire-body": 15
#       "votes-for": 5
#       "all-assets": false
#     expect: {allow: false, because: ["majority"]}
test_tied if {
	answer := policy.decision with input as {"facts": {
		"present": 10,
		"entire-body": 15,
		"votes-for": 5,
		"all-assets": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}

# Example: Ten of fifteen vote to sell nearly all of MLT’s land
# The number of Directors present is 12 (80%), the number of Directors on the
# entire Board is 15, the number of Directors voting for it is 10 (66.7%),
# and it buys, sells, mortgages, leases or disposes of all
# or nearly all of MLT’s property or assets.
# The answer should be yes.

# METADATA
# title: "Ten of fifteen vote to sell nearly all of MLT’s land"
# custom:
#   example:
#     id: "selling-everything"
#     title: "Ten of fifteen vote to sell nearly all of MLT’s land"
#     facts:
#       present: 12
#       "entire-body": 15
#       "votes-for": 10
#       "all-assets": true
#     expect: {allow: true}
test_selling_everything if {
	answer := policy.decision with input as {"facts": {
		"present": 12,
		"entire-body": 15,
		"votes-for": 10,
		"all-assets": true,
	}}
	answer.allow == true
}

# Example: Nine of fifteen vote to sell nearly all of it
# The number of Directors present is 12 (80%), the number of Directors on the
# entire Board is 15, the number of Directors voting for it is 9 (60%),
# and it buys, sells, mortgages, leases or disposes of all
# or nearly all of MLT’s property or assets.
# The answer should be no, because of (c).

# METADATA
# title: "Nine of fifteen vote to sell nearly all of it"
# custom:
#   example:
#     id: "selling-with-nine"
#     title: "Nine of fifteen vote to sell nearly all of it"
#     facts:
#       present: 12
#       "entire-body": 15
#       "votes-for": 9
#       "all-assets": true
#     expect: {allow: false, because: ["two-thirds"]}
test_selling_with_nine if {
	answer := policy.decision with input as {"facts": {
		"present": 12,
		"entire-body": 15,
		"votes-for": 9,
		"all-assets": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-thirds"}
}

# What it allows in "Six of nine present vote for an ordinary decision,
# of a Board of fifteen", nothing these documents follow refuses outright in the
# standard it answers.
test_ordinary_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"present": 9,
		"entire-body": 15,
		"votes-for": 6,
		"all-assets": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Ten of fifteen vote to sell nearly all of MLT’s land",
# nothing these documents follow refuses outright in the standard it answers.
test_selling_everything_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"present": 12,
		"entire-body": 15,
		"votes-for": 10,
		"all-assets": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["deciding-at-a-board-meeting"].decision`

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
