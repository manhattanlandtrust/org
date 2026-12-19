# The examples of The main account on the form, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-main-account-on-the-form_test"]

import data.handbook.mlt.policies["the-main-account-on-the-form"] as policy
import rego.v1

# Example: Everything through MLT
# All its transactions flow through MLT’s main account.
# The answer should be yes.

# METADATA
# title: "Everything through MLT"
# custom:
#   example:
#     id: "all-well"
#     title: "Everything through MLT"
#     facts: {"through-mlt": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"through-mlt": true}}
	answer.allow == true
}

# Example: A garden writing its own checks
# It has signers of its own.
# The answer should be no.

# METADATA
# title: "A garden writing its own checks"
# custom:
#   example:
#     id: "not-through-mlt"
#     title: "A garden writing its own checks"
#     facts: {"through-mlt": false}
#     expect: {allow: false, because: ["through-mlt"]}
test_not_through_mlt if {
	answer := policy.decision with input as {"facts": {"through-mlt": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"through-mlt"}
}
