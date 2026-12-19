# The examples of Using the licensed land, as tests:
# opa test shows whether the rules give the answers the organization says
# they should.
package handbook.mlt.tests["using-the-licensed-land_test"]

import data.handbook.mlt.policies["using-the-licensed-land"] as policy
import data.org.fairgarden.membership.policies["member-agreement"] as agreement
import rego.v1

# Example: Gardening, open to the neighborhood
# It is as a community garden and the group, its guests
# and the public may use it.
# The answer should be yes.

# METADATA
# title: "Gardening, open to the neighborhood"
# custom:
#   example:
#     id: "all-well"
#     title: "Gardening, open to the neighborhood"
#     facts: {"as-a-community-garden": true, "open-to-the-public": true}
#     expect: {allow: true}
test_all_well if {
	answer := policy.decision with input as {"facts": {"as-a-community-garden": true, "open-to-the-public": true}}
	answer.allow == true
}

# Example: A parking lot
# It is not as a community garden and the group, its guests
# and the public may use it.
# The answer should be no, because of (a).

# METADATA
# title: "A parking lot"
# custom:
#   example:
#     id: "not-garden"
#     title: "A parking lot"
#     facts: {"as-a-community-garden": false, "open-to-the-public": true}
#     expect: {allow: false, because: ["garden"]}
test_not_garden if {
	answer := policy.decision with input as {"facts": {"as-a-community-garden": false, "open-to-the-public": true}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"garden"}
}

# Example: Members only, all year
# It is as a community garden and it keeps the public out.
# The answer should be no, because of (b).

# METADATA
# title: "Members only, all year"
# custom:
#   example:
#     id: "not-public"
#     title: "Members only, all year"
#     facts: {"as-a-community-garden": true, "open-to-the-public": false}
#     expect: {allow: false, because: ["public"]}
test_not_public if {
	answer := policy.decision with input as {"facts": {"as-a-community-garden": true, "open-to-the-public": false}}
	answer.allow == false
	answer.missing == []
	object.keys(answer.reasons) == {"public"}
}

# What it refuses in "A parking lot", the agreement it is a clause of still
# refuses, whatever an organization that follows these documents adds.
test_not_garden_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"as-a-community-garden": false,
		"open-to-the-public": true,
		"clause": "using-the-licensed-land",
	}}]
	every answer in answers {
		answer.allow == false
	}
}

# What it refuses in "Members only, all year", the agreement it is a clause of
# still refuses, whatever an organization that follows these documents adds.
test_not_public_stands_in_the_agreement if {
	answers := [answer | answer := agreement.decision with input as {"facts": {
		"as-a-community-garden": true,
		"open-to-the-public": false,
		"clause": "using-the-licensed-land",
	}}]
	every answer in answers {
		answer.allow == false
	}
}
