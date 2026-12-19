# The examples of A Director resigning, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-director-resigning_test"]

import data.handbook.mlt.policies["a-director-resigning"] as policy
import rego.v1

# Example: A letter to the President
# The Director resigned in writing.
# The answer should be yes.

# METADATA
# title: "A letter to the President"
# custom:
#   example:
#     id: "all-well"
#     title: "A letter to the President"
#     facts: {"in-writing": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"in-writing": true}}
	answer.allow == true
}

# Example: Said in passing at a meeting
# The Director did not resign in writing.
# The answer should be no.

# METADATA
# title: "Said in passing at a meeting"
# custom:
#   example:
#     id: "not-written"
#     title: "Said in passing at a meeting"
#     facts: {"in-writing": false}
#     expect: {allow: false, because: ["written"]}
test_not_written if {
	answer := policy.decision with input as {"facts": {"in-writing": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"written"}
}
