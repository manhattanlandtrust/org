# The examples of Committees of the Corporation, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["committees-of-the-corporation_test"]

import data.handbook.mlt.policies["committees-of-the-corporation"] as policy
import rego.v1

# Example: A garden design committee advising the Board
# It only advises.
# The answer should be yes.

# METADATA
# title: "A garden design committee advising the Board"
# custom:
#   example:
#     id: "all-well"
#     title: "A garden design committee advising the Board"
#     facts: {"acts-for-the-organization": false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"acts-for-the-organization": false}}
	answer.allow == true
}

# Example: It signs a contract
# It would act on MLT’s behalf.
# The answer should be no.

# METADATA
# title: "It signs a contract"
# custom:
#   example:
#     id: "not-advises"
#     title: "It signs a contract"
#     facts: {"acts-for-the-organization": true}
#     expect: {allow: false, because: ["advises"]}
test_not_advises if {
	answer := policy.decision with input as {"facts": {"acts-for-the-organization": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"advises"}
}
