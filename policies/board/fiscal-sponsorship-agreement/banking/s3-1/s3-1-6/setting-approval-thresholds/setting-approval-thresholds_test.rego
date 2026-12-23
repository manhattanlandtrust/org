# The examples of Setting a garden’s approval thresholds, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["setting-approval-thresholds_test"]

import data.handbook.mlt.policies["setting-approval-thresholds"] as policy
import rego.v1

# Example: A lower threshold for a newly sponsored garden
# The answer should be yes.

# METADATA
# title: "A lower threshold for a newly sponsored garden"
# custom:
#   example:
#     id: "new-garden"
#     title: "A lower threshold for a newly sponsored garden"
#     facts: {}
#     expect: {allow: true}
test_new_garden if {
	answer := policy.decision with input as {"facts": {}}
	answer.allow == true
}
