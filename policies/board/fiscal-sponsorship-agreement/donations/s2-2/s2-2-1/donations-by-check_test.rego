# The examples of Donations by check, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["donations-by-check_test"]

import data.handbook.mlt.policies["donations-by-check"] as policy
import data.org.fairgarden.donations.policies.checks as standard
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A check to The Manhattan Land Trust, “for 11th Street Garden”
# It is made payable to The Manhattan Land Trust and it has a note
# that it is for the garden.
# The answer should be yes.

# METADATA
# title: "A check to The Manhattan Land Trust, “for 11th Street Garden”"
# custom:
#   example:
#     id: "right"
#     title: "A check to The Manhattan Land Trust, “for 11th Street Garden”"
#     facts: {"payable-to-sponsor": true, "notes-the-member": true}
#     expect: {allow: true}
test_right if {
	answer := policy.decision with input as {"facts": {"payable-to-sponsor": true, "notes-the-member": true}}
	answer.allow == true
}

# Example: A check made out to the garden
# It is made payable to someone else and it has a note
# that it is for the garden.
# The answer should be no, because of (a).

# METADATA
# title: "A check made out to the garden"
# custom:
#   example:
#     id: "to-the-garden"
#     title: "A check made out to the garden"
#     facts: {"payable-to-sponsor": false, "notes-the-member": true}
#     expect: {allow: false, because: ["to-mlt"]}
test_to_the_garden if {
	answer := policy.decision with input as {"facts": {"payable-to-sponsor": false, "notes-the-member": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"to-mlt"}
}

# Example: A check to MLT with no note
# It is made payable to The Manhattan Land Trust and it has no note of
# the garden.
# The answer should be no, because of (b).

# METADATA
# title: "A check to MLT with no note"
# custom:
#   example:
#     id: "no-note"
#     title: "A check to MLT with no note"
#     facts: {"payable-to-sponsor": true, "notes-the-member": false}
#     expect: {allow: false, because: ["for-the-garden"]}
test_no_note if {
	answer := policy.decision with input as {"facts": {"payable-to-sponsor": true, "notes-the-member": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"for-the-garden"}
}

# What it allows in "A check to The Manhattan Land Trust,
# “for 11th Street Garden”", nothing these documents follow refuses outright in
# the standard it answers.
test_right_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"payable-to-sponsor": true,
		"notes-the-member": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "A check made out to the garden",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_to_the_garden_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"payable-to-sponsor": false,
		"notes-the-member": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A check to MLT with no note",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_no_note_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"payable-to-sponsor": true,
		"notes-the-member": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A check made out to the garden",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_to_the_garden_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"payable-to-sponsor": false,
		"notes-the-member": true,
		"clause": "donations.fairgarden.org/policies/checks",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A check to MLT with no note",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_no_note_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"payable-to-sponsor": true,
		"notes-the-member": false,
		"clause": "donations.fairgarden.org/policies/checks",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["donations-by-check"].decision`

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
