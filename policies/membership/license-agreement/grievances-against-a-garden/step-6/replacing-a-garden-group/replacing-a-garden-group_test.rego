# The examples of Step six: replacing a garden group, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["replacing-a-garden-group_test"]

import data.handbook.mlt.policies["replacing-a-garden-group"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: A closed club that would not change, heard first
# The group runs the garden as a private garden club,
# the group failed to improve, every Gardener had a letter with the date, time,
# place and rationale, and the group could respond at the meeting.
# The answer should be yes.

# METADATA
# title: "A closed club that would not change, heard first"
# custom:
#   example:
#     id: "all-well"
#     title: "A closed club that would not change, heard first"
#     facts:
#       "private-club": true
#       "failed-to-improve": true
#       "gardeners-written-to": true
#       heard: true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"private-club": true,
		"failed-to-improve": true,
		"gardeners-written-to": true,
		"heard": true,
	}}
	answer.allow == true
}

# Example: An open garden behind on dues
# The group runs it for the public, the group failed to improve,
# every Gardener had a letter with the date, time, place and rationale,
# and the group could respond at the meeting.
# The answer should be no, because of (a).

# METADATA
# title: "An open garden behind on dues"
# custom:
#   example:
#     id: "not-club"
#     title: "An open garden behind on dues"
#     facts:
#       "private-club": false
#       "failed-to-improve": true
#       "gardeners-written-to": true
#       heard: true
#     expect: {allow: false, because: ["club"]}
test_not_club if {
	answer := policy.decision with input as {"facts": {
		"private-club": false,
		"failed-to-improve": true,
		"gardeners-written-to": true,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"club"}
}

# Example: A club that opened its gates
# The group runs the garden as a private garden club, the group improved,
# every Gardener had a letter with the date, time, place and rationale,
# and the group could respond at the meeting.
# The answer should be no, because of (b).

# METADATA
# title: "A club that opened its gates"
# custom:
#   example:
#     id: "not-failed"
#     title: "A club that opened its gates"
#     facts:
#       "private-club": true
#       "failed-to-improve": false
#       "gardeners-written-to": true
#       heard: true
#     expect: {allow: false, because: ["failed"]}
test_not_failed if {
	answer := policy.decision with input as {"facts": {
		"private-club": true,
		"failed-to-improve": false,
		"gardeners-written-to": true,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"failed"}
}

# Example: No letter
# The group runs the garden as a private garden club,
# the group failed to improve, not every Gardener had a letter,
# and the group could respond at the meeting.
# The answer should be no, because of (c).

# METADATA
# title: "No letter"
# custom:
#   example:
#     id: "not-written"
#     title: "No letter"
#     facts:
#       "private-club": true
#       "failed-to-improve": true
#       "gardeners-written-to": false
#       heard: true
#     expect: {allow: false, because: ["written"]}
test_not_written if {
	answer := policy.decision with input as {"facts": {
		"private-club": true,
		"failed-to-improve": true,
		"gardeners-written-to": false,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"written"}
}

# Example: Voted without hearing them
# The group runs the garden as a private garden club,
# the group failed to improve, every Gardener had a letter with the date, time,
# place and rationale, and the group was not heard.
# The answer should be no, because of (d).

# METADATA
# title: "Voted without hearing them"
# custom:
#   example:
#     id: "not-heard"
#     title: "Voted without hearing them"
#     facts:
#       "private-club": true
#       "failed-to-improve": true
#       "gardeners-written-to": true
#       heard: false
#     expect: {allow: false, because: ["heard"]}
test_not_heard if {
	answer := policy.decision with input as {"facts": {
		"private-club": true,
		"failed-to-improve": true,
		"gardeners-written-to": true,
		"heard": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"heard"}
}

# What it refuses in "An open garden behind on dues",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_club_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"private-club": false,
		"failed-to-improve": true,
		"gardeners-written-to": true,
		"heard": true,
		"clause": "replacing-a-garden-group",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A club that opened its gates",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_failed_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"private-club": true,
		"failed-to-improve": false,
		"gardeners-written-to": true,
		"heard": true,
		"clause": "replacing-a-garden-group",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "No letter", the agreement it is a clause of still refuses,
# whatever an organization that follows these documents adds.
test_not_written_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"private-club": true,
		"failed-to-improve": true,
		"gardeners-written-to": false,
		"heard": true,
		"clause": "replacing-a-garden-group",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Voted without hearing them",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_heard_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"private-club": true,
		"failed-to-improve": true,
		"gardeners-written-to": true,
		"heard": false,
		"clause": "replacing-a-garden-group",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
