# The examples of Taking part from elsewhere, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["taking-part-from-elsewhere_test"]

import data.handbook.mlt.policies["taking-part-from-elsewhere"] as policy
import rego.v1

# Example: A video call where everyone hears everyone
# Everyone taking part can hear each other at once, and take part in everything.
# The answer should be yes.

# METADATA
# title: "A video call where everyone hears everyone"
# custom:
#   example:
#     id: "all-well"
#     title: "A video call where everyone hears everyone"
#     facts: {"all-can-hear": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"all-can-hear": true}}
	answer.allow == true
}

# Example: A text chat
# Not everyone can hear each other.
# The answer should be no.

# METADATA
# title: "A text chat"
# custom:
#   example:
#     id: "not-hear"
#     title: "A text chat"
#     facts: {"all-can-hear": false}
#     expect: {allow: false, because: ["hear"]}
test_not_hear if {
	answer := policy.decision with input as {"facts": {"all-can-hear": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"hear"}
}
