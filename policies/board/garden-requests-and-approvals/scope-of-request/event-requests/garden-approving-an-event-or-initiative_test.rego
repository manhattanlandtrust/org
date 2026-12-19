# The examples of An event or initiative, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-approving-an-event-or-initiative_test"]

import data.handbook.mlt.policies["garden-approving-an-event-or-initiative"] as policy
import rego.v1

# Example: A ticketed fundraiser, approved
# It is a new revenue-generating event or a major garden-wide initiative
# and MLT approved it in writing first.
# The answer should be yes.

# METADATA
# title: "A ticketed fundraiser, approved"
# custom:
#   example:
#     id: "all-well"
#     title: "A ticketed fundraiser, approved"
#     facts: {"needs-approval": true, approved: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"needs-approval": true, "approved": true}}
	answer.allow == true
}

# Example: A ticketed fundraiser, not approved
# It is a new revenue-generating event or a major garden-wide initiative
# and MLT has not approved it.
# The answer should be no.

# METADATA
# title: "A ticketed fundraiser, not approved"
# custom:
#   example:
#     id: "not-approved"
#     title: "A ticketed fundraiser, not approved"
#     facts: {"needs-approval": true, approved: false}
#     expect: {allow: false, because: ["approved"]}
test_not_approved if {
	answer := policy.decision with input as {"facts": {"needs-approval": true, "approved": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"approved"}
}
