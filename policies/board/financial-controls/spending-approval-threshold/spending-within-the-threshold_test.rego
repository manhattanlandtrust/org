# The examples of Spending within the threshold, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["spending-within-the-threshold_test"]

import data.handbook.mlt.policies["spending-within-the-threshold"] as policy
import rego.v1

# Example: A small purchase under the threshold
# The garden has a sub-account, the form sets a threshold,
# and it is within the threshold.
# The answer should be yes.

# METADATA
# title: "A small purchase under the threshold"
# custom:
#   example:
#     id: "all-well"
#     title: "A small purchase under the threshold"
#     facts:
#       "under-option-a": true
#       "threshold-set": true
#       "within-threshold": true
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {
		"under-option-a": true,
		"threshold-set": true,
		"within-threshold": true,
	}}
	answer.allow == true
}

# Example: A garden under Option B
# The garden is under Option B, the form sets a threshold,
# and it is within the threshold.
# The answer should be no, because of (a).

# METADATA
# title: "A garden under Option B"
# custom:
#   example:
#     id: "not-option-a"
#     title: "A garden under Option B"
#     facts:
#       "under-option-a": false
#       "threshold-set": true
#       "within-threshold": true
#     expect: {allow: false, because: ["option-a"]}
test_not_option_a if {
	answer := policy.decision with input as {"facts": {
		"under-option-a": false,
		"threshold-set": true,
		"within-threshold": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"option-a"}
}

# Example: Over the threshold
# The garden has a sub-account, the form sets a threshold,
# and it is over the threshold.
# The answer should be no, because of (b).

# METADATA
# title: "Over the threshold"
# custom:
#   example:
#     id: "not-threshold"
#     title: "Over the threshold"
#     facts:
#       "under-option-a": true
#       "threshold-set": true
#       "within-threshold": false
#     expect: {allow: false, because: ["threshold"]}
test_not_threshold if {
	answer := policy.decision with input as {"facts": {
		"under-option-a": true,
		"threshold-set": true,
		"within-threshold": false,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"threshold"}
}
