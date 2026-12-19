# The examples of Who may be an officer, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["who-may-be-an-officer_test"]

import data.handbook.mlt.policies["who-may-be-an-officer"] as policy
import rego.v1

# Example: A Director standing for Treasurer
# The candidate is a Director, it would not make the candidate both President
# and Secretary, the candidate has not just served two terms in a row in this
# office, the number of Directors voting to set aside the two-term limit is 0
# (0%), and the number of Directors on the entire Board is 15.
# The answer should be yes.

# METADATA
# title: "A Director standing for Treasurer"
# custom:
#   example:
#     id: "treasurer"
#     title: "A Director standing for Treasurer"
#     facts:
#       "is-director": true
#       "president-and-secretary": false
#       "served-two-terms": false
#       "set-aside-votes": 0
#       "entire-body": 15
#     expect: {allow: true}
test_treasurer if {
	answer := policy.decision with input as {"facts": {
		"is-director": true,
		"president-and-secretary": false,
		"served-two-terms": false,
		"set-aside-votes": 0,
		"entire-body": 15,
	}}
	answer.allow == true
}

# Example: A gardener who is not on the Board
# The candidate is not a Director, it would not make the candidate both
# President and Secretary, the candidate has not just served two terms in a row
# in this office, the number of Directors voting to set aside the two-term limit
# is 0 (0%), and the number of Directors on the entire Board is 15.
# The answer should be no, because of (a).

# METADATA
# title: "A gardener who is not on the Board"
# custom:
#   example:
#     id: "not-a-director"
#     title: "A gardener who is not on the Board"
#     facts:
#       "is-director": false
#       "president-and-secretary": false
#       "served-two-terms": false
#       "set-aside-votes": 0
#       "entire-body": 15
#     expect: {allow: false, because: ["director"]}
test_not_a_director if {
	answer := policy.decision with input as {"facts": {
		"is-director": false,
		"president-and-secretary": false,
		"served-two-terms": false,
		"set-aside-votes": 0,
		"entire-body": 15,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"director"}
}

# Example: The President standing for Secretary as well
# The candidate is a Director, it would make the candidate both President
# and Secretary, the candidate has not just served two terms in a row in this
# office, the number of Directors voting to set aside the two-term limit is 0
# (0%), and the number of Directors on the entire Board is 15.
# The answer should be no, because of (b).

# METADATA
# title: "The President standing for Secretary as well"
# custom:
#   example:
#     id: "both"
#     title: "The President standing for Secretary as well"
#     facts:
#       "is-director": true
#       "president-and-secretary": true
#       "served-two-terms": false
#       "set-aside-votes": 0
#       "entire-body": 15
#     expect: {allow: false, because: ["two-offices"]}
test_both if {
	answer := policy.decision with input as {"facts": {
		"is-director": true,
		"president-and-secretary": true,
		"served-two-terms": false,
		"set-aside-votes": 0,
		"entire-body": 15,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-offices"}
}

# Example: A President after two terms, whom ten of fifteen Directors keep
# The candidate is a Director, it would not make the candidate both President
# and Secretary, the candidate has just served two terms in a row in this
# office, the number of Directors voting to set aside the two-term limit is 10
# (66.7%), and the number of Directors on the entire Board is 15.
# The answer should be yes.

# METADATA
# title: "A President after two terms, whom ten of fifteen Directors keep"
# custom:
#   example:
#     id: "kept-on"
#     title: "A President after two terms, whom ten of fifteen Directors keep"
#     facts:
#       "is-director": true
#       "president-and-secretary": false
#       "served-two-terms": true
#       "set-aside-votes": 10
#       "entire-body": 15
#     expect: {allow: true}
test_kept_on if {
	answer := policy.decision with input as {"facts": {
		"is-director": true,
		"president-and-secretary": false,
		"served-two-terms": true,
		"set-aside-votes": 10,
		"entire-body": 15,
	}}
	answer.allow == true
}

# Example: A President after two terms, whom nine of fifteen would keep
# The candidate is a Director, it would not make the candidate both President
# and Secretary, the candidate has just served two terms in a row in this
# office, the number of Directors voting to set aside the two-term limit is 9
# (60%), and the number of Directors on the entire Board is 15.
# The answer should be no, because of (c).

# METADATA
# title: "A President after two terms, whom nine of fifteen would keep"
# custom:
#   example:
#     id: "third-term"
#     title: "A President after two terms, whom nine of fifteen would keep"
#     facts:
#       "is-director": true
#       "president-and-secretary": false
#       "served-two-terms": true
#       "set-aside-votes": 9
#       "entire-body": 15
#     expect: {allow: false, because: ["two-terms"]}
test_third_term if {
	answer := policy.decision with input as {"facts": {
		"is-director": true,
		"president-and-secretary": false,
		"served-two-terms": true,
		"set-aside-votes": 9,
		"entire-body": 15,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-terms"}
}
