# The examples of MLT as fiscal sponsor, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["mlt-as-fiscal-sponsor_test"]

import data.handbook.mlt.policies["mlt-as-fiscal-sponsor"] as policy
import data.org.fairgarden.finances.policies["fiscal-sponsorship-agreement"] as agreement
import rego.v1

# Example: A community garden, while MLT is exempt
# MLT is recognized under Section 501(c)(3) and the garden preserves,
# develops or improves a community garden or open space.
# The answer should be yes.

# METADATA
# title: "A community garden, while MLT is exempt"
# custom:
#   example:
#     id: "all-well"
#     title: "A community garden, while MLT is exempt"
#     facts: {"recognized-501c3": true, "within-mission": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"recognized-501c3": true, "within-mission": true}}
	answer.allow == true
}

# Example: MLT has lost its exemption
# MLT is not recognized under Section 501(c)(3) and the garden preserves,
# develops or improves a community garden or open space.
# The answer should be no, because of (a).

# METADATA
# title: "MLT has lost its exemption"
# custom:
#   example:
#     id: "not-exempt"
#     title: "MLT has lost its exemption"
#     facts: {"recognized-501c3": false, "within-mission": true}
#     expect: {allow: false, because: ["exempt"]}
test_not_exempt if {
	answer := policy.decision with input as {"facts": {"recognized-501c3": false, "within-mission": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"exempt"}
}

# Example: A private club
# MLT is recognized under Section 501(c)(3) and the garden’s work is outside
# MLT’s mission.
# The answer should be no, because of (b).

# METADATA
# title: "A private club"
# custom:
#   example:
#     id: "not-mission"
#     title: "A private club"
#     facts: {"recognized-501c3": true, "within-mission": false}
#     expect: {allow: false, because: ["mission"]}
test_not_mission if {
	answer := policy.decision with input as {"facts": {"recognized-501c3": true, "within-mission": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"mission"}
}

# What it refuses in "MLT has lost its exemption",
# the agreement it is a clause of still refuses, whatever an organization
# that follows these documents adds.
test_not_exempt_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"recognized-501c3": false,
		"within-mission": true,
		"clause": "mlt-as-fiscal-sponsor",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "A private club", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_mission_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"recognized-501c3": true,
		"within-mission": false,
		"clause": "mlt-as-fiscal-sponsor",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
