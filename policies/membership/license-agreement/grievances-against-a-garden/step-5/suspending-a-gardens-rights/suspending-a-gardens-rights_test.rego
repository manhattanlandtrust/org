# The examples of Suspending a garden’s rights, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["suspending-a-gardens-rights_test"]

import data.handbook.mlt.policies["suspending-a-gardens-rights"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import data.org.fairgarden.membership.policies.sanctions as standard
import rego.v1

# Example: Three weeks on probation without improving, and heard
# The Board put the group on probation, the number of weeks since probation
# began, without improvement is 3, every member of the group had a letter with
# the date, time and place of the Board meeting that votes,
# and the group could answer for itself at the Board meeting.
# The answer should be yes.

# METADATA
# title: "Three weeks on probation without improving, and heard"
# custom:
#   example:
#     id: "all-well"
#     title: "Three weeks on probation without improving, and heard"
#     facts:
#       "on-probation": true
#       "weeks-on-probation": 3
#       heard: true
#       "members-written-to": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 3,
		"members-written-to": true,
		"heard": true,
	}}
	answer.allow == true
}

# Example: Two weeks on probation without improving, and heard
# The Board put the group on probation, the number of weeks since probation
# began, without improvement is 2, every member of the group had a letter with
# the date, time and place of the Board meeting that votes,
# and the group could answer for itself at the Board meeting.
# The answer should be yes.

# METADATA
# title: "Two weeks on probation without improving, and heard"
# custom:
#   example:
#     id: "two-weeks"
#     title: "Two weeks on probation without improving, and heard"
#     facts:
#       "on-probation": true
#       "weeks-on-probation": 2
#       "members-written-to": true
#       heard: true
#     expect: {allow: true}
test_two_weeks if {
	answer := policy.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 2,
		"members-written-to": true,
		"heard": true,
	}}
	answer.allow == true
}

# Example: A group never put on probation
# The group is not on probation, the number of weeks since probation began,
# without improvement is 3, every member of the group had a letter with the
# date, time and place of the Board meeting that votes,
# and the group could answer for itself at the Board meeting.
# The answer should be no, because of (a).

# METADATA
# title: "A group never put on probation"
# custom:
#   example:
#     id: "not-probation"
#     title: "A group never put on probation"
#     facts:
#       "on-probation": false
#       "weeks-on-probation": 3
#       heard: true
#       "members-written-to": true
#     expect: {allow: false, because: ["probation"]}
test_not_probation if {
	answer := policy.decision with input as {"facts": {
		"on-probation": false,
		"weeks-on-probation": 3,
		"members-written-to": true,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"probation"}
}

# Example: One week on probation
# The Board put the group on probation, the number of weeks since probation
# began, without improvement is 1, every member of the group had a letter with
# the date, time and place of the Board meeting that votes,
# and the group could answer for itself at the Board meeting.
# The answer should be no, because of (b).

# METADATA
# title: "One week on probation"
# custom:
#   example:
#     id: "not-two-weeks"
#     title: "One week on probation"
#     facts:
#       "on-probation": true
#       "weeks-on-probation": 1
#       heard: true
#       "members-written-to": true
#     expect: {allow: false, because: ["two-weeks"]}
test_not_two_weeks if {
	answer := policy.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 1,
		"members-written-to": true,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"two-weeks"}
}

# Example: Voted on without writing to the group’s members
# The Board put the group on probation, the number of weeks since probation
# began, without improvement is 3, not every member of the group was written to,
# and the group could answer for itself at the Board meeting.
# The answer should be no, because of (c).

# METADATA
# title: "Voted on without writing to the group’s members"
# custom:
#   example:
#     id: "not-written"
#     title: "Voted on without writing to the group’s members"
#     facts:
#       "on-probation": true
#       "weeks-on-probation": 3
#       "members-written-to": false
#       heard: true
#     expect: {allow: false, because: ["written"]}
test_not_written if {
	answer := policy.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 3,
		"members-written-to": false,
		"heard": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"written"}
}

# Example: Voted on without hearing the group
# The Board put the group on probation, the number of weeks since probation
# began, without improvement is 3, every member of the group had a letter with
# the date, time and place of the Board meeting that votes,
# and the group was not heard.
# The answer should be no, because of (d).

# METADATA
# title: "Voted on without hearing the group"
# custom:
#   example:
#     id: "not-heard"
#     title: "Voted on without hearing the group"
#     facts:
#       "on-probation": true
#       "weeks-on-probation": 3
#       heard: false
#       "members-written-to": true
#     expect: {allow: false, because: ["heard"]}
test_not_heard if {
	answer := policy.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 3,
		"members-written-to": true,
		"heard": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"heard"}
}

# What it allows in "Three weeks on probation without improving, and heard",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 3,
		"members-written-to": true,
		"heard": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Two weeks on probation without improving, and heard",
# nothing these documents follow refuses outright in the standard it answers.
test_two_weeks_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 2,
		"members-written-to": true,
		"heard": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A group never put on probation",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_not_probation_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"on-probation": false,
		"weeks-on-probation": 3,
		"members-written-to": true,
		"heard": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "One week on probation", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_not_two_weeks_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 1,
		"members-written-to": true,
		"heard": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Voted on without writing to the group’s members",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_not_written_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 3,
		"members-written-to": false,
		"heard": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Voted on without hearing the group",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_not_heard_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 3,
		"members-written-to": true,
		"heard": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A group never put on probation",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_probation_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"on-probation": false,
		"weeks-on-probation": 3,
		"members-written-to": true,
		"heard": true,
		"clause": "membership.fairgarden.org/policies/sanctions",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "One week on probation", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_two_weeks_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 1,
		"members-written-to": true,
		"heard": true,
		"clause": "membership.fairgarden.org/policies/sanctions",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Voted on without writing to the group’s members",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_written_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"on-probation": true,
		"weeks-on-probation": 3,
		"members-written-to": false,
		"heard": true,
		"clause": "membership.fairgarden.org/policies/sanctions",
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
		"on-probation": true,
		"weeks-on-probation": 3,
		"members-written-to": true,
		"heard": false,
		"clause": "membership.fairgarden.org/policies/sanctions",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["suspending-a-gardens-rights"].decision`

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
