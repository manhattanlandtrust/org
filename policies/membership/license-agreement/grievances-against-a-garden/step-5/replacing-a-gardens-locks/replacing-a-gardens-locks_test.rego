# The examples of Replacing a garden’s locks, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["replacing-a-gardens-locks_test"]

import data.handbook.mlt.policies["replacing-a-gardens-locks"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: Asked for in May, not given, and the letter signed for
# The Board of Directors required the group to give MLT a key,
# the group did not give it within a reasonable time,
# and a certified letter saying so was sent to its chairperson
# or contact person, return receipt requested.
# The answer should be yes.

# METADATA
# title: "Asked for in May, not given, and the letter signed for"
# custom:
#   example:
#     id: "all-well"
#     title: "Asked for in May, not given, and the letter signed for"
#     facts:
#       "key-required": true
#       "key-not-given": true
#       "certified-letter-sent": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"key-required": true,
		"key-not-given": true,
		"certified-letter-sent": true,
	}}
	answer.allow == true
}

# Example: Locks cut before the Board asked for a key
# The Board never required a key, the group did not give it within a reasonable
# time, and a certified letter saying so was sent to its chairperson
# or contact person, return receipt requested.
# The answer should be no, because of (a).

# METADATA
# title: "Locks cut before the Board asked for a key"
# custom:
#   example:
#     id: "not-key-required"
#     title: "Locks cut before the Board asked for a key"
#     facts:
#       "key-required": false
#       "key-not-given": true
#       "certified-letter-sent": true
#     expect: {allow: false, because: ["key-required"]}
test_not_key_required if {
	answer := policy.decision with input as {"facts": {
		"key-required": false,
		"key-not-given": true,
		"certified-letter-sent": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"key-required"}
}

# Example: A day after asking
# The Board of Directors required the group to give MLT a key,
# the group gave the key, or its time is not up, and a certified letter saying
# so was sent to its chairperson or contact person, return receipt requested.
# The answer should be no, because of (b).

# METADATA
# title: "A day after asking"
# custom:
#   example:
#     id: "not-key-not-given"
#     title: "A day after asking"
#     facts:
#       "key-required": true
#       "key-not-given": false
#       "certified-letter-sent": true
#     expect: {allow: false, because: ["key-not-given"]}
test_not_key_not_given if {
	answer := policy.decision with input as {"facts": {
		"key-required": true,
		"key-not-given": false,
		"certified-letter-sent": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"key-not-given"}
}

# Example: Only a phone call
# The Board of Directors required the group to give MLT a key,
# the group did not give it within a reasonable time,
# and no certified letter was sent.
# The answer should be no, because of (c).

# METADATA
# title: "Only a phone call"
# custom:
#   example:
#     id: "not-certified-letter-sent"
#     title: "Only a phone call"
#     facts:
#       "key-required": true
#       "key-not-given": true
#       "certified-letter-sent": false
#     expect: {allow: false, because: ["certified-letter-sent"]}
test_not_certified_letter_sent if {
	answer := policy.decision with input as {"facts": {
		"key-required": true,
		"key-not-given": true,
		"certified-letter-sent": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"certified-letter-sent"}
}

# What it refuses in "Locks cut before the Board asked for a key",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_key_required_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"key-required": false,
		"key-not-given": true,
		"certified-letter-sent": true,
		"clause": "replacing-a-gardens-locks",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A day after asking", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_key_not_given_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"key-required": true,
		"key-not-given": false,
		"certified-letter-sent": true,
		"clause": "replacing-a-gardens-locks",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Only a phone call", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_certified_letter_sent_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"key-required": true,
		"key-not-given": true,
		"certified-letter-sent": false,
		"clause": "replacing-a-gardens-locks",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
