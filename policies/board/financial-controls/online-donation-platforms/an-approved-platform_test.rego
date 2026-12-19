# The examples of An approved platform, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["an-approved-platform_test"]

import data.handbook.mlt.policies["an-approved-platform"] as policy
import rego.v1

# Example: A platform the form lists
# The form lists it as approved.
# The answer should be yes.

# METADATA
# title: "A platform the form lists"
# custom:
#   example:
#     id: "all-well"
#     title: "A platform the form lists"
#     facts: {"on-the-form": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"on-the-form": true}}
	answer.allow == true
}

# Example: A new app nobody approved
# The form does not list it.
# The answer should be no.

# METADATA
# title: "A new app nobody approved"
# custom:
#   example:
#     id: "not-on-the-form"
#     title: "A new app nobody approved"
#     facts: {"on-the-form": false}
#     expect: {allow: false, because: ["on-the-form"]}
test_not_on_the_form if {
	answer := policy.decision with input as {"facts": {"on-the-form": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"on-the-form"}
}
