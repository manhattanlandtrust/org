# The examples of Who the petty cash procedures bind, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-who-the-petty-cash-procedures-bind_test"]

import data.handbook.mlt.policies["garden-who-the-petty-cash-procedures-bind"] as policy
import rego.v1

# Example: A garden MLT sponsors
# It is under the Fiscal Sponsorship Agreement.
# The answer should be yes.

# METADATA
# title: "A garden MLT sponsors"
# custom:
#   example:
#     id: "all-well"
#     title: "A garden MLT sponsors"
#     facts: {sponsored: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"sponsored": true}}
	answer.allow == true
}

# Example: A garden MLT does not sponsor
# It is not sponsored by MLT.
# The answer should be no.

# METADATA
# title: "A garden MLT does not sponsor"
# custom:
#   example:
#     id: "not-sponsored"
#     title: "A garden MLT does not sponsor"
#     facts: {sponsored: false}
#     expect: {allow: false, because: ["sponsored"]}
test_not_sponsored if {
	answer := policy.decision with input as {"facts": {"sponsored": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"sponsored"}
}
