# The examples of Voting on one’s own pay, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["voting-on-ones-own-pay_test"]

import data.handbook.mlt.policies["voting-on-ones-own-pay"] as policy
import rego.v1

# Example: A paid Director voting on a contractor’s fee
# MLT pays them, directly or indirectly and the vote is about someone
# else’s pay.
# The answer should be yes.

# METADATA
# title: "A paid Director voting on a contractor’s fee"
# custom:
#   example:
#     id: "all-well"
#     title: "A paid Director voting on a contractor’s fee"
#     facts: {"paid-by-mlt": true, "about-their-pay": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"paid-by-mlt": true, "about-their-pay": false}}
	answer.allow == true
}

# Example: A paid Director voting on their own raise
# MLT pays them, directly or indirectly and the vote is about their own pay.
# The answer should be no.

# METADATA
# title: "A paid Director voting on their own raise"
# custom:
#   example:
#     id: "not-not-own-pay"
#     title: "A paid Director voting on their own raise"
#     facts: {"paid-by-mlt": true, "about-their-pay": true}
#     expect: {allow: false, because: ["not-own-pay"]}
test_not_not_own_pay if {
	answer := policy.decision with input as {"facts": {"paid-by-mlt": true, "about-their-pay": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"not-own-pay"}
}
