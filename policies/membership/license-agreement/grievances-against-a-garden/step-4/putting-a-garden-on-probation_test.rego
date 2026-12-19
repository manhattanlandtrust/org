# The examples of Step four: probation, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["putting-a-garden-on-probation_test"]

import data.handbook.mlt.policies["putting-a-garden-on-probation"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: No improvement, everyone written to, the group heard
# The group did not improve within the time the committee set,
# every member of the group had a letter with the date, time, place and reasons,
# every Member Garden was told of the vote first,
# and the group could be heard before the vote.
# The answer should be yes.

# METADATA
# title: "No improvement, everyone written to, the group heard"
# custom:
#   example:
#     id: "all-well"
#     title: "No improvement, everyone written to, the group heard"
#     facts:
#       "improved-in-time": false
#       "members-written-to": true
#       "member-gardens-told": true
#       heard: true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"improved-in-time": false,
		"members-written-to": true,
		"member-gardens-told": true,
		"heard": true,
	}}
	answer.allow == true
}

# Example: The group fixed it
# The group improved within the time the committee set,
# every member of the group had a letter with the date, time, place and reasons,
# every Member Garden was told of the vote first,
# and the group could be heard before the vote.
# The answer should be no, because of (a).

# METADATA
# title: "The group fixed it"
# custom:
#   example:
#     id: "not-not-improved"
#     title: "The group fixed it"
#     facts:
#       "improved-in-time": true
#       "members-written-to": true
#       "member-gardens-told": true
#       heard: true
#     expect: {allow: false, because: ["not-improved"]}
test_not_not_improved if {
	answer := policy.decision with input as {"facts": {
		"improved-in-time": true,
		"members-written-to": true,
		"member-gardens-told": true,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-improved"}
}

# Example: Only the chair was told
# The group did not improve within the time the committee set,
# not every member had a letter, every Member Garden was told of the vote first,
# and the group could be heard before the vote.
# The answer should be no, because of (b).

# METADATA
# title: "Only the chair was told"
# custom:
#   example:
#     id: "not-written"
#     title: "Only the chair was told"
#     facts:
#       "improved-in-time": false
#       "members-written-to": false
#       "member-gardens-told": true
#       heard: true
#     expect: {allow: false, because: ["written"]}
test_not_written if {
	answer := policy.decision with input as {"facts": {
		"improved-in-time": false,
		"members-written-to": false,
		"member-gardens-told": true,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"written"}
}

# Example: The other gardens never heard
# The group did not improve within the time the committee set,
# every member of the group had a letter with the date, time, place and reasons,
# the Member Gardens were not told, and the group could be heard before
# the vote.
# The answer should be no, because of (c).

# METADATA
# title: "The other gardens never heard"
# custom:
#   example:
#     id: "not-told"
#     title: "The other gardens never heard"
#     facts:
#       "improved-in-time": false
#       "members-written-to": true
#       "member-gardens-told": false
#       heard: true
#     expect: {allow: false, because: ["told"]}
test_not_told if {
	answer := policy.decision with input as {"facts": {
		"improved-in-time": false,
		"members-written-to": true,
		"member-gardens-told": false,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"told"}
}

# Example: Voted on without hearing the group
# The group did not improve within the time the committee set,
# every member of the group had a letter with the date, time, place and reasons,
# every Member Garden was told of the vote first, and the group was not heard.
# The answer should be no, because of (d).

# METADATA
# title: "Voted on without hearing the group"
# custom:
#   example:
#     id: "not-heard"
#     title: "Voted on without hearing the group"
#     facts:
#       "improved-in-time": false
#       "members-written-to": true
#       "member-gardens-told": true
#       heard: false
#     expect: {allow: false, because: ["heard"]}
test_not_heard if {
	answer := policy.decision with input as {"facts": {
		"improved-in-time": false,
		"members-written-to": true,
		"member-gardens-told": true,
		"heard": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"heard"}
}

# What it refuses in "The group fixed it", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_not_improved_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"improved-in-time": true,
		"members-written-to": true,
		"member-gardens-told": true,
		"heard": true,
		"clause": "putting-a-garden-on-probation",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Only the chair was told", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_written_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"improved-in-time": false,
		"members-written-to": false,
		"member-gardens-told": true,
		"heard": true,
		"clause": "putting-a-garden-on-probation",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "The other gardens never heard",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_told_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"improved-in-time": false,
		"members-written-to": true,
		"member-gardens-told": false,
		"heard": true,
		"clause": "putting-a-garden-on-probation",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Voted on without hearing the group",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_heard_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"improved-in-time": false,
		"members-written-to": true,
		"member-gardens-told": true,
		"heard": false,
		"clause": "putting-a-garden-on-probation",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
