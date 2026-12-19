# The examples of A complete request to MLT, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-complete-request-to-mlt_test"]

import data.handbook.mlt.policies["garden-complete-request-to-mlt"] as policy
import data.org.fairgarden.finances.policies["approval-requests"] as standard
import rego.v1

# Example: A request for a $1,200 irrigation system, with why and by when
# It names the garden, it says what kind of request it is:
# an event, a fundraiser, an expense, or something else,
# it gives the estimated cost or revenue, where there is one, it says why,
# and what it is for, and it says when it is wanted.
# The answer should be yes.

# METADATA
# title: "A request for a $1,200 irrigation system, with why and by when"
# custom:
#   example:
#     id: "complete"
#     title: "A request for a $1,200 irrigation system, with why and by when"
#     facts:
#       "names-the-member": true
#       "says-what-kind": true
#       "says-the-cost": true
#       "says-why": true
#       "says-when": true
#     expect: {allow: true}
test_complete if {
	answer := policy.decision with input as {"facts": {
		"names-the-member": true,
		"says-what-kind": true,
		"says-the-cost": true,
		"says-why": true,
		"says-when": true,
	}}
	answer.allow == true
}

# Example: A request that does not say what it will cost
# It names the garden, it says what kind of request it is:
# an event, a fundraiser, an expense, or something else,
# it does not give the estimated cost or revenue, it says why,
# and what it is for, and it says when it is wanted.
# The answer should be no, because of (c).

# METADATA
# title: "A request that does not say what it will cost"
# custom:
#   example:
#     id: "no-cost"
#     title: "A request that does not say what it will cost"
#     facts:
#       "names-the-member": true
#       "says-what-kind": true
#       "says-the-cost": false
#       "says-why": true
#       "says-when": true
#     expect: {allow: false, because: ["cost"]}
test_no_cost if {
	answer := policy.decision with input as {"facts": {
		"names-the-member": true,
		"says-what-kind": true,
		"says-the-cost": false,
		"says-why": true,
		"says-when": true,
	}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"cost"}
}

# What it refuses in "A request that does not say what it will cost",
# the standard it answers still refuses, whatever an organization
# that follows these documents adds.
test_no_cost_stands if {
	answers := [answer | answer := standard.decision with input as {"facts": {
		"names-the-member": true,
		"says-what-kind": true,
		"says-the-cost": false,
		"says-why": true,
		"says-when": true,
	}}]
	every answer in answers {
		answer.allow == false
	}
}
