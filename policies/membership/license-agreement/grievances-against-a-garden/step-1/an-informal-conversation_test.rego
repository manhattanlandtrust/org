# The examples of Step one: an informal conversation, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["an-informal-conversation_test"]

import data.handbook.mlt.policies["an-informal-conversation"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A call with the chair about what to fix
# MLT spoke, in person or by phone, with the group’s chairperson
# or contact person and they discussed the reason
# and the improvements the group must make.
# The answer should be yes.

# METADATA
# title: "A call with the chair about what to fix"
# custom:
#   example:
#     id: "all-well"
#     title: "A call with the chair about what to fix"
#     facts: {"spoke-with-contact": true, "discussed-improvements": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"spoke-with-contact": true, "discussed-improvements": true}}
	answer.allow == true
}

# Example: An email to a member who left
# Nobody spoke with the group and they discussed the reason
# and the improvements the group must make.
# The answer should be no, because of (a).

# METADATA
# title: "An email to a member who left"
# custom:
#   example:
#     id: "not-spoke"
#     title: "An email to a member who left"
#     facts: {"spoke-with-contact": false, "discussed-improvements": true}
#     expect: {allow: false, because: ["spoke"]}
test_not_spoke if {
	answer := policy.decision with input as {"facts": {"spoke-with-contact": false, "discussed-improvements": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"spoke"}
}

# Example: A chat about something else
# MLT spoke, in person or by phone, with the group’s chairperson
# or contact person and they did not discuss what the group must improve.
# The answer should be no, because of (b).

# METADATA
# title: "A chat about something else"
# custom:
#   example:
#     id: "not-discussed"
#     title: "A chat about something else"
#     facts: {"spoke-with-contact": true, "discussed-improvements": false}
#     expect: {allow: false, because: ["discussed"]}
test_not_discussed if {
	answer := policy.decision with input as {"facts": {"spoke-with-contact": true, "discussed-improvements": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"discussed"}
}

# What it refuses in "An email to a member who left",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_spoke_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"spoke-with-contact": false,
		"discussed-improvements": true,
		"clause": "an-informal-conversation",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A chat about something else",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_discussed_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"spoke-with-contact": true,
		"discussed-improvements": false,
		"clause": "an-informal-conversation",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
