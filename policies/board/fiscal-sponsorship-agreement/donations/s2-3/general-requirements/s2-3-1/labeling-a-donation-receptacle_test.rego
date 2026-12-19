# The examples of Labeling a donation receptacle, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["labeling-a-donation-receptacle_test"]

import data.handbook.mlt.policies["labeling-a-donation-receptacle"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A box labeled for the garden
# It says donations are made to The Manhattan Land Trust for the benefit of
# the garden.
# The answer should be yes.

# METADATA
# title: "A box labeled for the garden"
# custom:
#   example:
#     id: "all-well"
#     title: "A box labeled for the garden"
#     facts: {labeled: true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"labeled": true}}
	answer.allow == true
}

# Example: An unmarked jar
# It does not say who the donations are for.
# The answer should be no.

# METADATA
# title: "An unmarked jar"
# custom:
#   example:
#     id: "not-labeled"
#     title: "An unmarked jar"
#     facts: {labeled: false}
#     expect: {allow: false, because: ["labeled"]}
test_not_labeled if {
	answer := policy.decision with input as {"facts": {"labeled": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"labeled"}
}

# What it refuses in "An unmarked jar", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_labeled_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"labeled": false,
		"clause": "labeling-a-donation-receptacle",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
