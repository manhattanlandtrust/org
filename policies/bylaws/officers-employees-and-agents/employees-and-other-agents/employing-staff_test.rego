# The examples of Employing staff, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["employing-staff_test"]

import data.handbook.mlt.policies["employing-staff"] as policy
import rego.v1

# Example: An Executive Director the Board appointed, at pay it set
# The Board appointed them and a majority of the Board authorized their pay,
# if any.
# The answer should be yes.

# METADATA
# title: "An Executive Director the Board appointed, at pay it set"
# custom:
#   example:
#     id: "all-well"
#     title: "An Executive Director the Board appointed, at pay it set"
#     facts: {"board-appointed": true, "pay-authorized-by-majority": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"board-appointed": true, "pay-authorized-by-majority": true}}
	answer.allow == true
}

# Example: Hired by one officer alone
# The Board did not appoint them and a majority of the Board authorized their
# pay, if any.
# The answer should be no, because of (a).

# METADATA
# title: "Hired by one officer alone"
# custom:
#   example:
#     id: "not-appointed"
#     title: "Hired by one officer alone"
#     facts: {"board-appointed": false, "pay-authorized-by-majority": true}
#     expect: {allow: false, because: ["appointed"]}
test_not_appointed if {
	answer := policy.decision with input as {"facts": {"board-appointed": false, "pay-authorized-by-majority": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"appointed"}
}

# Example: Paid without the Board saying so
# The Board appointed them and nobody authorized their pay.
# The answer should be no, because of (b).

# METADATA
# title: "Paid without the Board saying so"
# custom:
#   example:
#     id: "not-pay"
#     title: "Paid without the Board saying so"
#     facts: {"board-appointed": true, "pay-authorized-by-majority": false}
#     expect: {allow: false, because: ["pay"]}
test_not_pay if {
	answer := policy.decision with input as {"facts": {"board-appointed": true, "pay-authorized-by-majority": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"pay"}
}
