# The examples of Adding controls on a garden, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["adding-controls-on-a-garden_test"]

import data.handbook.mlt.policies["adding-controls-on-a-garden"] as policy
import data.org.fairgarden.finances.policies["additional-controls"] as standard
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: Two quarterly reports missing
# MLT has found a compliance issue and MLT suspects no misuse.
# The answer should be yes.

# METADATA
# title: "Two quarterly reports missing"
# custom:
#   example:
#     id: "late-reports"
#     title: "Two quarterly reports missing"
#     facts: {"compliance-issue": true, "suspected-misuse": false}
#     expect: {allow: true}
test_late_reports if {
	answer := policy.decision with input as {"facts": {"compliance-issue": true, "suspected-misuse": false}}
	answer.allow == true
}

# Example: Cash withdrawals nobody can explain
# MLT has found no compliance issue and MLT suspects misuse.
# The answer should be yes.

# METADATA
# title: "Cash withdrawals nobody can explain"
# custom:
#   example:
#     id: "odd-spending"
#     title: "Cash withdrawals nobody can explain"
#     facts: {"compliance-issue": false, "suspected-misuse": true}
#     expect: {allow: true}
test_odd_spending if {
	answer := policy.decision with input as {"facts": {"compliance-issue": false, "suspected-misuse": true}}
	answer.allow == true
}

# Example: A garden whose reports are all in order
# MLT has found no compliance issue and MLT suspects no misuse.
# The answer should be no.

# METADATA
# title: "A garden whose reports are all in order"
# custom:
#   example:
#     id: "all-well"
#     title: "A garden whose reports are all in order"
#     facts: {"compliance-issue": false, "suspected-misuse": false}
#     expect: {allow: false, because: ["cause"]}
test_all_well if {
	answer := policy.decision with input as {"facts": {"compliance-issue": false, "suspected-misuse": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"cause"}
}

# What it allows in "Two quarterly reports missing",
# nothing these documents follow refuses outright in the standard it answers.
test_late_reports_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"compliance-issue": true,
		"suspected-misuse": false,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it allows in "Cash withdrawals nobody can explain",
# nothing these documents follow refuses outright in the standard it answers.
test_odd_spending_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"compliance-issue": false,
		"suspected-misuse": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A garden whose reports are all in order",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_all_well_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"compliance-issue": false,
		"suspected-misuse": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A garden whose reports are all in order",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_all_well_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"compliance-issue": false,
		"suspected-misuse": false,
		"clause": "finances.fairgarden.org/policies/additional-controls",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["adding-controls-on-a-garden"].decision`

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
