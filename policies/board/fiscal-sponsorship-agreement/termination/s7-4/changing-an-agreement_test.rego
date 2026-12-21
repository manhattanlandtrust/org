# The examples of Changing an agreement, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["changing-an-agreement_test"]

import data.handbook.mlt.policies["changing-an-agreement"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import data.org.fairgarden.procedure.policies["agreement-changes"] as standard
import rego.v1

# Example: A written amendment signed by both Presidents
# It is in writing and both MLT and the garden signed it.
# The answer should be yes.

# METADATA
# title: "A written amendment signed by both Presidents"
# custom:
#   example:
#     id: "all-well"
#     title: "A written amendment signed by both Presidents"
#     facts: {"in-writing": true, "signed-by-both": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"in-writing": true, "signed-by-both": true}}
	answer.allow == true
}

# Example: Agreed on a phone call
# It is not in writing and not both signed it.
# The answer should be no, because of (a).

# METADATA
# title: "Agreed on a phone call"
# custom:
#   example:
#     id: "not-written"
#     title: "Agreed on a phone call"
#     facts: {"in-writing": false, "signed-by-both": false}
#     expect: {allow: false, because: ["written"]}
test_not_written if {
	answer := policy.decision with input as {"facts": {"in-writing": false, "signed-by-both": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"written"}
}

# Example: Signed by MLT only
# It is in writing and not both signed it.
# The answer should be no, because of (b).

# METADATA
# title: "Signed by MLT only"
# custom:
#   example:
#     id: "not-signed"
#     title: "Signed by MLT only"
#     facts: {"in-writing": true, "signed-by-both": false}
#     expect: {allow: false, because: ["signed"]}
test_not_signed if {
	answer := policy.decision with input as {"facts": {"in-writing": true, "signed-by-both": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"signed"}
}

# What it allows in "A written amendment signed by both Presidents",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-writing": true,
		"signed-by-both": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# What it refuses in "Agreed on a phone call", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_not_written_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-writing": false,
		"signed-by-both": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Signed by MLT only", the standard it answers still
# refuses, whatever an organization that follows these documents adds.
test_not_signed_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"in-writing": true,
		"signed-by-both": false,
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Agreed on a phone call", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_written_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"in-writing": false,
		"signed-by-both": false,
		"clause": "procedure.fairgarden.org/policies/agreement-changes",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Signed by MLT only", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_signed_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"in-writing": true,
		"signed-by-both": false,
		"clause": "procedure.fairgarden.org/policies/agreement-changes",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["changing-an-agreement"].decision`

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
