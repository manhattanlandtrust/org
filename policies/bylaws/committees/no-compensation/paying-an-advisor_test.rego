# The examples of Paying an advisor, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["paying-an-advisor_test"]

import data.handbook.mlt.policies["paying-an-advisor"] as policy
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
