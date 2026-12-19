# The examples of The Members acting without a meeting, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-members-acting-without-a-meeting_test"]

import data.handbook.mlt.policies["the-members-acting-without-a-meeting"] as policy
import rego.v1

# Example: All thirty gardens consent by email
# The number of Member Gardens that consented in writing,
# or electronically is 30, the number of Member Gardens that may vote is 30,
# and each consent is signed, or can be told to come from the garden.
# The answer should be yes.

# METADATA
# title: "All thirty gardens consent by email"
# custom:
#   example:
#     id: "all-well"
#     title: "All thirty gardens consent by email"
#     facts: {consenting: 30, eligible: 30, "consents-kept": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"consenting": 30, "eligible": 30, "consents-kept": true}}
	answer.allow == true
}

# Example: Twenty-nine of thirty consent
# The number of Member Gardens that consented in writing,
# or electronically is 29, the number of Member Gardens that may vote is 30,
# and each consent is signed, or can be told to come from the garden.
# The answer should be no, because of (a).

# METADATA
# title: "Twenty-nine of thirty consent"
# custom:
#   example:
#     id: "not-everyone"
#     title: "Twenty-nine of thirty consent"
#     facts: {consenting: 29, eligible: 30, "consents-kept": true}
#     expect: {allow: false, because: ["everyone"]}
test_not_everyone if {
	answer := policy.decision with input as {"facts": {"consenting": 29, "eligible": 30, "consents-kept": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"everyone"}
}

# Example: An anonymous email says yes
# The number of Member Gardens that consented in writing,
# or electronically is 30, the number of Member Gardens that may vote is 30,
# and some consents cannot be told to come from their garden.
# The answer should be no, because of (b).

# METADATA
# title: "An anonymous email says yes"
# custom:
#   example:
#     id: "not-kept"
#     title: "An anonymous email says yes"
#     facts: {consenting: 30, eligible: 30, "consents-kept": false}
#     expect: {allow: false, because: ["kept"]}
test_not_kept if {
	answer := policy.decision with input as {"facts": {"consenting": 30, "eligible": 30, "consents-kept": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"kept"}
}
