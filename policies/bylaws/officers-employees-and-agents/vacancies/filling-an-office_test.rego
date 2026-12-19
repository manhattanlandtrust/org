# The examples of Filling an office, as tests: opa test shows whether the rules
# give the answers the organization says they should.
package handbook.mlt.tests["filling-an-office_test"]

import data.handbook.mlt.policies["filling-an-office"] as policy
import rego.v1

# Example: Eight of fifteen Directors vote for them
# The number of Directors voting for them is 8 (53.3%)
# and the number of Directors on the entire Board is 15.
# The answer should be yes.

# METADATA
# title: "Eight of fifteen Directors vote for them"
# custom:
#   example:
#     id: "all-well"
#     title: "Eight of fifteen Directors vote for them"
#     facts: {"votes-for": 8, "entire-body": 15}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"votes-for": 8, "entire-body": 15}}
	answer.allow == true
}

# Example: Seven of fifteen
# The number of Directors voting for them is 7 (46.7%)
# and the number of Directors on the entire Board is 15.
# The answer should be no.

# METADATA
# title: "Seven of fifteen"
# custom:
#   example:
#     id: "not-majority"
#     title: "Seven of fifteen"
#     facts: {"votes-for": 7, "entire-body": 15}
#     expect: {allow: false, because: ["majority"]}
test_not_majority if {
	answer := policy.decision with input as {"facts": {"votes-for": 7, "entire-body": 15}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"majority"}
}
