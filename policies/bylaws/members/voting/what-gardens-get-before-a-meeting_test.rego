# The examples of What gardens get before a meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["what-gardens-get-before-a-meeting_test"]

import data.handbook.mlt.policies["what-gardens-get-before-a-meeting"] as policy
import rego.v1

# Example: Everything sent twelve business days ahead, the list certified
# The time between sending the draft minutes, financial reports,
# agenda and what is to be voted on, and the meeting is 12 business days
# and the certified list of those who may vote is ready for whoever presides.
# The answer should be yes.

# METADATA
# title: "Everything sent twelve business days ahead, the list certified"
# custom:
#   example:
#     id: "all-well"
#     title: "Everything sent twelve business days ahead, the list certified"
#     facts: {"business-days-ahead": 12, "voter-list-ready": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"business-days-ahead": 12, "voter-list-ready": true}}
	answer.allow == true
}

# Example: The agenda sent a week ahead
# The time between sending the draft minutes, financial reports,
# agenda and what is to be voted on, and the meeting is 5 business days
# and the certified list of those who may vote is ready for whoever presides.
# The answer should be no, because of (a).

# METADATA
# title: "The agenda sent a week ahead"
# custom:
#   example:
#     id: "not-in-time"
#     title: "The agenda sent a week ahead"
#     facts: {"business-days-ahead": 5, "voter-list-ready": true}
#     expect: {allow: false, because: ["in-time"]}
test_not_in_time if {
	answer := policy.decision with input as {"facts": {"business-days-ahead": 5, "voter-list-ready": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"in-time"}
}

# Example: Nobody has the list of who may vote
# The time between sending the draft minutes, financial reports,
# agenda and what is to be voted on, and the meeting is 12 business days
# and there is no certified list of who may vote.
# The answer should be no, because of (b).

# METADATA
# title: "Nobody has the list of who may vote"
# custom:
#   example:
#     id: "not-list"
#     title: "Nobody has the list of who may vote"
#     facts: {"business-days-ahead": 12, "voter-list-ready": false}
#     expect: {allow: false, because: ["list"]}
test_not_list if {
	answer := policy.decision with input as {"facts": {"business-days-ahead": 12, "voter-list-ready": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"list"}
}
