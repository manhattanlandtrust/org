# The examples of The Nominations Committee, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-nominations-committee_test"]

import data.handbook.mlt.policies["the-nominations-committee"] as policy
import rego.v1

# Example: Five members, three of them gardeners, elected at the Annual Meeting
# The number of its members is 5, the number of them
# who are Gardeners is 3 (60%), and the Members elected them by majority at the
# Annual Meeting.
# The answer should be yes.

# METADATA
# title: "Five members, three of them gardeners, elected at the Annual Meeting"
# custom:
#   example:
#     id: "all-well"
#     title: "Five members, three of them gardeners,
#       elected at the Annual Meeting"
#     facts:
#       "committee-size": 5
#       "members-on-it": 3
#       "elected-by-majority": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"committee-size": 5,
		"members-on-it": 3,
		"elected-by-majority": true,
	}}
	answer.allow == true
}

# Example: Two members
# The number of its members is 2, the number of them
# who are Gardeners is 2 (100%), and the Members elected them by majority at the
# Annual Meeting.
# The answer should be no, because of (a).

# METADATA
# title: "Two members"
# custom:
#   example:
#     id: "not-three"
#     title: "Two members"
#     facts:
#       "committee-size": 2
#       "members-on-it": 2
#       "elected-by-majority": true
#     expect: {allow: false, because: ["three"]}
test_not_three if {
	answer := policy.decision with input as {"facts": {
		"committee-size": 2,
		"members-on-it": 2,
		"elected-by-majority": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"three"}
}

# Example: Nine members
# The number of its members is 9, the number of them
# who are Gardeners is 6 (66.7%), and the Members elected them by majority at
# the Annual Meeting.
# The answer should be no, because of (b).

# METADATA
# title: "Nine members"
# custom:
#   example:
#     id: "not-seven"
#     title: "Nine members"
#     facts:
#       "committee-size": 9
#       "members-on-it": 6
#       "elected-by-majority": true
#     expect: {allow: false, because: ["seven"]}
test_not_seven if {
	answer := policy.decision with input as {"facts": {
		"committee-size": 9,
		"members-on-it": 6,
		"elected-by-majority": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"seven"}
}

# Example: Two gardeners of five
# The number of its members is 5, the number of them
# who are Gardeners is 2 (40%), and the Members elected them by majority at the
# Annual Meeting.
# The answer should be no, because of (c).

# METADATA
# title: "Two gardeners of five"
# custom:
#   example:
#     id: "not-gardeners"
#     title: "Two gardeners of five"
#     facts:
#       "committee-size": 5
#       "members-on-it": 2
#       "elected-by-majority": true
#     expect: {allow: false, because: ["gardeners"]}
test_not_gardeners if {
	answer := policy.decision with input as {"facts": {
		"committee-size": 5,
		"members-on-it": 2,
		"elected-by-majority": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"gardeners"}
}

# Example: Appointed by the President
# The number of its members is 5, the number of them
# who are Gardeners is 3 (60%), and the Members did not elect them.
# The answer should be no, because of (d).

# METADATA
# title: "Appointed by the President"
# custom:
#   example:
#     id: "not-elected"
#     title: "Appointed by the President"
#     facts:
#       "committee-size": 5
#       "members-on-it": 3
#       "elected-by-majority": false
#     expect: {allow: false, because: ["elected"]}
test_not_elected if {
	answer := policy.decision with input as {"facts": {
		"committee-size": 5,
		"members-on-it": 3,
		"elected-by-majority": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"elected"}
}
