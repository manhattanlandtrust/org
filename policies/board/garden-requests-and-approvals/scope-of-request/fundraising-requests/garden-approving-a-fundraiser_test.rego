# The examples of A fundraiser, as tests: opa test shows whether the rules give
# the answers the organization says they should.
package handbook.mlt.tests["garden-approving-a-fundraiser_test"]

import data.handbook.mlt.policies["garden-approving-a-fundraiser"] as policy
import rego.v1

# Example: An online donation page, approved
# It uses MLT’s 501(c)(3) status, or solicits the public
# and MLT approved it in writing first.
# The answer should be yes.

# METADATA
# title: "An online donation page, approved"
# custom:
#   example:
#     id: "all-well"
#     title: "An online donation page, approved"
#     facts: {"needs-approval": true, approved: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"needs-approval": true, "approved": true}}
	answer.allow == true
}

# Example: An online donation page, not approved
# It uses MLT’s 501(c)(3) status, or solicits the public
# and MLT has not approved it.
# The answer should be no.

# METADATA
# title: "An online donation page, not approved"
# custom:
#   example:
#     id: "not-approved"
#     title: "An online donation page, not approved"
#     facts: {"needs-approval": true, approved: false}
#     expect: {allow: false, because: ["approved"]}
test_not_approved if {
	answer := policy.decision with input as {"facts": {"needs-approval": true, "approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}
