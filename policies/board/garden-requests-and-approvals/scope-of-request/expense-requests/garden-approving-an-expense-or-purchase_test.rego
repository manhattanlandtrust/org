# The examples of An expense or purchase, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-approving-an-expense-or-purchase_test"]

import data.handbook.mlt.policies["garden-approving-an-expense-or-purchase"] as policy
import rego.v1

# Example: A shed over the threshold, approved
# The FSA says it needs MLT’s approval and MLT approved it in writing first.
# The answer should be yes.

# METADATA
# title: "A shed over the threshold, approved"
# custom:
#   example:
#     id: "all-well"
#     title: "A shed over the threshold, approved"
#     facts: {"needs-approval": true, approved: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"needs-approval": true, "approved": true}}
	answer.allow == true
}

# Example: A shed over the threshold, not approved
# The FSA says it needs MLT’s approval and MLT has not approved it.
# The answer should be no.

# METADATA
# title: "A shed over the threshold, not approved"
# custom:
#   example:
#     id: "not-approved"
#     title: "A shed over the threshold, not approved"
#     facts: {"needs-approval": true, approved: false}
#     expect: {allow: false, because: ["approved"]}
test_not_approved if {
	answer := policy.decision with input as {"facts": {"needs-approval": true, "approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}
