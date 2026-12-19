# The examples of The garden indemnifying MLT, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["the-garden-indemnifying-mlt_test"]

import data.handbook.mlt.policies["the-garden-indemnifying-mlt"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A fine for a garden’s illegal bonfire,
# which the insurance does not cover
# It results from the garden’s willful violation of law,
# or reckless conduct and MLT’s insurance does not cover it.
# The answer should be yes.

# METADATA
# title: "A fine for a garden’s illegal bonfire, which the insurance does not cover"
# custom:
#   example:
#     id: "all-well"
#     title: "A fine for a garden’s illegal bonfire,
#       which the insurance does not cover"
#     facts: {"willful-or-reckless": true, insured: false}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"willful-or-reckless": true, "insured": false}}
	answer.allow == true
}

# Example: An accident nobody caused
# The garden did nothing willful or reckless and MLT’s insurance does not
# cover it.
# The answer should be no, because of (a).

# METADATA
# title: "An accident nobody caused"
# custom:
#   example:
#     id: "not-conduct"
#     title: "An accident nobody caused"
#     facts: {"willful-or-reckless": false, insured: false}
#     expect: {allow: false, because: ["conduct"]}
test_not_conduct if {
	answer := policy.decision with input as {"facts": {"willful-or-reckless": false, "insured": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"conduct"}
}

# Example: A claim the insurance pays
# It results from the garden’s willful violation of law,
# or reckless conduct and MLT’s insurance covers it.
# The answer should be no, because of (b).

# METADATA
# title: "A claim the insurance pays"
# custom:
#   example:
#     id: "not-uninsured"
#     title: "A claim the insurance pays"
#     facts: {"willful-or-reckless": true, insured: true}
#     expect: {allow: false, because: ["uninsured"]}
test_not_uninsured if {
	answer := policy.decision with input as {"facts": {"willful-or-reckless": true, "insured": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"uninsured"}
}

# What it refuses in "An accident nobody caused",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_conduct_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"willful-or-reckless": false,
		"insured": false,
		"clause": "the-garden-indemnifying-mlt",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A claim the insurance pays",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_uninsured_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"willful-or-reckless": true,
		"insured": true,
		"clause": "the-garden-indemnifying-mlt",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
