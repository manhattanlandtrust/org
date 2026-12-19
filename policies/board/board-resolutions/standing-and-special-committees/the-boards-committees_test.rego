# The examples of Standing and Special Committees, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-boards-committees_test"]

import data.handbook.mlt.policies["the-boards-committees"] as policy
import rego.v1

# Example: Before the Board adopts anything
# The answer should be yes.

# METADATA
# title: "Before the Board adopts anything"
# custom:
#   example:
#     id: "until-adopted"
#     title: "Before the Board adopts anything"
#     facts: {}
#     expect: {allow: true}
test_until_adopted if {
	answer := policy.decision with input as {"facts": {}}
	answer.allow == true
}
