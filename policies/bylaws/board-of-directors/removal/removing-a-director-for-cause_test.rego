# The examples of Removing a Director for cause, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["removing-a-director-for-cause_test"]

import data.handbook.mlt.policies["removing-a-director-for-cause"] as policy
import rego.v1

# Example: Ten of fifteen Directors vote to remove, eleven present,
# after 14 days’ notice
# The number of Directors voting to remove is 10 (66.7%),
# the number of Directors in office is 15, the number of Directors present is 11
# (73.3%), the number of Directors on the entire Board is 15,
# the time between the certified letter giving notice and the cause,
# and the meeting is 14 days, and the Director could answer the charges,
# with witnesses and counsel, at a recorded meeting.
# The answer should be yes.

# METADATA
# title: "Ten of fifteen Directors vote to remove, eleven present, after 14 days’ notice"
# custom:
#   example:
#     id: "removed"
#     title: "Ten of fifteen Directors vote to remove, eleven present,
#       after 14 days’ notice"
#     facts:
#       "votes-for": 10
#       "in-office": 15
#       present: 11
#       "entire-body": 15
#       "notice-days": 14
#       heard: true
#     expect: {allow: true}
test_removed if {
	answer := policy.decision with input as {"facts": {
		"votes-for": 10,
		"in-office": 15,
		"present": 11,
		"entire-body": 15,
		"notice-days": 14,
		"heard": true,
	}}
	answer.allow == true
}

# Example: Nine of fifteen vote to remove
# The number of Directors voting to remove is 9 (60%),
# the number of Directors in office is 15, the number of Directors present is 12
# (80%), the number of Directors on the entire Board is 15,
# the time between the certified letter giving notice and the cause,
# and the meeting is 14 days, and the Director could answer the charges,
# with witnesses and counsel, at a recorded meeting.
# The answer should be no, because of (a).

# METADATA
# title: "Nine of fifteen vote to remove"
# custom:
#   example:
#     id: "nine-of-fifteen"
#     title: "Nine of fifteen vote to remove"
#     facts:
#       "votes-for": 9
#       "in-office": 15
#       present: 12
#       "entire-body": 15
#       "notice-days": 14
#       heard: true
#     expect: {allow: false, because: ["two-thirds"]}
test_nine_of_fifteen if {
	answer := policy.decision with input as {"facts": {
		"votes-for": 9,
		"in-office": 15,
		"present": 12,
		"entire-body": 15,
		"notice-days": 14,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-thirds"}
}

# Example: Ten vote to remove, with seven of fifteen there
# The number of Directors voting to remove is 10 (66.7%),
# the number of Directors in office is 15, the number of Directors present is 7
# (46.7%), the number of Directors on the entire Board is 15,
# the time between the certified letter giving notice and the cause,
# and the meeting is 14 days, and the Director could answer the charges,
# with witnesses and counsel, at a recorded meeting.
# The answer should be no, because of (b).

# METADATA
# title: "Ten vote to remove, with seven of fifteen there"
# custom:
#   example:
#     id: "thin-meeting"
#     title: "Ten vote to remove, with seven of fifteen there"
#     facts:
#       "votes-for": 10
#       "in-office": 15
#       present: 7
#       "entire-body": 15
#       "notice-days": 14
#       heard: true
#     expect: {allow: false, because: ["most-present"]}
test_thin_meeting if {
	answer := policy.decision with input as {"facts": {
		"votes-for": 10,
		"in-office": 15,
		"present": 7,
		"entire-body": 15,
		"notice-days": 14,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"most-present"}
}

# Example: Notice sent 5 days before
# The number of Directors voting to remove is 10 (66.7%),
# the number of Directors in office is 15, the number of Directors present is 11
# (73.3%), the number of Directors on the entire Board is 15,
# the time between the certified letter giving notice and the cause,
# and the meeting is 5 days, and the Director could answer the charges,
# with witnesses and counsel, at a recorded meeting.
# The answer should be no, because of (c).

# METADATA
# title: "Notice sent 5 days before"
# custom:
#   example:
#     id: "short-notice"
#     title: "Notice sent 5 days before"
#     facts:
#       "votes-for": 10
#       "in-office": 15
#       present: 11
#       "entire-body": 15
#       "notice-days": 5
#       heard: true
#     expect: {allow: false, because: ["notice"]}
test_short_notice if {
	answer := policy.decision with input as {"facts": {
		"votes-for": 10,
		"in-office": 15,
		"present": 11,
		"entire-body": 15,
		"notice-days": 5,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"notice"}
}

# Example: The Director was not given a chance to answer
# The number of Directors voting to remove is 10 (66.7%),
# the number of Directors in office is 15, the number of Directors present is 11
# (73.3%), the number of Directors on the entire Board is 15,
# the time between the certified letter giving notice and the cause,
# and the meeting is 14 days, and the Director could not answer the charges at a
# recorded meeting.
# The answer should be no, because of (d).

# METADATA
# title: "The Director was not given a chance to answer"
# custom:
#   example:
#     id: "not-heard"
#     title: "The Director was not given a chance to answer"
#     facts:
#       "votes-for": 10
#       "in-office": 15
#       present: 11
#       "entire-body": 15
#       "notice-days": 14
#       heard: false
#     expect: {allow: false, because: ["heard"]}
test_not_heard if {
	answer := policy.decision with input as {"facts": {
		"votes-for": 10,
		"in-office": 15,
		"present": 11,
		"entire-body": 15,
		"notice-days": 14,
		"heard": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"heard"}
}
