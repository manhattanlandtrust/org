# The examples of Minutes of a conflict of interest, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["minutes-of-a-conflict_test"]

import data.handbook.mlt.policies["minutes-of-a-conflict"] as policy
import data.org.fairgarden.procedure.policies["conflict-records"] as standard
import rego.v1

# Example: Minutes with all of it
# They name who disclosed, or was found to have, an interest,
# they say what the interest was, and what was done to decide whether it was a
# conflict, they record the decision, the discussion,
# the alternatives and the votes, and they name who was there for the discussion
# and the votes.
# The answer should be yes.

# METADATA
# title: "Minutes with all of it"
# custom:
#   example:
#     id: "all-well"
#     title: "Minutes with all of it"
#     facts:
#       "names-recorded": true
#       "interest-recorded": true
#       "decision-recorded": true
#       "attendance-recorded": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"names-recorded": true,
		"interest-recorded": true,
		"decision-recorded": true,
		"attendance-recorded": true,
	}}
	answer.allow == true
}

# Example: No names
# They do not name them, they say what the interest was,
# and what was done to decide whether it was a conflict,
# they record the decision, the discussion, the alternatives and the votes,
# and they name who was there for the discussion and the votes.
# The answer should be no, because of (a).

# METADATA
# title: "No names"
# custom:
#   example:
#     id: "not-names"
#     title: "No names"
#     facts:
#       "names-recorded": false
#       "interest-recorded": true
#       "decision-recorded": true
#       "attendance-recorded": true
#     expect: {allow: false, because: ["names"]}
test_not_names if {
	answer := policy.decision with input as {"facts": {
		"names-recorded": false,
		"interest-recorded": true,
		"decision-recorded": true,
		"attendance-recorded": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"names"}
}

# Example: No word of what the interest was
# They name who disclosed, or was found to have, an interest,
# they do not say what the interest was, they record the decision,
# the discussion, the alternatives and the votes,
# and they name who was there for the discussion and the votes.
# The answer should be no, because of (b).

# METADATA
# title: "No word of what the interest was"
# custom:
#   example:
#     id: "not-interest"
#     title: "No word of what the interest was"
#     facts:
#       "names-recorded": true
#       "interest-recorded": false
#       "decision-recorded": true
#       "attendance-recorded": true
#     expect: {allow: false, because: ["interest"]}
test_not_interest if {
	answer := policy.decision with input as {"facts": {
		"names-recorded": true,
		"interest-recorded": false,
		"decision-recorded": true,
		"attendance-recorded": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"interest"}
}

# Example: Just “approved”
# They name who disclosed, or was found to have, an interest,
# they say what the interest was, and what was done to decide whether it was a
# conflict, they do not record the decision, and they name
# who was there for the discussion and the votes.
# The answer should be no, because of (c).

# METADATA
# title: "Just “approved”"
# custom:
#   example:
#     id: "not-decision"
#     title: "Just “approved”"
#     facts:
#       "names-recorded": true
#       "interest-recorded": true
#       "decision-recorded": false
#       "attendance-recorded": true
#     expect: {allow: false, because: ["decision"]}
test_not_decision if {
	answer := policy.decision with input as {"facts": {
		"names-recorded": true,
		"interest-recorded": true,
		"decision-recorded": false,
		"attendance-recorded": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"decision"}
}

# Example: No list of who was there
# They name who disclosed, or was found to have, an interest,
# they say what the interest was, and what was done to decide whether it was a
# conflict, they record the decision, the discussion,
# the alternatives and the votes, and they do not say who was there.
# The answer should be no, because of (d).

# METADATA
# title: "No list of who was there"
# custom:
#   example:
#     id: "not-attendance"
#     title: "No list of who was there"
#     facts:
#       "names-recorded": true
#       "interest-recorded": true
#       "decision-recorded": true
#       "attendance-recorded": false
#     expect: {allow: false, because: ["attendance"]}
test_not_attendance if {
	answer := policy.decision with input as {"facts": {
		"names-recorded": true,
		"interest-recorded": true,
		"decision-recorded": true,
		"attendance-recorded": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"attendance"}
}

# What it allows in "Minutes with all of it", nothing these documents follow
# refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"names-recorded": true,
		"interest-recorded": true,
		"decision-recorded": true,
		"attendance-recorded": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["minutes-of-a-conflict"].decision`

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
