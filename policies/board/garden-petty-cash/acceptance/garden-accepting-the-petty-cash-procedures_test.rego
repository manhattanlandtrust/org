# The examples of Accepting the petty cash procedures, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-accepting-the-petty-cash-procedures_test"]

import data.handbook.mlt.policies["garden-accepting-the-petty-cash-procedures"] as policy
import rego.v1

# Example: Bought stamps from the fund, and never signed
# They have used the petty cash fund and they have not signed it.
# The answer should be yes.

# METADATA
# title: "Bought stamps from the fund, and never signed"
# custom:
#   example:
#     id: "stamps"
#     title: "Bought stamps from the fund, and never signed"
#     facts: {"used-fund": true, signed: false}
#     expect: {allow: true}
test_stamps if {
	answer := policy.decision with input as {"facts": {"used-fund": true, "signed": false}}
	answer.allow == true
}

# Example: The Treasurer, having signed
# They have not used the petty cash fund and they signed the acknowledgment.
# The answer should be yes.

# METADATA
# title: "The Treasurer, having signed"
# custom:
#   example:
#     id: "signed"
#     title: "The Treasurer, having signed"
#     facts: {"used-fund": false, signed: true}
#     expect: {allow: true}
test_signed if {
	answer := policy.decision with input as {"facts": {"used-fund": false, "signed": true}}
	answer.allow == true
}

# Example: Named custodian, without signing or touching the fund
# They have not used the petty cash fund and they have not signed it.
# The answer should be no.

# METADATA
# title: "Named custodian, without signing or touching the fund"
# custom:
#   example:
#     id: "named"
#     title: "Named custodian, without signing or touching the fund"
#     facts: {"used-fund": false, signed: false}
#     expect: {allow: false, because: ["accepted"]}
test_named if {
	answer := policy.decision with input as {"facts": {"used-fund": false, "signed": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"accepted"}
}
