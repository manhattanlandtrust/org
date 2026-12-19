# The examples of Supervising a portable box, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["supervising-a-portable-box_test"]

import data.handbook.mlt.policies["supervising-a-portable-box"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A member at the table all afternoon
# A Garden member watches it at all times.
# The answer should be yes.

# METADATA
# title: "A member at the table all afternoon"
# custom:
#   example:
#     id: "all-well"
#     title: "A member at the table all afternoon"
#     facts: {supervised: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"supervised": true}}
	answer.allow == true
}

# Example: Left on a table during the raffle
# It is left alone at times.
# The answer should be no.

# METADATA
# title: "Left on a table during the raffle"
# custom:
#   example:
#     id: "not-supervised"
#     title: "Left on a table during the raffle"
#     facts: {supervised: false}
#     expect: {allow: false, because: ["supervised"]}
test_not_supervised if {
	answer := policy.decision with input as {"facts": {"supervised": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"supervised"}
}

# What it refuses in "Left on a table during the raffle",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_supervised_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"supervised": false,
		"clause": "supervising-a-portable-box",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
