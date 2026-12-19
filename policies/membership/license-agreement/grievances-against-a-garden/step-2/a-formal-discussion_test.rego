# The examples of Step two: a formal discussion, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-formal-discussion_test"]

import data.handbook.mlt.policies["a-formal-discussion"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A letter, then a meeting
# The Garden Operations and Maintenance Committee’s chair sent the group’s chair
# or contact a letter explaining the situation and a formal discussion followed,
# in person or by phone.
# The answer should be yes.

# METADATA
# title: "A letter, then a meeting"
# custom:
#   example:
#     id: "all-well"
#     title: "A letter, then a meeting"
#     facts: {"letter-sent": true, "discussion-followed": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"letter-sent": true, "discussion-followed": true}}
	answer.allow == true
}

# Example: Only a phone call
# No letter was sent and a formal discussion followed, in person or by phone.
# The answer should be no, because of (a).

# METADATA
# title: "Only a phone call"
# custom:
#   example:
#     id: "not-letter"
#     title: "Only a phone call"
#     facts: {"letter-sent": false, "discussion-followed": true}
#     expect: {allow: false, because: ["letter"]}
test_not_letter if {
	answer := policy.decision with input as {"facts": {"letter-sent": false, "discussion-followed": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"letter"}
}

# Example: A letter nobody followed up
# The Garden Operations and Maintenance Committee’s chair sent the group’s chair
# or contact a letter explaining the situation and no discussion followed.
# The answer should be no, because of (b).

# METADATA
# title: "A letter nobody followed up"
# custom:
#   example:
#     id: "not-discussion"
#     title: "A letter nobody followed up"
#     facts: {"letter-sent": true, "discussion-followed": false}
#     expect: {allow: false, because: ["discussion"]}
test_not_discussion if {
	answer := policy.decision with input as {"facts": {"letter-sent": true, "discussion-followed": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"discussion"}
}

# What it refuses in "Only a phone call", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_letter_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"letter-sent": false,
		"discussion-followed": true,
		"clause": "a-formal-discussion",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A letter nobody followed up",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_discussion_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"letter-sent": true,
		"discussion-followed": false,
		"clause": "a-formal-discussion",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
