# The examples of Committees of the Corporation, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["committees-of-the-corporation_test"]

import data.handbook.mlt.policies["committees-of-the-corporation"] as policy
import data.org.fairgarden.procedure.policies["advisory-committees"] as standard
import rego.v1

# Example: A garden design committee advising the Board
# It only advises.
# The answer should be yes.

# METADATA
# title: "A garden design committee advising the Board"
# custom:
#   example:
#     id: "all-well"
#     title: "A garden design committee advising the Board"
#     facts: {"acts-for-the-organization": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"acts-for-the-organization": false}}
	answer.allow == true
}

# Example: It signs a contract
# It would act on MLT’s behalf.
# The answer should be no.

# METADATA
# title: "It signs a contract"
# custom:
#   example:
#     id: "not-advises"
#     title: "It signs a contract"
#     facts: {"acts-for-the-organization": true}
#     expect: {allow: false, because: ["advises"]}
test_not_advises if {
	answer := policy.decision with input as {"facts": {"acts-for-the-organization": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"advises"}
}

# What it allows in "A garden design committee advising the Board",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {"acts-for-the-organization": false}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["committees-of-the-corporation"].decision`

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
