# The examples of Revising the petty cash procedures, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-revising-the-petty-cash-procedures_test"]

import data.handbook.mlt.policies["garden-revising-the-petty-cash-procedures"] as policy
import rego.v1

# Example: A new limit on the fund
# The answer should be yes.

# METADATA
# title: "A new limit on the fund"
# custom:
#   example:
#     id: "new-limit"
#     title: "A new limit on the fund"
#     facts: {}
#     expect: {allow: true}
test_new_limit if {
	answer := policy.decision with input as {"facts": {}}
	answer.allow == true
}
