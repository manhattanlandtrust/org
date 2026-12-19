# The examples of MLT’s purposes, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["mlts-purposes_test"]

import data.handbook.mlt.policies["mlts-purposes"] as policy
import rego.v1

# Example: Rebuilding a garden’s raised beds
# What the activity is for is stewardship, development,
# preservation or improvement of community gardens and open spaces.
# The answer should be yes.

# METADATA
# title: "Rebuilding a garden’s raised beds"
# custom:
#   example:
#     id: "all-well"
#     title: "Rebuilding a garden’s raised beds"
#     facts: {purpose: "stewardship"}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"purpose": "stewardship"}}
	answer.allow == true
}

# Example: Running a café for profit
# What the activity is for is something else.
# The answer should be no.

# METADATA
# title: "Running a café for profit"
# custom:
#   example:
#     id: "not-a-purpose"
#     title: "Running a café for profit"
#     facts: {purpose: "other"}
#     expect: {allow: false, because: ["a-purpose"]}
test_not_a_purpose if {
	answer := policy.decision with input as {"facts": {"purpose": "other"}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"a-purpose"}
}
