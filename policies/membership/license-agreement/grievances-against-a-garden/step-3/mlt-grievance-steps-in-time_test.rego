# The examples of The first steps of a grievance, in time, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["mlt-grievance-steps-in-time_test"]

import data.handbook.mlt.policies["mlt-grievance-steps-in-time"] as policy
import data.org.fairgarden.membership.policies["grievance-timing"] as standard
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: Done in 28 days
# The time taken from the informal conversation to the written warning is 28
# days and there is no approved extension.
# The answer should be yes.

# METADATA
# title: "Done in 28 days"
# custom:
#   example:
#     id: "a-month"
#     title: "Done in 28 days"
#     facts: {"days-taken": 28, extended: false}
#     expect: {allow: true}
test_a_month if {
	answer := policy.decision with input as {"facts": {"days-taken": 28, "extended": false}}
	answer.allow == true
}

# Example: Done in 40 days, with no extension
# The time taken from the informal conversation to the written warning is 40
# days and there is no approved extension.
# The answer should be no, because of (a).

# METADATA
# title: "Done in 40 days, with no extension"
# custom:
#   example:
#     id: "six-weeks"
#     title: "Done in 40 days, with no extension"
#     facts: {"days-taken": 40, extended: false}
#     expect: {allow: false, because: ["thirty-days"]}
test_six_weeks if {
	answer := policy.decision with input as {"facts": {"days-taken": 40, "extended": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"thirty-days"}
}

# Example: Done in 40 days, with an approved extension
# The time taken from the informal conversation to the written warning is 40
# days and the Garden Operations and Maintenance Committee approved
# an extension.
# The answer should be yes.

# METADATA
# title: "Done in 40 days, with an approved extension"
# custom:
#   example:
#     id: "extended"
#     title: "Done in 40 days, with an approved extension"
#     facts: {"days-taken": 40, extended: true}
#     expect: {allow: true}
test_extended if {
	answer := policy.decision with input as {"facts": {"days-taken": 40, "extended": true}}
	answer.allow == true
}

# Example: Done in 50 days, even with an extension
# The time taken from the informal conversation to the written warning is 50
# days and the Garden Operations and Maintenance Committee approved
# an extension.
# The answer should be no, because of (b).

# METADATA
# title: "Done in 50 days, even with an extension"
# custom:
#   example:
#     id: "too-long"
#     title: "Done in 50 days, even with an extension"
#     facts: {"days-taken": 50, extended: true}
#     expect: {allow: false, because: ["extension"]}
test_too_long if {
	answer := policy.decision with input as {"facts": {"days-taken": 50, "extended": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"extension"}
}

# What it allows in "Done in 28 days", nothing these documents follow refuses
# outright in the standard it answers.
test_a_month_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"days-taken": 28, "extended": false}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Done in 40 days, with an approved extension",
# nothing these documents follow refuses outright in the standard it answers.
test_extended_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"days-taken": 40, "extended": true}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Done in 40 days, with no extension",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_six_weeks_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"days-taken": 40, "extended": false}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Done in 50 days, even with an extension",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_too_long_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {"days-taken": 50, "extended": true}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Done in 40 days, with no extension",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_six_weeks_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"days-taken": 40,
		"extended": false,
		"clause": "membership.fairgarden.org/policies/grievance-timing",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Done in 50 days, even with an extension",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_too_long_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"days-taken": 50,
		"extended": true,
		"clause": "membership.fairgarden.org/policies/grievance-timing",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["mlt-grievance-steps-in-time"].decision`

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
