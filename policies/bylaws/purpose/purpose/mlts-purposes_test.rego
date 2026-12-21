# The examples of MLT’s purposes, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["mlts-purposes_test"]

import data.handbook.mlt.policies["mlts-purposes"] as policy
import data.org.fairgarden.procedure.policies.mission as standard
import rego.v1

# Example: Rebuilding a garden’s raised beds
# What the activity is for is stewardship, development,
# preservation or improvement of community gardens and open spaces.
# The answer should be yes.

# METADATA
# title: "Rebuilding a garden’s raised beds"
# custom:
#   example:
#     id: "all-well"
#     title: "Rebuilding a garden’s raised beds"
#     facts: {purpose: "stewardship"}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"purpose": "stewardship"}}
	answer.allow == true
}

# Example: Running a café for profit
# What the activity is for is something else.
# The answer should be no.

# METADATA
# title: "Running a café for profit"
# custom:
#   example:
#     id: "not-a-purpose"
#     title: "Running a café for profit"
#     facts: {purpose: "other"}
#     expect: {allow: false, because: ["a-purpose"]}
test_not_a_purpose if {
	answer := policy.decision with input as {"facts": {"purpose": "other"}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"a-purpose"}
}

# What it allows in "Rebuilding a garden’s raised beds",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"purpose": "stewardship"}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["mlts-purposes"].decision`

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
