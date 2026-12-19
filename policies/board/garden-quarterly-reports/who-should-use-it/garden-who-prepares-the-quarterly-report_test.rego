# The examples of Who prepares the quarterly report, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["garden-who-prepares-the-quarterly-report_test"]

import data.handbook.mlt.policies["garden-who-prepares-the-quarterly-report"] as policy
import rego.v1

# Example: The Treasurer
# They are the Treasurer or the Finance Committee.
# The answer should be yes.

# METADATA
# title: "The Treasurer"
# custom:
#   example:
#     id: "all-well"
#     title: "The Treasurer"
#     facts: {"responsible-for-it": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"responsible-for-it": true}}
	answer.allow == true
}

# Example: Any member
# They are neither.
# The answer should be no.

# METADATA
# title: "Any member"
# custom:
#   example:
#     id: "not-responsible-for-it"
#     title: "Any member"
#     facts: {"responsible-for-it": false}
#     expect: {allow: false, because: ["responsible-for-it"]}
test_not_responsible_for_it if {
	answer := policy.decision with input as {"facts": {"responsible-for-it": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"responsible-for-it"}
}
