# The examples of Periodic reviews, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["periodic-reviews_test"]

import data.handbook.mlt.policies["periodic-reviews"] as policy
import data.org.fairgarden.procedure.policies["periodic-reviews"] as standard
import rego.v1

# Example: A review of pay and of every arrangement
# It asks whether pay and benefits are reasonable, from survey information,
# and bargained at arm’s length and it asks whether partnerships
# and arrangements follow MLT’s policies, are recorded, are reasonable,
# further its purposes, and give no improper benefit.
# The answer should be yes.

# METADATA
# title: "A review of pay and of every arrangement"
# custom:
#   example:
#     id: "all-well"
#     title: "A review of pay and of every arrangement"
#     facts: {"compensation-reviewed": true, "arrangements-reviewed": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"compensation-reviewed": true, "arrangements-reviewed": true}}
	answer.allow == true
}

# Example: Pay left out
# It leaves out pay and benefits and it asks whether partnerships
# and arrangements follow MLT’s policies, are recorded, are reasonable,
# further its purposes, and give no improper benefit.
# The answer should be no, because of (a).

# METADATA
# title: "Pay left out"
# custom:
#   example:
#     id: "not-pay"
#     title: "Pay left out"
#     facts: {"compensation-reviewed": false, "arrangements-reviewed": true}
#     expect: {allow: false, because: ["pay"]}
test_not_pay if {
	answer := policy.decision with input as {"facts": {"compensation-reviewed": false, "arrangements-reviewed": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"pay"}
}

# Example: Arrangements left out
# It asks whether pay and benefits are reasonable, from survey information,
# and bargained at arm’s length and it leaves out partnerships and arrangements.
# The answer should be no, because of (b).

# METADATA
# title: "Arrangements left out"
# custom:
#   example:
#     id: "not-arrangements"
#     title: "Arrangements left out"
#     facts: {"compensation-reviewed": true, "arrangements-reviewed": false}
#     expect: {allow: false, because: ["arrangements"]}
test_not_arrangements if {
	answer := policy.decision with input as {"facts": {"compensation-reviewed": true, "arrangements-reviewed": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"arrangements"}
}

# What it allows in "A review of pay and of every arrangement",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"compensation-reviewed": true,
		"arrangements-reviewed": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["periodic-reviews"].decision`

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
