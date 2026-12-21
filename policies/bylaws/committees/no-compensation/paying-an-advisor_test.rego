# The examples of Paying an advisor, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["paying-an-advisor_test"]

import data.handbook.mlt.policies["paying-an-advisor"] as policy
import data.org.fairgarden.finances.policies["advisor-pay"] as standard
import rego.v1

# Example: Paying back the cost of printing flyers
# It is a reimbursement and the Board authorized it,
# for what they spent on MLT’s behalf.
# The answer should be yes.

# METADATA
# title: "Paying back the cost of printing flyers"
# custom:
#   example:
#     id: "all-well"
#     title: "Paying back the cost of printing flyers"
#     facts: {salary: false, "reimbursement-authorized": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"salary": false, "reimbursement-authorized": true}}
	answer.allow == true
}

# Example: A fee for each meeting
# It is a salary or fee for serving and the Board authorized it,
# for what they spent on MLT’s behalf.
# The answer should be no, because of (a).

# METADATA
# title: "A fee for each meeting"
# custom:
#   example:
#     id: "not-no-salary"
#     title: "A fee for each meeting"
#     facts: {salary: true, "reimbursement-authorized": true}
#     expect: {allow: false, because: ["no-salary"]}
test_not_no_salary if {
	answer := policy.decision with input as {"facts": {"salary": true, "reimbursement-authorized": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"no-salary"}
}

# Example: Expenses nobody approved
# It is a reimbursement and the Board has not authorized it.
# The answer should be no, because of (b).

# METADATA
# title: "Expenses nobody approved"
# custom:
#   example:
#     id: "not-authorized"
#     title: "Expenses nobody approved"
#     facts: {salary: false, "reimbursement-authorized": false}
#     expect: {allow: false, because: ["authorized"]}
test_not_authorized if {
	answer := policy.decision with input as {"facts": {"salary": false, "reimbursement-authorized": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"authorized"}
}

# What it allows in "Paying back the cost of printing flyers",
# nothing these documents follow refuses outright in the standard it answers.
test_all_well_nothing_beneath_refuses if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"salary": false,
		"reimbursement-authorized": true,
	}}]
	every answer in answers {
		not refused_beneath(answer)
	}
}

# This policy’s own answer, among those the standard puts together.
own := `handbook.mlt.policies["paying-an-advisor"].decision`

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
