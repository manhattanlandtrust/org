# The examples of The Vice President standing in, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-vice-president-standing-in_test"]

import data.handbook.mlt.policies["the-vice-president-standing-in"] as policy
import rego.v1

# Example: While the President is away
# The President is away.
# The answer should be yes.

# METADATA
# title: "While the President is away"
# custom:
#   example:
#     id: "all-well"
#     title: "While the President is away"
#     facts: {"president-present": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"president-present": false}}
	answer.allow == true
}

# Example: With the President there
# The President is there to do them.
# The answer should be no.

# METADATA
# title: "With the President there"
# custom:
#   example:
#     id: "not-absent"
#     title: "With the President there"
#     facts: {"president-present": true}
#     expect: {allow: false, because: ["absent"]}
test_not_absent if {
	answer := policy.decision with input as {"facts": {"president-present": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"absent"}
}
