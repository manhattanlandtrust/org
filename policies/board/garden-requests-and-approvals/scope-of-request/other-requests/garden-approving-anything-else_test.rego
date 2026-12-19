# The examples of Anything else MLT approves, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-approving-anything-else_test"]

import data.handbook.mlt.policies["garden-approving-anything-else"] as policy
import rego.v1

# Example: A sponsorship deal, approved
# The FSA or an MLT policy says it needs prior written approval
# and MLT approved it in writing first.
# The answer should be yes.

# METADATA
# title: "A sponsorship deal, approved"
# custom:
#   example:
#     id: "all-well"
#     title: "A sponsorship deal, approved"
#     facts: {"needs-approval": true, approved: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"needs-approval": true, "approved": true}}
	answer.allow == true
}

# Example: A sponsorship deal, not approved
# The FSA or an MLT policy says it needs prior written approval
# and MLT has not approved it.
# The answer should be no.

# METADATA
# title: "A sponsorship deal, not approved"
# custom:
#   example:
#     id: "not-approved"
#     title: "A sponsorship deal, not approved"
#     facts: {"needs-approval": true, approved: false}
#     expect: {allow: false, because: ["approved"]}
test_not_approved if {
	answer := policy.decision with input as {"facts": {"needs-approval": true, "approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}
