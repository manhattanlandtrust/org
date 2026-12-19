# The examples of A financial controls form in effect, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["a-financial-controls-form-in-effect_test"]

import data.handbook.mlt.policies["a-financial-controls-form-in-effect"] as policy
import rego.v1

# Example: MLT’s current record for the garden
# It is MLT’s current internal record for the garden.
# The answer should be yes.

# METADATA
# title: "MLT’s current record for the garden"
# custom:
#   example:
#     id: "all-well"
#     title: "MLT’s current record for the garden"
#     facts: {"mlts-record": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"mlts-record": true}}
	answer.allow == true
}

# Example: An old version
# It is an old or unofficial copy.
# The answer should be no.

# METADATA
# title: "An old version"
# custom:
#   example:
#     id: "not-mlts-record"
#     title: "An old version"
#     facts: {"mlts-record": false}
#     expect: {allow: false, because: ["mlts-record"]}
test_not_mlts_record if {
	answer := policy.decision with input as {"facts": {"mlts-record": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"mlts-record"}
}
