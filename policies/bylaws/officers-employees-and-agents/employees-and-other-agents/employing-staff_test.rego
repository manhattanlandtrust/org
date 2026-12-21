# The examples of Employing staff, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["employing-staff_test"]

import data.handbook.mlt.policies["employing-staff"] as policy
import data.org.fairgarden.finances.policies.staff as standard
import rego.v1

# Example: An Executive Director the Board appointed, at pay it set
# The Board appointed them and a majority of the Board authorized their pay,
# if any.
# The answer should be yes.

# METADATA
# title: "An Executive Director the Board appointed, at pay it set"
# custom:
#   example:
#     id: "all-well"
#     title: "An Executive Director the Board appointed, at pay it set"
#     facts: {"board-appointed": true, "pay-authorized-by-majority": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"board-appointed": true, "pay-authorized-by-majority": true}}
	answer.allow == true
}

# Example: Hired by one officer alone
# The Board did not appoint them and a majority of the Board authorized their
# pay, if any.
# The answer should be no, because of (a).

# METADATA
# title: "Hired by one officer alone"
# custom:
#   example:
#     id: "not-appointed"
#     title: "Hired by one officer alone"
#     facts: {"board-appointed": false, "pay-authorized-by-majority": true}
#     expect: {allow: false, because: ["appointed"]}
test_not_appointed if {
	answer := policy.decision with input as {"facts": {"board-appointed": false, "pay-authorized-by-majority": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"appointed"}
}

# Example: Paid without the Board saying so
# The Board appointed them and nobody authorized their pay.
# The answer should be no, because of (b).

# METADATA
# title: "Paid without the Board saying so"
# custom:
#   example:
#     id: "not-pay"
#     title: "Paid without the Board saying so"
#     facts: {"board-appointed": true, "pay-authorized-by-majority": false}
#     expect: {allow: false, because: ["pay"]}
test_not_pay if {
	answer := policy.decision with input as {"facts": {"board-appointed": true, "pay-authorized-by-majority": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"pay"}
}

# What it allows in "An Executive Director the Board appointed, at pay it set",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"board-appointed": true,
		"pay-authorized-by-majority": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["employing-staff"].decision`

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
